; The title screen's sky and logo: gradients with one colour per screen line.
; Each tile row of the logo has its own BG palette (title.asm): colour 0 is the sky, colour 1
; the logo's shadow and colour 2 its fill. TitleSkyLCD runs on every HBlank and writes those
; colours for the next line, so the rows' stripes become gradients.
; The handler and its table are copied into WRAM0 (wOverworldMapBlocks, unused on the title
; screen): an interrupt can come while any ROM bank is loaded.

DEF TITLE_SKY_FIRST EQU 24 ; the first line with colours of its own (the lines above share theirs)
DEF TITLE_SKY_LAST EQU 88  ; the first line of the Pokemon: the horizon's colour from here on
DEF TITLE_SKY_ENTRIES EQU TITLE_SKY_LAST - TITLE_SKY_FIRST + 1
DEF TITLE_SKY_ENTRY_SIZE EQU 16

DEF wTitleSkyCode EQUS "wOverworldMapBlocks"
DEF wTitleSkyTable EQUS "(wOverworldMapBlocks + TitleSkyLCDEnd - TitleSkyLCD)"

	assert TitleSkyLCDEnd - TitleSkyLCD + TitleSkyColorsEnd - TitleSkyColors <= wOverworldMapBlocksEnd - wOverworldMapBlocks
	assert LOW(wLYOverrides) == 0
	assert LOW(rBGPD) == LOW(rBGPI) + 1

TitleSky_On::
; Start the gradient. The LCD is off or the LCD interrupt disabled.
	ld hl, TitleSkyLCD
	ld de, wTitleSkyCode
	ld bc, TitleSkyLCDEnd - TitleSkyLCD
	rst CopyBytes
	ld hl, TitleSkyColors
	ld de, wTitleSkyTable
	ld bc, TitleSkyColorsEnd - TitleSkyColors
	rst CopyBytes
	ld a, LOW(wTitleSkyCode)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(wTitleSkyCode)
	ldh [hFunctionTargetHi], a
	ret

TitleSky_Off::
; Stop it: the LCD interrupt is off and points at LCDGeneric again.
	ld hl, rIE
	res LCD_STAT, [hl]
	ld a, LOW(LCDGeneric)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDGeneric)
	ldh [hFunctionTargetHi], a
	ret

TitleSkyLCD:
; The HBlank handler, run from wTitleSkyCode (position-independent).
; Scrolls the next line as LCDGeneric does (wLYOverrides: the logo's entrance), then writes
; the next line's colours: from line TITLE_SKY_FIRST - 1 on, the entry of the line below; on
; the last line of the frame, the last entry (the top of the screen).
	push af
	push hl
	ldh a, [rLY]
	ld l, a
	ld h, HIGH(wLYOverrides)
	ld a, [hl]
	ldh [rSCX], a
	ld a, l
	sub TITLE_SKY_FIRST - 1
	jr c, .done
	cp TITLE_SKY_ENTRIES
	jr c, .apply
	cp SCREEN_HEIGHT_PX - 1 - (TITLE_SKY_FIRST - 1)
	jr nz, .done
	ld a, TITLE_SKY_ENTRIES
.apply
	ld l, a
	ld h, 0
rept 4 ; TITLE_SKY_ENTRY_SIZE
	add hl, hl
endr
	ld a, l
	add LOW(wTitleSkyTable)
	ld l, a
	ld a, h
	adc HIGH(wTitleSkyTable)
	ld h, a
; colours 0-2 of the line's palette
	ld a, [hli]
	ldh [rBGPI], a
rept 3 * PAL_COLOR_SIZE
	ld a, [hli]
	ldh [rBGPD], a
endr
; colour 0 of a second palette
	ld a, [hli]
	ldh [rBGPI], a
rept PAL_COLOR_SIZE
	ld a, [hli]
	ldh [rBGPD], a
endr
.done
	pop hl
	pop af
	reti
TitleSkyLCDEnd:

MACRO title_blend
; Sets \1_r, \1_g, \1_b for line \2 if it is between lines \3 and \4:
; a blend from the colour \5, \6, \7 at line \3 to the colour \8, \9, \<10> at line \4.
	if (\2) >= (\3) && (\2) <= (\4)
		DEF blend_a = (\4) - (\2)
		DEF blend_b = (\2) - (\3)
		DEF blend_n = (\4) - (\3)
		DEF \1_r = ((\5) * blend_a + (\8) * blend_b + blend_n / 2) / blend_n
		DEF \1_g = ((\6) * blend_a + (\9) * blend_b + blend_n / 2) / blend_n
		DEF \1_b = ((\7) * blend_a + (\<10>) * blend_b + blend_n / 2) / blend_n
	endc
ENDM

MACRO title_sky_entry
; \1: the screen line. Its colours are in sky_*, edge_* and fill_*.
; An entry: the palette index of the line's tile row (colour 0, with auto-increment) and its
; colours 0-2; then a second palette index and its colour 0 (the subtitle's palette on its
; row, the same palette again elsewhere); padded to TITLE_SKY_ENTRY_SIZE.
; Below the logo the rows use palette 0: its colours 1 and 2 are Delibird's (title.pal).
	if (\1) < 32
		DEF sky_pal = 2
	elif (\1) < 40
		DEF sky_pal = 3
	elif (\1) < 48
		DEF sky_pal = 4
	elif (\1) < 56
		DEF sky_pal = 5
	elif (\1) < 72
		DEF sky_pal = 6
	else
		DEF sky_pal = 0
	endc
	DEF sky_pal2 = sky_pal
	if (\1) >= 64 && (\1) < 72
		DEF sky_pal2 = 1
	endc
	db $80 | (sky_pal * 8)
	RGB sky_r, sky_g, sky_b
	if sky_pal == 0
		RGB 30, 08, 02
		RGB 21, 16, 31
	else
		RGB edge_r, edge_g, edge_b
		RGB fill_r, fill_g, fill_b
	endc
	db $80 | (sky_pal2 * 8)
	RGB sky_r, sky_g, sky_b
	ds TITLE_SKY_ENTRY_SIZE - 10, 0
ENDM

MACRO title_sky_colors
; The three gradients at line \1. The colours they pass through are the old stripes'.
; The sky keeps one colour down to line 33: VBlank can run on into the top lines of the
; frame, and the HBlanks it holds up would otherwise show.
	title_blend sky, \1,  0, 33,  7,  4, 17,  7,  4, 17
	title_blend sky, \1, 33, 45,  7,  4, 17, 13,  5, 21
	title_blend sky, \1, 45, 55, 13,  5, 21, 19,  7, 21
	title_blend sky, \1, 55, 63, 19,  7, 21, 25, 10, 19
	title_blend sky, \1, 63, 73, 25, 10, 19, 29, 14, 15
	title_blend sky, \1, 73, 88, 29, 14, 15, 31, 25, 19
; the logo's shadow
	title_blend edge, \1,  0, 24,  7,  7,  7,  7,  7,  7
	title_blend edge, \1, 24, 36,  7,  7,  7, 13, 13, 13
	title_blend edge, \1, 36, 44, 13, 13, 13, 19, 19, 19
	title_blend edge, \1, 44, 52, 19, 19, 19, 25, 25, 25
	title_blend edge, \1, 52, 64, 25, 25, 25, 31, 31, 31
	title_blend edge, \1, 64, 88, 31, 31, 31, 31, 31, 31
; the logo's fill
	title_blend fill, \1,  0, 24, 31, 31, 31, 31, 31, 31
	title_blend fill, \1, 24, 36, 31, 31, 31, 31, 31, 18
	title_blend fill, \1, 36, 44, 31, 31, 18, 29, 28, 12
	title_blend fill, \1, 44, 52, 29, 28, 12, 28, 25,  6
	title_blend fill, \1, 52, 64, 28, 25,  6, 26, 21,  0
	title_blend fill, \1, 64, 88, 26, 21,  0, 26, 21,  0
ENDM

TitleSkyColors:
; Entry n is written in the HBlank of line TITLE_SKY_FIRST - 1 + n: the colours of the line
; below it. The last entry is written on the last line of the frame: the top of the screen.
	for sky_y, TITLE_SKY_FIRST, TITLE_SKY_LAST + 1
		title_sky_colors sky_y
		title_sky_entry sky_y
	endr
	title_sky_colors 0
	title_sky_entry 0
TitleSkyColorsEnd:
	assert TitleSkyColorsEnd - TitleSkyColors == (TITLE_SKY_ENTRIES + 1) * TITLE_SKY_ENTRY_SIZE
