; The versus card before a big trainer battle: after the battle transition, on the
; black screen, the opponent's band across the top and the player's across the
; bottom, with "VS" between them. Shown for title defense matches, any party with a
; boss, and the classes in VersusSplashClasses outside challenge facilities.

DEF VERSUS_PIC_TILE  EQU $00 ; the player's front pic, in VRAM bank 1 (the opponent's is in bank 0)
DEF VERSUS_GFX_TILE  EQU 7 * 7 ; VersusSplashGFX, in VRAM bank 1
DEF VERSUS_OPP_EDGE  EQU VERSUS_GFX_TILE
DEF VERSUS_PLAY_EDGE EQU VERSUS_GFX_TILE + 16
DEF VERSUS_VS_TILE   EQU VERSUS_GFX_TILE + 32
DEF VERSUS_PANEL     EQU VERSUS_GFX_TILE + 40
DEF VERSUS_GFX_TILES EQU 41

DEF VERSUS_SPACE EQU " "

; palettes
	const_def
	const VERSUSPAL_OPP_BAND
	const VERSUSPAL_OPP_PIC
	const VERSUSPAL_PLAYER_BAND
	const VERSUSPAL_PLAYER_PIC
	const VERSUSPAL_STRIP

DEF VERSUS_FRAMES      EQU 90 ; how long the card shows
DEF VERSUS_SKIP_FRAMES EQU 20 ; A or B ends it after this many

VersusSplash::
	call VersusSplashWanted
	ret nc
	xor a
	ldh [hBGMapMode], a
	call VersusSplash_LoadGFX
	call VersusSplash_DrawScreen
	call VersusSplash_LoadPalettes
	ld a, SCREEN_HEIGHT_PX ; the window (at the top since the battle transition) off screen
	ldh [hWY], a
	call CopyTilemapAtOnce
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	call DelayFrame
	ld de, SFX_TITLE_SCREEN_ENTRANCE
	call PlaySFX
	call VersusSplash_Wait
	; back to the black screen the battle intro expects: black palettes, a blank
	; tilemap and attributes on screen, and the trainer's pic in wTilemap
	call VersusSplash_BlackPalettes
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	call DelayFrame
	call ClearTilemap
	call VersusSplash_ClearAttrmap
	call CopyTilemapAtOnce
	xor a
	ldh [hWY], a
	xor a
	ldh [hGraphicStartTile], a
	hlcoord 12, 0
	lb bc, 7, 7
	predef_jump PlaceGraphic

VersusSplashWanted:
; carry if this battle gets the card
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, [wOtherTrainerClass]
	and a
	ret z
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTitleDefenseChallenger)
	ldh [rSVBK], a
	ld a, [wTitleDefenseChallenger]
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, b
	and a
	jr nz, .yes
	ld a, [wBossID]
	and a
	jr nz, .yes
	ld a, [wFacilityLevel]
	and a
	ret nz
	ld a, [wOtherTrainerClass]
	ld hl, VersusSplashClasses
	ld de, 1
	jmp IsInArray

.yes
	scf
	ret

VersusSplash_LoadGFX:
; The player's front pic and VersusSplashGFX into VRAM bank 1, with the LCD off
; (the screen is black).
	call DisableLCD
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles2 tile VERSUS_PIC_TILE
	farcall LoadPlayerFrontpic
	ld a, [wOtherTrainerClass]
	ld [wTrainerClass], a ; LoadPlayerFrontpic set it to the player's
	ld de, VersusSplashGFX
	ld hl, vTiles2 tile VERSUS_GFX_TILE
	lb bc, BANK(VersusSplashGFX), VERSUS_GFX_TILES
	call Get2bpp
	xor a
	ldh [rVBK], a
	call LoadStandardFont
	jmp EnableLCD

VersusSplash_DrawScreen:
	; black everywhere (the strip's palette, a blank tile)
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, VERSUS_SPACE
	rst ByteFill
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, VERSUSPAL_STRIP
	rst ByteFill

	; the opponent's band: rows 0-7
	hlcoord 0, 0, wAttrmap
	lb bc, 8, 13
	ld a, VERSUSPAL_OPP_BAND
	call FillBoxWithByte
	hlcoord 11, 0, wAttrmap
	lb bc, 8, 2
	ld a, VERSUSPAL_OPP_BAND | VRAM_BANK_1
	call FillBoxWithByte
	hlcoord 13, 0, wAttrmap
	lb bc, 1, 7
	ld a, VERSUSPAL_OPP_BAND | VRAM_BANK_1
	call FillBoxWithByte
	hlcoord 13, 0
	lb bc, 1, 7
	ld a, VERSUS_PANEL
	call FillBoxWithByte
	hlcoord 11, 0
	ld a, VERSUS_OPP_EDGE
	call VersusSplash_PlaceEdge
	; the edge's first column is all band in rows 0-2: blank bank-0 tiles there, so an
	; 11-letter class name can run into column 11
	ld a, VERSUS_SPACE
	hlcoord 11, 0
	ld [hl], a
	hlcoord 11, 1
	ld [hl], a
	hlcoord 11, 2
	ld [hl], a
	ld a, VERSUSPAL_OPP_BAND
	hlcoord 11, 0, wAttrmap
	ld [hl], a
	hlcoord 11, 1, wAttrmap
	ld [hl], a
	hlcoord 11, 2, wAttrmap
	ld [hl], a
	hlcoord 13, 1, wAttrmap
	lb bc, 7, 7
	ld a, VERSUSPAL_OPP_PIC
	call FillBoxWithByte
	xor a
	ldh [hGraphicStartTile], a
	hlcoord 13, 1
	lb bc, 7, 7
	predef PlaceGraphic
	; the class and the trainer's name (a rival: just the rival's name)
	ld a, [wOtherTrainerClass]
	cp RIVAL1
	jr z, .rival
	cp RIVAL2
	jr z, .rival
	ld de, wOTClassName
	hlcoord 1, 2
	call PlaceString
	farcall Battle_GetTrainerName
	ld de, wStringBuffer1
	jr .place_name
.rival
	ld de, wRivalName
.place_name
	hlcoord 1, 4
	call PlaceString

	; "VS": rows 8-9
	hlcoord 8, 8, wAttrmap
	lb bc, 2, 4
	ld a, VERSUSPAL_STRIP | VRAM_BANK_1
	call FillBoxWithByte
	hlcoord 8, 8
	ld a, VERSUS_VS_TILE
	ld c, 2
.vs_row
	ld b, 4
.vs_tile
	ld [hli], a
	inc a
	dec b
	jr nz, .vs_tile
	ld de, SCREEN_WIDTH - 4
	add hl, de
	dec c
	jr nz, .vs_row

	; the player's band: rows 10-17
	hlcoord 0, 10, wAttrmap
	lb bc, 8, SCREEN_WIDTH
	ld a, VERSUSPAL_PLAYER_BAND
	call FillBoxWithByte
	hlcoord 7, 10, wAttrmap
	lb bc, 8, 2
	ld a, VERSUSPAL_PLAYER_BAND | VRAM_BANK_1
	call FillBoxWithByte
	hlcoord 0, 10, wAttrmap
	lb bc, 1, 7
	ld a, VERSUSPAL_PLAYER_BAND | VRAM_BANK_1
	call FillBoxWithByte
	hlcoord 0, 10
	lb bc, 1, 7
	ld a, VERSUS_PANEL
	call FillBoxWithByte
	hlcoord 7, 10
	ld a, VERSUS_PLAY_EDGE
	call VersusSplash_PlaceEdge
	hlcoord 0, 11, wAttrmap
	lb bc, 7, 7
	ld a, VERSUSPAL_PLAYER_PIC | VRAM_BANK_1
	call FillBoxWithByte
	ld a, VERSUS_PIC_TILE
	ldh [hGraphicStartTile], a
	hlcoord 0, 11
	lb bc, 7, 7
	predef PlaceGraphic
	; the player's name, ending at column 18
	ld hl, wPlayerName
	ld c, 0
.count
	ld a, [hli]
	cp "@"
	jr z, .counted
	inc c
	jr .count
.counted
	hlcoord 19, 14
	ld a, l
	sub c
	ld l, a
	jr nc, .got_name_coord
	dec h
.got_name_coord
	ld de, wPlayerName
	jmp PlaceString

VersusSplash_PlaceEdge:
; Place the 2x8 edge tiles a, a+1, ... at hl.
	ld c, 8
.row
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld de, SCREEN_WIDTH - 2
	add hl, de
	dec c
	jr nz, .row
	ret

VersusSplash_LoadPalettes:
	; read what the palettes depend on while WRAM bank 1 is in
	call VersusSplash_GetRegion
	ld b, a
	ld a, [wPlayerColor]
	cp NUM_PLAYER_COLORS
	jr c, .got_color
	xor a
.got_color
	ld c, a
	ld a, [wOtherTrainerClass]
	ld e, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	push bc
	push de
	call VersusSplash_BlackPalettes.fill
	pop de
	pop bc

	; the opponent's band: the region's colour
	push bc
	push de
	ld a, b
	add a
	ld e, a
	ld d, 0
	ld hl, VersusSplashRegionColors
	add hl, de
	ld de, wBGPals1 palette VERSUSPAL_OPP_BAND
	call VersusSplash_BandPalette
	pop de

	; the opponent's pic
	ld l, e
	ld h, 0
	add hl, hl
	add hl, hl
	ld de, TrainerPalettes
	add hl, de
	ld de, wBGPals1 palette VERSUSPAL_OPP_PIC
	ld a, BANK(TrainerPalettes)
	call VersusSplash_PicPalette
	pop bc

	; the player's band and pic: the outfit colour
	ld l, c
	ld h, 0
	add hl, hl
	add hl, hl
	ld de, PlayerColorPalettes
	add hl, de
	push hl
	ld de, wBGPals1 palette VERSUSPAL_PLAYER_PIC
	ld a, BANK(PlayerColorPalettes)
	call VersusSplash_PicPalette
	pop hl
	inc hl
	inc hl ; the outfit colour
	ld de, wBGPals1 palette VERSUSPAL_PLAYER_BAND
	ld bc, PAL_COLOR_SIZE
	ld a, BANK(PlayerColorPalettes)
	call FarCopyBytes
	call VersusSplash_BandPalette.white3

	; the strip and "VS"
	ld hl, VersusSplashStripPalette
	ld de, wBGPals1 palette VERSUSPAL_STRIP
	ld bc, 1 palettes
	call CopyBytes

	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 8 palettes
	call CopyBytes

	pop af
	ldh [rSVBK], a
	ret

VersusSplash_BandPalette:
; Palette at de: the colour at hl, then white (the panel and the text).
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	inc de
.white3
	ld c, 3
.white
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	inc de
	dec c
	jr nz, .white
	ret

VersusSplash_PicPalette:
; Palette at de: white, the two colours at a:hl, black.
	push af
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	inc de
	pop af
	ld bc, 2 * PAL_COLOR_SIZE
	call FarCopyBytes ; de ends after the two colours
	xor a
	ld [de], a
	inc de
	ld [de], a
	ret

VersusSplash_BlackPalettes:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	call .fill
	pop af
	ldh [rSVBK], a
	ret

.fill
	ld hl, wBGPals1
	ld bc, 8 palettes
	xor a
	rst ByteFill
	ld hl, wBGPals2
	ld bc, 8 palettes
	xor a
	rst ByteFill
	ret

VersusSplash_ClearAttrmap:
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	xor a
	rst ByteFill
	ret

VersusSplash_GetRegion:
; a = MREGION_* of the current map (the Battle Resort and the World Cup: MREGION_WORLD)
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	cp LANDMARK_SPECIAL
	jr nz, .got_landmark
	ld a, [wBackupMapGroup]
	ld b, a
	ld a, [wBackupMapNumber]
	ld c, a
	call GetWorldMapLocation
.got_landmark
	cp LANDMARK_BATTLE_RESORT
	ld a, MREGION_WORLD
	ret z
	call IsInJohto
	assert MREGION_JOHTO == JOHTO_REGION && MREGION_KANTO == KANTO_REGION && MREGION_HOENN == HOENN_REGION
	ret

VersusSplash_Wait:
	ld c, VERSUS_FRAMES
.loop
	push bc
	call DelayFrame
	call GetJoypad
	pop bc
	ld a, c
	cp VERSUS_FRAMES - VERSUS_SKIP_FRAMES
	jr nc, .next
	ldh a, [hJoyPressed]
	and A_BUTTON | B_BUTTON
	ret nz
.next
	dec c
	jr nz, .loop
	ret

VersusSplashRegionColors:
; the journal's region colours, by MREGION_*
	table_width PAL_COLOR_SIZE
	RGB 22, 16, 28 ; Johto
	RGB 12, 17, 24 ; Kanto
	RGB 31, 18, 06 ; Hoenn
	RGB 08, 22, 10 ; World
	assert_table_length NUM_MISSION_REGIONS

VersusSplashStripPalette:
	RGB 00, 00, 00,  31, 14, 00,  31, 28, 04,  31, 31, 31

INCLUDE "data/battle/versus_classes.asm"

VersusSplashGFX:
INCBIN "gfx/battle/versus.2bpp"
