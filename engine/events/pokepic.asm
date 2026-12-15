; Trainer portrait (opendialog): a 5x4 crop of the 7x7 trainer pic (head and
; upper body) in the bottom-left corner, sitting on the text box. Pokemon get the
; same portrait from their front pic (MonPortrait: openmondialog). Its frame is
; a 1-pixel line drawn into the edge pixels of the pic itself, so it takes no
; extra tiles: the portrait ends at column 4, which keeps the player (columns
; 8-9) and anyone standing next to them visible. Which 5 columns to show is
; set per trainer class in data/trainers/portrait_columns.asm.
; Overworld sprites disappear wherever a window covers them.
DEF PORTRAIT_X EQU 0 ; portrait's top-left tile
DEF PORTRAIT_Y EQU 8
DEF PORTRAIT_COLS EQU 5 ; how many of the pic's 7 columns to show
DEF PORTRAIT_ROWS EQU 4 ; how many of the pic's 7 rows to show (from the top)
DEF MON_PORTRAIT_COLUMN EQU 1 ; a Pokemon portrait with nothing drawn: columns 1-5, from row 0

Pokepic::
	ld hl, PokepicMenuHeader
	call LoadMenuHeader
	call MenuBox
	call UpdateSprites
	call ApplyTilemap
	ld de, wBGPals1 palette PAL_BG_TEXT color 1
	farcall LoadPokemonPalette
	call UpdateTimePals
	xor a
	ldh [hBGMapMode], a
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	call GetBaseData

	ld a, 1
	ldh [rVBK], a                  ; select VRAM bank 1
	ld de, vTiles4                 ; was vTiles1
	predef GetMonFrontpic
	xor a
	ldh [rVBK], a

	ld a, [wMenuBorderTopCoord]
	inc a
	ld b, a
	ld a, [wMenuBorderLeftCoord]
	inc a
	ld c, a
	push bc                ; Coord2Tile clobbers bc, so save the coords
	call Coord2Tile
	ld a, $80
	ldh [hGraphicStartTile], a
	lb bc, 7, 7
	predef PlaceGraphic

	pop bc
	call Coord2Attr
	ld b, 7
.row
	push hl
	ld c, 7
.col
	ld a, [hl]
	or 1 << OAM_TILE_BANK
	ld [hli], a
	dec c
	jr nz, .col
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .row
	jmp CopyTilemapAtOnce

ClosePokepic::
	farcall CloseItemPopupOverHiddenPicture ; carry: the picture's window is already closed
	call nc, ExitMenu
	call GetMemSGBLayout
	call CopyTilemapAtOnce     ; attrs + tiles in one go
	call UpdateSprites
	farjp EnableDynPalUpdates

PokepicMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 6, 3, 14, 11
	dw NULL
	db 1 ; default option

Trainerpic::
	call OpenPortrait
	ld de, wBGPals1 palette PAL_BG_TEXT color 1
	farcall LoadTrainerPalette
	call UpdateTimePals
	xor a
	ldh [hBGMapMode], a

	call LoadFramedTrainerPortrait
	call GetPortraitFirstColumn
	call PortraitColumnTile
	jr PlacePortraitCrop

MonPortrait::
; Trainerpic for wCurPartySpecies: a 5x4-tile crop of its front pic, from any
; pixel row (as the Hall of Fame team screen crops: the pic is stored by columns
; of 56 pixel rows). MonPortraitCrop places it on what the pic has drawn (its
; head and upper body), unless MonPortraitCrops (data/pokemon/portrait_crops.asm)
; sets it for the species.
	call OpenPortrait
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld de, wBGPals1 palette PAL_BG_TEXT color 1
	farcall LoadPokemonPalette
	call UpdateTimePals
	xor a
	ldh [hBGMapMode], a
	; a crop set for it (wCurPartySpecies is in WRAM bank 1: read it first)
	call MonPortraitCropOverride
	push de
	; the pic, padded to 7x7 in SRAM; cropped and framed in wDecompressScratch;
	; then to vTiles4
	ldh a, [rSVBK]
	push af
	ld de, vTiles4
	farcall _PrepareFrontpic ; opens SRAM; rSVBK = BANK(wDecompressScratch)
	ld hl, sPaddedEnemyFrontPic
	ld de, wDecompressScratch
	ld bc, 7 * 7 * LEN_2BPP_TILE
	rst CopyBytes
	call CloseSRAM
	ld hl, sp + 2 ; the crop set for it (under rSVBK's push)
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld a, d
	cp -1
	call z, MonPortraitCrop ; none set: find it from the pic
	call MonPortraitMoveCrop
	xor a ; the crop now starts at the pic's first tile
	call DrawPortraitFrame
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles4
	ld de, wDecompressScratch
	ld c, PORTRAIT_COLS * 7
	ldh a, [hROMBank]
	ld b, a
	call Get2bpp
	xor a
	ldh [rVBK], a
	pop af
	ldh [rSVBK], a
	pop de
	xor a
	; fallthrough

PlacePortraitCrop:
; Place the crop starting at pic tile a. The pic's tiles are stored column by
; column (7 per column), starting at tile $80.
	add $80
	hlcoord PORTRAIT_X, PORTRAIT_Y
	ld de, SCREEN_WIDTH
	ld c, PORTRAIT_COLS
.column
	push af
	push hl
	ld b, PORTRAIT_ROWS
.row
	ld [hl], a
	inc a
	add hl, de
	dec b
	jr nz, .row
	pop hl
	inc hl
	pop af
	add 7 ; first tile of the next column
	dec c
	jr nz, .column

	; the pic's tiles are in VRAM bank 1 and use the text palette
	hlcoord PORTRAIT_X, PORTRAIT_Y, wAttrmap
	lb bc, PORTRAIT_ROWS, PORTRAIT_COLS
	ld a, PAL_BG_TEXT | 1 << OAM_TILE_BANK
	call FillBoxWithByte
	jmp CopyTilemapAtOnce

DEF PIC_COLUMN_BYTES EQU 7 * LEN_2BPP_TILE ; a padded pic's column: 56 pixel rows
DEF MON_PORTRAIT_MAX_TOP EQU 7 * TILE_WIDTH - PORTRAIT_ROWS * TILE_WIDTH ; 24: the rows still fit

MonPortraitCrop:
; For the 7x7 pic in wDecompressScratch: d = the crop's first column, e = its first
; pixel row. The row: the pic's blank pixel rows at the top (CountBlankPixelRows,
; at most MON_PORTRAIT_MAX_TOP). The columns: PORTRAIT_COLS of them centred on
; the columns with anything drawn (0-2). Pics come in 5x5, 6x6 and 7x7 at the
; bottom right of the box, and drawings can be smaller still.
	ld hl, wDecompressScratch
	ld b, MON_PORTRAIT_MAX_TOP
	call CountBlankPixelRows
	push af
	lb bc, 7, 0 ; b = the leftmost drawn column (7: none yet), c = the rightmost
	ld e, 0 ; the column
	ld hl, wDecompressScratch
.column
	push bc
	ld b, PIC_COLUMN_BYTES
	xor a
.column_bytes
	or [hl]
	inc hl
	dec b
	jr nz, .column_bytes
	pop bc
	and a
	jr z, .next_column
	ld a, e
	cp b
	jr nc, .not_left
	ld b, a
.not_left
	ld a, e
	cp c
	jr c, .next_column
	ld c, a
.next_column
	inc e
	ld a, e
	cp 7
	jr nz, .column
	pop af
	ld e, a ; the first pixel row
	ld a, b
	cp 7
	jr nz, .drawn
	lb de, MON_PORTRAIT_COLUMN, 0 ; nothing drawn
	ret

.drawn
	add c
	srl a ; the drawn columns' centre
	sub (PORTRAIT_COLS - 1) / 2
	jr nc, .not_before_0
	xor a
.not_before_0
	cp 7 - PORTRAIT_COLS + 1
	jr c, .got_column
	ld a, 7 - PORTRAIT_COLS
.got_column
	ld d, a
	ret

MonPortraitMoveCrop:
; Move the crop (first column d, first pixel row e) of the pic in wDecompressScratch
; to its start: column i's PORTRAIT_ROWS tiles from pixel row e go to the top of
; column i. Each copy goes to a lower address than it comes from, in order, so
; nothing is overwritten before it's copied.
	ld hl, wDecompressScratch
	ld a, d
	and a
	jr z, .got_column
	ld bc, PIC_COLUMN_BYTES
.skip_columns
	add hl, bc
	dec a
	jr nz, .skip_columns
.got_column
	ld a, e
	add a ; 2 bytes per pixel row
	ld c, a
	ld b, 0
	add hl, bc ; the crop's first byte
	ld de, wDecompressScratch
	ld a, PORTRAIT_COLS
.move_column
	push af
	push hl
	push de
	ld bc, PORTRAIT_ROWS * LEN_2BPP_TILE
	rst CopyBytes
	pop hl
	ld bc, PIC_COLUMN_BYTES
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	add hl, bc
	pop af
	dec a
	jr nz, .move_column
	ret

CountBlankPixelRows::
; a = how many pixel rows at the top of the padded 7x7 pic at hl (stored by
; columns of 56 pixel rows) have nothing drawn, at most b. Used by the Pokemon
; portraits and the Hall of Fame team screen.
	ld c, 0
.check_pixel_row
	ld a, c
	cp b
	ret z
	push hl
	push bc
	ld c, 7 ; columns
.check_column
	ld a, [hli]
	or [hl]
	jr nz, .found_pixels
	ld de, PIC_COLUMN_BYTES - 1 ; the same pixel row in the next column
	add hl, de
	dec c
	jr nz, .check_column
	pop bc
	pop hl
	inc hl ; the next pixel row
	inc hl
	inc c
	jr .check_pixel_row

.found_pixels
	pop bc
	pop hl
	ld a, c
	ret

MonPortraitCropOverride:
; d = the crop's first column and e its first pixel row as set for wCurPartySpecies
; in MonPortraitCrops, or d = -1
	ld a, [wCurPartySpecies]
	call GetPokemonIndexFromID
	ld d, h
	ld e, l
	ld hl, MonPortraitCrops
.loop
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	and c
	inc a
	jr z, .none ; -1: the end
	ld a, c
	cp e
	jr nz, .next
	ld a, b
	cp d
	jr z, .found
.next
	inc hl
	inc hl
	jr .loop

.found
	ld a, [hli]
	ld d, a ; the column
	ld e, [hl] ; the pixel row
	ret

.none
	ld d, -1
	ret

OpenPortrait:
; the portrait's window, blank while the pic loads
	ld hl, TrainerpicMenuHeader
	call LoadMenuHeader
	xor a
	ldh [hBGMapMode], a
	hlcoord PORTRAIT_X, PORTRAIT_Y
	lb bc, PORTRAIT_ROWS, PORTRAIT_COLS
	call ClearBox
	hlcoord PORTRAIT_X, PORTRAIT_Y, wAttrmap
	lb bc, PORTRAIT_ROWS, PORTRAIT_COLS
	ld a, PAL_BG_TEXT
	call FillBoxWithByte
	call UpdateSprites ; hides any NPC now covered by the portrait
	jmp ApplyTilemap

PortraitColumnTile:
; a = column a's first tile (* 7)
	ld b, a
	add a
	add a
	add a
	sub b
	ret

GetPortraitFirstColumn:
; a = first of the pic's columns to show, from TrainerPortraitColumns
	ld a, [wTrainerClass]
	dec a
	ld e, a
	ld d, 0
	ld hl, TrainerPortraitColumns
	add hl, de
	ld a, [hl]
	ret

LoadFramedTrainerPortrait:
; Like GetTrainerPicNoWait, but draws a 1-pixel frame around the crop
; before copying the pic to VRAM bank 1 (vTiles4).
	ld a, [wTrainerClass]
	and a
	ret z
	cp NUM_TRAINER_CLASSES + 1
	ret nc
	call GetPortraitFirstColumn ; (wTrainerClass is in WRAM bank 1, so read it first)
	push af
	ld a, [wTrainerClass]
	dec a
	ld hl, TrainerPicPointers
	ld bc, 3
	rst AddNTimes
	ldh a, [rSVBK]
	ld c, a
	pop af
	push bc ; c = old WRAM bank
	push af ; first column
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld a, BANK(TrainerPicPointers)
	call GetFarByte
	push af
	inc hl
	ld a, BANK(TrainerPicPointers)
	call GetFarWord
	pop af
	ld de, wDecompressScratch
	call FarDecompress

	pop af ; first column
	call PortraitColumnTile
	call DrawPortraitFrame

	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles4
	ld de, wDecompressScratch
	ld c, 7 * 7
	ldh a, [hROMBank]
	ld b, a
	call Get2bpp
	xor a
	ldh [rVBK], a
	pop bc
	ld a, c
	ldh [rSVBK], a
	ret

DrawPortraitFrame:
; Draw a 1-pixel black line around the crop's edge pixels in wDecompressScratch.
; a = the crop's first (top-left) tile
	push af

; Top and bottom edges: the first/last pixel row of the top/bottom tiles.
	ld c, PORTRAIT_COLS
.top_bottom
	push af
	push bc
	call .GetTile ; top tile of this column
	ld a, $ff
	ld [hli], a
	ld [hl], a
	pop bc
	pop af
	push af
	push bc
	add PORTRAIT_ROWS - 1
	call .GetTile ; bottom tile of the crop in this column
	ld de, LEN_2BPP_TILE - 2
	add hl, de
	ld a, $ff
	ld [hli], a
	ld [hl], a
	pop bc
	pop af
	add 7 ; next column
	dec c
	jr nz, .top_bottom

; Left and right edges: the leftmost/rightmost pixel of every row.
	pop af
	push af
	ld d, %10000000
	call .Side
	pop af
	add (PORTRAIT_COLS - 1) * 7
	ld d, %00000001
	; fallthrough
.Side:
; OR d into every byte of the PORTRAIT_ROWS tiles starting at tile a
	push de
	call .GetTile
	pop de
	ld c, PORTRAIT_ROWS * LEN_2BPP_TILE
.side_loop
	ld a, [hl]
	or d
	ld [hli], a
	dec c
	jr nz, .side_loop
	ret

.GetTile:
; hl = wDecompressScratch + a * LEN_2BPP_TILE
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, wDecompressScratch
	add hl, de
	ret

TrainerpicMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords PORTRAIT_X, PORTRAIT_Y, PORTRAIT_X + PORTRAIT_COLS - 1, PORTRAIT_Y + PORTRAIT_ROWS - 1
	dw NULL
	db 1 ; default option

INCLUDE "data/trainers/portrait_columns.asm"
INCLUDE "data/pokemon/portrait_crops.asm"
