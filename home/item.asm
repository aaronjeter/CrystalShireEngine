DoItemEffect::
	farjp _DoItemEffect

CheckTossableItem::
	push hl
	push de
	push bc
	farcall _CheckTossableItem
	jmp PopBCDEHL

; TossItem, ReceiveItem and CheckItem switch to the Pack's WRAM bank themselves (and back):
; a caller that left another WRAM bank active would otherwise read or write the lists at
; the same addresses in that bank (bank 2 holds the event flags there).
	assert BANK(wNumItems) == BANK(wPCItems) && BANK(wNumItems) == BANK(wKeyItems) && BANK(wNumItems) == BANK(wTMsHMs), \
		"the Pack, the PC's items and the TMs/HMs share one WRAM bank"

TossItem::
	push hl
	push de
	push bc
	ldh a, [hROMBank]
	push af
	ldh a, [rSVBK]
	push af
	ld a, BANK(wNumItems)
	ldh [rSVBK], a
	ld a, BANK(_TossItem)
	rst Bankswitch

	call _TossItem

	jr RestoreItemBanks

ReceiveItem::
	push hl
	push de
	push bc
	ldh a, [hROMBank]
	push af
	ldh a, [rSVBK]
	push af
	ld a, BANK(wNumItems)
	ldh [rSVBK], a
	ld a, BANK(_ReceiveItem)
	rst Bankswitch

	call _ReceiveItem

	jr RestoreItemBanks

ItemIsMail_a::
; No item is Mail: always returns nc.
	and a
	ret

CheckItem::
; [wCurItem] = item *ID* to check.
	push hl
	push de
	push bc
	ldh a, [hROMBank]
	push af
	ldh a, [rSVBK]
	push af
	ld a, BANK(wNumItems)
	ldh [rSVBK], a
	ld a, BANK(_CheckItem)
	rst Bankswitch

	call _CheckItem

RestoreItemBanks:
; the flags (carry) are the result: ld and ldh keep them
	pop bc
	ld a, b
	ldh [rSVBK], a
	pop bc
	ld a, b
	rst Bankswitch
	jmp PopBCDEHL

GetPocketIndexHigh::
; h = the high byte of the item indexes in pocket [wCurPocket]
	push af
	push de
	ld a, [wCurPocket]
	ld e, a
	ld d, 0
	ld hl, PocketIndexHighs
	add hl, de
	ld h, [hl]
	pop de
	pop af
	ret

PocketIndexHighs:
; entries correspond to *_POCKET constants
	table_width 1
	db HIGH(1)                   ; ITEM_POCKET
	db HIGH(FIRST_MEDICINE_ITEM) ; MEDICINE_POCKET
	db HIGH(FIRST_BALL_ITEM)     ; BALL_POCKET
	db HIGH(FIRST_BERRY_ITEM)    ; BERRY_POCKET
	db HIGH(FIRST_HELD_ITEM)     ; HELD_POCKET
	db HIGH(FIRST_TRAINING_ITEM) ; TRAINING_POCKET
	db HIGH(FIRST_TMHM_ITEM)     ; TM_HM_POCKET
	db HIGH(FIRST_KEY_ITEM)      ; KEY_ITEM_POCKET
	db HIGH(FIRST_TREASURE_ITEM) ; TREASURE_POCKET
	assert_table_length NUM_POCKETS
