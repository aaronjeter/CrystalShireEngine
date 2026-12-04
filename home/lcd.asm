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

LCDSelectBox::
; The Select box (engine/items/registered_items.asm) shows up to four item pictures, one
; below the other, all in the text palette's two middle colours. This LYC interrupt comes
; on the last line of each picture's band and changes those two colours in that line's
; HBlank: to the next picture's, and after the last band back to the first picture's.
	push af
	push hl
	ldh a, [rSVBK]
	push af
	ld a, BANK(wSelectBoxColors)
	ldh [rSVBK], a
	ld a, (1 << rBGPI_AUTO_INCREMENT) | (PAL_BG_TEXT * PALETTE_SIZE + PAL_COLOR_SIZE)
	ldh [rBGPI], a
	ld hl, wSelectBoxNextColors
	ld l, [hl]
.wait_draw
	ldh a, [rSTAT]
	and %11
	cp %11
	jr nz, .wait_draw
.wait_hblank
	ldh a, [rSTAT]
	and %11
	jr nz, .wait_hblank
rept 2 * PAL_COLOR_SIZE
	ld a, [hli]
	ldh [rBGPD], a
endr
	ldh a, [rLYC]
	add SELECT_BOX_BAND_LINES
	cp SELECT_BOX_FIRST_LYC + (NUM_REGISTERED_ITEMS - 1) * SELECT_BOX_BAND_LINES
	jr c, .set
	jr nz, .frame_done
	ld l, LOW(wSelectBoxColors) ; after the last band: the first picture's colours
	jr .set
.frame_done
	ld a, SELECT_BOX_FIRST_LYC
.set
	ldh [rLYC], a
	ld a, l
	ld [wSelectBoxNextColors], a
	pop af
	ldh [rSVBK], a
	pop hl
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
