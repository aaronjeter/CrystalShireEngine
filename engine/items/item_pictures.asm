; Item pictures: a 24x24 picture for each item (data/items/picture_files.asm) and two colours
; per item (data/items/pictures.asm).

DEF ITEM_PICTURE_TILES        EQU 3 * 3
DEF ITEM_PICTURE_ENTRY_LENGTH EQU 1 + PAL_COLOR_SIZE * 2
DEF NUM_ITEM_PICTURE_TYPES    EQU 20 ; the types without the unused gap, then one for "none"

; the Pack's picture: tiles in VRAM bank 1, its own BG palette
DEF PACK_PICTURE_FRAME_TILES EQU 9 ; the Pack uses the first 5
DEF PACK_PICTURE_TILE        EQU $80 ; vTiles4 tile 0
DEF PACK_PICTURE_FRAME_TILE  EQU PACK_PICTURE_TILE + ITEM_PICTURE_TILES
DEF PAL_PACK_ITEM_PICTURE    EQU 6
DEF PACK_PICTURE_X           EQU 1
DEF PACK_PICTURE_Y           EQU 8

; the shops' buy screen: a panel left of the item list
DEF SHOP_BAR_WIDTH     EQU 5
DEF SHOP_PICTURE_X     EQU 1
DEF SHOP_PICTURE_Y     EQU 3
DEF SHOP_OWNED_Y       EQU 8
DEF PAL_SHOP_TOP_BAR   EQU 4
DEF PAL_SHOP_SIDE_BAR  EQU 5

; the box shown over the map when an item is found or received
DEF ITEM_POPUP_X EQU 15
DEF ITEM_POPUP_Y EQU 7

; wItemPopupHiddenPicture
	const_def
	const HIDDEN_PICTURE_NONE
	const HIDDEN_PICTURE_TRAINER ; a trainer portrait (wTrainerClass)
	const HIDDEN_PICTURE_MON     ; a Pokemon picture (wCurPartySpecies)

; the top-left tile of the Pokemon picture in its box
DEF POKEPIC_X EQU 7
DEF POKEPIC_Y EQU 4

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

ShowItemPictureAt::
; Load the picture of item a (an item ID) into the picture tiles, with its two colours in BG
; palette c. b = the tile row the picture's top is shown at.
	push bc
	call GetItemPictureEntry
	pop bc
	jr ShowItemPicture

StatsScreenItemPicture::
; The stats screen: the picture of item a in VRAM bank 0 at hl (3x3 tiles) and its two
; colours as colours 1-2 of BG palette c in wBGPals1 (the page's palettes are applied
; after).
	push hl
	push bc
	call GetItemPictureEntry
.got_entry
	push hl
	call DecompressItemPicture
	pop hl
	pop bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, c
	add a
	add a
	add a ; 1 palette
	add LOW(wBGPals1 + PAL_COLOR_SIZE)
	ld e, a
	adc HIGH(wBGPals1 + PAL_COLOR_SIZE)
	sub e
	ld d, a
	ld bc, PAL_COLOR_SIZE * 2
	rst CopyBytes
	pop af
	pop hl
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld de, wDecompressScratch
	lb bc, BANK(@), ITEM_PICTURE_TILES ; (the source is in WRAM)
	call Get2bppViaHDMA
	pop af
	ldh [rSVBK], a
	ret

InitPackPictureBox::
; The Pack's picture box with no picture in it, for a Pack screen that is being drawn: the
; box's cells already have their attributes when the screen first shows.
	call NoItemPicture
	; fallthrough
ShowPackPicture:
; The Pack shows picture a in the two colours at hl.
	push af
	push hl
	call PlacePackPictureBox
	pop hl
	pop af
	lb bc, PACK_PICTURE_Y, PAL_PACK_ITEM_PICTURE
	; fallthrough
ShowItemPicture:
; Show picture a in the two colours at hl, in BG palette c, in the picture tiles placed with
; their top at tile row b.
	push bc
	push hl
	call DecompressItemPicture
	pop hl
	pop bc
	call .SetColors
	; fallthrough
.CopyToVRAM:
; Copy the picture and the Pack's frame to VRAM bank 1 and the two colours at hl to the BG
; palette, while the LCD is drawing lines away from the picture so it never shows half-changed.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	push bc
	push hl
	ld hl, PackPictureFrameGFX
	ld de, wDecompressScratch tile ITEM_PICTURE_TILES
	ld bc, PACK_PICTURE_FRAME_TILES tiles
	call CopyBytes
	pop hl
	pop bc
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	jr z, .lcd_off
	ld a, b
	add a
	add a
	add a
	ld d, a ; the picture's first line
.wait_line
; go ahead more than 2 rows above the picture, or 5 rows or more below its top (the picture
; and the Pack's frame), but not in the last lines before VBlank
	ldh a, [rLY]
	cp SCREEN_HEIGHT_PX - 8
	jr nc, .wait_line
	ld e, a
	add 2 * TILE_WIDTH
	cp d
	jr c, .go
	ld a, e
	sub 5 * TILE_WIDTH
	jr c, .wait_line
	cp d
	jr c, .wait_line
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
	ld a, c
	add a
	add a
	add a
	assert PALETTE_SIZE == 8
	add (1 << rBGPI_AUTO_INCREMENT) | PAL_COLOR_SIZE
	ldh [rBGPI], a
	ld b, PAL_COLOR_SIZE * 2
.color_loop
	ld a, [hli]
	ldh [rBGPD], a
	dec b
	jr nz, .color_loop
	ret

.SetColors:
; BG palette c in the palette buffers: white, the two colours at hl, black.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	push bc
	ld de, wBGPals1
	call .SetPalette
	ld de, wBGPals2
	call .SetPalette
	pop bc
	pop af
	ldh [rSVBK], a
	ret

.SetPalette:
; de = the palette buffer
	push hl
	ld a, c
	add a
	add a
	add a
	add e
	ld e, a
	adc d
	sub e
	ld d, a
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	inc de
	ld b, PAL_COLOR_SIZE * 2
.palette_loop
	ld a, [hli]
	ld [de], a
	inc de
	dec b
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

ShopUpdateItemDescription::
; A shop's buy screen: the description, the picture and how many are owned of the item under
; the cursor.
	farcall UpdateItemDescription
	call ShopShowOwned
	ld a, [wMenuSelection] ; the item (a TM's description leaves its move in wCurSpecies)
	cp -1
	jr z, .none
	call GetItemPictureEntry
	jr .show

.none
	call NoItemPicture
.show
	lb bc, SHOP_PICTURE_Y, PAL_PACK_ITEM_PICTURE
	jmp ShowItemPicture

ShopShowOwned:
; "x N" under "Owned": how many of item [wMenuSelection] are in the Pack (1 or 0 for a TM or HM).
	hlcoord 0, SHOP_OWNED_Y + 1
	ld bc, SHOP_BAR_WIDTH
	ld a, ' '
	rst ByteFill
	ld a, [wMenuSelection]
	inc a
	ret z
	ld a, [wCurItem]
	push af
	ld a, [wMenuSelection]
	ld [wCurItem], a
	call .Count
	pop af
	ld [wCurItem], a
	ld hl, wStringBuffer3 ; the count, for printing
	ld a, d
	ld [hli], a
	ld [hl], e
	hlcoord 1, SHOP_OWNED_Y + 1
	ld [hl], '×'
	inc hl
	ld de, wStringBuffer3
	lb bc, 2, 3
	jmp PrintNum

.Count:
; de = the count, 999 at most
	farcall GetBagListForItem
	jr nc, .list
	ld hl, wNumItems
	farcall _CheckItem
	ld de, 0
	ret nc
	inc e
	ret

.list
	push hl
	ld a, [wCurItem]
	call GetItemIndexFromID
	ld c, l
	pop hl
	inc hl
	ld de, 0
.loop
	ld a, [hli]
	cp -1
	jr z, .done
	cp c
	ld a, [hli]
	jr nz, .loop
	add e
	ld e, a
	jr nc, .loop
	inc d
	jr .loop

.done
	ld a, d
	cp HIGH(999)
	ret c
	jr nz, .cap
	ld a, e
	cp LOW(999)
	ret c
.cap
	ld de, 999
	ret

ShopDrawPanel::
; A Mart's buy screen: the side bar, and the player's money in the top bar.
	call ShopDrawSideBar
	hlcoord 1, 0
	ld de, .MoneyString
	rst PlaceString
	hlcoord 13, 0
	ld de, wMoney
	lb bc, PRINTNUM_MONEY | 3, 6
	jmp PrintNum

.MoneyString:
	db "Money@"

ShopDrawPanelBP::
; A BP shop's buy screen: the side bar, and wBPShopBalance in the top bar.
	call ShopDrawSideBar
	hlcoord 1, 0
	ld de, .BPString
	rst PlaceString
	hlcoord 15, 0
	ld de, wBPShopBalance
	lb bc, 2, 4
	jmp PrintNum

.BPString:
	db "BP@"

ShopDrawSideBar:
; The buy screen around the item list: a top bar in inverted colours, and a patterned bar on
; the left like the Pack's with the framed picture and "Owned".
	hlcoord 0, 1
	lb bc, TEXTBOX_Y - 1, SHOP_BAR_WIDTH
	ld a, PACK_PICTURE_FRAME_TILE + 5 ; the pattern
	call PackItemPictureAttrs.Fill
	hlcoord SHOP_PICTURE_X - 1, SHOP_PICTURE_Y - 1
	ld a, PACK_PICTURE_FRAME_TILE + 6 ; top left corner
	ld [hli], a
	inc a ; top edge
rept 3
	ld [hli], a
endr
	inc a ; top right corner
	ld [hl], a
	ld de, SCREEN_WIDTH - 4
	add hl, de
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
	hlcoord 0, SHOP_OWNED_Y
	lb bc, 2, SHOP_BAR_WIDTH
	ld a, ' '
	call PackItemPictureAttrs.Fill
	hlcoord 0, SHOP_OWNED_Y
	ld de, .OwnedString
	rst PlaceString
; the attributes, colours and tiles, the first time
	hlcoord 0, 0, wAttrmap
	ld a, [hl]
	cp PAL_SHOP_TOP_BAR
	ret z
	ld bc, SCREEN_WIDTH
	ld a, PAL_SHOP_TOP_BAR
	rst ByteFill
	hlcoord 0, 1, wAttrmap
	lb bc, TEXTBOX_Y - 1, SHOP_BAR_WIDTH
	ld a, VRAM_BANK_1 | PAL_SHOP_SIDE_BAR
	call PackItemPictureAttrs.Fill
	hlcoord SHOP_PICTURE_X, SHOP_PICTURE_Y, wAttrmap
	lb bc, 3, 3
	ld a, VRAM_BANK_1 | PAL_PACK_ITEM_PICTURE
	call PackItemPictureAttrs.Fill
	hlcoord 0, SHOP_OWNED_Y, wAttrmap
	lb bc, 2, SHOP_BAR_WIDTH
	ld a, PAL_BG_TEXT
	call PackItemPictureAttrs.Fill
	call .SetColors
	call NoItemPicture
	lb bc, SHOP_PICTURE_Y, PAL_PACK_ITEM_PICTURE
	call ShowItemPicture ; the frame's tiles, and no picture yet
	ldh a, [hBGMapMode]
	push af
	call WaitBGMap2
	pop af
	ldh [hBGMapMode], a
	ret

.SetColors:
; the top bar: text in white on black; the side bar: the Pack's colours
	ld hl, .MaleColors
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .got_colors
	ld hl, .FemaleColors
.got_colors
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	push hl
	ld de, wBGPals1 palette PAL_SHOP_SIDE_BAR
	ld bc, 1 palettes
	call CopyBytes
	pop hl
	ld de, wBGPals2 palette PAL_SHOP_SIDE_BAR
	ld bc, 1 palettes
	call CopyBytes
	ld hl, .TopBarColors
	ld de, wBGPals1 palette PAL_SHOP_TOP_BAR
	ld bc, 1 palettes
	call CopyBytes
	ld hl, .TopBarColors
	ld de, wBGPals2 palette PAL_SHOP_TOP_BAR
	ld bc, 1 palettes
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.OwnedString:
	db "Owned@"

.MaleColors:
	RGB 31, 31, 31
	RGB 15, 15, 31
	RGB 00, 00, 31
	RGB 00, 00, 00

.FemaleColors:
	RGB 31, 31, 31
	RGB 31, 14, 31
	RGB 31, 07, 31
	RGB 00, 00, 00

.TopBarColors:
	RGB 00, 00, 00
	RGB 10, 10, 10
	RGB 21, 21, 21
	RGB 31, 31, 31

ShowItemPicturePopup::
; A box above the right end of the text box with the picture of item [wCurItem], until
; HideItemPicturePopup. Nothing for an item without a picture. The picture uses the text
; palette, whose two middle colours the font and the frames don't use.
	call IsItemPicturePopupShown
	ret z
	ld a, [wCurItem]
	call GetItemPictureEntry
	and a ; ITEMPIC_NO_ITEM
	ret z
	push af
	push hl
	call HideDialogPicture
	pop hl
	pop af
	lb bc, ITEM_POPUP_Y + 1, PAL_BG_TEXT
	call ShowItemPicture
	ld hl, .MenuHeader
	call LoadMenuHeader
	call MenuBox
	hlcoord ITEM_POPUP_X + 1, ITEM_POPUP_Y + 1
	ld a, PACK_PICTURE_TILE
	ld de, SCREEN_WIDTH - 3
	ld b, 3
.row
rept 3
	ld [hli], a
	inc a
endr
	add hl, de
	dec b
	jr nz, .row
	hlcoord ITEM_POPUP_X + 1, ITEM_POPUP_Y + 1, wAttrmap
	lb bc, 3, 3
	ld a, VRAM_BANK_1 | PAL_BG_TEXT
	call PackItemPictureAttrs.Fill
	call UpdateSprites
	jmp ApplyTilemap

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords ITEM_POPUP_X, ITEM_POPUP_Y, ITEM_POPUP_X + 4, ITEM_POPUP_Y + 4
	dw NULL
	db 1 ; default option

HideItemPicturePopup::
; Take the picture's box away, if it is shown, and give the text palette its own colours back.
; A trainer portrait or Pokemon picture that the box replaced comes back.
	call IsItemPicturePopupShown
	ret nz
	call CloseWindow
	ld hl, .TextColors
	ld c, PAL_BG_TEXT
	call ShowItemPicture.SetColors
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ld hl, wItemPopupHiddenPicture
	ld a, [hl]
	and a ; HIDDEN_PICTURE_NONE
	ret z
	ld [hl], HIDDEN_PICTURE_NONE
	dec a
	ld a, [wItemPopupHiddenPictureID]
	jr nz, .mon
	assert HIDDEN_PICTURE_TRAINER == 1
	ld [wTrainerClass], a
	farjp Trainerpic

.mon
	ld [wCurPartySpecies], a
	farjp Pokepic

.TextColors:
; the middle colours of gfx/font/bg_text.pal
	RGB 08, 19, 28
	RGB 05, 05, 16

HideDialogPicture:
; A trainer portrait or a Pokemon picture on screen uses the text palette's middle colours and
; the picture tiles too: close it and remember it for HideItemPicturePopup.
	xor a ; HIDDEN_PICTURE_NONE
	ld [wItemPopupHiddenPicture], a
	hlcoord PORTRAIT_X, PORTRAIT_Y, wAttrmap
	ld a, [hl]
	cp VRAM_BANK_1 | PAL_BG_TEXT
	jr nz, .not_trainer
	ld a, [wTrainerClass]
	ld b, HIDDEN_PICTURE_TRAINER
	jr .hide

.not_trainer
	hlcoord POKEPIC_X, POKEPIC_Y
	ld a, [hl]
	cp PACK_PICTURE_TILE
	ret nz
	hlcoord POKEPIC_X, POKEPIC_Y, wAttrmap
	bit OAM_TILE_BANK, [hl]
	ret z
	ld a, [wCurPartySpecies]
	ld b, HIDDEN_PICTURE_MON
.hide
	ld [wItemPopupHiddenPictureID], a
	ld a, b
	ld [wItemPopupHiddenPicture], a
	farjp ClosePokepic

CloseItemPopupOverHiddenPicture::
; If the picture's box is up in place of a portrait or Pokemon picture, take the box away
; without bringing that picture back, and return carry.
	call IsItemPicturePopupShown
	jr nz, .no
	ld hl, wItemPopupHiddenPicture
	ld a, [hl]
	and a ; HIDDEN_PICTURE_NONE
	ret z
	ld [hl], HIDDEN_PICTURE_NONE
	call HideItemPicturePopup
	scf
	ret

.no
	and a
	ret

IsItemPicturePopupShown:
; z if the picture's box is on screen: its first tile is where the box puts it, in VRAM bank 1
; with the text palette.
	hlcoord ITEM_POPUP_X + 1, ITEM_POPUP_Y + 1
	ld a, [hl]
	cp PACK_PICTURE_TILE
	ret nz
	hlcoord ITEM_POPUP_X + 1, ITEM_POPUP_Y + 1, wAttrmap
	ld a, [hl]
	cp VRAM_BANK_1 | PAL_BG_TEXT
	ret

BoonPictureAt::
; The Boons screen: the picture of boon a (BOON_*) as StatsScreenItemPicture shows an item's.
	push hl
	push bc
	call GetBoonPictureEntry
	jmp StatsScreenItemPicture.got_entry

ShowPackBoonPicture::
; The boon list shows the picture of boon a, or none on Cancel (-1).
	cp -1
	jr z, .none
	call GetBoonPictureEntry
	jmp ShowPackPicture

.none
	call NoItemPicture
	jmp ShowPackPicture

GetBoonPictureEntry:
; The picture of boon a in a, and hl pointing to its two colours.
	ld l, a
	ld h, 0
	ld d, h
	ld e, l
	add hl, hl
	add hl, hl
	add hl, de ; * ITEM_PICTURE_ENTRY_LENGTH
	assert ITEM_PICTURE_ENTRY_LENGTH == 5
	ld de, BoonPictures
	add hl, de
	ld a, [hli]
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

INCLUDE "data/items/boon_pictures.asm"

	assert SELECT_BOX_PICTURE_TILE == PACK_PICTURE_TILE && SELECT_BOX_PICTURE_TILES == ITEM_PICTURE_TILES

LoadSelectBoxPicture::
; The Select box's picture for slot b: load the picture of item a (an item ID, or 0 for an
; empty slot) into the slot's nine picture tiles and put its two colours in the slot's
; wBandColors entry.
; Returns carry if there is a picture to show.
	and a
	jr z, .none
	push bc
	call GetItemPictureEntry
	pop bc
	and a ; ITEMPIC_NO_ITEM
	jr z, .none
	push bc
	push hl
	call DecompressItemPicture
	pop hl
	pop bc
	call .StoreColors
	; the tiles: GDMA from the scratch space to VRAM bank 1
	ld a, b
	ld hl, vTiles4
	ld bc, ITEM_PICTURE_TILES tiles
	rst AddNTimes
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld a, BANK(vTiles4)
	ldh [rVBK], a
	ld de, wDecompressScratch
	ldh a, [hROMBank]
	ld b, a
	ld c, ITEM_PICTURE_TILES
	call SafeHDMATransfer
	xor a
	ldh [rVBK], a
	pop af
	ldh [rSVBK], a
	scf
	ret

.none
	ld hl, .White
	call .StoreColors
	and a
	ret

.White:
	RGB 31, 31, 31
	RGB 31, 31, 31

.StoreColors:
; the two colours at hl to the wBandColors entry that starts slot b's band: both of its runs.
; Preserves bc.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBandColors)
	ldh [rSVBK], a
	push bc
	; the entry applied above slot b: b - 1, and the last one for slot 0
	ld a, b
	dec a
	and NUM_REGISTERED_ITEMS - 1
	assert NUM_REGISTERED_ITEMS == 4
	ld de, wBandColors + BAND_COLORS_HEADER_LENGTH
	ld bc, SELECT_BOX_BAND_COLORS_LENGTH
	push hl
	ld h, d
	ld l, e
	rst AddNTimes
	ld d, h
	ld e, l
	pop hl
	ld c, BAND_COLORS_RUNS
.run
	ld a, (1 << rBGPI_AUTO_INCREMENT) | (PAL_BG_TEXT * PALETTE_SIZE + PAL_COLOR_SIZE)
	ld [de], a
	inc de
	push hl
rept BAND_COLORS_RUN_COLORS * PAL_COLOR_SIZE
	ld a, [hli]
	ld [de], a
	inc de
endr
	pop hl
	dec c
	jr nz, .run
	pop bc
	pop af
	ldh [rSVBK], a
	ret

DEF SELECT_BOX_BAND_COLORS_LENGTH EQU BAND_COLORS_HEADER_LENGTH + BAND_COLORS_STEP_LENGTH + BAND_COLORS_FOOTER_LENGTH

SelectBoxColorsOn::
; Start showing the Select box's pictures in their own colours: the first picture's colours
; go in the text palette, and each band's last line changes them for the band below (the
; text palette's two middle colours, which the font and the frames don't use).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBandColors)
	ldh [rSVBK], a
	; the entries' fixed parts
	ld hl, wBandColors
	lb bc, NUM_REGISTERED_ITEMS, SELECT_BOX_FIRST_LYC + SELECT_BOX_BAND_LINES
.entry
	ld a, LOW(rBGPI)
	ld [hli], a
	ld a, 1 ; steps
	ld [hli], a
	ld de, BAND_COLORS_STEP_LENGTH
	add hl, de
	dec b
	jr z, .last
	ld a, c
	ld [hli], a
	add SELECT_BOX_BAND_LINES
	ld c, a
	ld a, l
	inc a
	ld [hli], a
	jr .entry
.last
	ld a, SELECT_BOX_FIRST_LYC
	ld [hli], a
	ld [hl], LOW(wBandColors)
	pop af
	ldh [rSVBK], a
	; the first picture's colours: the last entry's
	ld hl, wBandColors + (NUM_REGISTERED_ITEMS - 1) * SELECT_BOX_BAND_COLORS_LENGTH + BAND_COLORS_HEADER_LENGTH + 1
	ld c, PAL_BG_TEXT
	call ShowItemPicture.SetColors
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	call DelayFrame
	ld a, SELECT_BOX_FIRST_LYC
	farjp BandColorsOn

SelectBoxColorsOff::
; Stop it, and give the text palette its own colours back.
	farcall BandColorsOff
	ld hl, HideItemPicturePopup.TextColors
	ld c, PAL_BG_TEXT
	call ShowItemPicture.SetColors
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret
