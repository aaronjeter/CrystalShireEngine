; Colour changes between bands of screen lines.
; A screen that stacks pictures one below the other can give each its own colours in the same
; palette entries: wBandColors holds a ring of entries, one per boundary between bands, and
; LCDBandColors (home/lcd.asm) applies each on the last line of the band above it.
; An entry: db the palette index register (LOW(rBGPI) or LOW(rOBPI)), db steps; per step,
; BAND_COLORS_RUNS runs of [db palette index with auto-increment, BAND_COLORS_RUN_COLORS
; colours]; then db the line of the next change, db the low byte of the next entry's address.
; The last entry names the first, and should set the first band's colours again for the
; next frame. A step is written in one HBlank, so an entry with n steps needs n - 1 lines
; below its line on which the changed colours are not shown.

	assert LOW(rBGPD) == LOW(rBGPI) + 1 && LOW(rOBPD) == LOW(rOBPI) + 1
	assert HIGH(wBandColors) == HIGH(wBandColorsEnd - 1)

BandColorsOn::
; Start applying wBandColors: a = the line of the first change, whose entry is the first in
; wBandColors. The first band's colours must already be in the palettes.
	push af
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBandColorsNext)
	ldh [rSVBK], a
	ld a, LOW(wBandColors)
	ld [wBandColorsNext], a
	pop af
	ldh [rSVBK], a
	ld hl, rIE
	res LCD_STAT, [hl]
	ld a, LOW(LCDBandColors)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDBandColors)
	ldh [hFunctionTargetHi], a
	pop af
	ldh [rLYC], a
	ld a, 1 << rSTAT_INT_LYC
	ldh [rSTAT], a
	ldh a, [rIF]
	res LCD_STAT, a
	ldh [rIF], a
	set LCD_STAT, [hl]
	ret

BandColorsOff::
; Stop it: the LCD interrupt is as it was (off, LCDGeneric on HBlank).
	ld hl, rIE
	res LCD_STAT, [hl]
	ld a, 1 << rSTAT_INT_DEFAULT
	ldh [rSTAT], a
	ld a, LOW(LCDGeneric)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDGeneric)
	ldh [hFunctionTargetHi], a
	ldh a, [rIF]
	res LCD_STAT, a
	ldh [rIF], a
	ret
