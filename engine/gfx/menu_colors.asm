; Colors that change from one screen line to the next, for menus (LCDMenuColors, home/lcd.asm).
; Each screen line has an entry: a palette index and a color, written in that line's HBlank,
; so it shows from the next line on. Line 143's entry is line 0's color. One color a line: a
; screen with more colors to change takes turns between them.
; The entries are three lists of a byte a line, each at the start of a page, one page after
; the other: the indexes, the colors' low bytes, their high bytes. They use RAM that only
; battle animations use otherwise.
;
; The party menu (PartyMenuColors): each card is shaded from light to dark, and so is the
; background. The Passport (PassportColors): a sheen down the border, in a metal for the
; Leagues beaten, and down the page.
; Clearing the palettes turns the colors off (ClearPalettes), and so does loading another
; screen's layout. A screen that is built with white palettes has its colors come on with
; them (wMenuColorsArmed, MenuColorsReveal from SetDefaultBGPAndOBP). Nothing with Field
; Colors off in the Options.

DEF wMenuColorsIndex   EQUS "wLYOverrides"
DEF wMenuColorsLow     EQUS "wLYOverridesBackup"
DEF wMenuColorsHigh    EQUS "wBattleAnimTileDict"
DEF wMenuColorsScratch EQUS "(wBattleAnimTileDict + SCREEN_HEIGHT_PX)"
	assert LOW(wMenuColorsIndex) == 0
	assert wMenuColorsLow == wMenuColorsIndex + $100 && wMenuColorsHigh == wMenuColorsLow + $100
	assert BANK(wMenuColorsLow) == BANK(wMenuColorsIndex) && BANK(wMenuColorsHigh) == BANK(wMenuColorsIndex)
	assert BANK(wBGPals1) == BANK(wMenuColorsIndex) && LOW(wBGPals1) == 0

DEF PARTY_SHADES EQU 20 ; a card's levels, one for two lines

DEF wMenuColorsShades EQUS "wMenuColorsScratch" ; PARTY_SHADES levels of red, of green, of blue
DEF wMenuColorsWeight EQUS "(wMenuColorsScratch + PARTY_SHADES * 3)"
DEF wMenuColorsLevel  EQUS "(wMenuColorsScratch + PARTY_SHADES * 3 + 1)"
DEF wMenuColorsBg     EQUS "(wMenuColorsScratch + PARTY_SHADES * 3 + 2)"
DEF wMenuColorsShown  EQUS "(wMenuColorsScratch + PARTY_SHADES * 3 + 3)"
DEF wMenuColorsMetal  EQUS "(wMenuColorsScratch + PARTY_SHADES * 3 + 4)" ; (2 bytes)
; the Passport's three colors at each brightness, and two palettes for each tile row
DEF wMenuColorsTable  EQUS "(wMenuColorsScratch + PARTY_SHADES * 3 + 6)"
DEF wMenuColorsRows   EQUS "wMenuColorsShades" ; (the party menu's)
	assert SCREEN_HEIGHT * 2 <= PARTY_SHADES * 3
	assert wMenuColorsTable + (16 + 1) * 3 * PAL_COLOR_SIZE <= wBattleAnimEnd

DEF PARTY_CARD_LINES  EQU 5 * TILE_WIDTH
DEF PARTY_CARD_FILLED EQU PARTY_CARD_LINES - 4 ; the lines below are the background
DEF PARTY_BAR_LINE    EQU 3 * PARTY_CARD_LINES
DEF PARTY_BAR_SHADES  EQU 10

MenuColorsOn::
; The entries are applied from here on.
	di
	ld a, LOW(LCDMenuColors)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDMenuColors)
	ldh [hFunctionTargetHi], a
	ld a, 1 << rSTAT_INT_MODE_0
	ldh [rSTAT], a
	ldh a, [rIF]
	res LCD_STAT, a
	ldh [rIF], a
	ldh a, [rIE]
	set LCD_STAT, a
	ldh [rIE], a
	reti

MenuColorsPause::
; Not applied until MenuColorsOn; the entries stay. Preserves all registers.
	push af
	ldh a, [hFunctionTargetLo]
	cp LOW(LCDMenuColors)
	jr nz, .done
	ldh a, [hFunctionTargetHi]
	cp HIGH(LCDMenuColors)
	jr nz, .done
	push hl
	ld hl, rIE
	res LCD_STAT, [hl]
	pop hl
.done
	pop af
	ret

MenuColorsReveal::
; SetDefaultBGPAndOBP: a menu's entries that were waiting for its palettes are applied from
; the frame that shows those. Preserves all registers.
	push af
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMenuColorsArmed)
	ldh [rSVBK], a
	ld a, [wMenuColorsArmed]
	and a
	jr z, .not_armed
	xor a
	ld [wMenuColorsArmed], a
	pop af
	ldh [rSVBK], a
	call DelayFrame ; (the palettes are in; no line is drawn before the next frame)
	call MenuColorsOn
	pop af
	ret
.not_armed
	pop af
	ldh [rSVBK], a
	pop af
	ret

MenuColorsOff::
; No more of it: the interrupt is off, as it was, and wLYOverrides is clear again. Preserves
; all registers.
	push af
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMenuColorsArmed)
	ldh [rSVBK], a
	xor a
	ld [wMenuColorsArmed], a
	pop af
	ldh [rSVBK], a
	ldh a, [hFunctionTargetLo]
	cp LOW(LCDMenuColors)
	jr nz, .done
	ldh a, [hFunctionTargetHi]
	cp HIGH(LCDMenuColors)
	jr nz, .done
	di
	ldh a, [rIE]
	res LCD_STAT, a
	ldh [rIE], a
	ld a, LOW(LCDGeneric)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDGeneric)
	ldh [hFunctionTargetHi], a
	ldh a, [rIF]
	res LCD_STAT, a
	ldh [rIF], a
	ei
	push hl
	push bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wLYOverrides)
	ldh [rSVBK], a
	ld hl, wLYOverrides
	ld bc, SCREEN_HEIGHT_PX
	xor a
	rst ByteFill
	pop af
	ldh [rSVBK], a
	pop bc
	pop hl
.done
	pop af
	ret

PartyMenuColorsShow::
; The party menu's entries (PartyMenuColors made them) are applied again.
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	ret nz
	jmp MenuColorsOn

MenuColors_Put:
; The entry for screen line b: palette index c, color de. Preserves bc, de and hl.
	push hl
	ld a, b
	and a
	jr nz, .got_line
	ld a, SCREEN_HEIGHT_PX
.got_line
	dec a
	ld l, a
	ld h, HIGH(wMenuColorsIndex)
	di
	ld [hl], c
	inc h
	ld [hl], e
	inc h
	ld [hl], d
	ei
	pop hl
	ret

MenuColors_Pack:
; de = the color of red e, green d, blue a. Preserves bc and hl.
	push bc
	add a
	add a
	ld b, a
	ld a, d
	rrca
	rrca
	rrca
	ld c, a
	and %11100000
	or e
	ld e, a
	ld a, c
	and %00000011
	or b
	ld d, a
	pop bc
	ret

; The party menu ----------------------------------------------------------------------------

PartyMenuColors::
; The party menu's entries, from the palettes in wBGPals1 (PartyCards_WritePals): each card's
; color 0 from a light shade of its color at the top to a darker one at the bottom (.Curve), the left
; cards' on even lines and the right cards' on odd ones; the color between the cards
; (color 2 of each card's palette) in six steps down the screen, written in place of a
; card's color where it changes; the bar's color 0 under them. On the four lines under a
; card, which show the background, its two colors are set as its top line needs them: they
; are right for the next frame also when entries above the card aren't applied then (while
; another interrupt runs long: the card is too light lower down, on that frame). The top
; cards' are set again at the bottom of the screen.
; a nonzero: the palettes are being shown, and so are these.
	ld b, a
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	ret nz
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMenuColorsIndex)
	ldh [rSVBK], a
	ld a, b
	ld [wMenuColorsShown], a
	xor a
.card
	push af
	call .Card
	pop af
	inc a
	cp PARTY_LENGTH
	jr c, .card
	; the bar
	ld b, PARTY_BAR_LINE
	ld c, 1 << rBGPI_AUTO_INCREMENT | (6 * PALETTE_SIZE)
	ld hl, .BarColors
.bar
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	call MenuColors_Put
	inc b
	call MenuColors_Put
	inc b
	ld a, b
	cp PARTY_BAR_LINE + PARTY_BAR_SHADES * 2
	jr c, .bar
	; on the bar's last lines, the top cards' first colors once more (the entries under
	; those cards may not have been applied)
	ld hl, .TopCards
.top_card
	ld a, [hli]
	ld c, a
	push hl
	ld l, a
	ld h, HIGH(wBGPals1)
	res rBGPI_AUTO_INCREMENT, l
	ld a, [hli]
	ld e, a
	ld d, [hl]
	pop hl
	call MenuColors_Put
	inc b
	ld a, b
	cp SCREEN_HEIGHT_PX
	jr c, .top_card
	; shown now, or with the palettes
	ld a, [wMenuColorsShown]
	ld b, a
	and a
	ld a, TRUE
	jr z, .armed
	xor a
.armed
	ld [wMenuColorsArmed], a
	pop af
	ldh [rSVBK], a
	ld a, b
	and a
	ret z
	jmp MenuColorsOn

.Card:
; The entries of card a's palette.
	ld c, a
	add a
	add a
	add a
	ld l, a
	ld h, HIGH(wBGPals1)
	push bc
	call .Shades
	pop bc
	; b = the card's first line, c = its palette's index
	ld a, c
	srl a
	ld b, a
	add a
	add a
	add b
	add a
	add a
	add a
	assert PARTY_CARD_LINES == 40
	ld d, a ; the row's first line
	ld a, c
	and 1
	add d
	ld b, a
	ld a, c
	add a
	add a
	add a
	or 1 << rBGPI_AUTO_INCREMENT
	ld c, a
	ld a, d
	call .BgLevel
	ld [wMenuColorsBg], a
	xor a
.line
	ld [wMenuColorsLevel], a
	cp PARTY_CARD_FILLED / 2
	jr z, .first_fill
	jr nc, .first_bg
	ld a, b
	call .BgLevel
	ld hl, wMenuColorsBg
	cp [hl]
	jr z, .fill
	ld [hl], a
	call .BgColor
	push bc
	inc c
	inc c
	inc c
	inc c
	call MenuColors_Put
	pop bc
	jr .next
.fill
	ld a, [wMenuColorsLevel]
	add LOW(.Curve)
	ld l, a
	adc HIGH(.Curve)
	sub l
	ld h, a
	ld a, [hl]
	call .Shade
	call MenuColors_Put
.next
	inc b
	inc b
	ld a, [wMenuColorsLevel]
	inc a
	cp PARTY_SHADES
	jr c, .line
	ret

.first_fill
	; under the card: its top line's color again, for the next frame
	xor a
	call .Shade
	call MenuColors_Put
	call .Shown
	jr .next

.first_bg
	; and the color around it
	assert PARTY_CARD_FILLED / 2 + 2 == PARTY_SHADES
	ld a, b
	sub PARTY_CARD_LINES - 2
	and %11111110
	call .BgLevel
	call .BgColor
	push bc
	inc c
	inc c
	inc c
	inc c
	call MenuColors_Put
	call .Shown
	pop bc
	jr .next

.Shown:
; Color de is also the one of index c in wBGPals1, so that a palette update leaves each row
; as its first line needs it; and in wBGPals2 while the palettes are being shown. Preserves
; bc and de.
	ld a, c
	and %00111111
	ld l, a
	ld h, HIGH(wBGPals1)
	ld [hl], e
	inc hl
	ld [hl], d
	ld a, [wMenuColorsShown]
	and a
	ret z
	ld a, c
	and %00111111
	add LOW(wBGPals2)
	ld l, a
	ld [hl], e
	inc hl
	ld [hl], d
	ret

.Shades:
; wMenuColorsShades for the color at hl: every channel from a lighter level to a darker one
; in even steps.
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld hl, wMenuColorsShades
	ld a, e
	and %11111
	call .Channel
	ld a, e
	rlca
	rlca
	rlca
	and %111
	ld b, a
	ld a, d
	and %11
	add a
	add a
	add a
	or b
	call .Channel
	ld a, d
	rrca
	rrca
	and %11111
.Channel:
; PARTY_SHADES levels of channel value a to hl. Preserves de.
	push de
	ld c, a
	ld b, 0
	push hl
	ld hl, .Light
	add hl, bc
	ld d, [hl]
	ld hl, .Dark
	add hl, bc
	ld e, [hl]
	pop hl
	ld a, d
	sub e
	ld c, a ; the whole way down
	ld e, (PARTY_SHADES - 1) / 2
	ld b, PARTY_SHADES
.level
	ld [hl], d
	inc hl
	ld a, e
	add c
.step
	cp PARTY_SHADES - 1
	jr c, .stepped
	sub PARTY_SHADES - 1
	dec d
	jr .step
.stepped
	ld e, a
	dec b
	jr nz, .level
	pop de
	ret

.Shade:
; de = level a of wMenuColorsShades. Preserves bc.
	push bc
	ld c, a
	ld b, 0
	ld hl, wMenuColorsShades
	add hl, bc
	ld e, [hl]
	ld c, PARTY_SHADES
	add hl, bc
	ld d, [hl]
	add hl, bc
	ld a, [hl]
	pop bc
	jmp MenuColors_Pack

.BgLevel:
; a = the level of the color between the cards on screen line a. Preserves bc and de.
	push bc
	ld hl, .BgLines
	ld c, 0
.bg_line
	cp [hl]
	jr c, .got_bg_level
	inc hl
	inc c
	jr .bg_line
.got_bg_level
	ld a, c
	pop bc
	ret

.BgColor:
; de = the color of level a. Preserves bc.
	add a
	add LOW(.BgColors)
	ld l, a
	adc HIGH(.BgColors)
	sub l
	ld h, a
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ret

.TopCards:
; the indexes of the entries on the screen's last four lines
	db 1 << rBGPI_AUTO_INCREMENT | (1 * PALETTE_SIZE)
	db 1 << rBGPI_AUTO_INCREMENT | (1 * PALETTE_SIZE + 2 * PAL_COLOR_SIZE)
	db 1 << rBGPI_AUTO_INCREMENT | (0 * PALETTE_SIZE + 2 * PAL_COLOR_SIZE)
	db 1 << rBGPI_AUTO_INCREMENT | (0 * PALETTE_SIZE)
	assert PARTY_BAR_LINE + PARTY_BAR_SHADES * 2 + (@ - .TopCards) == SCREEN_HEIGHT_PX

.Curve:
; the shade of each two lines of a card. Its first lines are all the lightest: a VBlank that
; runs long keeps the top lines' entries from being applied, which nothing shows this way.
	db 0, 0, 0, 0, 0, 1, 3, 4, 5, 6, 8, 9, 10, 11, 13, 14, 15, 16, 18, 19
	assert @ - .Curve == PARTY_SHADES

.BgLines:
; the first line of each level after the first
	db 15, 45, 60, 75, 105, $ff

.BgColors:
	RGB 03, 13, 13
	RGB 03, 12, 13
	RGB 03, 11, 13
	RGB 03, 11, 14
	RGB 03, 10, 14
	RGB 03, 09, 14

.BarColors:
	RGB 03, 09, 14
	RGB 03, 09, 14
	RGB 03, 08, 14
	RGB 03, 08, 14
	RGB 03, 08, 14
	RGB 03, 08, 14
	RGB 04, 07, 13
	RGB 04, 07, 13
	RGB 04, 07, 13
	RGB 04, 07, 13
	assert (@ - .BarColors) / PAL_COLOR_SIZE == PARTY_BAR_SHADES

.Light:
; a channel's level at the top of a card: 60% of the way to white
	db 19, 19, 19, 20, 20, 21, 21, 21, 22, 22, 23, 23, 23, 24, 24, 25
	db 25, 25, 26, 26, 27, 27, 27, 28, 28, 29, 29, 29, 30, 30, 31, 31

.Dark:
; and at the bottom: 8% of the way to black
	db 00, 01, 02, 03, 04, 05, 06, 06, 07, 08, 09, 10, 11, 12, 13, 14
	db 15, 16, 17, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29

; The Passport ------------------------------------------------------------------------------

DEF PASSPORT_PAGE_INDEX  EQU 1 << rBGPI_AUTO_INCREMENT | 0 * PAL_COLOR_SIZE
DEF PASSPORT_LIGHT_INDEX EQU 1 << rBGPI_AUTO_INCREMENT | 1 * PAL_COLOR_SIZE
DEF PASSPORT_DARK_INDEX  EQU 1 << rBGPI_AUTO_INCREMENT | 2 * PAL_COLOR_SIZE
DEF PASSPORT_SHEEN_FULL  EQU 16

PassportColors::
; The Passport's entries, for the page in wAttrmap: a sheen down the screen in the border's
; two colors (colors 1 and 2 of palette 0), in bronze, silver or gold for one, two or three
; Leagues beaten, and in the page's color 0. Of every eight lines, the page's color has one,
; the border's two colors the others in turn. A palette of a medal on the tile row (or the
; next one) takes the page's color too, on the line after the page's; a second one on the
; line before it. The palettes in wBGPals1 and wBGPals2 take the top line's colors.
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	ret nz
	ld hl, .Leagues
	xor a
.league
	push af
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	push hl
	ld b, CHECK_FLAG
	call EventFlagAction
	pop hl
	ld a, c
	and a
	jr z, .not_beaten
	pop af
	inc a
	push af
.not_beaten
	pop af
	ld b, a
	ld a, l
	cp LOW(.LeaguesEnd)
	ld a, b
	jr nz, .league
	; the metal: 12 bytes each
	add a
	add a
	ld c, a
	add a
	add c
	add LOW(.Metals)
	ld l, a
	adc HIGH(.Metals)
	sub l
	ld h, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMenuColorsIndex)
	ldh [rSVBK], a
	ld a, l
	ld [wMenuColorsMetal], a
	ld a, h
	ld [wMenuColorsMetal + 1], a
	; the three colors at every brightness
	ld bc, wMenuColorsTable
	xor a
.brightness
	ld [wMenuColorsLevel], a
	ld a, [wMenuColorsMetal]
	ld l, a
	ld a, [wMenuColorsMetal + 1]
	ld h, a
	push hl
	call .Blend
	pop hl
	ld de, 2 * 3
	add hl, de
	call .Blend
	ld hl, .Page
	call .Blend
	ld a, [wMenuColorsLevel]
	inc a
	cp PASSPORT_SHEEN_FULL + 1
	jr c, .brightness
	; the medals' palettes of every tile row
	ld bc, wMenuColorsRows
	xor a
.row
	push af
	ld de, 0
	call .Row
	ld a, d
	ld [bc], a
	inc bc
	ld a, e
	ld [bc], a
	inc bc
	pop af
	inc a
	cp SCREEN_HEIGHT
	jr c, .row
	; the entries
	ld b, 0
.line
	ld a, b
	and %111
	cp 6
	jr z, .page
	jr nc, .first_medal
	cp 5
	jr z, .second_medal
	rrca
	jr c, .light
.dark
	ld c, PASSPORT_DARK_INDEX
	ld e, 0 * PAL_COLOR_SIZE
	ld a, b
	jr .put
.light
	ld c, PASSPORT_LIGHT_INDEX
	ld e, 1 * PAL_COLOR_SIZE
	ld a, b
	jr .put
.first_medal
	call .Medals
	ld a, d
	and a
	jr z, .dark
	jr .medal
.second_medal
	call .Medals
	ld a, e
	and a
	jr z, .light
.medal
	add a
	add a
	add a
	or 1 << rBGPI_AUTO_INCREMENT
	ld c, a
	jr .page_color
.page
	ld c, PASSPORT_PAGE_INDEX
.page_color
	ld e, 2 * PAL_COLOR_SIZE
	ld a, b
	or %111
	dec a ; the line of the page's own entry
.put
	call .Color
	call MenuColors_Put
	ld a, b
	and a
	call z, .Base ; (line 0 is a dark one)
	ld a, b
	dec a
	call z, .Base ; (line 1 a light one)
	inc b
	ld a, b
	cp SCREEN_HEIGHT_PX
	jr c, .line
	; the page's color at the top
	ld e, 2 * PAL_COLOR_SIZE
	xor a
	call .Color
	ld c, PASSPORT_PAGE_INDEX
	call .Base
	pop af
	ldh [rSVBK], a
	jmp MenuColorsOn

.Base:
; Color de is the one of index c in wBGPals1 and wBGPals2. Preserves bc and de.
	ld a, c
	and %00111111
	ld l, a
	ld h, HIGH(wBGPals1)
	ld [hl], e
	inc hl
	ld [hl], d
	add LOW(wBGPals2)
	ld l, a
	ld [hl], e
	inc hl
	ld [hl], d
	ret

.Color:
; de = color e (0: the border's dark one, PAL_COLOR_SIZE: its light one, 2 * PAL_COLOR_SIZE:
; the page's) on screen line a. Preserves bc.
	srl a
	add LOW(.Sheen)
	ld l, a
	adc HIGH(.Sheen)
	sub l
	ld h, a
	ld a, [hl]
	add a
	ld l, a
	add a
	add l
	add e
	ld e, a
	ld d, 0
	ld hl, wMenuColorsTable
	add hl, de
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ret

.Medals:
; d, e = the palettes other than the page's in the tile row below screen line b's and in its
; own (0: none). Preserves b.
	push bc
	ld a, b
	rrca
	rrca
	rrca
	and %11111
	inc a
	cp SCREEN_HEIGHT
	ld de, 0
	ld c, a
	jr nc, .own_row
	call .RowPals
	ld a, [hli]
	ld d, a
	ld e, [hl]
.own_row
	ld a, c
	dec a
	call .RowPals
	ld a, [hli]
	call .Merge
	ld a, [hl]
	call .Merge
	pop bc
	ret

.RowPals:
; hl = tile row a's two bytes in wMenuColorsRows
	add a
	add LOW(wMenuColorsRows)
	ld l, a
	adc HIGH(wMenuColorsRows)
	sub l
	ld h, a
	ret

.Merge:
; palette a (0: none) joins d and e
	and a
	ret z
	ld c, a
	ld a, d
	and a
	jr z, .merge_first
	cp c
	ret z
	ld a, e
	and a
	ret nz
	ld e, c
	ret
.merge_first
	ld d, c
	ret

.Row:
; d, e (0: none yet) take the palettes other than the page's in tile row a of wAttrmap.
; Preserves bc.
	push bc
	ld hl, wAttrmap
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	ld b, SCREEN_WIDTH
.cell
	ld a, [hli]
	and PALETTE_MASK
	call .Merge
	dec b
	jr nz, .cell
	pop bc
	ret

.Blend:
; The color of brightness wMenuColorsLevel between the two at hl (r, g, b of the sheen's dull
; end, then of its bright end) to bc; bc + 2.
	push bc
	ld a, [wMenuColorsLevel]
	rlca
	rlca
	rlca
	ld [wMenuColorsWeight], a ; (its five bits at the top)
	call .Channel
	push af
	call .Channel
	push af
	call .Channel
	ld c, a
	pop af
	ld d, a
	pop af
	ld e, a
	ld a, c
	pop bc
	call MenuColors_Pack
	ld a, e
	ld [bc], a
	inc bc
	ld a, d
	ld [bc], a
	inc bc
	ret

.Channel:
; a = the channel at hl (its bright end at hl + 3) for wMenuColorsWeight; hl + 1
	ld a, [hli]
	ld c, a
	inc hl
	inc hl
	ld a, [hld]
	dec hl
	sub c
	ld e, a
	ld d, 0
	push hl
	push bc
	ld hl, 0
	ld a, [wMenuColorsWeight]
	ld b, 5
.weight
	add hl, hl
	add a
	jr nc, .next_bit
	add hl, de
.next_bit
	dec b
	jr nz, .weight
	pop bc
	ld de, PASSPORT_SHEEN_FULL / 2
	add hl, de
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	assert PASSPORT_SHEEN_FULL == 16
	ld a, h
	pop hl
	add c
	ret

.Leagues:
	dw EVENT_BEAT_JOHTO_LEAGUE
	dw EVENT_BEAT_INDIGO_LEAGUE
	dw EVENT_BEAT_HOENN_LEAGUE
.LeaguesEnd:
	assert HIGH(.Leagues) == HIGH(.LeaguesEnd)

.Metals:
; by Leagues beaten: the border's dark color at the sheen's dull end and at its bright end,
; then its light color
	db 02, 05, 17,  08, 14, 27,  14, 20, 30,  24, 28, 31 ; none: blue
	db 13, 06, 02,  27, 15, 08,  26, 16, 10,  31, 24, 18 ; bronze
	db 11, 12, 16,  24, 25, 28,  22, 23, 26,  31, 31, 31 ; silver
	db 20, 11, 00,  31, 26, 06,  31, 28, 12,  31, 31, 22 ; gold

.Page:
	db 27, 28, 30,  31, 31, 31

.Sheen:
; how bright, of PASSPORT_SHEEN_FULL, for every two lines. The same at the bottom and for the
; first lines: a VBlank that runs long keeps the top lines' entries from being applied.
	db  7,  7,  7,  7,  7,  7,  7,  7,  7,  8,  9,  9, 10, 11, 12, 12, 13, 14
	db 15, 15, 16, 15, 15, 14, 13, 13, 12, 11, 11, 10,  9,  9,  8,  8,  7,  7
	db  6,  6,  6,  5,  5,  4,  4,  4,  3,  3,  2,  2,  2,  1,  1,  0,  0,  0
	db  1,  1,  1,  2,  2,  3,  3,  3,  4,  4,  4,  5,  5,  6,  6,  6,  7,  7
	assert @ - .Sheen == SCREEN_HEIGHT_PX / 2
