; The Pokedex's main screen: the selected Pokemon across the top, and below it a grid of
; DEX_LIST_ROWS rows of DEX_LIST_COLS menu icons, each in its species' own two colours.
;
; The icons are BG tiles in VRAM bank 1. A column has one BG palette (PAL_DEX_LIST_ICONS on),
; and the rows get their own colours in those palettes through LCDBandColors: one wBandColors
; entry per row of icons, applied in the lines under it, where no icon is drawn.
;
; Scrolling by a row keeps two rows on screen. An icon row's tiles depend on its row number
; (DEX_LIST_BLOCKS blocks of tiles, block = row number mod DEX_LIST_BLOCKS), so only the new
; row's icons are loaded, into the block no visible row uses. The three wBandColors entries
; form a ring; scrolling turns the ring by one (wDexListRing = the entry applied under the
; first visible row) and gives the new row the entry of the row that left.
;
; wDexListingScrollOffset is always wDexListTopRow * DEX_LIST_COLS here, and wDexListingCursor
; is the selected cell (0 to DEX_LIST_CELLS - 1).

DEF DEX_LIST_COLS       EQU 5
DEF DEX_LIST_ROWS       EQU 3
DEF DEX_LIST_CELLS      EQU DEX_LIST_COLS * DEX_LIST_ROWS
DEF DEX_LIST_X          EQU 3 ; the first icon's tile column
DEF DEX_LIST_Y          EQU 9 ; the first icon's tile row (a blank row above each row of icons)
DEF DEX_LIST_PITCH      EQU 3 ; tiles from one icon to the next, both ways
DEF DEX_LIST_BLOCKS     EQU 4
DEF DEX_LIST_ICON_TILES EQU 4 ; a 2x2 icon
DEF DEX_LIST_ICON_TILE  EQU $80 ; VRAM bank 1 (vTiles4): DEX_LIST_BLOCKS blocks of a row's icons
DEF DEX_LIST_DOT_TILE   EQU DEX_LIST_ICON_TILE + DEX_LIST_BLOCKS * DEX_LIST_COLS * DEX_LIST_ICON_TILES ; an unseen Pokemon's cell
DEF DEX_LIST_BLANK_TILE EQU DEX_LIST_DOT_TILE + DEX_LIST_ICON_TILES ; a cell past the end of the list
; the grid's lines, in the panel's palette (black, gray, white):
	const_def DEX_LIST_BLANK_TILE + 1
	const DEX_LIST_DIVIDER_TILE        ; the black line under the panel
	const DEX_LIST_DIVIDER_V_TILE      ; ... where a vertical line starts
	const DEX_LIST_HLINE_TILE
	const DEX_LIST_VLINE_TILE
	const DEX_LIST_CROSS_TILE
; the bars beside the grid, in the black bars' palette (white, orange, red, black):
	const DEX_LIST_LEFT_EDGE_TILE      ; the grid's black left edge, red left of it
	const DEX_LIST_LEFT_EDGE_DIV_TILE  ; ... under the divider
	const DEX_LIST_RIGHT_EDGE_TILE     ; the right edge, an orange highlight and red right of it
	const DEX_LIST_RIGHT_EDGE_DIV_TILE
	const DEX_LIST_RED_TILE
	const DEX_LIST_RED_DIV_TILE        ; under the divider: a highlight along its top
	const DEX_LIST_RED_LEFT_TILE       ; a highlight down its left
	const DEX_LIST_RED_LEFT_DIV_TILE
	const DEX_LIST_TRACK_TILE          ; the scroll marker's track
	const DEX_LIST_RED_TOP_TILE        ; the panel's highlights: along its top
	const DEX_LIST_RED_TOP_LEFT_TILE   ; ... and in its corner (DEX_LIST_RED_LEFT_TILE down its left)
DEF DEX_LIST_CELL_TILES EQU const_value - DEX_LIST_DOT_TILE
DEF DEX_LIST_MARKER_TILE EQU $7e ; OBJ tiles in VRAM bank 1, after the type icons: the scroll marker
DEF DEX_LIST_CURSOR_TILE EQU $7f ; ... and the cursor's arrow
DEF DEX_LIST_TRACK_X     EQU 18 ; the marker's track: a column of tiles beside the grid

DEF PAL_DEX_LIST_UI    EQU 0 ; the black bars (the Pokedex's own palette)
DEF PAL_DEX_LIST_PIC   EQU 1
DEF PAL_DEX_LIST_ICONS EQU 2 ; one per column
DEF PAL_DEX_LIST_TEXT  EQU 7 ; black on white

; the lines of the three colour changes: each icon row's last line
DEF DEX_LIST_FIRST_LYC  EQU (DEX_LIST_Y + 2) * TILE_WIDTH - 1
DEF DEX_LIST_BAND_LINES EQU DEX_LIST_PITCH * TILE_WIDTH
DEF DEX_LIST_STEPS      EQU 3 ; DEX_LIST_COLS runs, BAND_COLORS_RUNS to a step
DEF DEX_LIST_ENTRY_LENGTH EQU BAND_COLORS_HEADER_LENGTH + DEX_LIST_STEPS * BAND_COLORS_STEP_LENGTH + BAND_COLORS_FOOTER_LENGTH
	assert DEX_LIST_STEPS * BAND_COLORS_RUNS >= DEX_LIST_COLS
	assert DEX_LIST_STEPS <= TILE_WIDTH ; the changes fit in the lines between two rows of icons
; VRAM and the entries are changed only on lines away from the colour changes
DEF DEX_LIST_SAFE_LY     EQU DEX_LIST_FIRST_LYC + 2 * DEX_LIST_BAND_LINES + DEX_LIST_STEPS + 1 ; from here to the end of the frame
DEF DEX_LIST_SAFE_LY_TOP EQU DEX_LIST_FIRST_LYC - 9 ; and from the top of the screen to here
DEF DEX_LIST_PIC_DELAY   EQU 8 ; frames without a direction held before the picture loads

; a row's colours while they are worked out, after the three entries
DEF wDexListNewColors EQUS "(wBandColors + DEX_LIST_ROWS * DEX_LIST_ENTRY_LENGTH)"
	assert DEX_LIST_ROWS * DEX_LIST_ENTRY_LENGTH + DEX_LIST_COLS * 2 * PAL_COLOR_SIZE <= SCREEN_HEIGHT_PX - 1

Pokedex_InitListScreen::
	xor a
	ldh [hBGMapMode], a
	farcall Pokedex_BlackOutBG
	farcall HideTypeIcons
	call ClearSprites
	xor a
	ldh [hSCX], a
	ld a, $a7
	ldh [hWX], a
	ld a, SCREEN_HEIGHT_PX
	ldh [hWY], a
	ld a, 7 ; the entry screen steps through the list seven entries at a time
	ld [wDexListingHeight], a
	call DexList_Normalize
	xor a
	ld [wDexListRing], a
	ld [wDexListPicTimer], a

	call DexList_LoadCellGFX
	call DexList_DrawStatic
	call DexList_InitEntries
	xor a
.row
	push af
	ld b, TRUE ; load the icons
	call DexList_PrepareRow
	pop af
	push af
	call DexList_StoreRowColors
	pop af
	inc a
	cp DEX_LIST_ROWS
	jr nz, .row
	call DexList_DrawPanelText
	call DexList_LoadPic

	call WaitBGMap
	xor a
	ldh [hBGMapMode], a
	ld a, SCGB_POKEDEX_LIST
	farcall Pokedex_GetSGBLayout
	call DexList_FirstRowColorsToPalettes
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	call DelayFrame
	farcall LoadTypeIconGFX
	call DexList_PlaceTypeIcons
	call DexList_PlaceCursor
	ld a, DEX_LIST_FIRST_LYC
	farcall BandColorsOn
	ld hl, wJumptableIndex
	inc [hl]
	ret

Pokedex_UpdateListScreen::
	ld hl, hJoyPressed
	ld a, [hl]
	and B_BUTTON
	jr nz, .b
	ld a, [hl]
	and A_BUTTON
	jr nz, .a
	ld a, [hl]
	and SELECT
	jr nz, .select
	ld a, [hl]
	and START
	jr nz, .start
	call DexList_HandleDPad
	jr nc, DexList_PicTimer
; the cursor moved
	call DexList_PlaceCursor
	call DexList_DrawPanelText
	hlcoord 8, 2
	lb bc, 2, 12
	call DexList_PushRect
	; the picture and the types wait until the cursor rests
	ld a, [wDexListPicTimer]
	and a
	jr nz, .pending
	farcall HideTypeIcons
	call DexList_BlankPic
.pending
	ld a, DEX_LIST_PIC_DELAY
	ld [wDexListPicTimer], a
	ret

.a
	farcall Pokedex_GetSelectedMon
	ld a, [wTempSpecies]
	call CheckSeenMon
	ret z
	call DexList_ToListForm
	call DexList_Leave
	ld a, DEXSTATE_DEX_ENTRY_SCR
	ld [wJumptableIndex], a
	ld a, DEXSTATE_MAIN_SCR
	ld [wPrevDexEntryJumptableIndex], a
	ret

.select
	ld a, DEXSTATE_OPTION_SCR
	jr .menu
.start
	ld a, DEXSTATE_SEARCH_SCR
.menu
	push af
	call DexList_Leave
	farcall Pokedex_BlackOutBG
	pop af
	ld [wJumptableIndex], a
	xor a
	ldh [hSCX], a
	ld a, $a7
	ldh [hWX], a
	jmp DelayFrame

.b
	call DexList_Leave
	ld a, DEXSTATE_EXIT
	ld [wJumptableIndex], a
	ret

DexList_Leave:
; The colour changes, the type icons and the cursor go away.
	farcall BandColorsOff
	farcall HideTypeIcons
	jmp ClearSprites

DexList_PicTimer:
; Load the selected Pokemon's picture once no direction has been held for a moment.
	ld hl, wDexListPicTimer
	ld a, [hl]
	and a
	ret z
	ldh a, [hJoyDown]
	and D_PAD
	jr z, .count
	ld [hl], DEX_LIST_PIC_DELAY
	ret
.count
	dec [hl]
	ret nz
	call DexList_LoadPic
	farcall LoadPokedexListPicPalette
	jmp DexList_PlaceTypeIcons

DexList_HandleDPad:
; Move the cursor. Returns carry if it moved.
	ld hl, hJoyLast
	ld a, [hl]
	and D_RIGHT
	jr nz, .right
	ld a, [hl]
	and D_LEFT
	jr nz, .left
	ld a, [hl]
	and D_DOWN
	jr nz, .down
	ld a, [hl]
	and D_UP
	jr nz, .up
	and a
	ret

.right
	call DexList_SelectedIndex
	inc hl
	call DexList_IsPastEnd
	jmp nc, .no
	ld hl, wDexListingCursor
	inc [hl]
	ld a, [hl]
	cp DEX_LIST_CELLS
	jr c, .yes
	ld [hl], DEX_LIST_CELLS - DEX_LIST_COLS
	jr .scroll_down

.left
	call DexList_SelectedIndex
	ld a, h
	or l
	jr z, .no
	ld hl, wDexListingCursor
	ld a, [hl]
	and a
	jr z, .left_scroll
	dec [hl]
	jr .yes
.left_scroll
	ld [hl], DEX_LIST_COLS - 1
	jr .scroll_up

.down
	call DexList_SelectedIndex
	ld de, DEX_LIST_COLS
	add hl, de
	call DexList_IsPastEnd
	jr nc, .last_row
	ld a, DEX_LIST_COLS
.move_down
	ld hl, wDexListingCursor
	add [hl]
	ld [hl], a
	cp DEX_LIST_CELLS
	jr c, .yes
	sub DEX_LIST_COLS
	ld [hl], a
	jr .scroll_down
.last_row
; the cell below is past the end: go to the last Pokemon if it is on a row further down
	call DexList_SelectedIndex
	ld d, h
	ld e, l
	ld hl, wDexListingEnd
	ld a, [hli]
	ld h, [hl]
	ld l, a
	dec hl
	; hl = the last index, de = the selected one
	ld a, l
	sub e
	ld c, a ; the distance (under DEX_LIST_COLS)
	ld a, [wDexListingCursor]
.column
	sub DEX_LIST_COLS
	jr nc, .column
	add DEX_LIST_COLS ; the selected cell's column
	add c
	cp DEX_LIST_COLS
	jr c, .no ; the same row
	ld a, c
	jr .move_down

.up
	ld hl, wDexListingCursor
	ld a, [hl]
	sub DEX_LIST_COLS
	jr c, .up_scroll
	ld [hl], a
	jr .yes
.up_scroll
	ld a, [wDexListTopRow]
	and a
	jr z, .no
.scroll_up
	ld hl, wDexListTopRow
	dec [hl]
	xor a ; the new row is the first
	call DexList_Scroll
	jr .yes

.scroll_down
	ld hl, wDexListTopRow
	inc [hl]
	ld a, DEX_LIST_ROWS - 1
	call DexList_Scroll
.yes
	scf
	ret
.no
	and a
	ret

DexList_Scroll:
; wDexListTopRow has changed by one row. a = the visible row that is new (0 after scrolling
; up, the last after scrolling down).
	push af
	call DexList_SetOffset
	; the rows that stay: their tiles' new places
	xor a
.row
	pop bc
	push bc
	cp b
	jr z, .next
	push af
	ld b, FALSE
	call DexList_PrepareRow
	pop af
.next
	inc a
	cp DEX_LIST_ROWS
	jr nz, .row
	; the new row: its icons, tiles and colours
	pop af
	push af
	ld b, TRUE
	call DexList_PrepareRow
	pop af
	; fallthrough
DexList_CommitScroll:
; a = the new visible row, whose colours are in wDexListNewColors. Turn the ring of entries,
; give the new row its entry, put the first row's colours in the palettes and show the rows'
; tiles. It starts right after the frame's last colour change and has until the next frame's
; first row of icons; no colour change comes in between.
	ld d, a
.wait
	ldh a, [rLY]
	sub DEX_LIST_SAFE_LY
	cp SCREEN_HEIGHT_PX - DEX_LIST_SAFE_LY
	jr nc, .wait
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBandColors)
	ldh [rSVBK], a
	; down: the ring turns forward; up: backward
	ld a, d
	and a
	ld a, [wDexListRing]
	jr z, .back
	inc a
	jr .turned
.back
	add DEX_LIST_ROWS - 1
.turned
	cp DEX_LIST_ROWS
	jr c, .ring_ok
	sub DEX_LIST_ROWS
.ring_ok
	ld [wDexListRing], a
	push de
	call DexList_SetEntryLines
	pop de
	ld a, d
	call DexList_StoreRowColors.stored
	call DexList_FirstRowColorsToPalettes.stored
	call DexList_WriteFirstRowColors
	pop af
	ldh [rSVBK], a
	; fallthrough
DexList_PushGrid:
; the grid's tiles from the tilemap to the screen
	hlcoord DEX_LIST_X, DEX_LIST_Y
	lb bc, DEX_LIST_ROWS * DEX_LIST_PITCH - 1, DEX_LIST_COLS * DEX_LIST_PITCH - 1
	; fallthrough
DexList_PushRect:
; Copy b rows of c tiles from the tilemap at hl to the same place in the BG map, two tiles at
; a time while VRAM can be written. c is even.
	push hl
	ld de, $10000 - wTilemap
	add hl, de
	; hl = y * SCREEN_WIDTH + x
	ld de, -SCREEN_WIDTH
	ld a, -1
.divide
	inc a
	add hl, de
	jr c, .divide
	ld de, SCREEN_WIDTH
	add hl, de
	; a = y, l = x
	ld e, l
	ld l, a
	ld h, 0
rept 5
	add hl, hl
endr
	assert BG_MAP_WIDTH == 32
	ld d, HIGH(vBGMap0)
	add hl, de
	ld d, h
	ld e, l
	pop hl
	; hl = tilemap, de = BG map
	inc c
	srl c
.push_row
	push bc
	push hl
	push de
.pair
	di
.wait_vram
	ldh a, [rSTAT]
	and %10
	jr nz, .wait_vram
	ld a, [hli]
	ld [de], a
	inc e
	ld a, [hli]
	ld [de], a
	inc e
	ei
	dec c
	jr nz, .pair
	pop hl
	ld bc, BG_MAP_WIDTH
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .push_row
	ret

DexList_SelectedIndex:
; hl = the selected Pokemon's place in the list.
	ld hl, wDexListingScrollOffset
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wDexListingCursor]
	add l
	ld l, a
	ret nc
	inc h
	ret

DexList_IsPastEnd:
; Returns carry if list place hl is before the end of the list.
	ld a, [wDexListingEnd]
	ld e, a
	ld a, [wDexListingEnd + 1]
	ld d, a
	ld a, l
	sub e
	ld a, h
	sbc d
	ret

DexList_SetOffset:
; wDexListingScrollOffset = wDexListTopRow * DEX_LIST_COLS
	ld a, [wDexListTopRow]
	ld l, a
	ld h, 0
	ld d, h
	ld e, l
	add hl, hl
	add hl, hl
	add hl, de
	assert DEX_LIST_COLS == 5
	ld a, l
	ld [wDexListingScrollOffset], a
	ld a, h
	ld [wDexListingScrollOffset + 1], a
	ret

DexList_Normalize:
; The selected Pokemon (wDexListingScrollOffset + wDexListingCursor, as the entry screen
; leaves them) as a top row and a cell, with its row in the middle of the grid if it can be.
	call DexList_SelectedIndex
	; b = its row, a = its column
	ld b, -1
	ld de, -DEX_LIST_COLS
.row
	inc b
	add hl, de
	jr c, .row
	ld a, l
	add DEX_LIST_COLS
	ld c, a
	; the top row: one above the selected row, at most the highest there is
	push bc
	call DexList_MaxTopRow
	pop bc
	ld e, a
	ld a, b
	and a
	jr z, .got_top
	dec a
.got_top
	cp e
	jr c, .top_ok
	ld a, e
.top_ok
	ld [wDexListTopRow], a
	; the cell: (row - top row) * DEX_LIST_COLS + column
	ld e, a
	ld a, b
	sub e
	ld e, a
	add a
	add a
	add e
	add c
	ld [wDexListingCursor], a
	jr DexList_SetOffset

DexList_ToListForm:
; For the entry screen, which steps through the list as the old seven-row list did: the
; selected Pokemon as a scroll offset and a cursor from 0 to 6.
	call DexList_SelectedIndex
	push hl
	ld a, [wDexListingEnd]
	ld e, a
	ld a, [wDexListingEnd + 1]
	ld d, a
	; bc = the last offset: the end - 7, or 0
	ld a, e
	sub 7
	ld c, a
	ld a, d
	sbc 0
	ld b, a
	jr nc, .got_last
	ld bc, 0
.got_last
	; de = the index - 3, or 0
	ld a, l
	sub 3
	ld e, a
	ld a, h
	sbc 0
	ld d, a
	jr nc, .got_offset
	ld de, 0
.got_offset
	; at most the last offset
	ld a, c
	sub e
	ld a, b
	sbc d
	jr nc, .offset_ok
	ld d, b
	ld e, c
.offset_ok
	pop hl
	ld a, e
	ld [wDexListingScrollOffset], a
	ld a, d
	ld [wDexListingScrollOffset + 1], a
	ld a, l
	sub e
	ld [wDexListingCursor], a
	ret

DexList_CellSpecies:
; de = the species index at list place hl, or 0 past the end of the list.
	call DexList_IsPastEnd
	ld de, 0
	ret nc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokedexOrder)
	ldh [rSVBK], a
	add hl, hl
	ld de, wPokedexOrder
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	pop af
	ldh [rSVBK], a
	ret

DexList_PrepareRow:
; Visible row a: its cells' tiles in the tilemap. With b = TRUE, also load its icons and
; work out its colours (to wDexListNewColors).
	ld c, a
	push bc
	; hl = the row's first list place
	ld a, [wDexListTopRow]
	add c
	ld l, a
	ld h, 0
	ld d, h
	ld e, l
	add hl, hl
	add hl, hl
	add hl, de
	pop bc
	xor a
.cell
	push af
	push bc
	push hl
	call .Cell
	pop hl
	pop bc
	pop af
	inc hl
	inc a
	cp DEX_LIST_COLS
	jr nz, .cell
	ret

.Cell:
; column a of visible row c at list place hl; b = load
	ld [wDexListColumn], a
	ld a, b
	ld [wDexListLoad], a
	ld a, c
	ld [wDexListRow], a
	call DexList_CellSpecies
	ld a, d
	or e
	jr z, .blank
	push de
	call CheckSeenMonIndex
	pop de
	jr z, .unseen
	; seen: its icon's tiles, in the block of its row number
	ld a, [wDexListLoad]
	and a
	jr z, .place_icon
	push de
	call .IconTile
	; the address of tile a in vTiles4
	sub DEX_LIST_ICON_TILE
	ld l, a
	ld h, 0
rept 4
	add hl, hl
endr
	ld bc, vTiles4
	add hl, bc
	pop de
	push de
	call DexList_LoadIcon
	pop de
	; its colours: the species' own if caught, gray if only seen
	push de
	call CheckCaughtMonIndex
	pop hl
	jr z, .gray
	call DexList_SpeciesColors
	jr .got_colors
.gray
	ld bc, palred 21 + palgreen 21 + palblue 21
	ld de, palred 12 + palgreen 12 + palblue 12
.got_colors
	call .StoreColors
.place_icon
	call .IconTile
	lb bc, 1, 1
	jr .place

.unseen
	ld a, DEX_LIST_DOT_TILE
	lb bc, 1, 1
	jr .white
.blank
	ld a, DEX_LIST_BLANK_TILE
	lb bc, 0, 0
.white
	push af
	push bc
	ld a, [wDexListLoad]
	and a
	jr z, .no_colors
	ld bc, PALRGB_WHITE
	ld d, b
	ld e, c
	call .StoreColors
.no_colors
	pop bc
	pop af
.place
; the cell's four tiles: a, a + b, a + 2b, a + 3b... (b = 0 for one tile four times)
	push af
	push bc
	; hl = the cell in the tilemap
	ld a, [wDexListRow]
	ld c, a
	add a
	add c
	assert DEX_LIST_PITCH == 3
	add DEX_LIST_Y
	ld hl, wTilemap
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	ld a, [wDexListColumn]
	ld c, a
	add a
	add c
	add DEX_LIST_X
	ld c, a
	ld b, 0
	add hl, bc
	pop bc
	pop af
	ld [hli], a
	add b
	ld [hld], a
	add b
	ld de, SCREEN_WIDTH
	add hl, de
	ld [hli], a
	add b
	ld [hl], a
	ret

.IconTile:
; a = the first tile of this cell's icon: its row number's block, its column
	ld a, [wDexListRow]
	ld c, a
	ld a, [wDexListTopRow]
	add c
	and DEX_LIST_BLOCKS - 1
	assert DEX_LIST_BLOCKS == 4
	ld c, a
	add a
	add a
	add c
	assert DEX_LIST_COLS == 5
	ld c, a
	ld a, [wDexListColumn]
	add c
	add a
	add a
	assert DEX_LIST_ICON_TILES == 4
	add DEX_LIST_ICON_TILE
	ret

.StoreColors:
; colours bc and de to this column's place in wDexListNewColors
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBandColors)
	ldh [rSVBK], a
	ld a, [wDexListColumn]
	add a
	add a
	add LOW(wDexListNewColors)
	ld l, a
	ld h, HIGH(wDexListNewColors)
	ld a, c
	ld [hli], a
	ld a, b
	ld [hli], a
	ld a, e
	ld [hli], a
	ld [hl], d
	pop af
	ldh [rSVBK], a
	ret

DexList_SpeciesColors:
; bc, de = the two colours of species index hl's menu icon.
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, FollowerPalettes
	add hl, de
	push hl
	ld a, BANK(FollowerPalettes)
	call GetFarWord
	ld b, h
	ld c, l
	pop hl
	inc hl
	inc hl
	ld a, BANK(FollowerPalettes)
	call GetFarWord
	ld d, h
	ld e, l
	ret

DexList_LoadIcon:
; Load the menu icon of species index de (its first frame) into the four tiles at hl in
; VRAM bank 1.
	push hl
	call DexList_UnpackIcon
	pop hl
	jr DexList_TransferIcon

DexList_UnpackIcon:
; The menu icon of species index de (its first frame) to wDecompressScratch.
	ld h, d
	ld l, e
	farcall GetIconPointer
	; b:de = the icon, or a compressed follower sprite (bit 15 of de) that starts with it
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld h, d
	ld l, e
	ld a, b
	ld de, wDecompressScratch
	bit 7, h
	jr z, .plain
	res 7, h
	call FarDecompress
	jr .unpacked
.plain
	ld bc, DEX_LIST_ICON_TILES tiles
	call FarCopyBytes
.unpacked
	pop af
	ldh [rSVBK], a
	ret

DexList_TransferIcon:
; GDMA four tiles from wDecompressScratch to hl in VRAM bank 1, on a line away from the
; colour changes.
	ld de, wDecompressScratch
DexList_TransferTiles:
; ... from de, in wDecompressScratch
.wait_line
	ldh a, [rLY]
	cp DEX_LIST_SAFE_LY
	jr nc, .go
	cp DEX_LIST_SAFE_LY_TOP
	jr nc, .wait_line
.go
	di
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld a, BANK(vTiles4)
	ldh [rVBK], a
	ld a, d
	ldh [rHDMA1], a
	ld a, e
	ldh [rHDMA2], a
	ld a, h
	ldh [rHDMA3], a
	ld a, l
	ldh [rHDMA4], a
.wait_hblank_end
	ldh a, [rSTAT]
	and %11
	jr z, .wait_hblank_end
.wait_hblank
	ldh a, [rSTAT]
	and %11
	jr nz, .wait_hblank
	ld a, DEX_LIST_ICON_TILES - 1
	ldh [rHDMA5], a
	xor a
	ldh [rVBK], a
	pop af
	ldh [rSVBK], a
	ei
	ret

DexList_LoadCellGFX:
; the tiles of the cells without an icon
	ld a, BANK(vTiles4)
	ldh [rVBK], a
	ld hl, vTiles4 tile (DEX_LIST_DOT_TILE - DEX_LIST_ICON_TILE)
	ld de, DexListCellsGFX
	lb bc, BANK(DexListCellsGFX), DEX_LIST_CELL_TILES
	call Get2bpp ; GDMA (DexListCellsGFX is aligned), so VRAM bank 1 is safe
	; the scroll marker and the cursor's arrow, OBJ tiles
	ld hl, vTiles3 tile DEX_LIST_MARKER_TILE
	ld de, DexListCellsGFX tile DEX_LIST_CELL_TILES
	lb bc, BANK(DexListCellsGFX), 2
	assert DEX_LIST_CURSOR_TILE == DEX_LIST_MARKER_TILE + 1
	call Get2bpp
	xor a
	ldh [rVBK], a
	ret

DexList_EntryAddress:
; hl = the address of wBandColors entry a.
	ld hl, wBandColors
	and a
	ret z
	ld bc, DEX_LIST_ENTRY_LENGTH
.loop
	add hl, bc
	dec a
	jr nz, .loop
	ret

DexList_RowEntry:
; a = the entry that holds visible row a's colours: the one applied under the row above it
; (for the first row, under the last).
	ld c, a
	ld a, [wDexListRing]
	add c
	add DEX_LIST_ROWS - 1
.mod
	sub DEX_LIST_ROWS
	jr nc, .mod
	add DEX_LIST_ROWS
	ret

DexList_InitEntries:
; the three entries' fixed parts, for wDexListRing = 0
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBandColors)
	ldh [rSVBK], a
	ld hl, wBandColors
	ld b, DEX_LIST_ROWS
.entry
	ld a, LOW(rBGPI)
	ld [hli], a
	ld a, DEX_LIST_STEPS
	ld [hli], a
	ld de, DEX_LIST_STEPS * BAND_COLORS_STEP_LENGTH + 1
	add hl, de
	; the next entry's address
	ld a, l
	inc a
	ld [hli], a
	dec b
	jr nz, .entry
	dec hl
	ld [hl], LOW(wBandColors)
	call DexList_SetEntryLines
	pop af
	ldh [rSVBK], a
	ret

DexList_SetEntryLines:
; Each entry's "line of the next change", for the ring as it is turned: the entry at
; wDexListRing is applied on the first line; and that entry is the next to apply.
; BANK(wBandColors) is loaded.
	ld a, [wDexListRing]
	ld b, DEX_LIST_ROWS
	ld d, DEX_LIST_FIRST_LYC + DEX_LIST_BAND_LINES
.loop
	push af
	push bc
	push de
	call DexList_EntryAddress
	ld bc, DEX_LIST_ENTRY_LENGTH - BAND_COLORS_FOOTER_LENGTH
	add hl, bc
	pop de
	pop bc
	ld a, b
	dec a
	ld a, d
	jr nz, .not_last
	ld a, DEX_LIST_FIRST_LYC
.not_last
	ld [hl], a
	ld a, d
	add DEX_LIST_BAND_LINES
	ld d, a
	pop af
	inc a
	cp DEX_LIST_ROWS
	jr c, .next
	xor a
.next
	dec b
	jr nz, .loop
	; the next change is the first line's
	ld a, [wDexListRing]
	call DexList_EntryAddress
	ld a, l
	ld [wBandColorsNext], a
	ld a, DEX_LIST_FIRST_LYC
	ldh [rLYC], a
	ret

DexList_StoreRowColors:
; The colours in wDexListNewColors to visible row a's entry: a run for each column, and the
; last column's again to fill the last step.
	ld d, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBandColors)
	ldh [rSVBK], a
	ld a, d
	call .stored
	pop af
	ldh [rSVBK], a
	ret

.stored
; with BANK(wBandColors) loaded
	call DexList_RowEntry
	call DexList_EntryAddress
	inc hl
	inc hl
	assert BAND_COLORS_HEADER_LENGTH == 2
	ld de, wDexListNewColors
	ld b, 0
.run
	ld a, b
	cp DEX_LIST_COLS
	jr c, .column
	; the filler: the last column again
	ld a, DEX_LIST_COLS - 1
	ld de, wDexListNewColors + (DEX_LIST_COLS - 1) * 2 * PAL_COLOR_SIZE
.column
	add PAL_DEX_LIST_ICONS
	add a
	add a
	add a
	assert PALETTE_SIZE == 8
	add (1 << rBGPI_AUTO_INCREMENT) | PAL_COLOR_SIZE
	ld [hli], a
	ld c, 2 * PAL_COLOR_SIZE
.color
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .color
	inc b
	ld a, b
	cp DEX_LIST_STEPS * BAND_COLORS_RUNS
	jr nz, .run
	ret

DexList_FirstRowColorsToPalettes:
; The first visible row's colours into the icon palettes' buffers: they are the colours the
; frame starts with.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBandColors)
	ldh [rSVBK], a
	call .stored
	pop af
	ldh [rSVBK], a
	ret

.stored
	; wBandColors and the palette buffers are in the same section
	xor a
	call DexList_RowEntry
	call DexList_EntryAddress
	inc hl
	inc hl
	ld b, DEX_LIST_COLS
	ld de, wBGPals2 palette PAL_DEX_LIST_ICONS + PAL_COLOR_SIZE
.palette
	inc hl ; the palette index
	ld c, 2 * PAL_COLOR_SIZE
.color
	ld a, [hli]
	ld [de], a
	; the same place in wBGPals1
	push hl
	ld hl, wBGPals1 - wBGPals2
	add hl, de
	ld [hl], a
	pop hl
	inc de
	dec c
	jr nz, .color
rept PALETTE_SIZE - 2 * PAL_COLOR_SIZE
	inc de
endr
	dec b
	jr nz, .palette
	ret

DexList_WriteFirstRowColors:
; The first visible row's colours straight to the icon palettes, a palette at a time while
; the palettes can be written. BANK(wBandColors) is loaded.
	xor a
	call DexList_RowEntry
	call DexList_EntryAddress
	inc hl
	inc hl
	ld b, DEX_LIST_COLS
.palette
	di
.wait_draw
	ldh a, [rSTAT]
	and %11
	dec a
	jr z, .write ; VBlank
	cp %11 - 1
	jr nz, .wait_draw
.wait_hblank
	ldh a, [rSTAT]
	and %11
	jr nz, .wait_hblank
.write
	ld a, [hli]
	ldh [rBGPI], a
rept 2 * PAL_COLOR_SIZE
	ld a, [hli]
	ldh [rBGPD], a
endr
	ei
	dec b
	jr nz, .palette
	ret

DexList_DrawStatic:
; The parts of the screen that don't change, in the tilemap.
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, ' '
	rst ByteFill
	hlcoord 1, 0
	ld de, .Title
	rst PlaceString
	; the grid: blank tiles in the icons' palettes, with its lines, its edges and the red
	; beside it; a row of tiles at a time
	hlcoord 0, DEX_LIST_Y - 1
	ld bc, DEX_LIST_ROWS * DEX_LIST_PITCH * SCREEN_WIDTH
	ld a, DEX_LIST_BLANK_TILE
	rst ByteFill
	hlcoord 0, DEX_LIST_Y - 1
	ld de, .GridRows
	ld b, DEX_LIST_ROWS * DEX_LIST_PITCH
.grid_row
	push bc
	push de
	; de = the row's tiles in .GridRowTiles
	ld a, [de]
	add a
	add a
	add a
	assert GRID_ROW_TILES == 8
	add LOW(.GridRowTiles)
	ld e, a
	adc HIGH(.GridRowTiles)
	sub e
	ld d, a
	; the left bar and edge
rept 3
	ld a, [de]
	inc de
	ld [hli], a
endr
	; the row itself, then the lines between the columns
	ld a, [de]
	inc de
	push hl
	ld b, DEX_LIST_COLS * DEX_LIST_PITCH - 1
.fill
	ld [hli], a
	dec b
	jr nz, .fill
	pop hl
	inc hl
	inc hl
	ld a, [de]
	inc de
	ld b, DEX_LIST_COLS - 1
.separator
	ld [hli], a
	inc hl
	inc hl
	dec b
	jr nz, .separator
	; the right edge and bar
rept 3
	ld a, [de]
	inc de
	ld [hli], a
endr
	pop de
	inc de
	pop bc
	dec b
	jr nz, .grid_row
	hlcoord 0, SCREEN_HEIGHT - 1
	ld bc, SCREEN_WIDTH
	ld a, $32
	rst ByteFill
	; the left bar's highlight runs down to the bottom of the screen
	hlcoord 0, SCREEN_HEIGHT - 1
	ld [hl], DEX_LIST_RED_LEFT_TILE
	; the panel's highlights: along its top and down its left, beside the picture
	hlcoord 7, 1
	ld [hl], DEX_LIST_RED_TOP_LEFT_TILE
	inc hl
	ld bc, SCREEN_WIDTH - 8
	ld a, DEX_LIST_RED_TOP_TILE
	rst ByteFill
	hlcoord 7, 2
	ld de, SCREEN_WIDTH
	ld b, 6
.panel_left
	ld [hl], DEX_LIST_RED_LEFT_TILE
	add hl, de
	dec b
	jr nz, .panel_left
	hlcoord 1, SCREEN_HEIGHT - 1
	ld de, .Buttons
.button
	ld a, [de]
	inc de
	cp -1
	jr z, .buttons_done
	ld [hli], a
	jr .button
.buttons_done
	; the picture's tiles
	hlcoord 0, 1
	xor a
	ld b, 7
.pic_row
	ld c, 7
	push af
	push hl
.pic_col
	ld [hli], a
	add 7
	dec c
	jr nz, .pic_col
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	pop af
	inc a
	dec b
	jr nz, .pic_row
	; the counts
	hlcoord 8, 5
	ld de, .Seen
	rst PlaceString
	ld hl, wPokedexSeen
	ld bc, wEndPokedexSeen - wPokedexSeen
	decoord 13, 5
	call .Count
	hlcoord 8, 6
	ld de, .Own
	rst PlaceString
	ld hl, wPokedexCaught
	ld bc, wEndPokedexCaught - wPokedexCaught
	decoord 13, 6
	; fallthrough
.Count:
	push de
	call CountDexFlags
	ld a, c
	ld de, wPokedexDisplayNumber + 1
	ld [de], a
	dec de
	ld a, b
	ld [de], a
	pop hl
	lb bc, 2, 3
	jmp PrintNum

.GridRows:
; the kind of each row of tiles: the divider, then rows of icons with a line between them
	db 0
	db 1, 1, 2
	db 1, 1, 2
	db 1, 1

DEF GRID_ROW_TILES EQU 8
.GridRowTiles:
; the left bar's two tiles, the left edge, the row, between columns, the right edge, the
; right bar's two tiles
	db DEX_LIST_RED_LEFT_DIV_TILE, DEX_LIST_RED_DIV_TILE, DEX_LIST_LEFT_EDGE_DIV_TILE, DEX_LIST_DIVIDER_TILE, DEX_LIST_DIVIDER_V_TILE, DEX_LIST_RIGHT_EDGE_DIV_TILE, DEX_LIST_RED_DIV_TILE, DEX_LIST_RED_DIV_TILE
	db DEX_LIST_RED_LEFT_TILE, DEX_LIST_RED_TILE, DEX_LIST_LEFT_EDGE_TILE, DEX_LIST_BLANK_TILE, DEX_LIST_VLINE_TILE, DEX_LIST_RIGHT_EDGE_TILE, DEX_LIST_TRACK_TILE, DEX_LIST_RED_TILE
	db DEX_LIST_RED_LEFT_TILE, DEX_LIST_RED_TILE, DEX_LIST_LEFT_EDGE_TILE, DEX_LIST_HLINE_TILE, DEX_LIST_CROSS_TILE, DEX_LIST_RIGHT_EDGE_TILE, DEX_LIST_TRACK_TILE, DEX_LIST_RED_TILE

.Title:
	db "Pokédex@"
.Seen:
	db "Seen@"
.Own:
	db "Own@"
.Buttons:
	db $3b, $48, $49, $4a, $44, $45, $46, $47 ; SELECT > OPTION
	db $3c, $3b, $41, $42, $43, $4b, $4c, $4d, $4e, $3c, -1 ; START > SEARCH

DexList_DrawPanelText:
; The selected Pokemon's number and name, in the tilemap.
	hlcoord 8, 2
	ld bc, 12
	ld a, ' '
	rst ByteFill
	hlcoord 8, 3
	ld bc, 12
	ld a, ' '
	rst ByteFill
	call DexList_SelectedIndex
	call DexList_CellSpecies
	ld a, d
	or e
	ret z
	push de
	hlcoord 8, 2
	ld a, 'N'
	ld [hli], a
	ld a, 'o'
	ld [hli], a
	ld a, '.'
	ld [hli], a
	ld a, e
	ld [wPokedexDisplayNumber + 1], a
	ld a, d
	ld de, wPokedexDisplayNumber
	ld [de], a
	lb bc, PRINTNUM_LEADINGZEROS | 2, 3
	call PrintNum
	pop de
	push de
	call CheckSeenMonIndex
	pop de
	hlcoord 8, 3
	jr nz, .name
	ld de, .NotSeen
	jmp PlaceString
.name
	ld bc, wPokedexNameBuffer
	call DexList_GetName
	hlcoord 8, 3
	jmp PlaceString

.NotSeen:
	db "-----@"

DexList_GetName:
; The name of species index de to bc (MON_NAME_LENGTH bytes). Returns de = where it is.
	push bc
	; hl = index * 10 (the length of a name)
	ld h, d
	ld l, e
	add hl, hl
	add hl, hl
	add hl, de
	add hl, hl
	ld de, PokemonNames - (MON_NAME_LENGTH - 1)
	add hl, de
	ld a, BANK(PokemonNames)
	ld bc, MON_NAME_LENGTH - 1
	pop de
	push de
	call FarCopyBytes
	ld a, '@'
	ld [de], a
	pop de
	ret

DexList_BlankPic:
; The picture's palette all white, until the picture of the Pokemon the cursor rests on loads.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a
	ld hl, wBGPals2 palette PAL_DEX_LIST_PIC
	ld bc, 1 palettes
	ld a, $ff
	rst ByteFill
	pop af
	ldh [rSVBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

DexList_LoadPic:
; Load the selected Pokemon's picture (a question mark if it isn't seen) on lines away from
; the colour changes. wCurPartySpecies = the species, or -1.
	farcall Pokedex_GetSelectedMon
	ld a, [wTempSpecies]
	call CheckSeenMon
	jr z, .question_mark
	ld a, [wFirstUnownSeen]
	and a
	jr nz, .letter
	inc a ; seen with no letter on record: UNOWN_A
.letter
	ld [wUnownLetter], a
	ld a, [wTempSpecies]
	ld [wCurPartySpecies], a
	call GetBaseData
	ld de, vTiles2
	farjp GetMonFrontpicBelowLine

.question_mark
	ld a, -1
	ld [wCurPartySpecies], a
	ld a, BANK(sScratch)
	call OpenSRAM
	farcall LoadQuestionMarkPic
.wait
	ldh a, [rLY]
	sub DEX_LIST_SAFE_LY
	cp SCREEN_HEIGHT_PX - DEX_LIST_SAFE_LY
	jr nc, .wait
	ld hl, vTiles2
	ld de, sScratch
	ld c, 7 * 7
	ldh a, [hROMBank]
	ld b, a
	call Get2bpp
	jmp CloseSRAM

DexList_PlaceTypeIcons:
; The selected Pokemon's types as icon sprites, if it is seen.
	ld a, [wCurPartySpecies]
	inc a
	ret z
	ld a, [wBaseType1]
	farcall GetTypeIcon
	lb bc, 4, 8 * TILE_WIDTH
	lb de, 0, 0
	farcall PlaceTypeIconAtX
	ld a, [wBaseType2]
	ld hl, wBaseType1
	cp [hl]
	ret z
	farcall GetTypeIcon
	lb bc, 4, 12 * TILE_WIDTH + 2
	lb de, 1, 1
	farjp PlaceTypeIconAtX

DexList_PlaceCursor:
; A small arrow sprite over the selected cell's icon, pointing down at it.
	ld a, [wDexListingCursor]
	ld c, -1
.row
	inc c
	sub DEX_LIST_COLS
	jr nc, .row
	add DEX_LIST_COLS
	; a = column, c = row
	ld b, a
	add a
	add b
	add DEX_LIST_X
	add a
	add a
	add a
	add 8 + 4 ; over the middle of the icon
	ld e, a
	ld a, c
	add a
	add c
	add DEX_LIST_Y
	add a
	add a
	add a
	add 16 - TILE_WIDTH - 2 ; its tip two lines over the icon
	ld hl, wShadowOAMSprite00
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, DEX_LIST_CURSOR_TILE
	ld [hli], a
	ld a, VRAM_BANK_1 | 7 | Y_FLIP
	ld [hli], a
	; the scroll marker: down its track by the top row's share of the rows there are to scroll
	push hl
	call DexList_MaxTopRow
	ld c, a
	ld a, [wDexListTopRow]
	ld hl, 0
	and a
	jr z, .got_offset
	ld de, DEX_LIST_TRACK_RANGE
.multiply
	add hl, de
	dec a
	jr nz, .multiply
	; hl / c
	ld a, c
	cpl
	ld e, a
	ld d, $ff
	inc de ; -c
	ld a, -1
.divide
	inc a
	add hl, de
	jr c, .divide
	ld l, a
.got_offset
	ld a, l
	add 16 + DEX_LIST_Y * TILE_WIDTH
	pop hl
	ld [hli], a
	ld a, 8 + DEX_LIST_TRACK_X * TILE_WIDTH
	ld [hli], a
	ld a, DEX_LIST_MARKER_TILE
	ld [hli], a
	ld [hl], VRAM_BANK_1 | 7
	ret

DEF DEX_LIST_TRACK_RANGE EQU DEX_LIST_ROWS * DEX_LIST_PITCH * TILE_WIDTH - TILE_WIDTH - 6 ; the track's length less the marker's height

DexList_MaxTopRow:
; a = the highest top row: the last row there is, less the other rows on screen (0 at least).
	ld hl, wDexListingEnd
	ld a, [hli]
	ld h, [hl]
	ld l, a
	dec hl
	ld a, -1
	ld bc, -DEX_LIST_COLS
.row
	inc a
	add hl, bc
	jr c, .row
	sub DEX_LIST_ROWS - 1
	ret nc
	xor a
	ret


INCLUDE "engine/pokedex/field_guide.asm"


SECTION "Pokedex List Graphics", ROMX, ALIGN[4]

DexListCellsGFX:
INCBIN "gfx/pokedex/list_cells.2bpp"
