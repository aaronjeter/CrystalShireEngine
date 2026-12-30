; The journal's colors by line (LCDMenuColors, engine/gfx/menu_colors.asm). On the list the
; chosen mission's two rows are shaded in its region's color, light to deeper; on a mission's
; page the region's color fades from the band down into the white of the page.

DEF JOURNAL_ROW_SHADES    EQU 8  ; a list row's levels, one for two lines
DEF JOURNAL_FADE_SHADES   EQU 36 ; a mission page's levels, one for two lines
DEF JOURNAL_LIST_LINE     EQU 2 * TILE_WIDTH ; the first mission's first line
DEF JOURNAL_ROW_LINES     EQU 2 * TILE_WIDTH
DEF JOURNAL_COLORS_FIRST  EQU JOURNAL_LIST_LINE - 1 ; the entries in use
DEF JOURNAL_COLORS_END    EQU 12 * TILE_WIDTH + 1
DEF JOURNAL_IDLE_ENTRY    EQU $80 | (JOURNALPAL_BAR * PALETTE_SIZE) ; the bar's black
	assert JOURNAL_LIST_LINE + JOURNAL_FADE_SHADES * 2 <= 11 * TILE_WIDTH
	assert JOURNAL_LIST_LINE + JOURNAL_LIST_ROWS * JOURNAL_ROW_LINES < JOURNAL_COLORS_END

MACRO journal_shades
; red, green, blue, the color's share in percent at the first level and at the last, levels
	for i, \6
		DEF share = (\4) + ((\5) - (\4)) * i / ((\6) - 1)
		RGB 31 - ((31 - (\1)) * share + 50) / 100, 31 - ((31 - (\2)) * share + 50) / 100, 31 - ((31 - (\3)) * share + 50) / 100
	endr
ENDM

JournalShowPage::
; Copies the page to the BG map that isn't shown, then shows that map, so the new tiles and
; attributes appear together; the page's colors by line come with them, from the same frame.
	ldh a, [rLCDC]
	bit rLCDC_BG_TILEMAP, a
	ld bc, (4 << 8) | 3 ; BG map 1: attributes, then tiles
	jr z, .copy
	ld bc, (2 << 8) | 1 ; BG map 0: attributes, then tiles
.copy
	ld a, b
	ldh [hBGMapMode], a
	push bc
	ld c, 4
	call DelayFrames
	pop bc
	ld a, c
	ldh [hBGMapMode], a
	ld c, 3
	call DelayFrames
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	jr z, .colors
	call DelayFrame
	xor a
	ldh [hBGMapMode], a
	jr .show

.colors
; the map is whole by now. The entries are written while the lines below them are drawn,
; and the map changes when the last line has been.
	xor a
	ldh [hBGMapMode], a
.wait
	ldh a, [rLY]
	cp JOURNAL_COLORS_END + 1
	jr c, .wait
	cp JOURNAL_COLORS_END + 20
	jr nc, .wait
	di
	call JournalColors
.wait_end
	ldh a, [rLY]
	cp LY_VBLANK
	jr c, .wait_end
	call .show
	ldh a, [hFunctionTargetLo]
	cp LOW(LCDMenuColors)
	jmp nz, MenuColorsOn
	reti

.show
	ldh a, [rLCDC]
	xor 1 << rLCDC_BG_TILEMAP
	ldh [rLCDC], a
	ret

JournalColors:
; The entries for the page in wTilemap and wAttrmap.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMenuColorsIndex)
	ldh [rSVBK], a
	ld hl, wMenuColorsIndex
	ld bc, (SCREEN_HEIGHT_PX << 8) | JOURNAL_IDLE_ENTRY
	call .Fill
	ld hl, wMenuColorsLow
	ld bc, SCREEN_HEIGHT_PX << 8
	call .Fill
	ld hl, wMenuColorsHigh
	ld bc, SCREEN_HEIGHT_PX << 8
	call .Fill
	hlcoord 0, 1, wAttrmap
	ld a, [hl]
	cp JOURNALPAL_BAND
	jr z, .mission
	ld a, [wJournalCount]
	and a
	jr z, .done
	call .List
	jr .done
.mission
	call .Mission
.done
	pop af
	ldh [rSVBK], a
	ret

.Fill:
; b bytes c from hl
	ld [hl], c
	inc l
	dec b
	jr nz, .Fill
	ret

.List:
; The chosen mission's rows: its palette's color 0 a level darker every two lines, and white
; again under them. The region's name below the title has the gray palette, which follows
; in two steps. An offered mission's rows have the gray palette only. Of the two palettes,
; the one that the row below uses is white again on that row's first line, the other a line
; later.
	ld a, [wJournalScroll]
	ld b, a
	ld a, [wJournalCursor]
	sub b
	ld b, a ; the row
	hlcoord 0, 2, wAttrmap
	ld de, 2 * SCREEN_WIDTH
	and a
	jr z, .got_row
.next_row
	add hl, de
	dec a
	jr nz, .next_row
.got_row
	ld a, [hl]
	and PALETTE_MASK
	ld c, a ; the rows' palette
	add hl, de
	ld a, [hl]
	and PALETTE_MASK
	push af ; the palette of the row below
	ld a, c
	ld hl, JournalRowShades
	sub JOURNALPAL_JOHTO
	jr c, .got_shades ; gray
	inc a
	ld de, JOURNAL_ROW_SHADES * PAL_COLOR_SIZE
.next_region
	add hl, de
	dec a
	jr nz, .next_region
.got_shades
	ld a, c
	add a
	add a
	add a
	or $80
	ld c, a ; its index
	ld a, b
	swap a ; * JOURNAL_ROW_LINES
	add JOURNAL_LIST_LINE - 1
	ld b, a ; the entry that shows on the rows' first line
	assert JOURNAL_ROW_LINES == 16
	ld d, JOURNAL_ROW_SHADES
.row_shade
	call .PutColor
	ld a, d
	cp JOURNAL_ROW_SHADES / 2
	jr z, .gray_shade
	cp JOURNAL_ROW_SHADES / 4
	jr nz, .row_next
.gray_shade
; the fifth level and the seventh: the gray palette a line sooner
	ld a, c
	cp $80 | (JOURNALPAL_GRAY * PALETTE_SIZE)
	jr z, .row_next
	push bc
	dec b
	ld c, $80 | (JOURNALPAL_GRAY * PALETTE_SIZE)
	call .PutColor
	pop bc
.row_next
	inc hl
	inc hl
	inc b
	inc b
	dec d
	jr nz, .row_shade
	ld hl, .White
	pop af
	cp JOURNALPAL_GRAY
	jr nz, .rows_first
	push bc
	ld c, $80 | (JOURNALPAL_GRAY * PALETTE_SIZE)
	call .PutColor
	pop bc
	inc b
	jr .PutColor
.rows_first
	call .PutColor
	inc b
	ld c, $80 | (JOURNALPAL_GRAY * PALETTE_SIZE)
	jr .PutColor

.Mission:
; From the band down, the text palette's color 0 and the gray palette's a level lighter
; every two lines, the gray one a line after the other, to white above the text box.
	ld a, [wJournalMission]
	farcall Journal_GetMission
	ld a, BANK(Journal_GetMission)
	call GetFarByte ; MISSION_REGION
	ld hl, JournalFadeShades
	and a
	jr z, .got_fade
	ld de, JOURNAL_FADE_SHADES * PAL_COLOR_SIZE
.next_fade
	add hl, de
	dec a
	jr nz, .next_fade
.got_fade
	ld b, JOURNAL_LIST_LINE - 1
	ld d, JOURNAL_FADE_SHADES
.fade_shade
	ld c, $80 | (JOURNALPAL_TEXT * PALETTE_SIZE)
	call .PutColor
	inc b
	ld c, $80 | (JOURNALPAL_GRAY * PALETTE_SIZE)
	call .PutColor
	inc b
	inc hl
	inc hl
	dec d
	jr nz, .fade_shade
	ret

.PutColor:
; The entry b: palette index c, the color at hl. Preserves bc, d and hl.
	push de
	ld a, [hli]
	ld e, [hl]
	dec hl
	push hl
	ld h, HIGH(wMenuColorsIndex)
	ld l, b
	ld [hl], c
	inc h
	ld [hl], a
	inc h
	ld [hl], e
	pop hl
	pop de
	ret

.White:
	RGB 31, 31, 31

JournalRowShades:
; an offered mission's gray, then per MREGION_*
	journal_shades 20, 20, 20, 15, 50, JOURNAL_ROW_SHADES
	journal_shades {JOURNAL_JOHTO_RGB}, 15, 50, JOURNAL_ROW_SHADES
	journal_shades {JOURNAL_KANTO_RGB}, 15, 50, JOURNAL_ROW_SHADES
	journal_shades {JOURNAL_HOENN_RGB}, 15, 50, JOURNAL_ROW_SHADES
	journal_shades {JOURNAL_WORLD_RGB}, 15, 50, JOURNAL_ROW_SHADES

JournalFadeShades:
; per MREGION_*
	journal_shades {JOURNAL_JOHTO_RGB}, 55, 0, JOURNAL_FADE_SHADES
	journal_shades {JOURNAL_KANTO_RGB}, 55, 0, JOURNAL_FADE_SHADES
	journal_shades {JOURNAL_HOENN_RGB}, 55, 0, JOURNAL_FADE_SHADES
	journal_shades {JOURNAL_WORLD_RGB}, 55, 0, JOURNAL_FADE_SHADES
