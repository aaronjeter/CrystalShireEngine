; Item pictures: a 24x24 picture for each item (data/items/picture_files.asm) and two colours
; per item (data/items/pictures.asm).

DEF ITEM_PICTURE_TILES        EQU 3 * 3
DEF ITEM_PICTURE_ENTRY_LENGTH EQU 1 + PAL_COLOR_SIZE * 2
DEF NUM_ITEM_PICTURE_TYPES    EQU 20 ; the types without the unused gap, then one for "none"

; the Pack's picture: tiles in VRAM bank 1, its own BG palette
DEF PACK_PICTURE_FRAME_TILES EQU 5
DEF PACK_PICTURE_TILE        EQU $80 ; vTiles4 tile 0
DEF PACK_PICTURE_FRAME_TILE  EQU PACK_PICTURE_TILE + ITEM_PICTURE_TILES
DEF PAL_PACK_ITEM_PICTURE    EQU 6
DEF PACK_PICTURE_X           EQU 1
DEF PACK_PICTURE_Y           EQU 8

MACRO item_picture_file
; picture name, an INCBIN of the picture's compressed 2bpp
	const ITEMPIC_\1
	dba ItemPicture_\1
	PUSHS
SECTION "Item Picture \1", ROMX
ItemPicture_\1:
	\2
	POPS
ENDM

MACRO item_picture
; picture name, light colour (red, green, blue), dark colour (red, green, blue)
	db ITEMPIC_\1
	RGB \2, \3, \4
	RGB \5, \6, \7
ENDM

GetItemPictureEntry:
; The picture of item a (an item ID) in a, and hl pointing to its two colours.
	call GetItemIndexFromID
	ld a, h
	cp HIGH(FIRST_TMHM_ITEM)
	jr nc, .tmhm
	ld b, h
	ld c, l
	ld a, BANK(ItemPictures)
	ld hl, ItemPictures
	call LoadIndirectPointer
	jr z, NoItemPicture
	ld a, [hli]
	ret

.tmhm
	jr nz, NoItemPicture
	ld a, l
	sub LOW(FIRST_TMHM_ITEM) - 1
	cp NUM_TMS + NUM_HMS + 1
	jr nc, NoItemPicture
	ld [wTempTMHM], a
	predef GetTMHMMove
	ld a, [wTempTMHM]
	; fallthrough
GetMovePictureEntry:
; The TM/HM picture in a, and hl pointing to the two colours of move a's type.
	ld l, a
	ld a, MOVE_TYPE
	call GetMoveAttribute
	and TYPE_MASK
	cp UNUSED_TYPES
	jr c, .got_type
	sub UNUSED_TYPES_END - UNUSED_TYPES
	cp UNUSED_TYPES
	jr nc, .got_type
	ld a, NUM_ITEM_PICTURE_TYPES - 1
.got_type
	cp NUM_ITEM_PICTURE_TYPES
	jr c, .ok
	ld a, NUM_ITEM_PICTURE_TYPES - 1
.ok
	add a
	add a
	ld l, a
	ld h, 0
	ld de, ItemPictureTypeColors
	add hl, de
	ld a, ITEMPIC_TM_HM
	ret

NoItemPicture:
	ld hl, .Colors
	xor a ; ITEMPIC_NO_ITEM
	ret

.Colors:
	RGB 24, 24, 24
	RGB 16, 16, 16

DecompressItemPicture:
; Decompress picture a to wDecompressScratch.
	ld l, a
	ld h, 0
	ld d, h
	ld e, l
	add hl, hl
	add hl, de
	ld de, ItemPictureFiles
	add hl, de
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld a, b
	ld de, wDecompressScratch
	call FarDecompress
	pop af
	ldh [rSVBK], a
	ret

PackUpdateItemDescription::
	farcall UpdateItemDescription
	jr ShowPackItemPicture

PackUpdateKeyItemDescription::
	farcall UpdateKeyItemDescription
	jr ShowPackItemPicture

PackUpdateItemBallDescription::
	farcall UpdateItemBallDescription
	; fallthrough
ShowPackItemPicture:
; The Pack shows the picture of item [wCurSpecies], or none on Cancel.
	ld a, [wMenuSelection]
	inc a
	jr z, .none
	ld a, [wCurSpecies]
	call GetItemPictureEntry
	jr ShowPackPicture

.none
	call NoItemPicture
	jr ShowPackPicture

ShowPackTMHMPicture::
; The Pack shows the picture of TM/HM number [wCurItem], or none on Cancel (-1).
; Returns carry unless it is Cancel.
	ld a, [wCurItem]
	cp NUM_TMS + NUM_HMS + 1
	jr nc, .none
	ld [wTempTMHM], a
	predef GetTMHMMove
	ld a, [wTempTMHM]
	call GetMovePictureEntry
	jr .show

.none
	call NoItemPicture
.show
	call ShowPackPicture
	ld a, [wCurItem]
	cp -1
	ret

ShowPackPicture:
; The Pack shows picture a in the two colours at hl.
	push hl
	call DecompressItemPicture
	pop hl
	call .SetColors
	push hl
	call PlacePackPictureBox
	pop hl
	; fallthrough
.CopyToVRAM:
; Copy the picture and its frame to VRAM bank 1 and the two colours at hl to the BG palette,
; while the LCD is drawing lines away from the picture so it never shows half-changed.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	push hl
	ld hl, PackPictureFrameGFX
	ld de, wDecompressScratch tile ITEM_PICTURE_TILES
	ld bc, PACK_PICTURE_FRAME_TILES tiles
	call CopyBytes
	pop hl
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	jr z, .lcd_off
.wait_line
	ldh a, [rLY]
	cp (PACK_PICTURE_Y - 2) * TILE_WIDTH
	jr c, .go
	cp (PACK_PICTURE_Y + 4) * TILE_WIDTH
	jr c, .wait_line
	cp SCREEN_HEIGHT_PX - 8
	jr nc, .wait_line
.go
	di
	call .WaitHBlank
	call .WriteColors
	ld a, BANK(vTiles4)
	ldh [rVBK], a
	call .SetHDMA
	ld c, ITEM_PICTURE_TILES + PACK_PICTURE_FRAME_TILES - 1
.loop
	ld a, c
	cp 4
	ld d, c
	jr c, .got_count
	ld d, 3
.got_count
	call .WaitHBlank
	ld a, d
	ldh [rHDMA5], a
	ld a, c
	sub 4
	ld c, a
	jr nc, .loop
	xor a
	ldh [rVBK], a
	ei
	jr .done

.lcd_off
	call .WriteColors
	ld a, BANK(vTiles4)
	ldh [rVBK], a
	call .SetHDMA
	ld a, ITEM_PICTURE_TILES + PACK_PICTURE_FRAME_TILES - 1
	ldh [rHDMA5], a
	xor a
	ldh [rVBK], a
.done
	pop af
	ldh [rSVBK], a
	ret

.SetHDMA:
	ld a, HIGH(wDecompressScratch)
	ldh [rHDMA1], a
	ld a, LOW(wDecompressScratch)
	ldh [rHDMA2], a
	ld a, HIGH(vTiles4)
	ldh [rHDMA3], a
	ld a, LOW(vTiles4)
	ldh [rHDMA4], a
	ret

.WaitHBlank:
; Wait for the start of the next HBlank.
	ldh a, [rSTAT]
	and %11
	jr z, .WaitHBlank
.wait_hblank
	ldh a, [rSTAT]
	and %11
	jr nz, .wait_hblank
	ret

.WriteColors:
; the palette's two middle colours, from hl
	ld a, (1 << rBGPI_AUTO_INCREMENT) | (PAL_PACK_ITEM_PICTURE * PALETTE_SIZE + PAL_COLOR_SIZE)
	ldh [rBGPI], a
	ld b, PAL_COLOR_SIZE * 2
.color_loop
	ld a, [hli]
	ldh [rBGPD], a
	dec b
	jr nz, .color_loop
	ret

.SetColors:
; The picture's palette in the palette buffers: white, the two colours at hl, black.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld de, wBGPals1 palette PAL_PACK_ITEM_PICTURE
	call .SetPalette
	ld de, wBGPals2 palette PAL_PACK_ITEM_PICTURE
	call .SetPalette
	pop af
	ldh [rSVBK], a
	ret

.SetPalette:
	push hl
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	inc de
	ld c, PAL_COLOR_SIZE * 2
.palette_loop
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .palette_loop
	xor a
	ld [de], a
	inc de
	ld [de], a
	pop hl
	ret

PlacePackPictureBox:
; The picture's tiles and the frame around them, under the bag.
	hlcoord PACK_PICTURE_X - 1, PACK_PICTURE_Y
	ld a, PACK_PICTURE_TILE
	ld b, 3
.row
	ld [hl], PACK_PICTURE_FRAME_TILE ; left edge
	inc hl
rept 3
	ld [hli], a
	inc a
endr
	ld [hl], PACK_PICTURE_FRAME_TILE + 1 ; right edge
	ld de, SCREEN_WIDTH - 4
	add hl, de
	dec b
	jr nz, .row
	ld a, PACK_PICTURE_FRAME_TILE + 2 ; bottom left corner
	ld [hli], a
	inc a ; bottom edge
rept 3
	ld [hli], a
endr
	inc a ; bottom right corner
	ld [hl], a
	ret

PackItemPictureAttrs::
; The attributes of the Pack's picture box: VRAM bank 1 tiles, the picture in its own palette.
	hlcoord PACK_PICTURE_X - 1, PACK_PICTURE_Y, wAttrmap
	lb bc, 4, 5
	ld a, VRAM_BANK_1
	call .Fill
	hlcoord PACK_PICTURE_X, PACK_PICTURE_Y, wAttrmap
	lb bc, 3, 3
	ld a, VRAM_BANK_1 | PAL_PACK_ITEM_PICTURE
.Fill:
	ld de, SCREEN_WIDTH
.fill_row
	push hl
	push bc
.fill_col
	ld [hli], a
	dec c
	jr nz, .fill_col
	pop bc
	pop hl
	add hl, de
	dec b
	jr nz, .fill_row
	ret

PackPictureFrameGFX:
INCBIN "gfx/pack/item_picture_frame.2bpp"

	const_def
INCLUDE "data/items/picture_files.asm"

INCLUDE "data/items/pictures.asm"
