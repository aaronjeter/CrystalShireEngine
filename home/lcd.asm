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
