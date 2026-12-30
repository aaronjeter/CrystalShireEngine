; A gradient behind a menu screen: a color per band of MENU_GRADIENT_LINES screen lines in
; place of color 0 of the BG palettes.
; wLYOverrides holds the bands' colors (a word each, the top band first). LCDMenuGradient, on
; the HBlank interrupt, writes the next band's color on the last line of each band. Bit 7 of a
; color's high byte says which palettes take it: set, LCDMenuGradient's first list; clear, its second.
; A screen whose two halves use different palettes can so have a gradient in each.
; The stats screen (StatsScreenGradient): the top half's palettes take the Pokemon's type
; colors, the page's palettes below take the page color. The catch card (CatchCardGradient):
; the type colors between the title bar and the text box.

DEF MENU_GRADIENT_LINES EQU 2
DEF MENU_GRADIENT_BANDS EQU SCREEN_HEIGHT_PX / MENU_GRADIENT_LINES

DEF STATS_GRADIENT_TOP_BANDS    EQU 8 * TILE_WIDTH / MENU_GRADIENT_LINES ; the rows above the divider
DEF STATS_GRADIENT_BOTTOM_BANDS EQU MENU_GRADIENT_BANDS - STATS_GRADIENT_TOP_BANDS

DEF CATCH_GRADIENT_FIRST_BAND EQU 2 * TILE_WIDTH / MENU_GRADIENT_LINES ; under the title bar
DEF CATCH_GRADIENT_BANDS      EQU 12 * TILE_WIDTH / MENU_GRADIENT_LINES ; to the text box
DEF CATCH_GRADIENT_END_BAND   EQU CATCH_GRADIENT_FIRST_BAND + CATCH_GRADIENT_BANDS
DEF CATCH_GRADIENT_STATS_BAND EQU 10 * TILE_WIDTH / MENU_GRADIENT_LINES ; the row with the nature's stats
DEF CATCH_GRADIENT_ROW_BANDS  EQU TILE_WIDTH / MENU_GRADIENT_LINES
; The title bar's color. Not quite black: MENU_GRADIENT_SPRITES has the high byte 0.
DEF CATCH_GRADIENT_TITLE EQU palred 0 + palgreen 0 + palblue 1

; scratch for MenuGradient_Blend (not in use on a screen with a gradient): three channels each
DEF wMenuGradientFrom  EQUS "(wMenuGradientBlend)"      ; r, g, b: the band's values
DEF wMenuGradientTo    EQUS "(wMenuGradientBlend + 3)"  ; r, g, b
DEF wMenuGradientDenom EQUS "(wMenuGradientBlend + 6)"  ; bands - 1
DEF wMenuGradientErr   EQUS "(wMenuGradientBlend + 7)"  ; what is left of the steps so far
DEF wMenuGradientStep  EQUS "(wMenuGradientBlend + 10)" ; the whole change, without its sign
DEF wMenuGradientDir   EQUS "(wMenuGradientBlend + 13)" ; 1 or -1
	assert wMenuGradientDir + 3 <= wMenuColorsArmed

	assert BANK(wLYOverrides) == BANK(wBGPals1) && BANK(wLYOverrides) == BANK(wMenuGradientBlend)
	assert LOW(wLYOverrides) == 0
	assert MENU_GRADIENT_LINES == 2 ; (LCDMenuGradient)

StatsScreenPalsAndGradient::
; LoadStatsScreenPals for page c, then the page's gradient.
	farcall LoadStatsScreenPals
	; fallthrough
StatsScreenGradient:
; The stats screen's gradient for the Pokemon in wBaseData and the page whose palettes are
; loaded: its colors, the top band's color in the buffers of the top half's palettes, and
; the interrupt; the palette and the sprites of the pic's white (stats_pic_white.asm) with
; them. Nothing with Field Colors off in the Options.
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	ret nz
	ld a, [wBaseType1]
	ld d, a
	ld a, [wBaseType2]
	ld e, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wLYOverrides)
	ldh [rSVBK], a
	; the top half
	call MenuGradient_TypeColors
	ld hl, wLYOverrides
	lb de, STATS_GRADIENT_TOP_BANDS, 1 << MENU_GRADIENT_PALS_A_F
	call MenuGradient_Blend

	; the bottom half: the page's color at the bottom, 7/16 of it over white at the top
	ld hl, wBGPals1 palette 0
	ld a, [hli]
	ld b, [hl]
	ld c, a
	and %11111
	ld [wMenuGradientTo], a
	ld a, c
	rlca
	rlca
	rlca
	and %111
	ld c, a
	ld a, b
	and %11
	add a
	add a
	add a
	or c
	ld [wMenuGradientTo + 1], a
	ld a, b
	rrca
	rrca
	and %11111
	ld [wMenuGradientTo + 2], a
	ld hl, wMenuGradientTo
	ld de, wMenuGradientFrom
	ld b, 3
.lighter
	ld a, 31
	sub [hl]
	ld c, a
	add a
	add a
	add a
	sub c
	add 8
	swap a
	and %1111
	ld c, a
	ld a, 31
	sub c
	ld [de], a
	inc hl
	inc de
	dec b
	jr nz, .lighter
	ld hl, wLYOverrides + STATS_GRADIENT_TOP_BANDS * 2
	lb de, STATS_GRADIENT_BOTTOM_BANDS, 0
	call MenuGradient_Blend

	; the top band's color is color 0 of the top half's palettes in the buffers, so that a
	; palette update shows the top of the screen right
	ld hl, wLYOverrides
	ld a, [hli]
	ld d, a
	ld a, [hl]
	res MENU_GRADIENT_PALS_A_F, a
	ld e, a
	ld hl, wBGPals1
	call StatsGradient_TopPals
	ld hl, wBGPals2
	call StatsGradient_TopPals
	; the pic's palette with white kept, for the tiles with white only inside the outline;
	; and white as color 3 of the OBJ palette of the sprites that cover the rest of it
	ld hl, wBGPals1 palette PAL_STATS_PIC
	ld de, wBGPals1 palette PAL_STATS_PIC_WHITE
	call StatsGradient_WhitePal
	ld hl, wBGPals2 palette PAL_STATS_PIC
	ld de, wBGPals2 palette PAL_STATS_PIC_WHITE
	call StatsGradient_WhitePal
	ld a, LOW(PALRGB_WHITE)
	ld [wOBPals1 palette PIC_WHITE_OB_PAL + PAL_COLOR_SIZE * 3], a
	ld [wOBPals2 palette PIC_WHITE_OB_PAL + PAL_COLOR_SIZE * 3], a
	ld a, HIGH(PALRGB_WHITE)
	ld [wOBPals1 palette PIC_WHITE_OB_PAL + PAL_COLOR_SIZE * 3 + 1], a
	ld [wOBPals2 palette PIC_WHITE_OB_PAL + PAL_COLOR_SIZE * 3 + 1], a
	; the first color to write: the top band's
	ld a, [wLYOverrides]
	ld [wMenuGradientColorLo], a
	ld a, [wLYOverrides + 1]
	ld [wMenuGradientColorHi], a
	ld hl, wStatsPicWhiteState
	res STATS_PIC_WHITE_HIDDEN_F, [hl] ; (the moves sub-page is over)
	pop af
	ldh [rSVBK], a
	call StatsPicWhite_Apply
	; a page that loads its pic first shows nothing yet: StatsScreenShowPic turns the
	; gradient on, and the load has the whole frame until then
	ld a, [wStatsScreenFlags]
	bit STATS_SCREEN_PLACE_FRONTPIC, a
	ret nz
	; fallthrough
MenuGradientOn::
; The gradient in wLYOverrides is shown from here on.
	di
	ld a, LOW(LCDMenuGradient)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDMenuGradient)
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

CatchCardGradient::
; The catch card's gradient for the Pokemon in wBaseData, with the card's palettes in wBGPals1
; and its attributes in wAttrmap (_CGB_CatchCard): the type colors on rows 2-13, and white
; kept inside the pic's outline (PicWhite_Still has run). MenuGradientOn shows it. Nothing
; with Field Colors off in the Options.
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	ret nz
	ld a, [wBaseType1]
	ld d, a
	ld a, [wBaseType2]
	ld e, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wLYOverrides)
	ldh [rSVBK], a
	call MenuGradient_TypeColors
	; the title bar's color above and below the card, for its palette alone
	ld hl, wLYOverrides
	ld b, MENU_GRADIENT_BANDS
.title
	ld a, LOW(CATCH_GRADIENT_TITLE)
	ld [hli], a
	ld a, HIGH(CATCH_GRADIENT_TITLE)
	ld [hli], a
	dec b
	jr nz, .title
	ld [wMenuGradientColorHi], a
	ld a, LOW(CATCH_GRADIENT_TITLE)
	ld [wMenuGradientColorLo], a
	ld hl, wLYOverrides + CATCH_GRADIENT_FIRST_BAND * 2
	lb de, CATCH_GRADIENT_BANDS, 1 << MENU_GRADIENT_PALS_A_F
	call MenuGradient_Blend
	; the row of the nature's stats has the other palettes
	ld hl, wLYOverrides + CATCH_GRADIENT_STATS_BAND * 2 + 1
	ld b, CATCH_GRADIENT_ROW_BANDS
.stats_band
	res MENU_GRADIENT_PALS_A_F, [hl]
	inc hl
	inc hl
	dec b
	jr nz, .stats_band
	; color 0 of the palettes: the first band's and the title bar's. Below the card its
	; palettes take the first band's color for the next frame, which can start late.
	ld a, [wLYOverrides + CATCH_GRADIENT_FIRST_BAND * 2]
	ld [wLYOverrides + CATCH_GRADIENT_END_BAND * 2], a
	ld d, a
	ld a, [wLYOverrides + CATCH_GRADIENT_FIRST_BAND * 2 + 1]
	ld [wLYOverrides + CATCH_GRADIENT_END_BAND * 2 + 1], a
	res MENU_GRADIENT_PALS_A_F, a
	ld e, a
	ld hl, wBGPals1
	call StatsGradient_TopPals
	ld a, LOW(CATCH_GRADIENT_TITLE)
	ld [wBGPals1 palette 7], a
	ld a, HIGH(CATCH_GRADIENT_TITLE)
	ld [wBGPals1 palette 7 + 1], a
	ld hl, wBGPals1 palette PAL_STATS_PIC
	ld de, wBGPals1 palette PAL_STATS_PIC_WHITE
	call StatsGradient_WhitePal
	pop af
	ldh [rSVBK], a
	hlcoord 0, 2, wAttrmap
	jmp PicWhite_StillAttrs

MenuGradient_TypeColors:
; wMenuGradientFrom and wMenuGradientTo for the types d and e: the first one's color to the
; second's, or to white with one type.
	push de
	ld a, d
	ld de, wMenuGradientFrom
	call StatsGradient_TypeColor
	pop de
	ld a, d
	cp e
	ld a, e
	ld de, wMenuGradientTo
	jr nz, StatsGradient_TypeColor
	ld a, 31
	ld [de], a
	inc de
	ld [de], a
	inc de
	ld [de], a
	ret

StatsGradient_WhitePal:
; The palette at de = the one at hl, with white as color 0.
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	inc de
	inc hl
	inc hl
	ld bc, PALETTE_SIZE - PAL_COLOR_SIZE
	rst CopyBytes
	ret

StatsGradient_TopPals:
; de (d the low byte) to color 0 of the top half's palettes with the gradient (1, 3, 4, 6:
; LCDMenuGradient's first list) in the buffer at hl
	ld bc, PALETTE_SIZE
	add hl, bc
	call .put
	add hl, bc
	add hl, bc
	call .put
	add hl, bc
	call .put
	add hl, bc
	add hl, bc
.put
	ld a, d
	ld [hli], a
	ld a, e
	ld [hld], a
	ret

StatsGradient_TypeColor:
; The r, g, b of type a to de. Preserves nothing but hl.
	and TYPE_MASK
	cp UNUSED_TYPES_END
	jr c, .got_type
	sub UNUSED_TYPES_END - UNUSED_TYPES
.got_type
	ld c, a
	add a
	add c
	ld c, a
	ld b, 0
	push hl
	ld hl, StatsGradientTypeColors
	add hl, bc
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	pop hl
	ret

StatsScreenShowPic::
; The pic is loaded: its white (StatsPicWhite), then the palettes and the gradient.
	call StatsPicWhite
	call SetDefaultBGPAndOBP
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	ret nz
	jmp MenuGradientOn

StatsScreenGradientWhite::
; The gradient's colors to white, before the palettes are cleared (then StatsScreenGradientOff),
; so that no frame shows the last band's color all the way down.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wLYOverrides)
	ldh [rSVBK], a
	ld hl, wLYOverrides
	ld b, MENU_GRADIENT_BANDS
.white
	ld a, LOW(PALRGB_WHITE)
	ld [hli], a
	ld a, [hl]
	and 1 << MENU_GRADIENT_PALS_A_F
	or HIGH(PALRGB_WHITE)
	ld [hli], a
	dec b
	jr nz, .white
	pop af
	ldh [rSVBK], a
	ret

StatsScreenGradientOff::
; No gradient (the stats screen is left, or loads another Pokemon): the interrupt is off, as
; it was. Color 0 of the palettes is the next palette update's.
	call StatsPicWhite_Off
	ldh a, [hFunctionTargetLo]
	cp LOW(LCDMenuGradient)
	ret nz
	ldh a, [hFunctionTargetHi]
	cp HIGH(LCDMenuGradient)
	ret nz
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
	ret

MenuGradient_Blend:
; d bands at hl: the colors from wMenuGradientFrom (the first band) to wMenuGradientTo (the
; last one), each channel in even steps, with e in each color's high byte. WRAM bank:
; wLYOverrides's. A band's color is replaced in one go: the gradient may be showing.
	ld a, d
	dec a
	ld [wMenuGradientDenom], a
	push hl
	ld hl, wMenuGradientFrom
	ld b, 3
.init
	push hl
	ld c, [hl]
	inc hl
	inc hl
	inc hl
	ld a, [hl] ; (wMenuGradientTo)
	sub c
	ld c, 1
	jr nc, .got_dir
	cpl
	inc a
	ld c, -1
.got_dir
	push af
	inc hl
	inc hl
	inc hl
	inc hl
	ld a, [wMenuGradientDenom]
	srl a
	ld [hl], a ; (wMenuGradientErr: it starts at half, so the steps are rounded)
	inc hl
	inc hl
	inc hl
	pop af
	ld [hl], a ; (wMenuGradientStep)
	inc hl
	inc hl
	inc hl
	ld [hl], c ; (wMenuGradientDir)
	pop hl
	inc hl
	dec b
	jr nz, .init
	pop hl
.band
	ld a, [wMenuGradientFrom + 1]
	ld b, a
	swap a
	add a
	and %11100000
	ld c, a
	ld a, [wMenuGradientFrom]
	or c
	ld c, a
	ld a, b
	rrca
	rrca
	rrca
	and %11
	ld b, a
	ld a, [wMenuGradientFrom + 2]
	add a
	add a
	or b
	or e
	di
	ld [hl], c
	inc hl
	ld [hli], a
	ei
	; the next band's values
	push hl
	push de
	ld hl, wMenuGradientFrom
	ld b, 3
.channel
	push hl
	ld c, [hl]
	ld de, wMenuGradientErr - wMenuGradientFrom
	add hl, de
	ld a, [wMenuGradientDenom]
	ld e, a
	push hl
	inc hl
	inc hl
	inc hl
	ld a, [hl] ; (wMenuGradientStep)
	inc hl
	inc hl
	inc hl
	ld d, [hl] ; (wMenuGradientDir)
	pop hl
	add [hl]
.carry
	inc e
	dec e
	jr z, .stepped
	cp e
	jr c, .stepped
	sub e
	push af
	ld a, c
	add d
	ld c, a
	pop af
	jr .carry
.stepped
	ld [hl], a
	pop hl
	ld [hl], c
	inc hl
	dec b
	jr nz, .channel
	pop de
	pop hl
	dec d
	jr nz, .band
	ret

StatsGradientTypeColors:
; The gradient's color for each type (r, g, b), in the types' order
; with the unused range closed up.
	table_width 3
	db 29, 28, 25 ; NORMAL
	db 30, 23, 21 ; FIGHTING
	db 25, 27, 31 ; FLYING
	db 28, 23, 30 ; POISON
	db 30, 27, 21 ; GROUND
	db 27, 26, 23 ; ROCK
	db 25, 27, 31 ; BIRD
	db 27, 30, 21 ; BUG
	db 25, 23, 30 ; GHOST
	db 26, 28, 29 ; STEEL
	db 31, 25, 20 ; FIRE
	db 22, 26, 31 ; WATER
	db 24, 30, 22 ; GRASS
	db 31, 30, 20 ; ELECTRIC
	db 31, 23, 27 ; PSYCHIC_TYPE
	db 24, 30, 31 ; ICE
	db 23, 22, 31 ; DRAGON
	db 23, 23, 26 ; DARK
	db 31, 26, 29 ; FAIRY
	assert_table_length TYPES_END - (UNUSED_TYPES_END - UNUSED_TYPES)
	assert FIRE == UNUSED_TYPES_END && STEEL == UNUSED_TYPES - 1

