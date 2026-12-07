UpgradeLoadedSave::
; After a save is loaded: UpgradeMonFlags, then RepairPack.
	farcall UpgradeMonFlags
	ldh a, [rSVBK]
	push af
	ld a, BANK(wNumItems)
	ldh [rSVBK], a
	call RepairPack
	pop af
	ldh [rSVBK], a
	ret

RepairPack:
; Rewrite each of the Pack's 2-byte lists (PackRepairLists) without the
; entries that can't be real: a quantity of 0 or above MAX_ITEM_STACK, or an
; item outside its pocket. The list ends at its count, its capacity or the
; first -1, whichever comes first; the count and the -1 are written again.
; wStringBuffer1 and wStringBuffer1 + 1 hold the list's low byte bounds.
	ld hl, PackRepairLists
.list
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	ret z
	ld a, [hli]
	ld [wStringBuffer1], a
	ld a, [hli]
	ld [wStringBuffer1 + 1], a
	ld a, [hli]
	ld b, a ; capacity
	push hl
	ld h, d
	ld l, e
	call RepairPackList
	pop hl
	jr .list

RepairPackList:
; hl = a list's count byte, b = its capacity
	ld a, [hl]
	cp b
	jr nc, .got_limit
	ld b, a
.got_limit
	push hl
	inc hl
	ld d, h
	ld e, l ; de = where the next kept entry goes
	ld c, 0 ; entries kept
	inc b
.loop
	dec b
	jr z, .done
	ld a, [hli]
	cp -1
	jr z, .done
	push bc
	ld c, a ; the item's low byte
	ld a, [hli] ; the quantity
	ld b, a
	and a
	jr z, .drop
	cp MAX_ITEM_STACK + 1
	jr nc, .drop
	ld a, [wStringBuffer1]
	ld b, a
	ld a, c
	cp b
	jr c, .drop ; below the pocket's first item
	ld a, [wStringBuffer1 + 1]
	ld b, a
	ld a, c
	cp b
	jr nc, .drop ; past its last item
	dec hl
	ld a, [hli]
	ld b, a ; the quantity
	ld a, c
	ld [de], a
	inc de
	ld a, b
	ld [de], a
	inc de
	pop bc
	inc c
	jr .loop

.drop
	pop bc
	jr .loop

.done
	ld a, -1
	ld [de], a
	pop hl
	ld [hl], c
	ret

PackRepairLists:
; the list's count byte, its first and last+1 low bytes, its capacity
	table_width 5
	dw wNumItems
	db 1, NUM_ITEM_POCKET + 1, MAX_ITEMS
	dw wNumMedicine
	db 0, NUM_MEDICINE_POCKET, MAX_MEDICINE
	dw wNumBerries
	db 0, NUM_BERRY_POCKET, MAX_BERRIES
	dw wNumHeldItems
	db 0, NUM_HELD_POCKET, MAX_HELD
	dw wNumTrainingItems
	db 0, NUM_TRAINING_POCKET, MAX_TRAINING
	dw wNumTreasures
	db 0, NUM_TREASURE_POCKET, MAX_TREASURES
	dw wNumBalls
	db 0, NUM_BALL_ITEM_POCKET, MAX_BALLS
	assert_table_length 7
	dw 0
