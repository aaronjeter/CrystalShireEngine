; Boons (constants/boon_constants.asm): items the player owns for good and equips in a few
; slots. The start menu's Boons entry opens the slots screen (BoonsMenu); A on a slot opens
; the boon list (BoonsList, laid out like the Pack) to equip a boon there or remove it.
; Battle and overworld code checks an equipped boon with CheckBoon (home/boons.asm).

; the slots screen
DEF BOONS_SLOT_TOP      EQU 2 ; the first slot's picture row
DEF BOONS_SLOT_ROWS     EQU 3 ; rows per slot
DEF BOONS_PICTURE_X     EQU 2
DEF BOONS_NAME_X        EQU 6
DEF BOONS_PICTURE_TILE  EQU $40 ; vTiles2: 3x3 tiles per slot
DEF PAL_BOONS_SLOT1     EQU 1 ; BG palettes 1-3: the slots' pictures

; the boon list's slot pips (top bar)
DEF BOONS_PIPS_X        EQU 16
DEF BOONS_PIP_EQUIPPED  EQU $4c
DEF BOONS_PIP_EMPTY     EQU $2c

BoonsMenu::
; The slots screen: up/down choose a slot, A opens the boon list for it, B or START leaves.
	ld hl, hInMenu
	ld a, [hl]
	push af
	ld [hl], TRUE
	xor a
	ld [wBoonsSlotCursor], a
.redraw
	call Boons_DrawSlotsScreen
.loop
	call JoyTextDelay
	ldh a, [hJoyPressed]
	ld b, a
	and START | B_BUTTON
	jr nz, .exit
	bit A_BUTTON_F, b
	jr nz, .open
	ld hl, wBoonsSlotCursor
	bit D_UP_F, b
	jr nz, .up
	bit D_DOWN_F, b
	jr nz, .down
	call DelayFrame
	jr .loop

.up
	ld a, [hl]
	and a
	jr z, .loop
	dec [hl]
	jr .moved

.down
	ld a, [hl]
	cp MAX_BOON_SLOTS - 1
	jr z, .loop
	inc [hl]
.moved
	call Boons_DrawSlotCursor
	call Boons_SlotDescription
	call WaitBGMap
	jr .loop

.open
	call GetBoonSlotCount
	ld b, a
	ld a, [wBoonsSlotCursor]
	cp b
	jr c, .unlocked
	ld de, SFX_WRONG
	call PlaySFX
	jr .loop

.unlocked
	ld [wBoonsTargetSlot], a
	call PlayClickSFX
	call BoonsList
	jr .redraw

.exit
	call ClearBGPalettes
	pop af
	ldh [hInMenu], a
	ret

Boons_DrawSlotsScreen:
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	call DisableLCD
	ld b, SCGB_DIPLOMA
	call GetSGBLayout
	hlcoord 0, 0
	lb bc, 10, SCREEN_WIDTH - 2
	call Textbox
	hlcoord 2, 1
	ld de, .TitleString
	rst PlaceString
	xor a
.slot
	push af
	call Boons_DrawSlot
	pop af
	inc a
	cp MAX_BOON_SLOTS
	jr nz, .slot
	call Boons_DrawSlotCursor
	call Boons_SlotDescription
	call Boons_SlotPalettes
	call EnableLCD
	call WaitBGMap
	jmp SetDefaultBGPAndOBP

.TitleString: db "Equipped boons@"

Boons_SlotRow:
; hl = the tilemap at column c of slot a's top row
	push bc
	ld b, a
	add a
	add b
	assert BOONS_SLOT_ROWS == 3
	add BOONS_SLOT_TOP
	ld hl, wTilemap
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	pop bc
	ld b, 0
	add hl, bc
	ret

Boons_DrawSlot:
; slot a: its picture (an equipped boon), and its name, "Empty" or "Locked"
	ld [wBoonsTargetSlot], a
	call GetBoonSlotCount
	ld b, a
	ld a, [wBoonsTargetSlot]
	cp b
	ld de, .LockedString
	jr nc, .name
	call GetSlotBoon
	ld de, .EmptyString
	jr c, .name
	push af
	; the picture's tiles and colours
	ld a, [wBoonsTargetSlot]
	ld b, a
	add a
	add a
	add a
	add b ; * 9 tiles
	add BOONS_PICTURE_TILE
	push af
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, vTiles2
	add hl, de
	ld a, [wBoonsTargetSlot]
	add PAL_BOONS_SLOT1
	ld c, a
	pop de ; d = the first tile
	pop af
	push af
	push de
	farcall BoonPictureAt
	ld c, BOONS_PICTURE_X
	ld a, [wBoonsTargetSlot]
	call Boons_SlotRow
	pop af ; the first tile
	ld de, SCREEN_WIDTH - 3
	ld b, 3
.pic_row
	ld c, 3
.pic_col
	ld [hli], a
	inc a
	dec c
	jr nz, .pic_col
	add hl, de
	dec b
	jr nz, .pic_row
	pop af
	ld hl, BoonNames
	call GetNthString
	ld d, h
	ld e, l
.name
	push de
	ld c, BOONS_NAME_X
	ld a, [wBoonsTargetSlot]
	call Boons_SlotRow
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop de
	rst PlaceString
	ret

.EmptyString: db "Empty@"
.LockedString: db "Locked@"

Boons_DrawSlotCursor:
	xor a
.slot
	push af
	ld c, 1
	call Boons_SlotRow
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop af
	ld b, a
	ld a, [wBoonsSlotCursor]
	cp b
	ld [hl], ' '
	jr nz, .next
	ld [hl], '▶'
.next
	ld a, b
	inc a
	cp MAX_BOON_SLOTS
	jr nz, .slot
	ret

Boons_SlotDescription:
; the description box: the slot's boon, "empty" or what unlocks it
	hlcoord 0, 12
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	call GetBoonSlotCount
	ld b, a
	ld a, [wBoonsSlotCursor]
	cp b
	jr nc, .locked
	call GetSlotBoon
	ld de, .EmptyText
	jr c, .print
	ld hl, BoonDescriptions
	call GetNthString
	ld d, h
	ld e, l
.print
	hlcoord 1, 14
	rst PlaceString
	ret

.locked
	dec a
	ld de, .Locked2Text
	jr z, .print
	ld de, .Locked3Text
	jr .print

.EmptyText:
	db   "A: equip a boon"
	next "in this slot.@"
.Locked2Text:
	db   "Win 8 badges to"
	next "unlock.@"
	assert BOON_SLOT2_BADGES == 8 ; the text's number
.Locked3Text:
	db   "Win 16 badges to"
	next "unlock.@"
	assert BOON_SLOT3_BADGES == 16 ; the text's number

Boons_SlotPalettes:
; BG palettes 1-3: white, the picture's two colours (BoonPictureAt), black; and the
; pictures' attributes
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1 + PAL_BOONS_SLOT1 * PALETTE_SIZE
	ld b, MAX_BOON_SLOTS
.pal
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
	ld [hli], a
	dec b
	jr nz, .pal
	pop af
	ldh [rSVBK], a
	xor a
.attr
	push af
	ld c, BOONS_PICTURE_X
	call Boons_SlotRow
	ld de, wAttrmap - wTilemap
	add hl, de
	pop af
	push af
	add PAL_BOONS_SLOT1
	lb bc, 3, 3
	farcall FillBoxCGB
	pop af
	inc a
	cp MAX_BOON_SLOTS
	jr nz, .attr
	farcall ApplyAttrmap
	farcall ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

; ---------------------------------------------------------------- the boon list

BoonsList:
; The owned boons, laid out like the Pack: A on one opens Equip (into wBoonsTargetSlot)
; or Remove, and Cancel; B leaves.
	ld a, [wCurPocket]
	push af
	ld a, KEY_ITEM_POCKET ; the bag picture
	ld [wCurPocket], a
	call Boons_BuildList
	call BoonsList_InitGFX
	ld a, 1
	ld [wMenuCursorPosition], a
	xor a
	ld [wMenuScrollPosition], a
.menu
	ld hl, BoonsListMenuHeader
	call CopyMenuHeader
	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp B_BUTTON
	jr z, .done
	ld a, [wMenuCursorY]
	ld [wMenuCursorPosition], a
	ld a, [wMenuSelection]
	cp -1
	jr z, .done
	ld c, a
	call GetSlotBoonTarget
	cp c
	ld hl, .RemoveMenuHeader
	jr z, .submenu
	ld hl, .EquipMenuHeader
.submenu
	push bc
	call LoadMenuHeader
	call VerticalMenu
	call ExitMenu
	pop bc
	jr c, .menu
	ld a, [wMenuCursorY]
	dec a
	jr nz, .menu ; Cancel
	call GetSlotBoonTarget
	cp c
	jr z, .remove
	ld a, c
	call EquipBoon
	ld de, SFX_FULL_HEAL
	call PlaySFX
	jr .done

.remove
	ld a, [wBoonsTargetSlot]
	ld c, 0
	call SetSlotBoon
	ld de, SFX_READ_TEXT_2
	call PlaySFX
.done
	call WaitSFX
	pop af
	ld [wCurPocket], a
	ret

.EquipMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 11, 7, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .EquipMenuData
	db 1 ; default option

.EquipMenuData:
	db STATICMENU_CURSOR | STATICMENU_NO_TOP_SPACING ; flags
	db 2 ; items
	db "Equip@"
	db "Cancel@"

.RemoveMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 11, 7, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .RemoveMenuData
	db 1 ; default option

.RemoveMenuData:
	db STATICMENU_CURSOR | STATICMENU_NO_TOP_SPACING ; flags
	db 2 ; items
	db "Remove@"
	db "Cancel@"

BoonsListMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_WRAP | STATICMENU_CURSOR ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dbw 0, wBoonsListCount
	dba BoonsList_PlaceName
	dba BoonsList_PlaceSlot
	dba BoonsList_UpdateDescription

BoonsList_InitGFX:
; the Pack's screen, with the Boons label and the slot pips in the top bar
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	call DisableLCD
	ld hl, PackMenuGFX
	ld de, vTiles2
	lb bc, BANK(PackMenuGFX), 80
	call DecompressRequest2bpp
	ld de, BoonsLabelGFX
	ld hl, vTiles2 tile $60
	lb bc, BANK(BoonsLabelGFX), 5
	call Get2bpp
	hlcoord 0, 1
	ld bc, 11 * SCREEN_WIDTH
	ld a, $24
	rst ByteFill
	hlcoord 5, 1
	lb bc, 11, 15
	call ClearBox
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH
	ld a, $28
	rst ByteFill
	hlcoord 0, 0
	ld a, $60
	ld c, 5
.label
	ld [hli], a
	inc a
	dec c
	jr nz, .label
	call BoonsList_DrawPips
	farcall PlacePackGFX
	hlcoord 0, SCREEN_HEIGHT - 4 - 2
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	call EnableLCD
	farcall DrawPackGFX
	farjp Pack_InitColors

BoonsList_DrawPips:
; one pip per unlocked slot: the item icon if a boon is equipped there, a dot if not
	call GetBoonSlotCount
	ld b, a
	ld c, 0
	hlcoord BOONS_PIPS_X, 0
.pip
	push hl
	ld a, c
	call GetSlotBoon
	pop hl
	ld a, BOONS_PIP_EQUIPPED
	jr nc, .got_pip
	ld a, BOONS_PIP_EMPTY
.got_pip
	ld [hli], a
	inc c
	ld a, c
	cp b
	jr nz, .pip
	ret

BoonsList_PlaceName:
	push de
	ld a, [wMenuSelection]
	ld hl, BoonNames
	call GetNthString
	ld d, h
	ld e, l
	pop hl
	jmp PlaceString

BoonsList_PlaceSlot:
; "Slot N" under an equipped boon's name (de = the name's position + the menu's 8 columns)
	ld a, [wMenuSelection]
	call GetBoonSlot
	ret c
	ld hl, SCREEN_WIDTH - 3
	add hl, de
	push af
	push hl
	ld de, .SlotString
	rst PlaceString
	pop hl
	ld bc, .SlotStringEnd - .SlotString - 1
	add hl, bc
	pop af
	add '1'
	ld [hl], a
	ret

.SlotString: db "Slot @"
.SlotStringEnd:

BoonsList_UpdateDescription:
	hlcoord 0, 12
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	ld a, [wMenuSelection]
	cp -1
	jr z, .picture
	ld hl, BoonDescriptions
	call GetNthString
	ld d, h
	ld e, l
	hlcoord 1, 14
	rst PlaceString
	ld a, [wMenuSelection]
.picture
	farjp ShowPackBoonPicture

Boons_BuildList:
; wBoonsListCount and wBoonsList: the owned boons in BOON_* order, -1 after them
	ld hl, wBoonsList
	ld c, 0
.loop
	ld a, c
	push hl
	call CheckBoonOwned
	pop hl
	jr z, .next
	ld [hl], c
	inc hl
.next
	inc c
	ld a, c
	cp NUM_BOONS
	jr nz, .loop
	ld [hl], -1
	ld a, l
	sub LOW(wBoonsList)
	ld [wBoonsListCount], a
	ret

; ---------------------------------------------------------------- slots

GetBoonSlotCount::
; a = the number of unlocked slots: 1, +1 with BOON_SLOT2_BADGES badges, +1 with
; BOON_SLOT3_BADGES badges (Johto, Kanto and Hoenn together)
	assert wKantoBadges == wJohtoBadges + 1 && wHoennBadges == wKantoBadges + 1
	ld hl, wJohtoBadges
	ld b, 3
	call CountSetBits
	ld b, 1
	cp BOON_SLOT2_BADGES
	jr c, .done
	inc b
	cp BOON_SLOT3_BADGES
	jr c, .done
	inc b
.done
	ld a, b
	ret

GetSlotBoonTarget:
; a = the boon in slot [wBoonsTargetSlot], or -1. Preserves bc.
	ld a, [wBoonsTargetSlot]
	; fallthrough
GetSlotBoon:
; a = the boon in slot a; carry (and a = -1) if the slot is empty. Preserves bc, de.
	ld hl, wBoonSlots
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, BANK(wBoonSlots)
	call GetFarWRAMByte
	sub 1
	ret

SetSlotBoon:
; slot a holds wBoonSlots value c (BOON_* + 1, or 0)
	ld hl, wBoonSlots
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBoonSlots)
	ldh [rSVBK], a
	ld [hl], c
	pop af
	ldh [rSVBK], a
	ret

GetBoonSlot:
; a = the slot boon a is equipped in; carry if it isn't. Preserves de.
	inc a
	ld b, a
	ld c, 0
	ld hl, wBoonSlots
.loop
	ld a, BANK(wBoonSlots)
	call GetFarWRAMByte
	cp b
	ld a, c
	ret z ; nc
	inc hl
	inc c
	ld a, c
	cp MAX_BOON_SLOTS
	jr nz, .loop
	scf
	ret

EquipBoon:
; Equip boon a in slot [wBoonsTargetSlot]: taken out of any other slot, and the boon it
; conflicts with (BoonConflicts) unequipped
	push af
	call .Unequip
	pop af
	push af
	ld hl, BoonConflicts
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	cp -1
	call nz, .Unequip
	pop af
	inc a
	ld c, a
	ld a, [wBoonsTargetSlot]
	jr SetSlotBoon

.Unequip:
	call GetBoonSlot
	ret c
	ld c, 0
	jr SetSlotBoon

; ---------------------------------------------------------------- effects

BoonsAfterBattle::
; After a battle: the equipped status cures clear their statuses from the party.
	ld hl, BoonStatusCures
	ld c, 0 ; the statuses cured
.cure
	ld a, [hli]
	cp -1
	jr z, .got_cures
	call CheckBoon
	ld a, [hli]
	jr z, .cure
	or c
	ld c, a
	jr .cure

.got_cures
	ld a, c
	and a
	ret z
	cpl
	ld b, a
	ld a, [wPartyCount]
	and a
	ret z
	ld e, a
	ld hl, wPartyMon1Status
.mon
	ld a, [hl]
	and b
	ld [hl], a
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	dec e
	jr nz, .mon
	ret

BoonStatusCures:
; the boon, the statuses it cures
	db BOON_POISON_CURE,  1 << PSN
	db BOON_BURN_CURE,    1 << BRN
	db BOON_FREEZE_CURE,  1 << FRZ
	db BOON_PARLYZ_CURE,  1 << PAR
	db BOON_SLEEP_CURE,   SLP_MASK
	db BOON_MIRACLE_CURE, ALL_STATUS
	db -1

HealerCharmStep::
; Every HEALER_CHARM_STEPS steps with the Healer Charm boon: each party Pokemon that
; isn't fainted or an Egg heals 1/16 of its max HP (at least 1).
	ld a, BOON_HEALER_CHARM
	call CheckBoon
	ret z
	ld a, [wPartyCount]
	and a
	ret z
	ld hl, wPartyMon1HP
	ld de, wPartySpecies
.mon
	push af
	ld a, [de]
	inc de
	cp EGG
	jr z, .next
	push de
	push hl
	ld a, [hli]
	ld b, a
	ld c, [hl] ; bc = HP
	or c
	jr z, .done ; fainted
	inc hl
	ld a, [hli]
	ld d, a
	ld e, [hl] ; de = max HP
	push de
	ld h, d
	ld l, e
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld a, h
	or l
	jr nz, .got_heal
	inc l
.got_heal
	add hl, bc
	pop de
	; at most max HP
	ld a, e
	sub l
	ld a, d
	sbc h
	jr nc, .not_over
	ld h, d
	ld l, e
.not_over
	ld b, h
	ld c, l
	pop hl
	push hl
	ld [hl], b
	inc hl
	ld [hl], c
.done
	pop hl
	pop de
.next
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop af
	dec a
	jr nz, .mon
	ret

KeenEyeSkipsWildMon::
; Carry if the Keen Eye boon skips the wild Pokemon of level wCurPartyLevel: half the
; time when it's KEEN_EYE_LEVELS or more levels under the first party Pokemon that isn't
; fainted. Preserves bc, de, hl.
	ld a, BOON_KEEN_EYE
	call CheckBoon
	ret z ; nc
	push hl
	push bc
	push de
	ld a, [wPartyCount]
	ld d, a
	ld hl, wPartyMon1HP
	ld bc, PARTYMON_STRUCT_LENGTH
.lead
	ld a, d
	and a
	jr z, .no
	ld a, [hli]
	or [hl]
	dec hl
	jr nz, .got_lead
	add hl, bc
	dec d
	jr .lead

.got_lead
	ld bc, MON_LEVEL - MON_HP
	add hl, bc
	ld a, [wCurPartyLevel]
	add KEEN_EYE_LEVELS - 1
	jr c, .no
	cp [hl] ; carry if the wild level is KEEN_EYE_LEVELS or more under the lead's
	jr nc, .no
	call Random
	rrca ; carry half the time
	jr .done

.no
	and a
.done
	pop de
	pop bc
	pop hl
	ret

; ---------------------------------------------------------------- owning

CheckBoonOwned::
; nz if the player has boon a. Preserves bc, de.
	push bc
	call Boons_OwnedBit
	ld a, BANK(wBoonsOwned)
	call GetFarWRAMByte
	and b
	pop bc
	ret

Boons_OwnedBit:
; hl = boon a's byte in wBoonsOwned, b = its bit. Preserves de.
	ld hl, wBoonsOwned
	ld c, a
	srl a
	srl a
	srl a
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, c
	and 7
	ld b, 1
	ret z
.shift
	sla b
	dec a
	jr nz, .shift
	ret

Boons_SetOwned:
; the player gets boon a
	call Boons_OwnedBit
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBoonsOwned)
	ldh [rSVBK], a
	ld a, [hl]
	or b
	ld [hl], a
	pop af
	ldh [rSVBK], a
	ret

AnyBoonOwned::
; nz if the player has any boon
	ld hl, wBoonsOwned
	ld c, BOON_BYTES
.loop
	ld a, BANK(wBoonsOwned)
	call GetFarWRAMByte
	and a
	ret nz
	inc hl
	dec c
	jr nz, .loop
	ret

GiveBoon::
; special: the player gets boon [wScriptVar]
	ld a, [wScriptVar]
	jr Boons_SetOwned

CheckBoonOwnedScript::
; special: wScriptVar = TRUE if the player has boon [wScriptVar]
	ld a, [wScriptVar]
	call CheckBoonOwned
	ld a, FALSE
	jr z, .done
	inc a
.done
	ld [wScriptVar], a
	ret

GiveAllBoons::
; special (the test room): the player gets every boon
	ld c, 0
.loop
	push bc
	ld a, c
	call Boons_SetOwned
	pop bc
	inc c
	ld a, c
	cp NUM_BOONS
	jr nz, .loop
	ret

BoonNames:
; BOON_* order
	list_start
	li "Amulet Coin"
	li "Lure"
	li "Cleanse"
	li "Incubator"
	li "Shiny Charm"
	li "Exp. Charm"
	li "Catch Charm"
	li "Pickup"
	li "HP Charm"
	li "Atk. Charm"
	li "Def. Charm"
	li "Speed Charm"
	li "Sp.Atk Charm"
	li "Sp.Def Charm"
	li "Macho Charm"
	li "Smoke Charm"
	li "Ever Charm"
	li "Poison Cure"
	li "Burn Cure"
	li "Freeze Cure"
	li "Paralyz Cure"
	li "Sleep Cure"
	li "Miracle Cure"
	li "Healer Charm"
	li "Green Thumb"
	li "Alpha Charm"
	li "Oval Charm"
	li "Soothe Charm"
	li "Keen Eye"
	li "Compound Ch."
	li "Pedigree"
	li "Silent Step"
	assert_list_length NUM_BOONS

BoonDescriptions:
; BOON_* order; two lines of up to 18 characters
	db   "Doubles the prize"
	next "money from battles@"
	db   "More wild #mon"
	next "encounters.@"
	db   "Fewer wild #mon"
	next "encounters.@"
	db   "Eggs hatch in"
	next "half the steps.@"
	db   "Shiny #mon are"
	next "more common.@"
	db   "#mon earn 1.25x"
	next "Exp. from battles.@"
	db   "Wild #mon are"
	next "easier to catch.@"
	db   "Your partner finds"
	next "items more often.@"
	db   "4 more HP EVs"
	next "per foe defeated.@"
	db   "4 more Attack EVs"
	next "per foe defeated.@"
	db   "4 more Defense EVs"
	next "per foe defeated.@"
	db   "4 more Speed EVs"
	next "per foe defeated.@"
	db   "4 more Sp.Atk EVs"
	next "per foe defeated.@"
	db   "4 more Sp.Def EVs"
	next "per foe defeated.@"
	assert TRAINING_CHARM_EVS == 4 ; the descriptions' number
	db   "Doubles the EVs"
	next "#mon gain.@"
	db   "Always get away"
	next "from wild #mon.@"
	db   "Stops #mon from"
	next "evolving.@"
	db   "Cures poison after"
	next "each battle.@"
	db   "Cures burns after"
	next "each battle.@"
	db   "Cures freezing"
	next "after each battle.@"
	db   "Cures paralysis"
	next "after each battle.@"
	db   "Cures sleep after"
	next "each battle.@"
	db   "Cures all status"
	next "after each battle.@"
	db   "Heals #mon a"
	next "bit as you walk.@"
	db   "Trees give twice"
	next "as much fruit.@"
	db   "Alpha #mon"
	next "appear more often.@"
	db   "The Day-Care finds"
	next "Eggs more often.@"
	db   "#mon grow"
	next "friendly faster.@"
	db   "Weak wild #mon"
	next "appear less often.@"
	db   "Wild #mon hold"
	next "items more often.@"
	db   "Wild #mon are"
	next "better raised.@"
	db   "Wild #mon are"
	next "slower to notice.@"

BoonConflicts:
; BOON_* order: the boon unequipped when this one is equipped (-1: none)
	db -1           ; BOON_AMULET_COIN
	db BOON_CLEANSE ; BOON_LURE
	db BOON_LURE    ; BOON_CLEANSE
	db -1           ; BOON_INCUBATOR
	db -1           ; BOON_SHINY_CHARM
	db -1           ; BOON_EXP_CHARM
	db -1           ; BOON_CATCH_CHARM
	db -1           ; BOON_PICKUP
	db -1           ; BOON_HP_CHARM
	db -1           ; BOON_ATK_CHARM
	db -1           ; BOON_DEF_CHARM
	db -1           ; BOON_SPD_CHARM
	db -1           ; BOON_SAT_CHARM
	db -1           ; BOON_SDF_CHARM
	db -1           ; BOON_MACHO_CHARM
	db -1           ; BOON_SMOKE_CHARM
	db -1           ; BOON_EVER_CHARM
	db -1           ; BOON_POISON_CURE
	db -1           ; BOON_BURN_CURE
	db -1           ; BOON_FREEZE_CURE
	db -1           ; BOON_PARLYZ_CURE
	db -1           ; BOON_SLEEP_CURE
	db -1           ; BOON_MIRACLE_CURE
	db -1           ; BOON_HEALER_CHARM
	db -1           ; BOON_GREEN_THUMB
	db -1           ; BOON_ALPHA_CHARM
	db -1           ; BOON_OVAL_CHARM
	db -1           ; BOON_SOOTHE_CHARM
	db -1           ; BOON_KEEN_EYE
	db -1           ; BOON_COMPOUND_CHARM
	db -1           ; BOON_PEDIGREE
	db -1           ; BOON_SILENT_STEP
	assert @ - BoonConflicts == NUM_BOONS

BoonsLabelGFX:
INCBIN "gfx/pack/boons_label.2bpp"
