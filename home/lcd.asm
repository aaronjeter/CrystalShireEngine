; LCD handling

LCDGeneric::
	push af
; At this point it's assumed we're in BANK(wLYOverrides)!
	push bc
	ldh a, [rLY]
	cp SCREEN_HEIGHT_PX
	jr c, .continue
	xor a
.continue
	ld c, a
	ld b, HIGH(wLYOverrides)
	ld a, [bc]
	ld b, a
	ldh a, [hLCDCPointer]
	ld c, a
	ld a, b
	ldh [c], a
	pop bc
	pop af
	reti

LCDDoublesWX::
; The double battle screen's moving window (engine/battle_anims/doubles_window.asm):
; rWX = hWX - the line's override (an SCX value). Same bank assumption as LCDGeneric.
	push af
	push bc
	ldh a, [rLY]
	cp SCREEN_HEIGHT_PX
	jr c, .continue
	xor a
.continue
	ld c, a
	ld b, HIGH(wLYOverrides)
	ld a, [bc]
	ld b, a
	ldh a, [hWX]
	sub b
	ldh [rWX], a
	pop bc
	pop af
	reti

LCDBandColors::
; Colour changes between bands of screen lines, so that pictures stacked one below the other
; can each have their own colours in the same palette entries (engine/gfx/band_colors.asm).
; An LYC interrupt on the last line of a band: apply the wBandColors entry at wBandColorsNext
; (its steps, one per HBlank from this line on; each writes BAND_COLORS_RUNS runs of a
; palette index and BAND_COLORS_RUN_COLORS colours), then set rLYC and wBandColorsNext for
; the entry that follows.
	push af
	push bc
	push hl
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBandColors)
	ldh [rSVBK], a
	ld hl, wBandColorsNext
	ld l, [hl]
	assert BAND_COLORS_REGISTER == 0 && BAND_COLORS_STEPS == 1
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
.step
.wait_draw
	ldh a, [rSTAT]
	and %11
	cp %11
	jr nz, .wait_draw
.wait_hblank
	ldh a, [rSTAT]
	and %11
	jr nz, .wait_hblank
rept BAND_COLORS_RUNS
	ld a, [hli]
	ldh [c], a
	inc c
rept BAND_COLORS_RUN_COLORS * PAL_COLOR_SIZE
	ld a, [hli]
	ldh [c], a
endr
	dec c
endr
	dec b
	jr nz, .step
	ld a, [hli]
	ldh [rLYC], a
	ld a, [hl]
	ld [wBandColorsNext], a
	pop af
	ldh [rSVBK], a
	pop hl
	pop bc
	pop af
	reti

LCDFieldGradientEffect::
; LCDFieldGradient while a per-line effect runs too (LCDGeneric on every HBlank): the LYC
; interrupt comes on the band's last line (or the first interrupt after it, if it was held up).
	push af
	push hl
	ld hl, rLYC
	ldh a, [rLY]
	cp [hl]
	pop hl
	jr nc, LCDFieldGradient.band
	pop af
	jmp LCDGeneric

LCDFieldGradientEffectWX::
; LCDFieldGradientEffect for the double battle screen's moving window (LCDDoublesWX).
	push af
	push hl
	ld hl, rLYC
	ldh a, [rLY]
	cp [hl]
	pop hl
	jr nc, LCDFieldGradient.band
	pop af
	jmp LCDDoublesWX

LCDFieldGradient::
; The battle screen's background gradient (engine/battle/field_gradient.asm): an LYC interrupt
; on the last line of each band.
	push af
.band
	ldh a, [hROMBank]
	push af
	ld a, BANK(_LCDFieldGradient)
	; (Bankswitch, without the call: a late interrupt has few cycles to spare)
	ldh [hROMBank], a
	ld [MBC3RomBank], a
	call _LCDFieldGradient
	pop af
	rst Bankswitch
	pop af
	reti

LCDMenuGradient::
; The HBlank interrupt of a screen with a gradient (engine/gfx/menu_gradient.asm). On the
; last line of a band, the next band's color (wMenuGradientColor) goes to color 0 of its
; palettes; on a band's first line, the color after that is read from wLYOverrides for the
; next time. The write is short, to be over before the next line is drawn, also with
; sprites on the line. Line 0 writes the top band again (after a palette update).
; When it comes late (the screen is being drawn, or the frame has ended): the frame's top
; band at once; a band's color at the next HBlank, a line low, but not while an HBlank DMA
; copies, which reads through the WRAM bank selected as each HBlank starts.
; MENU_GRADIENT_SPRITES in place of a color: the sprites in wMenuGradientOAM from this line on
; (the next frame starts with wShadowOAM's again). Not while an HBlank DMA copies.
	push af
	ldh a, [rSTAT]
	and %11
	jr nz, .late
	ldh a, [rLY]
	rrca
	jr nc, .first_line
.write
	push hl
	push de
	ld a, [wMenuGradientColorLo]
	ld e, a
	ld a, [wMenuGradientColorHi]
	ld d, a
	ld hl, rBGPI
	bit MENU_GRADIENT_PALS_A_F, d
	jr z, .pals_b
for n, 8
if n == 1 || n == 3 || n == 4 || n == 6
	ld [hl], 1 << rBGPI_AUTO_INCREMENT | (n * PALETTE_SIZE)
	inc l
	ld [hl], e
	ld [hl], d
	dec l
endc
endr
	jr .written
.pals_b
	assert HIGH(MENU_GRADIENT_SPRITES) == 0
	inc d
	dec d
	jr z, .sprites ; (carry is kept)
for n, 8
if n == 0 || n == 2 || n == 7
	ld [hl], 1 << rBGPI_AUTO_INCREMENT | (n * PALETTE_SIZE)
	inc l
	ld [hl], e
	ld [hl], d
	dec l
endc
endr
.written
	pop de
	pop hl
	jr c, .done ; (carry: the band's last line)
	ldh a, [rLY]
	rrca
	and %01111111
.next_color
	; a = the band of this line: the color of the one after the next
	inc a
	add a
	cp SCREEN_HEIGHT_PX
	jr c, .got_band
	xor a
.got_band
	push hl
	ld l, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wLYOverrides)
	ldh [rSVBK], a
	ld h, HIGH(wLYOverrides)
	ld a, [hli]
	ld [wMenuGradientColorLo], a
	ld a, [hl]
	ld [wMenuGradientColorHi], a
	pop af
	ldh [rSVBK], a
	pop hl
.done
	pop af
	reti

.first_line
	and a
	jr nz, .next_color
	jr .write

.late
	ldh a, [rLY]
	cp SCREEN_HEIGHT_PX
	ccf
	jr c, .write
	rrca
	jr c, .done ; (the band's last line: its own interrupt is still to come)
	ldh a, [rHDMA5]
	add a
	jr nc, .done
.wait
	ldh a, [rSTAT]
	and %11
	jr nz, .wait
	jmp .write

.sprites
	push af
	ldh a, [rHDMA5]
	add a
	jr nc, .no_sprites
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMenuGradientOAM)
	ldh [rSVBK], a
	ld a, HIGH(wMenuGradientOAM)
	call hTransferShadowOAM.from
	pop af
	ldh [rSVBK], a
.no_sprites
	pop af
	jr .written

LCDMenuColors::
; The HBlank interrupt of a screen whose colors change from line to line
; (engine/gfx/menu_colors.asm): this line's entry, a palette index and a color, is written
; for the next line. Nothing is written when it comes late, after the HBlank: what is begun in
; an HBlank ends before the next line's drawing starts. (No waiting for the next HBlank: an
; HBlank DMA that is stopped on a certain line would be stopped late.)
	push af
	ldh a, [rSTAT]
	and %11
	jr nz, .late
	push hl
	ldh a, [rSVBK]
	push af
	ld a, BANK(wLYOverrides)
	ldh [rSVBK], a
	ldh a, [rLY]
	ld l, a
	ld h, HIGH(wLYOverrides)
	ld a, [hl]
	ldh [rBGPI], a
	inc h
	ld a, [hl]
	ldh [rBGPD], a
	inc h
	ld a, [hl]
	ldh [rBGPD], a
	pop af
	ldh [rSVBK], a
	pop hl
.late
	pop af
	reti

DisableLCD::
; Turn the LCD off

; Don't need to do anything if the LCD is already off
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	ret z

	xor a
	ldh [rIF], a
	ldh a, [rIE]
	ld b, a

; Disable VBlank
	res VBLANK, a
	ldh [rIE], a

.wait
; Wait until VBlank would normally happen
	ldh a, [rLY]
	cp LY_VBLANK + 1
	jr nz, .wait

	ldh a, [rLCDC]
	and ~(1 << rLCDC_ENABLE)
	ldh [rLCDC], a

	xor a
	ldh [rIF], a
	ld a, b
	ldh [rIE], a
	ret

EnableLCD::
	ldh a, [rLCDC]
	set rLCDC_ENABLE, a
	ldh [rLCDC], a
	ret
