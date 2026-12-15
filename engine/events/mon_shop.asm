; Pokemon shops: the pick-one screen with PICK_SHOP (engine/menus/pick_one.asm).
; Scripts use the monshop macro with the text box open:
;	monshop .Stock
; .Stock:
;	monshop_header MONSHOP_MONEY ; or MONSHOP_COINS, MONSHOP_BP
;	monshop_mon PIKACHU, 0, 5000 ; level 0: MONSHOP_CAP_GAP under the level cap
;	monshop_mon EEVEE, 15, 8000, EVENT_SOLD_EEVEE ; one-time: Sold out once the flag is set
;	monshop_end
; The player buys until B; each Pokemon goes to the party, or the PC when it's full.

DEF PICK_PRICE_Y EQU PICK_TYPE_Y + 2 ; the price, under the type icons

MonShop::
; special (the monshop macro): the stock's pointer follows the special command
	rst GetScriptByte
	ld e, a
	rst GetScriptByte
	ld d, a
	ld c, 0 ; the highlighted entry
.loop
	push de
	push bc
	call MonShop_Load
	pop bc
	push bc
	ld a, c
	ld [wPickCursor], a
	call PickOneShowAtCursor
	pop bc
	pop de
	ld a, [wScriptVar]
	and a
	ret z ; B: done
	dec a
	ld c, a ; the shop opens again on the one just bought
	push de
	push bc
	call MonShop_Buy
	pop bc
	pop de
	jr .loop

MonShop_Byte:
; a = the byte at wScriptBank:hl, hl + 1
	ld a, [wScriptBank]
	call GetFarByte
	inc hl
	ret

MonShop_Load:
; the pick-one options for stock de: IDs, levels, prices, sold-out bits, the balance
	ld h, d
	ld l, e
	call MonShop_Byte
	ld [wPickShopCurrency], a
	ld a, PICK_MONS
	ld [wPickMode], a
	ld a, PICK_SHOP
	ld [wPickFlags], a
	xor a
	ld [wPickSoldOut], a
	ld c, 0
.entry
	ld a, c
	cp MAX_PICK_OPTIONS
	jr z, .done
	push bc
	call MonShop_ReadEntry
	pop bc
	jr c, .done
	push hl
	ld b, 0
	ld hl, wPickIDs
	add hl, bc
	ld a, [wCurPartySpecies]
	ld [hl], a
	ld hl, wPickParams
	add hl, bc
	ld a, [wCurPartyLevel]
	ld [hl], a
	ld hl, wPickPrices
	add hl, bc
	add hl, bc
	add hl, bc
	ldh a, [hMoneyTemp]
	ld [hli], a
	ldh a, [hMoneyTemp + 1]
	ld [hli], a
	ldh a, [hMoneyTemp + 2]
	ld [hl], a
	; a one-time entry whose flag is set is sold out
	ld a, d
	or e
	jr z, .next
	push bc
	ld b, CHECK_FLAG
	call EventFlagAction
	pop bc
	jr z, .next
	ld b, c
	inc b
	xor a
	scf
.bit
	rla ; 1 << c
	dec b
	jr nz, .bit
	ld hl, wPickSoldOut
	or [hl]
	ld [hl], a
.next
	pop hl
	inc c
	jr .entry

.done
	ld a, c
	ld [wPickCount], a
	jr MonShop_GetBalance

MonShop_ReadEntry:
; reads the entry at wScriptBank:hl: c if it's monshop_end; else wCurPartySpecies,
; wCurPartyLevel, hMoneyTemp = the price, de = the one-time flag (0: none), hl past it
	call MonShop_Byte
	ld e, a
	call MonShop_Byte
	ld d, a
	and e
	inc a
	scf
	ret z
	push hl
	ld h, d
	ld l, e
	call GetPokemonIDFromIndex
	ld [wCurPartySpecies], a
	pop hl
	call MonShop_Byte
	and a
	jr nz, .got_level
	push hl
	farcall GetWorldLevelCap
	pop hl
	sub MONSHOP_CAP_GAP
	jr c, .lowest
	cp 2
	jr nc, .got_level
.lowest
	ld a, 2
.got_level
	ld [wCurPartyLevel], a
	ld de, hMoneyTemp
	ld b, 3
.price
	call MonShop_Byte
	ld [de], a
	inc de
	dec b
	jr nz, .price
	call MonShop_Byte
	ld e, a
	call MonShop_Byte
	ld d, a
	and a
	ret

MonShop_GetBalance:
; wPickBalance = the player's money, coins or BP (wPickShopCurrency), 3 bytes big-endian
	ld a, [wPickShopCurrency]
	cp MONSHOP_COINS
	jr z, .coins
	cp MONSHOP_BP
	jr z, .bp
	ld hl, wMoney
	ld de, wPickBalance
	ld bc, 3
	rst CopyBytes
	ret

.coins
	ld a, [wCoins]
	ld b, a
	ld a, [wCoins + 1]
	ld c, a
	jr .two_bytes

.bp
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBattlePoints)
	ldh [rSVBK], a
	ld a, [wBattlePoints]
	ld b, a
	ld a, [wBattlePoints + 1]
	ld c, a
	pop af
	ldh [rSVBK], a
.two_bytes
	xor a
	ld [wPickBalance], a
	ld a, b
	ld [wPickBalance + 1], a
	ld a, c
	ld [wPickBalance + 2], a
	ret

MonShop_SetBalance:
; the player's money, coins or BP = wPickBalance
	ld a, [wPickShopCurrency]
	cp MONSHOP_COINS
	jr z, .coins
	cp MONSHOP_BP
	jr z, .bp
	ld hl, wPickBalance
	ld de, wMoney
	ld bc, 3
	rst CopyBytes
	ret

.coins
	ld a, [wPickBalance + 1]
	ld [wCoins], a
	ld a, [wPickBalance + 2]
	ld [wCoins + 1], a
	ret

.bp
	ld a, [wPickBalance + 1]
	ld b, a
	ld a, [wPickBalance + 2]
	ld c, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBattlePoints)
	ldh [rSVBK], a
	ld a, b
	ld [wBattlePoints], a
	ld a, c
	ld [wBattlePoints + 1], a
	pop af
	ldh [rSVBK], a
	ret

MonShop_Buy:
; buys entry c of stock de and gives it (the shop screen checked the stock, the
; room and the price): pays, sets its one-time flag, then the gift card and nickname
	ld h, d
	ld l, e
	call MonShop_Byte
	ld [wPickShopCurrency], a
	ld a, c
	and a
	jr z, .got_entry
	ld de, MONSHOP_ENTRY_LENGTH
.skip
	add hl, de
	dec a
	jr nz, .skip
.got_entry
	call MonShop_ReadEntry
	push de
	call MonShop_GetBalance
	ld de, hMoneyTemp
	call MonShop_SubtractPrice
	call MonShop_SetBalance
	pop de
	ld a, d
	or e
	jr z, .give
	ld b, SET_FLAG
	call EventFlagAction
.give
	xor a
	ld [wCurItem], a
	ld b, a ; not a trainer's gift
	farcall RollGiftHiddenAbility ; 10% hidden ability, as givepoke
	farcall GivePoke
	xor a
	ld [wAbilitySlotOverride], a
	ret

; ---------------------------------------------------------------- the shop screen

MonShop_DrawInfo:
; PICK_SHOP's lines for the highlighted Pokemon: its price (or "Sold out") under
; the types; in the text box, the balance and "A: Buy  B: Quit"
	hlcoord PICK_INFO_X, PICK_PRICE_Y
	lb bc, 1, SCREEN_WIDTH - PICK_INFO_X
	call ClearBox
	hlcoord PICK_INFO_X, PICK_PRICE_Y
	call MonShop_CursorSoldOut
	jr z, .price
	ld de, MonShop_SoldOutString
	rst PlaceString
	jr .balance

.price
	call MonShop_CursorPrice
	call MonShop_PlacePrice
.balance
	ld a, [wPickShopCurrency]
	ld e, a
	ld d, 0
	ld hl, .BalanceLabels
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 1, 14
	rst PlaceString
	ld h, b
	ld l, c
	ld de, wPickBalance
	call MonShop_PlaceAmount
	hlcoord 1, 16
	ld de, .BuyQuit
	rst PlaceString
	ret

.BalanceLabels:
	table_width 2
	dw .Money
	dw .Coins
	dw .BP
	assert_table_length NUM_MONSHOP_CURRENCIES

.Money: db "Money: @"
.Coins: db "Coins: @"
.BP: db "BP: @"
.BuyQuit: db "A: Buy  B: Quit@"

MonShop_SoldOutString: db "Sold out@"

MonShop_Confirm:
; A on a Pokemon in the shop: nc to buy it. "Sold out", no room in the party or
; the PC, "No" to "<name> for <price>?" or not enough to pay give c.
	call MonShop_CursorSoldOut
	jr z, .in_stock
	ld de, .SoldOut
	ld hl, .Empty
	jr .say

.in_stock
	ld a, [wPartyCount]
	cp PARTY_LENGTH
	jr c, .room
	farcall NewStorageBoxPointer ; c and z: the PC is full too
	jr nc, .room
	jr nz, .room
	ld de, .NoRoom1
	ld hl, .NoRoom2
	jr .say

.room
	hlcoord 0, 12
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	call Pick_CursorID
	ld [wNamedObjectIndex], a
	call GetPokemonName
	hlcoord 1, 14
	rst PlaceString
	hlcoord 1, 16
	ld de, .For
	rst PlaceString
	ld h, b
	ld l, c
	call MonShop_CursorPrice
	call MonShop_PlacePrice
	ld [hl], '?'
	call WaitBGMap
	call YesNoBox
	ret c ; no
	call MonShop_CursorPrice
	call MonShop_ComparePrice ; c: the balance is less than the price
	ret nc
	ld a, [wPickShopCurrency]
	ld e, a
	ld d, 0
	ld hl, .NotEnoughStrings
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld hl, .Empty
.say
	push hl
	push de
	hlcoord 0, 12
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	pop de
	hlcoord 1, 14
	rst PlaceString
	pop de
	hlcoord 1, 16
	rst PlaceString
	call WaitBGMap
	call JoyWaitAorB
	scf
	ret

.NotEnoughStrings:
	table_width 2
	dw .NoMoney
	dw .NoCoins
	dw .NoBP
	assert_table_length NUM_MONSHOP_CURRENCIES

.SoldOut: db "Sold out.@"
.NoRoom1: db "No room for more@"
.NoRoom2: db "#mon.@"
.For: db "for @"
.NoMoney: db "Not enough money.@"
.NoCoins: db "Not enough coins.@"
.NoBP: db "Not enough BP.@"
.Empty: db "@"

MonShop_ComparePrice:
; c if wPickBalance is less than the 3-byte price at de (both big-endian)
	ld hl, wPickBalance + 2
	inc de
	inc de
	ld b, 3
	and a
.loop
	ld a, [de]
	ld c, a
	ld a, [hld]
	sbc c
	dec de
	dec b
	jr nz, .loop
	ret

MonShop_SubtractPrice:
; wPickBalance -= the 3-byte price at de (both big-endian; the balance is enough)
	ld hl, wPickBalance + 2
	inc de
	inc de
	ld b, 3
	and a
.loop
	ld a, [de]
	ld c, a
	ld a, [hl]
	sbc c
	ld [hld], a
	dec de
	dec b
	jr nz, .loop
	ret

MonShop_CursorSoldOut:
; nz if the highlighted entry is sold out
	ld a, [wPickCursor]
	inc a
	ld b, a
	ld a, [wPickSoldOut]
.shift
	dec b
	jr z, .test
	rrca
	jr .shift
.test
	and 1
	ret

MonShop_CursorPrice:
; de = the highlighted entry's price in wPickPrices
	ld a, [wPickCursor]
	ld e, a
	add a
	add e
	ld e, a
	ld d, 0
	push hl
	ld hl, wPickPrices
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ret

MonShop_PlacePrice:
; the price at de, at hl: the money sign and "1500", "500 Coins" or "40 BP"; hl = the
; tile after it
	call MonShop_PlaceAmount
	ld a, [wPickShopCurrency]
	and a
	assert MONSHOP_MONEY == 0
	ret z
	ld de, .Coins
	cp MONSHOP_COINS
	jr z, .suffix
	ld de, .BP
.suffix
	rst PlaceString
	ld h, b
	ld l, c
	ret

.Coins: db " Coins@"
.BP: db " BP@"

MonShop_PlaceAmount:
; the 3-byte amount at de, at hl, after the money sign for money; hl = the tile after it
	ld a, [wPickShopCurrency]
	and a
	assert MONSHOP_MONEY == 0
	jr nz, .number
	ld [hl], '¥'
	inc hl
.number
	lb bc, PRINTNUM_LEFTALIGN | 3, 7
	jmp PrintNum
