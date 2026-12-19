; The Field Guide (a key item): the wild Pokemon of the map the player is on, by the way they
; are met. A grid of menu icons as on the Pokedex's main screen (engine/pokedex/pokedex_list.asm,
; whose tiles and transfer routines it shares): a caught species in its own colours, one only
; seen in gray, any other as a silhouette. Under the grid, the selected Pokemon's name, how
; common it is, and when (or with which rod) it is met.
;
; The lists come from the wild tables themselves. Swarms, roaming Pokemon, a map's own Pokemon
; and alpha spots aren't listed. Surfing and fishing count only if the map has water.
;
; Four wBandColors entries: each row of icons' colours are set under the row above it; the
; colours of the box under the third row; the first row's again under the box's last line.

DEF GUIDE_COLS    EQU DEX_LIST_COLS
DEF GUIDE_ROWS    EQU DEX_LIST_ROWS
	assert GUIDE_COLS * GUIDE_ROWS == GUIDE_CELLS
DEF GUIDE_Y       EQU 3 ; the first row of icons
DEF GUIDE_STATIC_Y EQU 2 ; the first row of .Rows
DEF GUIDE_BOX_Y   EQU 11
DEF GUIDE_BIG_X   EQU 1 ; the selected Pokemon's icon, doubled
DEF GUIDE_BIG_Y   EQU 13
DEF GUIDE_TEXT_X  EQU 6
DEF GUIDE_NAME_Y  EQU 12
DEF GUIDE_CHANCE_Y EQU 14
DEF GUIDE_LABEL_Y EQU 16
DEF GUIDE_COUNT_X EQU 18 ; the counts beside the grid
DEF GUIDE_COUNT_Y EQU 3

; VRAM bank 1, vTiles5
DEF GUIDE_BIG_TILE EQU $00 ; 16 tiles
	const_def $10
	const GUIDE_BOX_TL_TILE
	const GUIDE_BOX_T_TILE
	const GUIDE_BOX_TR_TILE
	const GUIDE_BOX_L_TILE
	const GUIDE_BOX_R_TILE
	const GUIDE_BOX_BL_TILE
	const GUIDE_BOX_B_TILE
	const GUIDE_BOX_BR_TILE
	const GUIDE_BALL_TILE
	const_skip
	const GUIDE_COUNT_LINE_TILE
DEF GUIDE_MORN_TILE  EQU const_value
DEF GUIDE_DAY_TILE   EQU GUIDE_MORN_TILE + 4
DEF GUIDE_NITE_TILE  EQU GUIDE_DAY_TILE + 3
DEF GUIDE_OLD_TILE   EQU GUIDE_NITE_TILE + 4
DEF GUIDE_GOOD_TILE  EQU GUIDE_OLD_TILE + 3
DEF GUIDE_SUPER_TILE EQU GUIDE_GOOD_TILE + 4
DEF GUIDE_TILES      EQU GUIDE_SUPER_TILE + 5 - GUIDE_BOX_TL_TILE

; BG palettes: 0 the bars (PAL_DEX_LIST_UI), then
DEF PAL_GUIDE_TAB   EQU 1
DEF PAL_GUIDE_ICONS EQU PAL_DEX_LIST_ICONS ; one per column
DEF PAL_GUIDE_TEXT  EQU PAL_DEX_LIST_TEXT
; in the box, where the columns' palettes have other colours
DEF PAL_GUIDE_LABEL EQU PAL_GUIDE_ICONS ; one for each of the three labels
DEF PAL_GUIDE_BIG   EQU PAL_GUIDE_ICONS + 4

; the colour changes' lines: each icon row's last one, and the labels' last one
DEF GUIDE_FIRST_LYC EQU (GUIDE_Y + 2) * TILE_WIDTH - 1
DEF GUIDE_LAST_LYC  EQU (GUIDE_LABEL_Y + 1) * TILE_WIDTH - 1
DEF GUIDE_BANDS     EQU GUIDE_ROWS + 1
DEF GUIDE_BOX_BAND  EQU GUIDE_ROWS - 1 ; the entry with the box's colours
	assert GUIDE_BANDS * DEX_LIST_ENTRY_LENGTH <= SCREEN_HEIGHT_PX - 1
	assert DEX_LIST_STEPS * BAND_COLORS_RUNS == GUIDE_COLS + 1

; work space after the unpacked icon
DEF wGuideBigIcon EQUS "(wDecompressScratch tile $10)" ; 16 tiles
DEF wGuideBack    EQUS "(wDecompressScratch tile $20)" ; per line, the pixels that can be background
DEF wGuideOutside EQUS "(wGuideBack + 2 * 16 + 2)"     ; ... and those that are; a blank line above and below

FieldGuide::
	ldh a, [hInMenu]
	push af
	ld a, TRUE
	ldh [hInMenu], a
	xor a
	ldh [hMapAnims], a
	call Guide_BuildLists
	call Guide_InitScreen
	ld a, NUM_GUIDE_METHODS - 1
	ld [wGuideMethod], a
	ld a, [wGuideNumEntries]
	and a
	jr z, .empty
	ld c, 1
	call Guide_StepMethod
	call Guide_ShowMethod
.loop
	call JoyTextDelay
	ldh a, [hJoyPressed]
	ld b, a
	bit B_BUTTON_F, b
	jr nz, .done
	bit SELECT_F, b
	jr nz, .next_method
	bit A_BUTTON_F, b
	call nz, Guide_Cry
	ldh a, [hJoyLast]
	and D_PAD
	call nz, Guide_HandleDPad
	call DelayFrame
	jr .loop

.next_method
	ld c, 1
	call Guide_ChangeMethod
	jr .loop

.empty
	call Guide_ShowEmpty
.empty_loop
	call JoyTextDelay
	call DelayFrame
	ldh a, [hJoyPressed]
	and A_BUTTON | B_BUTTON
	jr z, .empty_loop
	jr .close

.done
	farcall BandColorsOff
.close
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	call ClearSprites
	call ClearBGPalettes
	call ClearTilemap
	call LoadStandardFont
	call LoadFontsExtra
	pop af
	ldh [hInMenu], a
	ret

; The lists

Guide_BuildLists:
; wGuideEntries: the species of each method (GUIDE_*) in turn, wGuideCounts of each;
; wGuideTotal and wGuideCaught: the map's different species.
	ld hl, wGuideCounts
	ld bc, wGuideEntries - wGuideCounts
	xor a
	rst ByteFill

	call Guide_AddLand
	ld a, GUIDE_LAND
	call .EndMethod
	call Guide_HasWater
	jr nc, .no_water
	call Guide_AddSurf
	ld a, GUIDE_SURF
	call .EndMethod
	call Guide_AddFish
	ld a, GUIDE_FISH
	call .EndMethod
.no_water
	ld hl, TreeMonMaps
	ld c, 2 ; common and rare trees
	call Guide_AddTrees
	ld a, GUIDE_TREE
	call .EndMethod
	ld hl, RockMonMaps
	ld c, 1
	call Guide_AddTrees
	ld a, GUIDE_ROCK
	call .EndMethod

	; the different species
	ld a, [wGuideNumEntries]
	and a
	ret z
	ld b, a
.species
	dec b
	ld a, b
	call Guide_Species
	; is it in an entry before this one?
	ld a, b
	and a
	jr z, .new
	ld c, b
	ld hl, wGuideEntries
.compare
	ld a, [hli]
	cp e
	jr nz, .different
	ld a, [hl]
	cp d
	jr z, .next
.different
	inc hl
	inc hl
	inc hl
	inc hl
	dec c
	jr nz, .compare
.new
	ld hl, wGuideTotal
	inc [hl]
	push bc
	call CheckCaughtMonIndex
	pop bc
	jr z, .next
	ld hl, wGuideCaught
	inc [hl]
.next
	ld a, b
	and a
	jr nz, .species
	ret

.EndMethod:
; method a's entries are those added since wGuideFirst
	ld hl, wGuideCounts
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [wGuideFirst]
	ld b, a
	ld a, [wGuideNumEntries]
	ld [wGuideFirst], a
	sub b
	ld [hl], a
	ret

Guide_AddLand:
	farcall GrassWildmonsForGuide
	ret nc
	ld de, 2 + NUM_DAYTIMES - 1 ; the map, the encounter rates
	assert NUM_DAYTIMES - 1 == 3 ; morning, day, night (also the evening's)
	add hl, de
	ld a, 1 << 0
.time
	ld [wGuideGroup], a
	ld de, GrassMonProbTable
	ld c, NUM_GRASSMON
	call Guide_AddSlots
	ld a, [wGuideGroup]
	add a
	cp 1 << 3
	jr nz, .time
	ret

Guide_AddSurf:
	farcall WaterWildmonsForGuide
	ret nc
	inc hl ; the map
	inc hl
	inc hl ; the encounter rate
	ld a, GUIDE_ALL_GROUPS
	ld [wGuideGroup], a
	ld de, WaterMonProbTable
	ld c, NUM_WATERMON
	; fallthrough
Guide_AddSlots:
; Add c slots of [level, species] at hl in a wild table; de = their chances, a *MonProbTable.
	xor a
	ld [wGuideLast], a
.slot
	push bc
	push de
	push hl
	ld h, d
	ld l, e
	ld a, BANK(GrassMonProbTable)
	assert BANK(GrassMonProbTable) == BANK(WaterMonProbTable)
	call GetFarByte
	call Guide_SetPercent
	pop hl
	push hl
	inc hl
	ld a, BANK(JohtoGrassWildMons)
	call GetFarWord
	ld d, h
	ld e, l
	call Guide_Add
	pop hl
	pop de
	pop bc
	inc hl
	inc hl
	inc hl
	inc de
	inc de
	dec c
	jr nz, .slot
	ret

Guide_SetPercent:
; wGuidePercent = a less the last a (wGuideLast)
	ld hl, wGuideLast
	ld b, [hl]
	ld [hl], a
	sub b
	ld [wGuidePercent], a
	ret

Guide_AddFish:
	call GetFishingGroup
	and a
	ret z
	dec a
	ld hl, FishGroups + 1 ; the chance of a bite
	ld bc, FISHGROUP_DATA_LENGTH
	rst AddNTimes
	ld a, 1 << 0
.rod
	ld [wGuideGroup], a
	push hl
	ld a, BANK(FishGroups)
	call GetFarWord
	xor a
	ld [wGuideLast], a
.slot
	ld a, BANK(FishGroups)
	call GetFarByte
	push af ; the last slot's is 100 percent
	push hl
	call Guide_SetPercent
	; of 256 to of 100
	ld hl, 1 << 7
	ld bc, 100
	ld a, [wGuidePercent]
	rst AddNTimes
	ld a, h
	ld [wGuidePercent], a
	pop hl
	inc hl
	ld a, BANK(FishGroups)
	call GetFarByte
	ld c, a ; the level, or the place in TimeFishGroups
	inc hl
	push hl
	ld a, BANK(FishGroups)
	call GetFarWord
	ld a, h
	or l
	jr z, .by_time
	ld d, h
	ld e, l
	call Guide_Add
.next
	pop hl
	inc hl
	inc hl
	pop af
	cp 100 percent
	jr nz, .slot
	pop hl
	inc hl
	inc hl
	ld a, [wGuideGroup]
	add a
	cp 1 << 3
	jr nz, .rod
	ret

.by_time
; one species by day, another at night
	ld a, c
	ld hl, TimeFishGroups + 1
	ld bc, 2 * 3
	rst AddNTimes
	push hl
	ld a, BANK(TimeFishGroups)
	call GetFarWord
	ld d, h
	ld e, l
	call Guide_Add
	pop hl
	push de
	ld bc, 3
	add hl, bc
	ld a, BANK(TimeFishGroups)
	call GetFarWord
	pop de
	ld a, h
	cp d
	jr nz, .night
	ld a, l
	cp e
	jr z, .next
.night
	ld d, h
	ld e, l
	call Guide_Add
	jr .next

Guide_AddTrees:
; The Headbutt or Rock Smash Pokemon: hl = TreeMonMaps or RockMonMaps, c = how many of the
; set's tables count.
	push bc
	farcall GetTreeMonSet
	pop bc
	ret nc
	push bc
	farcall GetTreeMons
	pop bc
	ret nc
	ld a, 1 << 0
.table
	ld [wGuideGroup], a
.slot
	ld a, BANK(TreeMons)
	call GetFarByte
	inc hl
	cp -1
	jr z, .end_table
	ld [wGuidePercent], a
	inc hl ; the level
	push bc
	push hl
	ld a, BANK(TreeMons)
	call GetFarWord
	ld d, h
	ld e, l
	call Guide_Add
	pop hl
	pop bc
	inc hl
	inc hl
	jr .slot
.end_table
	ld a, [wGuideGroup]
	add a
	dec c
	jr nz, .table
	ret

Guide_Add:
; Add wGuidePercent percent in group wGuideGroup for species index de to the method's entries
; (from wGuideFirst on). An entry's chance is its highest in any one group. Preserves de.
	ld a, [wGuideFirst]
	ld b, a
	call Guide_EntryAddress
	ld a, [wGuideNumEntries]
	sub b
	ld c, a
	ld b, a
	jr z, .new
.find
	ld a, [hli]
	cp e
	jr nz, .next
	ld a, [hl]
	cp d
	jr z, .found
.next
	inc hl
	inc hl
	inc hl
	inc hl
	dec b
	jr nz, .find
.new
	ld a, c
	cp GUIDE_CELLS
	ret nc
	ld a, [wGuideNumEntries]
	cp MAX_GUIDE_ENTRIES
	ret nc
	inc a
	ld [wGuideNumEntries], a
	ld a, e
	ld [hli], a
	ld [hl], d
	push hl
	inc hl
	xor a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	pop hl
.found
	inc hl ; GUIDE_ENTRY_GROUPS
	ld a, [wGuideGroup]
	ld b, a
	and [hl]
	jr nz, .same_group
	ld a, b
	or [hl]
	ld [hli], a
	inc hl
	ld [hl], 0 ; this group's chance so far
	dec hl
	dec hl
.same_group
	inc hl
	inc hl
	ld a, [wGuidePercent]
	add [hl]
	ld [hld], a
	cp [hl]
	ret c
	ld [hl], a
	ret

Guide_EntryAddress:
; hl = the address of entry a
	ld hl, wGuideEntries
	ld c, a
	add a
	add a
	add c
	assert GUIDE_ENTRY_LENGTH == 5 && MAX_GUIDE_ENTRIES * GUIDE_ENTRY_LENGTH <= $100
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ret

Guide_Species:
; de = the species index of entry a, hl = its address + GUIDE_ENTRY_GROUPS
	call Guide_EntryAddress
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ret

Guide_HasWater:
; carry if a block of the map has water to surf or fish on
	ld a, [wMapWidth]
	ld c, a
	add 2 * MAP_CONNECTION_PADDING_WIDTH
	ld e, a
	ld d, 0
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH
rept MAP_CONNECTION_PADDING_WIDTH
	add hl, de
endr
	ld a, [wMapHeight]
	ld b, a
	xor a
	ld [wGuideLast], a
.row
	push bc
	push hl
.block
	ld a, [hli]
	and a
	jr z, .next
	; a run of one block is checked once
	push hl
	ld hl, wGuideLast
	cp [hl]
	ld [hl], a
	pop hl
	jr z, .next
	push hl
	push bc
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld a, [wTilesetCollisionAddress]
	ld c, a
	ld a, [wTilesetCollisionAddress + 1]
	ld b, a
	add hl, bc
	ld c, 4
.tile
	ld a, [wTilesetCollisionBank]
	call GetFarByte
	inc hl
	call GetTilePermission
	cp WATER_TILE
	jr z, .water
	dec c
	jr nz, .tile
	pop bc
	pop hl
.next
	dec c
	jr nz, .block
	pop hl
	add hl, de
	pop bc
	dec b
	jr nz, .row
	and a
	ret

.water
	add sp, 2 * 4
	scf
	ret

; The screen

Guide_InitScreen:
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	call DisableLCD
	xor a
	ldh [hBGMapMode], a
	ldh [hSCX], a
	ldh [hSCY], a
	farcall Pokedex_LoadInvertedFont
	call LoadFontsExtra
	ld hl, vTiles2 tile $60
	ld bc, $20 tiles
	farcall Pokedex_InvertTiles
	call DexList_LoadCellGFX
	ld a, BANK(vTiles5)
	ldh [rVBK], a
	ld hl, vTiles5 tile GUIDE_BOX_TL_TILE
	ld de, FieldGuideGFX
	lb bc, BANK(FieldGuideGFX), GUIDE_TILES
	call Get2bpp
	xor a
	ldh [rVBK], a
	call EnableLCD

	; the palettes that stay: to both buffers once the screen is shown
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, .Palettes
	ld de, wBGPals1
	ld bc, 8 palettes
	rst CopyBytes
	ld hl, .CursorPalette
	ld de, wOBPals1 palette 7
	ld bc, 1 palettes
	rst CopyBytes
	pop af
	ldh [rSVBK], a

	; the place's name
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH
	xor a ; PAL_DEX_LIST_UI
	rst ByteFill
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	ld e, a
	farcall GetLandmarkName
	ld hl, wStringBuffer1
.name
	ld a, [hl]
	cp '@'
	jr z, .got_name
	cp '<BSP>'
	jr nz, .not_space
	ld [hl], ' '
.not_space
	inc hl
	jr .name
.got_name
	ld de, wStringBuffer1
	hlcoord 1, 0
	rst PlaceString
	jr Guide_DrawStatic

.Palettes:
; the font is white on black here: colour 0 is the text, colour 3 what is behind it
	RGB 31, 31, 31, 31, 20, 10, 30, 10, 06, 00, 00, 00 ; the bars: white, orange, red, black
	RGB 31, 31, 31, 31, 20, 10, 30, 10, 06, 19, 05, 03 ; the other tabs, the counts
rept GUIDE_COLS
	RGB 31, 31, 31, 31, 31, 31, 31, 31, 31, 00, 00, 00 ; a column of icons
endr
	RGB 00, 00, 00, 20, 20, 20, 31, 31, 31, 31, 31, 31 ; text, the grid's lines, the box
.CursorPalette:
	RGB 31, 31, 31, 30, 10, 06, 30, 10, 06, 30, 10, 06

Guide_DrawStatic:
; The grid without icons, the box without its contents, the counts: to wTilemap and wAttrmap.
	hlcoord 0, GUIDE_STATIC_Y
	ld de, .Rows
.row
	ld a, [de]
	inc de
	cp -1
	jr z, .counts
	push de
	push hl
	ld hl, .Templates
	ld bc, 2 * SCREEN_WIDTH
	rst AddNTimes
	ld d, h
	ld e, l
	pop hl
	call .Copy
	push hl
	ld bc, wAttrmap - wTilemap - SCREEN_WIDTH
	add hl, bc
	call .Copy
	pop hl
	pop de
	jr .row

.Copy:
	ld c, SCREEN_WIDTH
.copy
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .copy
	ret

.counts
	hlcoord GUIDE_COUNT_X, GUIDE_COUNT_Y
	ld a, GUIDE_BALL_TILE
	ld [hli], a
	inc a
	ld [hl], a
	hlcoord GUIDE_COUNT_X, GUIDE_COUNT_Y + 2
	ld a, GUIDE_COUNT_LINE_TILE
	ld [hli], a
	ld [hl], a
	hlcoord GUIDE_COUNT_X, GUIDE_COUNT_Y + 2, wAttrmap
	ld a, VRAM_BANK_1 | PAL_GUIDE_TAB
	ld [hli], a
	ld [hl], a
	ld a, PAL_GUIDE_TAB
	hlcoord GUIDE_COUNT_X, GUIDE_COUNT_Y + 1, wAttrmap
	ld [hli], a
	ld [hl], a
	hlcoord GUIDE_COUNT_X, GUIDE_COUNT_Y + 3, wAttrmap
	ld [hli], a
	ld [hl], a
	hlcoord GUIDE_COUNT_X, GUIDE_COUNT_Y + 1
	ld de, wGuideCaught
	call .Count
	hlcoord GUIDE_COUNT_X, GUIDE_COUNT_Y + 3
	ld de, wGuideTotal
.Count:
	ld [hl], ' ' ; PrintNum leaves out a leading zero
	lb bc, 1, 2
	jmp PrintNum

.Rows:
; each row of tiles from GUIDE_STATIC_Y on: a row of .Templates
	db 0, 0, 0, 1, 0, 0, 1, 0, 0
	db 2, 3, 4, 4, 4, 4, 5
	db -1

.Templates:
; a row's tiles, then its attributes
MACRO guide_side_tiles
	db DEX_LIST_RED_LEFT_TILE, DEX_LIST_RED_TILE, DEX_LIST_LEFT_EDGE_TILE
ENDM
MACRO guide_side_tiles_right
	db DEX_LIST_RIGHT_EDGE_TILE, DEX_LIST_RED_TILE, DEX_LIST_RED_TILE
ENDM
DEF GUIDE_SIDE_ATTR EQUS "VRAM_BANK_1 | PAL_DEX_LIST_UI, VRAM_BANK_1 | PAL_DEX_LIST_UI, VRAM_BANK_1 | PAL_DEX_LIST_UI"
DEF GUIDE_LINE_ATTR EQU VRAM_BANK_1 | PAL_GUIDE_TEXT
; 0: a row of cells
	guide_side_tiles
for x, GUIDE_COLS * DEX_LIST_PITCH - 1
	if x % DEX_LIST_PITCH == 2
		db DEX_LIST_VLINE_TILE
	else
		db DEX_LIST_BLANK_TILE
	endc
endr
	guide_side_tiles_right
	db {GUIDE_SIDE_ATTR}
for x, GUIDE_COLS * DEX_LIST_PITCH - 1
	if x % DEX_LIST_PITCH == 2
		db GUIDE_LINE_ATTR
	else
		db VRAM_BANK_1 | (PAL_GUIDE_ICONS + x / DEX_LIST_PITCH)
	endc
endr
	db {GUIDE_SIDE_ATTR}
; 1: the line between two rows of cells
	guide_side_tiles
for x, GUIDE_COLS * DEX_LIST_PITCH - 1
	if x % DEX_LIST_PITCH == 2
		db DEX_LIST_CROSS_TILE
	else
		db DEX_LIST_HLINE_TILE
	endc
endr
	guide_side_tiles_right
	db {GUIDE_SIDE_ATTR}
	ds GUIDE_COLS * DEX_LIST_PITCH - 1, GUIDE_LINE_ATTR
	db {GUIDE_SIDE_ATTR}
; 2: the box's top
	db GUIDE_BOX_TL_TILE
	ds SCREEN_WIDTH - 2, GUIDE_BOX_T_TILE
	db GUIDE_BOX_TR_TILE
	ds SCREEN_WIDTH, GUIDE_LINE_ATTR
; 3: the box's inside
	db GUIDE_BOX_L_TILE
	ds SCREEN_WIDTH - 2, ' '
	db GUIDE_BOX_R_TILE
	db GUIDE_LINE_ATTR
	ds SCREEN_WIDTH - 2, PAL_GUIDE_TEXT
	db GUIDE_LINE_ATTR
; 4: ... with the doubled icon's place
	db GUIDE_BOX_L_TILE
	ds 4, DEX_LIST_BLANK_TILE
	ds SCREEN_WIDTH - 6, ' '
	db GUIDE_BOX_R_TILE
	db GUIDE_LINE_ATTR
	ds 4, VRAM_BANK_1 | PAL_GUIDE_BIG
	ds SCREEN_WIDTH - 6, PAL_GUIDE_TEXT
	db GUIDE_LINE_ATTR
; 5: the box's bottom
	db GUIDE_BOX_BL_TILE
	ds SCREEN_WIDTH - 2, GUIDE_BOX_B_TILE
	db GUIDE_BOX_BR_TILE
	ds SCREEN_WIDTH, GUIDE_LINE_ATTR

Guide_ShowEmpty:
; a map without wild Pokemon
	hlcoord 0, 1
	ld bc, SCREEN_WIDTH
	ld a, DEX_LIST_RED_TILE
	rst ByteFill
	hlcoord 0, 1, wAttrmap
	ld bc, SCREEN_WIDTH
	ld a, VRAM_BANK_1 | PAL_DEX_LIST_UI
	rst ByteFill
	hlcoord 1, GUIDE_NAME_Y, wAttrmap
	ld bc, SCREEN_WIDTH - 2
	ld a, PAL_GUIDE_TEXT
	rst ByteFill
	hlcoord 1, GUIDE_NAME_Y + 2, wAttrmap
	ld bc, SCREEN_WIDTH - 2
	ld a, PAL_GUIDE_TEXT
	rst ByteFill
	hlcoord 1, GUIDE_NAME_Y
	ld bc, SCREEN_WIDTH - 2
	ld a, ' '
	rst ByteFill
	hlcoord 1, GUIDE_NAME_Y + 2
	ld bc, SCREEN_WIDTH - 2
	ld a, ' '
	rst ByteFill
	ld de, .Line1
	hlcoord 1, GUIDE_NAME_Y
	rst PlaceString
	ld de, .Line2
	hlcoord 1, GUIDE_NAME_Y + 2
	rst PlaceString
	call Guide_PushScreen
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	call Guide_ShowPalettes
	pop af
	ldh [rSVBK], a
	ret

.Line1: db "No wild #mon@"
.Line2: db "live here.@"

Guide_PushScreen:
; wTilemap and wAttrmap to the screen
	call WaitBGMap
	farcall ApplyAttrmap
	xor a
	ldh [hBGMapMode], a
	ret

Guide_ShowPalettes:
; wBGPals1 and wOBPals1 to the hardware. BANK(wBGPals1) is loaded.
	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 8 palettes
	rst CopyBytes
	ld hl, wOBPals1 palette 7
	ld de, wOBPals2 palette 7
	ld bc, 1 palettes
	rst CopyBytes
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

Guide_StepMethod:
; wGuideMethod = the next method with entries (c = 1) or the one before (c = -1).
; wGuideCursor = 0.
	ld a, [wGuideMethod]
.step
	add c
	cp -1
	jr nz, .not_below
	ld a, NUM_GUIDE_METHODS - 1
.not_below
	cp NUM_GUIDE_METHODS
	jr c, .ok
	xor a
.ok
	ld b, a
	ld e, a
	ld d, 0
	ld hl, wGuideCounts
	add hl, de
	ld a, [hl]
	and a
	ld a, b
	jr z, .step
	ld [wGuideMethod], a
	; its first entry
	ld hl, wGuideCounts
	xor a
	inc b
.count
	dec b
	jr z, .got_first
	add [hl]
	inc hl
	jr .count
.got_first
	ld [wGuideFirst], a
	xor a
	ld [wGuideCursor], a
	ret

Guide_ChangeMethod:
; Show the next or the previous method (c, as Guide_StepMethod), if there is another.
	ld a, [wGuideMethod]
	push af
	ld a, [wGuideCursor]
	push af
	push bc
	call Guide_StepMethod
	pop bc
	pop de ; d = the cursor
	pop af
	ld hl, wGuideMethod
	cp [hl]
	jr z, .same
	; back from the first Pokemon: to the last of the method before
	bit 7, c
	jr z, .show
	call Guide_Count
	dec a
	ld [wGuideCursor], a
.show
	farcall BandColorsOff
	call ClearSprites
	jr Guide_ShowMethod

.same
	ld a, d
	ld [wGuideCursor], a
	ret

Guide_Count:
; a = the shown method's number of entries
	ld a, [wGuideMethod]
	ld hl, wGuideCounts
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ret

Guide_ShowMethod:
; Draw wGuideMethod's tab, icons and box. The grid is empty while the icons load.
	call Guide_DrawStatic
	call Guide_DrawTabs
	call Guide_DrawLabelCells
	call Guide_PushScreen
	call Guide_InitEntries
	xor a
.cell
	push af
	call Guide_PrepareCell
	pop af
	inc a
	ld b, a
	push bc
	call Guide_Count
	pop bc
	cp b
	ld a, b
	jr nz, .cell

	call Guide_UpdateBox
	call Guide_PlaceLabels
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBandColors)
	ldh [rSVBK], a
	call Guide_FirstRowToPalettes
	call Guide_ShowPalettes
	pop af
	ldh [rSVBK], a
	call DelayFrame
	hlcoord DEX_LIST_X, GUIDE_Y
	lb bc, GUIDE_ROWS * DEX_LIST_PITCH - 1, GUIDE_COLS * DEX_LIST_PITCH - 1
	call DexList_PushRect
	hlcoord 0, GUIDE_BOX_Y + 1
	lb bc, GUIDE_LABEL_Y - GUIDE_BOX_Y, SCREEN_WIDTH
	call DexList_PushRect
	call Guide_PlaceCursor
	ld a, GUIDE_FIRST_LYC
	farjp BandColorsOn

Guide_DrawTabs:
	hlcoord 0, 1
	ld bc, SCREEN_WIDTH
	ld a, DEX_LIST_RED_TILE
	rst ByteFill
	hlcoord 0, 1, wAttrmap
	ld bc, SCREEN_WIDTH
	ld a, VRAM_BANK_1 | PAL_DEX_LIST_UI
	rst ByteFill
	hlcoord 0, 1
	xor a
.method
	push af
	ld c, a
	ld b, 0
	push hl
	ld hl, wGuideCounts
	add hl, bc
	ld a, [hl]
	pop hl
	and a
	jr z, .next
	; its attribute: text on white if it is the one shown
	ld a, [wGuideMethod]
	cp c
	ld b, PAL_GUIDE_TEXT
	jr z, .got_attr
	ld b, PAL_GUIDE_TAB
.got_attr
	call .Name
.letter
	ld a, [de]
	inc de
	cp '@'
	jr z, .gap
	ld [hl], a
	push hl
	push de
	ld de, wAttrmap - wTilemap
	add hl, de
	ld [hl], b
	pop de
	pop hl
	inc hl
	jr .letter
.gap
	inc hl
.next
	pop af
	inc a
	cp NUM_GUIDE_METHODS
	jr nz, .method
	ret

.Name:
; de = method c's name
	ld a, c
	and a
	assert GUIDE_LAND == 0
	jr nz, .not_land
	push hl
	push bc
	call GetMapEnvironment
	call CheckOutdoorMap
	pop bc
	pop hl
	ld de, .Grass
	ret z
.not_land
	ld de, .Names
	ld a, c
	add a
	add a
	add c
	add e
	ld e, a
	adc d
	sub e
	ld d, a
	ret

.Names:
	table_width 5
	db "Land@"
	db "Surf@"
	db "Fish@"
	db "Tree@"
	db "Rock@"
	assert_table_length NUM_GUIDE_METHODS
.Grass:
	db "Grass@"

Guide_Labels:
; hl = the shown method's labels: per label its first tile, its length and its column, then the
; two colours it has when it applies (behind its text, its text). z if it has none.
	ld a, [wGuideMethod]
	ld hl, .Times
	cp GUIDE_FISH
	jr c, .yes
	ld hl, .Rods
	jr z, .yes
	xor a
	ret
.yes
	or 1
	ret
	assert GUIDE_LAND < GUIDE_FISH && GUIDE_SURF < GUIDE_FISH

.Times:
	db GUIDE_MORN_TILE, 4, 6
	RGB 31, 24, 08, 00, 00, 00
	db GUIDE_DAY_TILE, 3, 11
	RGB 10, 22, 31, 00, 00, 00
	db GUIDE_NITE_TILE, 4, 15
	RGB 12, 09, 24, 31, 31, 31
.Rods:
	db GUIDE_OLD_TILE, 3, 5
	RGB 24, 17, 09, 00, 00, 00
	db GUIDE_GOOD_TILE, 4, 9
	RGB 12, 22, 28, 00, 00, 00
	db GUIDE_SUPER_TILE, 5, 14
	RGB 28, 08, 08, 31, 31, 31
DEF GUIDE_LABEL_LENGTH EQU 3 + 2 * PAL_COLOR_SIZE

Guide_DrawLabelCells:
; The labels' attributes, and blank tiles for now.
	ld d, FALSE
	jr Guide_DoLabels

Guide_PlaceLabels:
	ld d, TRUE
	; fallthrough
Guide_DoLabels:
; d: place the labels' tiles, else their attributes and blank tiles
	call Guide_Labels
	ret z
	ld e, VRAM_BANK_1 | PAL_GUIDE_LABEL
.label
	ld a, [hli]
	ld b, a ; the first tile
	ld a, [hli]
	ld c, a ; the length
	ld a, [hli]
	push hl
	hlcoord 0, GUIDE_LABEL_Y
	add l
	ld l, a
	adc h
	sub l
	ld h, a
.tile
	ld a, d
	and a
	jr z, .blank
	ld a, b
	inc b
	ld [hli], a
	jr .next
.blank
	ld [hl], DEX_LIST_BLANK_TILE
	push hl
	push bc
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld [hl], e
	pop bc
	pop hl
	inc hl
.next
	dec c
	jr nz, .tile
	pop hl
rept 2 * PAL_COLOR_SIZE
	inc hl
endr
	inc e
	ld a, e
	cp VRAM_BANK_1 | (PAL_GUIDE_LABEL + 3)
	jr nz, .label
	ret

Guide_InitEntries:
; the fixed parts of the four wBandColors entries, with white for every colour
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBandColors)
	ldh [rSVBK], a
	ld hl, wBandColors
	ld de, .Lines
	ld b, GUIDE_BANDS
.entry
	ld a, LOW(rBGPI)
	ld [hli], a
	ld a, DEX_LIST_STEPS
	ld [hli], a
	ld a, (1 << rBGPI_AUTO_INCREMENT) | (PAL_GUIDE_ICONS * PALETTE_SIZE + PAL_COLOR_SIZE)
	ld c, GUIDE_COLS
.run
	ld [hli], a
	push af
	ld a, $ff
rept 2 * PAL_COLOR_SIZE
	ld [hli], a
endr
	pop af
	add PALETTE_SIZE
	dec c
	jr nz, .run
	; the last step's second run: the text palette's own colours again
	ld [hli], a
	assert PAL_GUIDE_TEXT == PAL_GUIDE_ICONS + GUIDE_COLS
	ld a, LOW(palred 20 + palgreen 20 + palblue 20)
	ld [hli], a
	ld a, HIGH(palred 20 + palgreen 20 + palblue 20)
	ld [hli], a
	ld a, LOW(PALRGB_WHITE)
	ld [hli], a
	ld a, HIGH(PALRGB_WHITE)
	ld [hli], a
	ld a, [de] ; the line of the next change
	inc de
	ld [hli], a
	ld a, l
	inc a
	ld [hli], a
	dec b
	jr nz, .entry
	dec hl
	ld [hl], LOW(wBandColors)
	pop af
	ldh [rSVBK], a
	ret

.Lines:
	db GUIDE_FIRST_LYC + DEX_LIST_BAND_LINES, GUIDE_FIRST_LYC + 2 * DEX_LIST_BAND_LINES
	db GUIDE_LAST_LYC, GUIDE_FIRST_LYC

Guide_StoreColors:
; wGuideColors to wBandColors entry b, palette PAL_GUIDE_ICONS + c. Preserves bc.
	ld hl, wBandColors + BAND_COLORS_HEADER_LENGTH + 1
	ld de, DEX_LIST_ENTRY_LENGTH
	ld a, b
	and a
	jr z, .got_entry
.entry
	add hl, de
	dec a
	jr nz, .entry
.got_entry
	ld a, c
	add a
	add a
	add c
	assert BAND_COLORS_RUN_LENGTH == 5
	ld e, a
	ld d, 0
	add hl, de
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBandColors)
	ldh [rSVBK], a
	ld de, wGuideColors
rept 2 * PAL_COLOR_SIZE
	ld a, [de]
	inc de
	ld [hli], a
endr
	pop af
	ldh [rSVBK], a
	ret

Guide_FirstRowToPalettes:
; The first row's colours are the ones the frame starts with. BANK(wBandColors) is loaded.
	ld hl, wBandColors + GUIDE_ROWS * DEX_LIST_ENTRY_LENGTH + BAND_COLORS_HEADER_LENGTH
	ld de, wBGPals1 palette PAL_GUIDE_ICONS + PAL_COLOR_SIZE
	ld b, GUIDE_COLS
.palette
	inc hl ; the palette index
	ld c, 2 * PAL_COLOR_SIZE
.color
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .color
	inc de
	inc de
	inc de
	inc de
	dec b
	jr nz, .palette
	ret

Guide_PrepareCell:
; Cell a: load its icon, put its tiles in wTilemap and its colours in wBandColors.
	push af
	call Guide_LoadCellIcon ; to wDecompressScratch, its colours to wGuideColors
	pop af
	push af
	; the icon's tiles: vTiles4 + a * 4 tiles
	ld l, a
	ld h, 0
rept 6
	add hl, hl
endr
	ld de, vTiles4
	add hl, de
	call DexList_TransferIcon
	pop af
	ld e, a
	call Guide_CellPosition
	; c = its column, b = its row: the row's colours are in the entry applied above it
	push bc
	push de
	ld a, b
	and a
	jr nz, .not_first
	ld a, GUIDE_BANDS
.not_first
	dec a
	ld b, a
	call Guide_StoreColors
	pop de
	pop bc
	; the cell in the tilemap
	ld a, b
	add a
	add b
	ld hl, wTilemap + GUIDE_Y * SCREEN_WIDTH + DEX_LIST_X
	push bc
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	pop bc
	ld a, c
	add a
	add c
	ld c, a
	ld b, 0
	add hl, bc
	assert DEX_LIST_PITCH == 3
	ld a, e
	add a
	add a
	add DEX_LIST_ICON_TILE
	ld [hli], a
	inc a
	ld [hl], a
	ld bc, SCREEN_WIDTH - 1
	add hl, bc
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	ret

Guide_CellPosition:
; c, b = the column and row of cell a
	ld b, -1
.row
	inc b
	sub GUIDE_COLS
	jr nc, .row
	add GUIDE_COLS
	ld c, a
	ret

Guide_LoadCellIcon:
; The icon of the shown method's entry a, as it is drawn, to wDecompressScratch; its light and
; dark colours to wGuideColors.
	ld hl, wGuideFirst
	add [hl]
	call Guide_Species
	push de
	call DexList_UnpackIcon
	pop de
	push de
	call CheckCaughtMonIndex
	pop de
	jr nz, .caught
	push de
	call CheckSeenMonIndex
	pop de
	ld bc, palred 21 + palgreen 21 + palblue 21
	ld de, palred 12 + palgreen 12 + palblue 12
	jr nz, .store
	call Guide_MakeSilhouette
	ld bc, palred 7 + palgreen 7 + palblue 9
	ld d, b
	ld e, c
	jr .store
.caught
	ld h, d
	ld l, e
	call DexList_SpeciesColors
.store
	ld hl, wGuideColors
	ld a, c
	ld [hli], a
	ld a, b
	ld [hli], a
	ld a, e
	ld [hli], a
	ld [hl], d
	ret

Guide_MakeSilhouette:
; The icon in wDecompressScratch, filled with colour 1. What is white there but can't be reached
; from the icon's edge without crossing its lines is filled too.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a

	; the white pixels, a line at a time, left half and right half
	ld de, wGuideBack
	ld hl, wDecompressScratch
	call .WhiteLines
	ld hl, wDecompressScratch tile 2
	call .WhiteLines

	; the ones on the edge are outside
	ld hl, wGuideOutside - 2
	ld bc, 2 * (16 + 2)
	xor a
	rst ByteFill
	ld hl, wGuideBack
	ld de, wGuideOutside
	ld c, 16
.edge
	ld b, $80
	ld a, c
	cp 16
	jr z, .whole
	dec a
	jr nz, .sides
.whole
	ld b, $ff
.sides
	ld a, [hli]
	and b
	ld [de], a
	inc de
	swap b ; $80 to $01: the right edge
	ld a, b
	cp $08
	jr nz, .right
	ld b, $01
.right
	ld a, [hli]
	and b
	ld [de], a
	inc de
	dec c
	jr nz, .edge

	; spread from there until nothing changes
.pass
	ld hl, wGuideOutside
	ld de, wGuideBack
	ld c, 16
	xor a
	ld [wGuideLast], a
.line
	push bc
	; bc = this line's outside pixels, the line above's and the line below's
	push hl
	push de
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	or b
	ld b, a
	ld a, [hl]
	or c
	ld c, a
	ld de, -5
	add hl, de
	ld a, [hli]
	or b
	ld b, a
	ld a, [hl]
	or c
	ld c, a
	; and their neighbours left and right
	ld d, b
	ld e, c
	sla e
	rl d
	ld a, d
	or b
	ld h, a
	ld a, e
	or c
	ld l, a
	srl b
	rr c
	ld a, h
	or b
	ld b, a
	ld a, l
	or c
	ld c, a
	pop de
	pop hl
	; as far as they are white
	ld a, [de]
	inc de
	and b
	cp [hl]
	call nz, .Changed
	ld [hli], a
	ld a, [de]
	inc de
	and c
	cp [hl]
	call nz, .Changed
	ld [hli], a
	pop bc
	dec c
	jr nz, .line
	ld a, [wGuideLast]
	and a
	jr nz, .pass

	; colour 1 everywhere else
	ld de, wGuideOutside
	ld hl, wDecompressScratch
	call .FillLines
	ld hl, wDecompressScratch tile 2
	call .FillLines
	pop af
	ldh [rSVBK], a
	ret

.Changed:
	push af
	ld a, TRUE
	ld [wGuideLast], a
	pop af
	ret

.WhiteLines:
; the white pixels of the two tiles at hl, eight lines of two bytes to de
	ld c, 8
.white_line
	call .White
	push hl
	ld a, l
	add 1 tiles - 1
	ld l, a
	adc h
	sub l
	ld h, a
	call .White
	pop hl
	inc hl
	dec c
	jr nz, .white_line
	ret

.White:
	ld a, [hli]
	or [hl]
	cpl
	ld [de], a
	inc de
	ret

.FillLines:
; eight lines of outside pixels at de to the two tiles at hl
	ld c, 8
.fill_line
	call .Fill
	push hl
	ld a, l
	add 1 tiles - 1
	ld l, a
	adc h
	sub l
	ld h, a
	call .Fill
	pop hl
	inc hl
	dec c
	jr nz, .fill_line
	ret

.Fill:
	ld a, [de]
	inc de
	cpl
	ld [hli], a
	ld [hl], 0
	ret

Guide_UpdateBox:
; The selected entry's name, chance, labels and doubled icon, to wTilemap, wBandColors and VRAM.
	hlcoord GUIDE_TEXT_X, GUIDE_NAME_Y
	ld bc, SCREEN_WIDTH - 1 - GUIDE_TEXT_X
	ld a, ' '
	rst ByteFill
	hlcoord GUIDE_TEXT_X, GUIDE_CHANCE_Y
	ld bc, SCREEN_WIDTH - 1 - GUIDE_TEXT_X
	ld a, ' '
	rst ByteFill
	call Guide_SelectedSpecies
	push hl
	push de
	call CheckSeenMonIndex
	pop de
	jr nz, .name
	push de
	call CheckCaughtMonIndex
	pop de
	ld de, .Unknown
	jr z, .got_name
	call Guide_SelectedSpecies
.name
	ld bc, wStringBuffer2
	call DexList_GetName
.got_name
	hlcoord GUIDE_TEXT_X, GUIDE_NAME_Y
	rst PlaceString
	pop hl
	; the labels' colours
	ld a, [hli] ; GUIDE_ENTRY_GROUPS
	push hl
	call .LabelColors
	pop hl
	; how common it is
	ld a, [hl]
	ld de, .Common
	cp 20
	jr nc, .got_chance
	ld de, .Uncommon
	cp 10
	jr nc, .got_chance
	ld de, .Rare
	cp 4
	jr nc, .got_chance
	ld de, .VeryRare
.got_chance
	hlcoord GUIDE_TEXT_X, GUIDE_CHANCE_Y
	rst PlaceString

	; the doubled icon
	ld a, [wGuideCursor]
	call Guide_LoadCellIcon
	call Guide_DoubleIcon
	hlcoord GUIDE_BIG_X, GUIDE_BIG_Y
	ld de, SCREEN_WIDTH - 4
	ld a, GUIDE_BIG_TILE
	ld b, 4
.tile_row
	ld c, 4
.tile
	ld [hli], a
	inc a
	dec c
	jr nz, .tile
	add hl, de
	dec b
	jr nz, .tile_row
	; its colours and its tiles go up in the same frame, after the box is drawn
.wait
	ldh a, [rLY]
	sub DEX_LIST_SAFE_LY
	cp SCREEN_HEIGHT_PX - DEX_LIST_SAFE_LY
	jr nc, .wait
	lb bc, GUIDE_BOX_BAND, PAL_GUIDE_BIG - PAL_GUIDE_ICONS
	call Guide_StoreColors
	ld hl, vTiles5 tile GUIDE_BIG_TILE
	ld de, wGuideBigIcon
	ld b, 4
.transfer
	push bc
	push hl
	push de
	call DexList_TransferTiles
	pop de
	ld hl, DEX_LIST_ICON_TILES tiles
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld bc, DEX_LIST_ICON_TILES tiles
	add hl, bc
	pop bc
	dec b
	jr nz, .transfer
	ret

.LabelColors:
; a = the groups that apply
	ld d, a
	call Guide_Labels
	ret z
	lb bc, GUIDE_BOX_BAND, 0
.label
	inc hl
	inc hl
	inc hl
	srl d
	push de
	push hl
	jr c, .applies
	ld hl, .NoLabel
.applies
	ld de, wGuideColors
rept 2 * PAL_COLOR_SIZE
	ld a, [hli]
	ld [de], a
	inc de
endr
	call Guide_StoreColors
	pop hl
	ld de, 2 * PAL_COLOR_SIZE
	add hl, de
	pop de
	inc c
	ld a, c
	cp 3
	jr nz, .label
	ret

.NoLabel:
	RGB 27, 27, 27, 19, 19, 19

.Unknown:  db "?????@"
.Common:   db "Common@"
.Uncommon: db "Uncommon@"
.Rare:     db "Rare@"
.VeryRare: db "Very rare@"

Guide_SelectedSpecies:
; de = the selected entry's species index, hl = its address + GUIDE_ENTRY_GROUPS
	ld a, [wGuideFirst]
	ld hl, wGuideCursor
	add [hl]
	jmp Guide_Species

Guide_DoubleIcon:
; The 2x2 tiles in wDecompressScratch as 4x4 tiles in wGuideBigIcon, row by row.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld de, wGuideBigIcon
	ld b, 0 ; bits 0-1: column, bits 2-3: row
.tile
	; hl = the tile it is a quarter of, at the quarter's first line
	ld hl, wDecompressScratch
	ld a, b
	and %0010 ; the right half
	jr z, .left
	ld hl, wDecompressScratch tile 1
.left
	bit 3, b
	jr z, .top
	ld a, l
	add 2 tiles
	ld l, a
	adc h
	sub l
	ld h, a
.top
	bit 2, b
	jr z, .top_quarter
	ld a, l
	add 4 * 2
	ld l, a
	adc h
	sub l
	ld h, a
.top_quarter
	ld c, 4
.line
	push bc
	ld a, [hli]
	call .Half
	ld c, a
	ld a, [hli]
	call .Half
	ld b, a
rept 2
	ld a, c
	ld [de], a
	inc de
	ld a, b
	ld [de], a
	inc de
endr
	pop bc
	dec c
	jr nz, .line
	inc b
	bit 4, b
	jr z, .tile
	pop af
	ldh [rSVBK], a
	ret

.Half:
; a = the left nybble of a, or the right one in an odd column, each bit twice. The column is
; on the stack (b, under the return address).
	push hl
	push bc
	ld hl, sp + 7
	bit 0, [hl]
	jr nz, .right
	swap a
.right
	and $f
	ld hl, .Doubled
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	pop bc
	pop hl
	ret

.Doubled:
for x, 16
	db (x & 1) * 3 + (x >> 1 & 1) * 3 << 2 + (x >> 2 & 1) * 3 << 4 + (x >> 3 & 1) * 3 << 6
endr

Guide_HandleDPad:
; a = the directions pressed
	ld b, a
	call Guide_Count
	ld c, a
	ld hl, wGuideCursor
	ld a, [hl]
	bit D_RIGHT_F, b
	jr nz, .right
	bit D_LEFT_F, b
	jr nz, .left
	bit D_DOWN_F, b
	jr nz, .down
; up
	sub GUIDE_COLS
	ret c
	jr .move
.down
	add GUIDE_COLS
	cp c
	ret nc
	jr .move
.right
	inc a
	cp c
	jr c, .move
	ld c, 1
	jmp Guide_ChangeMethod
.left
	dec a
	cp -1
	jr nz, .move
	ld c, -1
	jmp Guide_ChangeMethod
.move
	ld [hl], a
	call Guide_PlaceCursor
	call Guide_UpdateBox
	hlcoord GUIDE_TEXT_X, GUIDE_NAME_Y
	lb bc, GUIDE_CHANCE_Y - GUIDE_NAME_Y + 1, 12
	jmp DexList_PushRect

Guide_PlaceCursor:
; the Pokedex's arrow over the selected icon
	ld a, [wGuideCursor]
	call Guide_CellPosition
	ld hl, wShadowOAMSprite00
	ld a, b
	add a
	add b
	add GUIDE_Y
	add a
	add a
	add a
	add 16 - TILE_WIDTH - 2
	ld [hli], a
	ld a, c
	add a
	add c
	add DEX_LIST_X
	add a
	add a
	add a
	add 8 + 4
	ld [hli], a
	ld a, DEX_LIST_CURSOR_TILE
	ld [hli], a
	ld [hl], VRAM_BANK_1 | 7 | Y_FLIP
	ret

Guide_Cry:
; the selected Pokemon's cry, if it was seen
	call Guide_SelectedSpecies
	push de
	call CheckSeenMonIndex
	pop hl
	ret z
	call GetPokemonIDFromIndex
	jmp PlayMonCry2


SECTION "Field Guide Graphics", ROMX, ALIGN[4]

FieldGuideGFX:
INCBIN "gfx/pokedex/field_guide.2bpp"
