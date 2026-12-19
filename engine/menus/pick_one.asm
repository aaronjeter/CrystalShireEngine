; The pick-one screen: the player chooses one of up to MAX_PICK_OPTIONS Pokemon or
; items (constants/pick_constants.asm). Scripts use the pickone macro:
;	pickone .Options ; wScriptVar = 1 to MAX_PICK_OPTIONS, or 0 if cancelled
; .Options:
;	pick_header PICK_MONS, 0
;	pick_mon CHARMANDER, 5
;	...
;	pick_end
;
; PICK_MONS: a row of menu icons at the top, the highlighted Pokemon's picture, name,
; level and types below, its Pokedex category in the text box.
; PICK_ITEMS: item pictures side by side (cards up to PICK_MAX_CARDS items, a plain row
; past that), the highlighted item's name and description below.
; A asks to confirm; B cancels unless PICK_NO_CANCEL.
; Code can fill the wPick* options itself and farcall PickOneShow.
; PICK_SHOP makes it a shop (engine/events/mon_shop.asm, the monshop and itemshop macros).

; BG palettes: 0 text, 1 the big picture (PICK_MONS), then one per option
DEF PAL_PICK_BIG     EQU 1
DEF PAL_PICK_MON1    EQU 2 ; PICK_MONS: the icons
DEF PAL_PICK_ITEM1   EQU 1 ; PICK_ITEMS: the pictures
	assert PAL_PICK_MON1 + MAX_PICK_OPTIONS <= 8 && PAL_PICK_ITEM1 + MAX_PICK_OPTIONS <= 8

; PICK_MONS layout
DEF PICK_ICON_Y      EQU 1
DEF PICK_ICON_TILE   EQU $00 ; vTiles5 (VRAM bank 1; the font uses bank 0): 8 tiles per icon
DEF PICK_PIC_X       EQU 1
DEF PICK_PIC_Y       EQU 4
DEF PICK_INFO_X      EQU 9
DEF PICK_TYPE_Y      EQU 9
DEF PICK_TYPE_OBPAL  EQU 6 ; OBJ palettes 6-7: the type icons

; PICK_ITEMS layout
DEF PICK_CARD_Y      EQU 1 ; cards: rows 1-5, the picture at rows 2-4
DEF PICK_ITEMPIC_Y   EQU 2
DEF PICK_ITEM_TILE   EQU $30 ; vTiles5 (VRAM bank 1): 9 tiles per picture
DEF PICK_ITEM_NAME_Y EQU 8
DEF PICK_SHOP_NAME_Y EQU 7 ; PICK_SHOP: the name, the price, the balance
DEF PICK_SHOP_PRICE_Y EQU 9
DEF PICK_SHOP_BALANCE_Y EQU 11

PickOne::
; special (the pickone macro): the options pointer follows the special command
	rst GetScriptByte
	ld e, a
	rst GetScriptByte
	ld d, a
	ld a, [wScriptBank]
	ld b, a
	ld h, d
	ld l, e
	call PickOne_Byte
	ld [wPickMode], a
	call PickOne_Byte
	ld [wPickFlags], a
	ld c, 0
.entry
	ld a, c
	cp MAX_PICK_OPTIONS
	jr z, .parsed
	call PickOne_Byte
	ld e, a
	call PickOne_Byte
	ld d, a
	and e
	inc a
	jr z, .parsed ; pick_end
	call PickOne_Byte ; the level
	push bc
	push hl
	push af
	ld h, d
	ld l, e
	ld a, [wPickMode]
	and a
	assert PICK_MONS == 0
	jr nz, .item
	call GetPokemonIDFromIndex
	jr .got_id
.item
	call GetItemIDFromIndex
.got_id
	ld d, a
	pop af
	ld e, a
	pop hl
	pop bc
	call Pick_SetOption
	inc c
	jr .entry

.parsed
	ld a, c
	ld [wPickCount], a
	; fallthrough

PickOneShow::
; Shows the pick-one screen for the options in wPickMode, wPickFlags, wPickCount,
; wPickIDs (8-bit IDs) and wPickParams (levels); code sets each option with
; Pick_SetOption (wPickMode first).
; out: wScriptVar = the option chosen (1 to wPickCount), or 0 if cancelled;
; with PICK_RETURN_ID, the chosen option's ID instead (still 0 if cancelled)
	xor a
	ld [wPickCursor], a
PickOneShowAtCursor::
; PickOneShow, starting at option wPickCursor
	call FadeToMenu
	call PickOneScreen
	ld [wScriptVar], a
	and a
	jmp z, ExitAllMenus
	ld hl, wPickFlags
	bit PICK_RETURN_ID_F, [hl]
	jmp z, ExitAllMenus
	ld hl, wPickIDs - 1
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ld [wScriptVar], a
	jmp ExitAllMenus

Pick_SetOption::
; Option c (from 0) = ID d (a species with PICK_MONS in wPickMode, else an item) at
; level e. The ID is locked: the index table can't recycle it while later options
; get their IDs or while the screen is open. Preserves bc, de, hl.
	push hl
	ld hl, wPickIDs
	ld a, c
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld [hl], d
	ld a, l
	add MAX_PICK_OPTIONS
	ld l, a
	adc h
	sub l
	ld h, a
	assert wPickParams == wPickIDs + MAX_PICK_OPTIONS
	ld [hl], e
	ld a, [wPickMode]
	and a
	assert PICK_MONS == 0
	ld a, c
	jr nz, .item
	add LOCKED_MON_ID_PICK_1
	ld l, a
	ld a, d
	call LockPokemonID
	pop hl
	ret
.item
	add LOCKED_ITEM_ID_PICK_1
	ld l, a
	ld a, d
	call LockItemID
	pop hl
	ret
	assert LOCKED_MON_ID_PICK_6 - LOCKED_MON_ID_PICK_1 + 1 == MAX_PICK_OPTIONS
	assert LOCKED_ITEM_ID_PICK_6 - LOCKED_ITEM_ID_PICK_1 + 1 == MAX_PICK_OPTIONS

PickOne_Byte:
; a = the byte at b:hl, hl + 1
	ld a, b
	call GetFarByte
	inc hl
	ret

PickOneScreen:
; a = the option chosen (1 to wPickCount), or 0 if cancelled
	ld hl, hInMenu
	ld a, [hl]
	push af
	ld [hl], TRUE
	call Pick_DrawScreen
.loop
	call JoyTextDelay
	ldh a, [hJoyPressed]
	ld b, a
	bit A_BUTTON_F, b
	jr nz, .choose
	bit B_BUTTON_F, b
	jr nz, .cancel
	ld hl, wPickCursor
	ld a, b
	and D_LEFT | D_UP
	jr nz, .left
	ld a, b
	and D_RIGHT | D_DOWN
	jr nz, .right
	call DelayFrame
	jr .loop

.left
	ld a, [hl]
	and a
	jr z, .loop
	dec [hl]
	jr .moved

.right
	ld a, [wPickCount]
	dec a
	cp [hl]
	jr z, .loop
	inc [hl]
.moved
	call Pick_Update
	jr .loop

.cancel
	ld a, [wPickFlags]
	bit PICK_NO_CANCEL_F, a
	jr nz, .loop
	xor a
	jr .done

.choose
	call PlayClickSFX
	call Pick_Confirm
	jr nc, .chosen
	call Pick_Update
	jr .loop

.chosen
	ld a, [wPickCursor]
	inc a
.done
	push af
	farcall HideTypeIcons
	call ClearBGPalettes
	pop bc
	pop af
	ldh [hInMenu], a
	ld a, b
	ret

Pick_DrawScreen:
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	call DisableLCD
	; the overworld leaves the background scrolled: the screen is drawn at (0, 0)
	xor a
	ldh [hSCX], a
	ldh [hSCY], a
	; the overworld leaves parts of the font out: the whole font and the frames
	call LoadStandardFont
	call LoadFontsExtra
	ld b, SCGB_DIPLOMA
	call GetSGBLayout
	ld a, [wPickMode]
	and a
	jr nz, .items
	call PickMons_DrawStatic
	jr .drawn
.items
	call PickItems_DrawStatic
.drawn
	call EnableLCD
	call Pick_Update
	jmp SetDefaultBGPAndOBP

Pick_Update:
; the parts that follow the cursor
	xor a
	ldh [hBGMapMode], a
	ld a, [wPickMode]
	and a
	jr nz, .items
	call PickMons_Update
	jr .done
.items
	call PickItems_Update
.done
	farcall ApplyAttrmap
	farcall ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	jmp WaitBGMap

Pick_CursorID:
; a = the highlighted option's ID, b = its level
	ld a, [wPickCursor]
	ld hl, wPickParams
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld b, [hl]
	ld a, [wPickCursor]
	ld hl, wPickIDs
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ret

Pick_OptionID:
; a = option a's ID
	ld hl, wPickIDs
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ret

Pick_SlotX:
; a = the left column of option a's icon (PICK_MONS), card (PICK_ITEMS, up to
; PICK_MAX_CARDS) or picture (more items)
	ld c, a
	ld b, 3
	ld a, [wPickMode]
	and a
	jr z, .got_width
	ld a, [wPickCount]
	cp PICK_MAX_CARDS + 1
	jr nc, .got_width
	ld b, 5
.got_width
	; the first slot: centered
	ld a, [wPickCount]
	ld e, a
	xor a
.total
	add b
	dec e
	jr nz, .total
	ld e, a
	ld a, SCREEN_WIDTH
	sub e
	srl a
	ld e, a
	ld a, [wPickMode]
	and a
	jr nz, .no_gap
	inc e ; PICK_MONS: a column for the cursor left of each icon
.no_gap
	ld a, c
	and a
	ld a, e
	ret z
.step
	add b
	dec c
	jr nz, .step
	ret

Pick_SetPalette:
; BG palette a: white, bc, de, black (in wBGPals1)
	push af
	ldh a, [rSVBK]
	ld h, a
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	pop af
	push hl ; h = the WRAM bank to go back to
	ld hl, wBGPals1
	add a
	add a
	add a ; * PALETTE_SIZE
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, LOW(PALRGB_WHITE)
	ld [hli], a
	ld a, HIGH(PALRGB_WHITE)
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, b
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	xor a
	ld [hli], a
	ld [hl], a
	pop hl
	ld a, h
	ldh [rSVBK], a
	ret

Pick_FillAttr:
; hl = a tilemap position: a b x c box of wAttrmap there = a
	push de
	ld de, wAttrmap - wTilemap
	add hl, de
	pop de
	farjp FillBoxCGB

Pick_Prompt:
; the text box: line 2 = "A: Choose  B: Back" (no B part with PICK_NO_CANCEL)
	hlcoord 1, 16
	ld de, .ChooseBack
	ld a, [wPickFlags]
	bit PICK_NO_CANCEL_F, a
	jr z, .got
	ld de, .Choose
.got
	rst PlaceString
	ret

.ChooseBack: db "A: Choose  B: Back@"
.Choose: db "A: Choose@"

Pick_Confirm:
; the highlighted option's name and "Is this OK?"; nc if yes
	ld a, [wPickFlags]
	bit PICK_SHOP_F, a
	jmp nz, MonShop_Confirm
	hlcoord 0, 12
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	call Pick_CursorID
	ld [wNamedObjectIndex], a
	ld a, [wPickMode]
	and a
	jr nz, .item
	call GetPokemonName
	jr .got_name
.item
	call GetItemName
.got_name
	hlcoord 1, 14
	rst PlaceString
	hlcoord 1, 16
	ld de, .OKString
	rst PlaceString
	call WaitBGMap
	jmp YesNoBox

.OKString: db "Is this OK?@"

; ---------------------------------------------------------------- Pokemon

PickMons_DrawStatic:
; the icon row's box, the icons and their colours, the picture's attributes
	hlcoord 0, 0
	lb bc, 2, SCREEN_WIDTH - 2
	call Textbox
	xor a
.icon
	push af
	; its tiles: frame 1 of its menu icon
	call Pick_OptionID
	ld [wCurIcon], a
	pop af
	push af
	add a
	add a
	add a ; * 8 tiles
	add PICK_ICON_TILE
	ld e, a
	ld d, 1 ; GetIcon_de counts tiles from vTiles0: vTiles5 (in VRAM bank 1) is tile $100
	assert vTiles5 - vTiles3 == $100 * $10 && vTiles3 == vTiles0
	ld a, 1
	ldh [rVBK], a
	farcall GetIcon_de
	xor a
	ldh [rVBK], a
	; its place
	pop af
	push af
	call Pick_SlotX
	ld e, a
	ld d, 0
	hlcoord 0, PICK_ICON_Y
	add hl, de
	pop af
	push af
	push hl
	add a
	add a
	add a
	add PICK_ICON_TILE
	ld [hli], a
	inc a
	ld [hld], a
	inc a
	ld de, SCREEN_WIDTH
	add hl, de
	ld [hli], a
	inc a
	ld [hl], a
	pop hl
	pop af
	push af
	add VRAM_BANK_1 | PAL_PICK_MON1
	lb bc, 2, 2
	call Pick_FillAttr
	; its colours
	pop af
	push af
	call Pick_OptionID
	ld c, a
	ld b, 0 ; not shiny
	farcall GetMonPalInBCDE
	pop af
	push af
	add PAL_PICK_MON1
	call Pick_SetPalette
	pop af
	inc a
	ld hl, wPickCount
	cp [hl]
	jr nz, .icon
	; the big picture: VRAM bank 1 tiles, its own palette
	hlcoord PICK_PIC_X, PICK_PIC_Y
	lb bc, 7, 7
	ld a, VRAM_BANK_1 | PAL_PICK_BIG
	call Pick_FillAttr
	ld a, PAL_PICK_BIG
	lb bc, 0, 0
	ld d, b
	ld e, c
	call Pick_SetPalette
	farjp LoadTypeIconGFX

PickMons_Update:
	call Pick_DrawCursor
	call Pick_CursorID
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	call GetBaseData
	; the picture
	ld a, 1
	ldh [rVBK], a
	ld de, vTiles4
	predef GetMonFrontpic
	xor a
	ldh [rVBK], a
	hlcoord PICK_PIC_X, PICK_PIC_Y
	ld a, $80
	ldh [hGraphicStartTile], a
	lb bc, 7, 7
	predef PlaceGraphic
	ld de, wBGPals1 palette PAL_PICK_BIG color 1
	farcall LoadPokemonPalette
	; name, level, types
	hlcoord PICK_INFO_X, PICK_PIC_Y
	lb bc, 7, SCREEN_WIDTH - PICK_INFO_X
	call ClearBox
	ld a, [wCurPartySpecies]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	hlcoord PICK_INFO_X, PICK_PIC_Y + 1
	rst PlaceString
	hlcoord PICK_INFO_X, PICK_PIC_Y + 3
	ld de, .LvString
	rst PlaceString
	call Pick_CursorID
	ld a, b
	ld [wStringBuffer2], a
	hlcoord PICK_INFO_X + 3, PICK_PIC_Y + 3
	ld de, wStringBuffer2
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	call PrintNum
	farcall HideTypeIcons
	ld a, [wBaseType1]
	lb bc, PICK_TYPE_Y, PICK_INFO_X
	lb de, 0, PICK_TYPE_OBPAL
	farcall PlaceTypeIconForType
	ld a, [wBaseType2]
	ld hl, wBaseType1
	cp [hl]
	jr z, .one_type
	; under the first: the confirm box covers the columns to the right
	lb bc, PICK_TYPE_Y + 1, PICK_INFO_X
	lb de, 1, PICK_TYPE_OBPAL + 1
	farcall PlaceTypeIconForType
.one_type
	; the text box: the Pokedex category and the buttons
	hlcoord 0, 12
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	ld a, [wPickFlags]
	bit PICK_SHOP_F, a
	jmp nz, MonShop_DrawInfo ; the price, the balance and "A: Buy  B: Quit" instead
	ld a, [wCurPartySpecies]
	ld b, a
	farcall GetDexEntryPointer ; b:de = the category
	ld h, d
	ld l, e
	ld de, wStringBuffer1
.copy
	ld a, b
	call GetFarByte
	ld [de], a
	inc hl
	inc de
	cp '@'
	jr nz, .copy
	hlcoord 1, 14
	ld de, wStringBuffer1
	rst PlaceString
	jmp Pick_Prompt

.LvString: db "Lv.@"

Pick_DrawCursor:
; "▶" left of the highlighted icon (PICK_MONS), "▲" under the highlighted card or
; picture (PICK_ITEMS)
	xor a
.slot
	push af
	call Pick_SlotX
	ld e, a
	ld d, 0
	ld a, [wPickMode]
	and a
	jr nz, .item
	hlcoord -1, PICK_ICON_Y + 1
	jr .got_row
.item
	hlcoord 2, PICK_CARD_Y + 5
	ld a, [wPickCount]
	cp PICK_MAX_CARDS + 1
	jr c, .got_row
	hlcoord 1, PICK_ITEMPIC_Y + 3
.got_row
	add hl, de
	pop af
	push af
	ld b, a
	ld a, [wPickCursor]
	cp b
	ld [hl], ' '
	jr nz, .next
	ld a, [wPickMode]
	and a
	ld [hl], '▶'
	jr z, .next
	ld [hl], '▲'
.next
	pop af
	inc a
	ld hl, wPickCount
	cp [hl]
	jr nz, .slot
	ret

; ---------------------------------------------------------------- items

PickItems_DrawStatic:
; the cards (or the row), the pictures and their colours
	xor a
.item
	push af
	call Pick_SlotX
	ld e, a
	ld d, 0
	ld a, [wPickCount]
	cp PICK_MAX_CARDS + 1
	jr nc, .no_card
	push de
	hlcoord 0, PICK_CARD_Y
	add hl, de
	lb bc, 3, 3
	call Textbox
	pop de
	inc e ; the picture inside the card
.no_card
	; its tiles (in VRAM bank 0) and colours
	pop af
	push af
	ld b, a
	push de ; its column
	call Pick_OptionID ; (preserves b)
	push af ; the item
	ld a, b
	add a
	add a
	add a
	add b ; * 9 tiles
	add PICK_ITEM_TILE
	push af ; its first tile
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, vTiles5
	add hl, de
	ld a, b
	add PAL_PICK_ITEM1
	ld c, a
	pop de ; d = the first tile
	pop af ; the item
	push de
	push af
	ld a, 1
	ldh [rVBK], a
	pop af
	farcall StatsScreenItemPicture
	xor a
	ldh [rVBK], a
	pop af ; the first tile
	pop de ; its column
	; its tiles on the screen
	hlcoord 0, PICK_ITEMPIC_Y
	add hl, de
	push hl
	ld de, SCREEN_WIDTH - 3
	ld b, 3
.row
	ld c, 3
.col
	ld [hli], a
	inc a
	dec c
	jr nz, .col
	add hl, de
	dec b
	jr nz, .row
	pop hl
	pop af
	push af
	add VRAM_BANK_1 | PAL_PICK_ITEM1
	lb bc, 3, 3
	call Pick_FillAttr
	; white and black around its two colours
	pop af
	push af
	add PAL_PICK_ITEM1
	call Pick_WhiteBlack
	pop af
	inc a
	ld hl, wPickCount
	cp [hl]
	jr nz, .item
	ret

Pick_WhiteBlack:
; BG palette a's colours 0 and 3: white and black (StatsScreenItemPicture set 1 and 2)
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, b
	ld hl, wBGPals1
	add a
	add a
	add a
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, LOW(PALRGB_WHITE)
	ld [hli], a
	ld a, HIGH(PALRGB_WHITE)
	ld [hli], a
	inc hl
	inc hl
	inc hl
	inc hl
	xor a
	ld [hli], a
	ld [hl], a
	pop af
	ldh [rSVBK], a
	ret

PickItems_Update:
	call Pick_DrawCursor
	hlcoord 1, PICK_ITEM_NAME_Y
	lb bc, 1, SCREEN_WIDTH - 2
	call ClearBox
	ld a, [wPickFlags]
	bit PICK_SHOP_F, a
	jr z, .name
	call MonShop_DrawItemInfo
	jr .description

.name
	call Pick_CursorID
	ld [wNamedObjectIndex], a
	call GetItemName
	hlcoord 2, PICK_ITEM_NAME_Y
	rst PlaceString
.description
	hlcoord 0, 12
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	call Pick_CursorID
	ld [wCurSpecies], a
	decoord 1, 14
	farjp PrintItemDescription
