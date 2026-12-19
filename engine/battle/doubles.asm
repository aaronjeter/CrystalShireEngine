; Double (2v2) and triple (3v3) battles, and raids: the parts that run only when
; wDoubleBattle is set (BATTLE_TRIPLES: a triple battle or a raid). In the "Battle Core" section,
; so it can call the core routines directly.

InitDoubleBattleSlots:
; Double and triple battles, before any lead is sent out: copy the fresh live variables of
; each side (as ClearBattleRAM and InitEnemyTrainer left them) into each of its slots, so a
; battler swapped in for the first time starts from the same state as the first lead.
	ld a, [wDoubleBattle]
	and a
	ret z
	farcall InitBattlerSlots
	farcall RaidInitSlots
	ld a, 1 ; the leads' entrance abilities run together (DoublesLeadAbilities)
	ld [wDoublesDeferEntrance], a
	farjp DoublesEnterScreen ; the trainers slide out; the double battle screen

SendOutSecondEnemyLead:
; Double and triple battles, after E1 was sent out: send the next OT mons with HP into E2 and
; E3 (or mark them empty; not a closed slot), then load E1 back. Their entrance abilities run
; later (DoublesLeadAbilities). A raid's boss is alone, in its own slot (RaidInitSlots).
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, [wRaidFlags]
	and a
	ret nz
	ld a, [wCurOTMon]
	ld d, a ; E1's mon
	ld e, a ; E2's, once it's out
	ld c, BATTLER_SLOT_E2
	call .lead
	ld c, BATTLER_SLOT_E3
	call .lead
	ld a, BATTLER_SLOT_E1
	farjp SwapInBattlerSlot

.lead
	ld a, c
	call DoublesIsSlotEmpty
	ret nz
	ld b, -1
	ld hl, wOTPartyMon1HP
.find
	inc b
	ld a, [wOTPartyCount]
	cp b
	jr z, .none
	ld a, b
	cp d
	jr z, .next
	cp e
	jr z, .next
	ld a, [hli]
	or [hl]
	dec hl
	jr nz, .found
.next
	push de
	ld de, PARTYMON_STRUCT_LENGTH
	add hl, de
	pop de
	jr .find

.none
	ld a, c
	jp MarkBattlerSlotEmpty

.found
	ld e, b
	push de
	push bc
	ld a, c
	farcall SwapInBattlerSlot
	pop bc
	ld a, b
	inc a
	ld [wEnemySwitchMonIndex], a
	call PrepareEnemySendIn
	call EnemySwitch_SetMode
	xor a
	ld [wEnemySwitchMonIndex], a
	ld [wEnemyIsSwitching], a ; BattleTurn clears it for the loaded battler only
	pop de
	ret

SendOutSecondPlayerLead:
; Double and triple battles, after P1 was sent out: send the next fit party mons into P2 and
; P3 (or mark them empty: the player has fewer; not a closed slot), then load P1 back. Every
; enemy lead has faced every player lead (EXP).
	ld a, [wDoubleBattle]
	and a
	ret z
	ld c, BATTLER_SLOT_P2
	call .lead
	ld c, BATTLER_SLOT_P3
	call .lead
	ld a, BATTLER_SLOT_P1
	farcall SwapInBattlerSlot
	ld a, [wFieldMons]
	ld [wBattleParticipantsNotFainted], a
	ld [wBattleParticipantsIncludingFainted], a
	ld e, a
	ld c, BATTLER_SLOT_E2
	call .participants
	ld c, BATTLER_SLOT_E3
	call .participants
	jr DrawLoadedBattlers

.participants
	ld a, c
	call DoublesIsSlotEmpty
	ret nz
	ld hl, BSLOT_PARTICIPANTS
	farcall WriteBattlerSlotByte
	ld a, c
	ld hl, BSLOT_PARTICIPANTS_ALL
	farjp WriteBattlerSlotByte

.lead
; the search goes on from the mon of the lead sent out last (the loaded one)
	ld a, c
	call DoublesIsSlotEmpty
	ret nz
	ld a, [wCurBattleMon]
	ld [wCurPartyMon], a
.find
	ld hl, wCurPartyMon
	inc [hl]
	ld a, [wPartyCount]
	cp [hl]
	jr z, .none
	push bc
	call CheckIfCurPartyMonIsFitToFight
	pop bc
	jr z, .find

	ld a, c
	farcall SwapInBattlerSlot
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	inc a
	ld hl, wPartySpecies - 1
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld [wCurPartySpecies], a
	ld [wTempBattleMonSpecies], a
	call InitBattleMon
	call ResetPlayerStatLevels
	call SendOutMonText
	call PreparePlayerSendIn
	jp PlayerMonEntersField

.none
	ld a, c
	; fallthrough

MarkBattlerSlotEmpty:
; a = slot: it has no battler. Update wFieldMons.
	farcall BattlerSlotMask
	ld hl, wEmptyBattlerSlots
	or [hl]
	ld [hl], a
	farjp UpdateFieldMons

DoublesLeadAbilities:
; Double battles, at the start: every lead's entrance ability, in Speed order.
; Returns nz in a double battle (DoBattle then goes to the turn loop), z in singles.
	ld a, [wDoubleBattle]
	and a
	ret z
	xor a
	ld [wDoublesDeferEntrance], a
	ld a, [wEmptyBattlerSlots]
	cpl
	and ALL_BATTLER_SLOTS
	ld [wDoublesNewMons], a
	call DoublesEntrances
	or 1
	ret

DrawLoadedBattlers:
; Redraw the double battle screen: the four pics and HP boxes (doubles_screen.asm). Its pics
; are reloaded only when they changed; move animations may have drawn over the screen.
	farjp DoublesRefreshScreen

; ---------------------------------------------------------------- the doubles turn (2B)

DoublesBattleTurn:
; BattleTurn for double battles. Returns when the battle ends.
.loop
	call DoublesTurnStart
	call DoublesAIChooseMoves
	call DoublesPlayerChoices
	jr c, .done
	call DoublesAIDecisions
	call DoublesAddFieldParticipants
	call SetEnemyTurn
	call DoublesCheckFaints ; an AI switch-in that fainted from Spikes
	jr c, .done
	call DoublesDetermineOrder
	call DoublesRunActions
	jr c, .done
	call DoublesBetweenTurnEffects
	jr c, .done
	call DoublesReplaceFainted
	jr nc, .loop
.done
	; the battle ended: write the player's battlers back to the party
	jp DoublesUpdatePlayersInParty

DoublesTurnStart:
; Nobody is switching or has flinched; Speed order for the start-of-turn handlers.
	xor a
	ld [wBattleHasJustStarted], a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ld [wDoublesEnemyItemUsed], a
	ld [wDoublesActed], a
	ld hl, wRaidFlags
	ld a, [hl]
	and RAID_BATTLE | RAID_CAN_LOSE ; the others last a turn
	ld [hl], a
	ld hl, .reset
	call DoublesForEachSlot
	call DoublesComputeSpeedOrder
	farcall ClearWideGuard
	farcall SnapshotTurnStartMons ; for Speed Boost
	call HandleBerserkGene
	jr DoublesUpdatePlayersInParty

.reset
	xor a
	ld [wPlayerIsSwitching], a
	ld [wEnemyIsSwitching], a
	ld hl, wPlayerLastDamage ; Counter and Mirror Coat count this turn's hits only
	ld [hli], a
	ld [hli], a
	ld hl, wEnemyLastDamage
	ld [hli], a
	ld [hl], a
	; Helping Hand and Follow Me last one turn
	ld hl, wPlayerSubStatus5
	res SUBSTATUS_HELPED, [hl]
	res SUBSTATUS_CENTER, [hl]
	ld hl, wEnemySubStatus5
	res SUBSTATUS_HELPED, [hl]
	res SUBSTATUS_CENTER, [hl]
	jmp ResetTurnFlinches

DoublesUpdatePlayersInParty:
; UpdateBattleMonInParty for each of the player's battlers.
	ld hl, .update
	jr DoublesForEachSlot

.update
	bit BATTLER_SLOT_ENEMY_F, c
	ret nz
	jmp UpdateBattleMonInParty

DoublesAddFieldParticipants:
; Every enemy battler has faced the player's battlers on the field (EXP).
	ld hl, .add
	jr DoublesForEachSlot

.add
	bit BATTLER_SLOT_ENEMY_F, c
	ret z
	ld a, [wFieldMons]
	ld b, a
	ld hl, wBattleParticipantsNotFainted
	or [hl]
	ld [hl], a
	ld a, b
	ld hl, wBattleParticipantsIncludingFainted
	or [hl]
	ld [hl], a
	ret

DoublesRemoveParticipant:
; The player's party mon a fainted: it no longer gets EXP from any enemy battler.
	ld b, a
	inc b
	ld a, 1 << 7
.mask
	rlca
	dec b
	jr nz, .mask
	cpl
	ld [wDoublesTemp], a
	ld hl, .remove
	jr DoublesForEachSlot

.remove
	bit BATTLER_SLOT_ENEMY_F, c
	ret z
	ld a, [wDoublesTemp]
	ld hl, wBattleParticipantsNotFainted
	and [hl]
	ld [hl], a
	ret

DoublesForEachSlot:
; For each slot with a battler, in slot order: load it, set hBattleTurn to its side and call
; hl with c = the slot.
	ld c, 0
.loop
	ld a, c
	call DoublesIsSlotEmpty
	jr nz, .next
	push hl
	push bc
	call DoublesSwapIn
	call DoublesSetTurn
	call _hl_
	pop bc
	pop hl
.next
	inc c
	ld a, c
	cp NUM_BATTLER_SLOTS
	jr nz, .loop
	ret

DoublesForEachBattler:
; ForEachBattler in double battles: routine hl for each battler in Speed order
; (wDoublesSpeedOrder), loaded with a foe and with hBattleTurn set.
	ld d, h
	ld e, l
DoublesForEachBattlerPair:
; ForEachBattlerPair in double battles: hl for the player's battlers, de for the enemy's.
	call DoublesSetRoutines
	ld c, 0
.loop
	push bc
	ld hl, wDoublesSpeedOrder
	ld b, 0
	add hl, bc
	ld a, [hl]
	cp $ff
	jr z, .next
	call DoublesIsSlotEmpty
	jr nz, .next
	call DoublesCallRoutine
.next
	pop bc
	inc c
	ld a, c
	cp NUM_BATTLERS
	jr nz, .loop
	ret

DoublesForEachSide:
; ForEachSide in double battles: hl for the player's side, de for the enemy's, once each,
; with a battler of that side loaded (side state is shared).
	call DoublesSetRoutines
	ld a, BATTLER_SLOT_P1
	call .side
	ld a, BATTLER_SLOT_E1
.side
	call DoublesIsSlotEmpty
	jr z, DoublesCallRoutine
	inc a
	call DoublesIsSlotEmpty
	jr z, DoublesCallRoutine
	inc a
	call DoublesIsSlotEmpty
	jr z, DoublesCallRoutine
	dec a
	dec a
DoublesCallRoutine:
; Load slot a with a foe and call its side's routine (wDoublesRoutines) with hBattleTurn set.
	ld c, a
	call DoublesSwapIn
	call DoublesLoadFoeFor
	ld hl, wDoublesRoutines
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_routine
	inc hl
	inc hl
.got_routine
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call DoublesSetTurn
	jp hl

DoublesCallForSlot::
; Call hl (the player's side) or de (the enemy's) for the battler in slot c, if there is one,
; loaded with a foe and with hBattleTurn set.
	ld a, c
	call DoublesIsSlotEmpty
	ret nz
	call DoublesSetRoutines
	ld a, c
	jr DoublesCallRoutine

DoublesSetRoutines:
	ld a, l
	ld [wDoublesRoutines], a
	ld a, h
	ld [wDoublesRoutines + 1], a
	ld a, e
	ld [wDoublesRoutines + 2], a
	ld a, d
	ld [wDoublesRoutines + 3], a
	ret

; ---------------------------------------------------------------- choosing

DoublesAIChooseMoves:
; Each enemy battler chooses a move and a target (DoublesAIChooseMove, the doubles AI).
	xor a
	ld [wDoublesAIDoomed], a
	ld hl, wDoublesAIPlan
rept BATTLER_SIDE_SLOTS
	ld [hli], a
endr
	ld c, BATTLER_SLOT_E1
.loop
	ld a, c
	call DoublesIsSlotEmpty
	jr nz, .next
	push bc
	call DoublesSwapIn
	farcall DoublesAIChooseMove
	pop bc
.next
	inc c
	ld a, c
	cp NUM_BATTLER_SLOTS
	jr nz, .loop
	ret

DoublesPlayerChoices:
; The player's battlers choose their actions, P1 first. B on a later one's battle menu goes
; back to the last one before it that chose a move at its menu, if no item or switch came
; between (wDoublesP1Chose: the mask of those slots). Carry if the battle ended.
	xor a
	ld [wDoublesP1Chose], a
	ld c, BATTLER_SLOT_P1
.loop
	ld a, [wDoublesP1Chose]
	ld [wDoublesMenuBack], a
	push bc
	ld a, c
	call DoublesChooseAction
	pop bc
	jr c, .ended
	ld hl, wDoublesMenuBack
	bit 7, [hl]
	jr nz, .back
	inc c
	ld a, c
	cp BATTLER_SLOT_P1 + BATTLER_SIDE_SLOTS
	jr nz, .loop
	and a
.ended
	ld a, 0 ; no-optimize a = 0 (keep the carry)
	ld [wDoublesMenuBack], a
	ld [wDoublesChooser], a
	ret

.back
	ld hl, wDoublesP1Chose
.previous
	dec c
	ld a, c
	call DoublesSlotMask
	and [hl]
	jr z, .previous
	xor [hl]
	ld [hl], a
	jr .loop

DoublesChooseAction:
; The player's battler in slot a chooses: the battle menu (items and switches take effect
; there), then a target for a move. Carry if the battle ended; nc with bit 7 of
; wDoublesMenuBack set if B went back.
	call DoublesIsSlotEmpty
	ret nz ; nc
	ld c, a
	inc a
	ld [wDoublesChooser], a ; its HP box is marked
	ld a, c
	call DoublesSwapIn
	call DoublesLoadFoeFor
	call DrawLoadedBattlers
	call CheckPlayerLockedIn
	jr c, .parse
.menu
	call BattleMenu
	jr nc, .chosen
	ld a, [wDoublesMenuBack]
	bit 7, a
	jr z, .ended
	and a
	ret

.chosen
	ld a, [wBattleEnded]
	and a
	jr nz, .ended
	ld a, [wForcedSwitch]
	and a
	jr nz, .ended
.parse
	call ParsePlayerAction
	push af
	call ClearSprites
	pop af
	jr nz, .menu
	ld a, [wBattlePlayerAction]
	and a ; BATTLEPLAYERACTION_USEMOVE?
	jr nz, .store ; a switch or an item
	call CheckPlayerLockedIn
	jr c, .store_move ; keeps its target
	farcall DoublesChooseTarget
	jr c, .menu
	ld a, [wAreaSlots]
	call DoublesSlotMask
	ld hl, wDoublesP1Chose
	or [hl]
	jr .store_chose
.store_move
	ld a, [wDoublesP1Chose]
.store_chose
	ld [wDoublesP1Chose], a
	xor a ; BATTLEPLAYERACTION_USEMOVE
	jr .store_action
.store
	ld b, a
	xor a ; an item or a switch: B can't go back past it
	ld [wDoublesP1Chose], a
	ld a, b
.store_action
	ld b, a
	ld a, [wAreaSlots]
	ld hl, wDoublesActions
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld [hl], b
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ret

.ended
	scf
	ret

DoublesAIDecisions:
; Each enemy battler: the AI's switch or item (one item per side per turn), else its move
; is parsed. Sets the enemy slots' wDoublesActions.
	xor a
	ld [wDoublesEnemyItemUsed], a
	ld c, BATTLER_SLOT_E1
.loop
	ld a, c
	call DoublesIsSlotEmpty
	jr nz, .next
	push bc
	call DoublesSwapIn
	call DoublesLoadFoeFor
	call SetEnemyTurn
	ld a, [wCurEnemyMove]
	inc a
	ld b, BATTLEPLAYERACTION_USEITEM
	jr z, .got_action ; it already used Pursuit on a switching battler
	farcall AI_SwitchOrTryItem
	ld b, BATTLEPLAYERACTION_USEMOVE
	jr nc, .move
	ld b, BATTLEPLAYERACTION_USEITEM
	ld a, [wEnemyIsSwitching]
	and a
	jr nz, .switched
	ld a, 1
	ld [wDoublesEnemyItemUsed], a
	jr .got_action
.switched
	push bc
	farcall UpdateFieldMons
	pop bc
	jr .got_action
.move
	push bc
	call ParseEnemyAction
	pop bc
.got_action
	pop de
	push de
	ld hl, wDoublesActions
	ld d, 0
	add hl, de
	ld [hl], b
	pop bc
.next
	inc c
	ld a, c
	cp NUM_BATTLER_SLOTS
	jr nz, .loop
	ret

; ---------------------------------------------------------------- order

DoublesDetermineOrder:
; The turn's action list (wBattleActions): the battlers with their actions, ordered by move
; class (a switch or an item first, then move priority), Quick Claw, then Speed, with random
; ties. Fixed for the turn. A raid boss's extra actions are entries of the empty enemy slots
; (RaidExtraAction). Singles keeps DetermineMoveOrder.
	ld hl, wBattleActions
	lb bc, 0, BATTLER_SLOT_P1 ; b = count, c = slot
.loop
	ld a, c
	call DoublesIsSlotEmpty
	jr nz, .empty
	ld [hl], c
	inc hl
	push hl
	ld hl, wDoublesActions
	ld e, c
	ld d, 0
	add hl, de
	ld a, [hl]
	pop hl
	ld [hli], a
	inc b
	push hl
	push bc
	ld a, c
	call DoublesTurnKeys
	pop bc
	pop hl
	jr .next
.empty
	farcall RaidExtraAction
.next
	inc c
	ld a, c
	cp NUM_BATTLER_SLOTS
	jr nz, .loop
	ld a, b
	ld [wNumBattleActions], a
	ld hl, wBattleActions
	ld e, 2
	jr DoublesSortSlots

DoublesComputeSpeedOrder:
; wDoublesSpeedOrder = the slots with a battler, fastest first (random ties), $ff after them.
	ld hl, wDoublesSpeedOrder
	ld a, $ff
rept NUM_BATTLERS - 1
	ld [hli], a
endr
	ld [hl], a
	ld hl, wDoublesSpeedOrder
	lb bc, 0, BATTLER_SLOT_P1
.loop
	ld a, c
	call DoublesIsSlotEmpty
	jr nz, .next
	ld [hl], c
	inc hl
	inc b
	push hl
	push bc
	ld a, c
	call DoublesSpeedKeys
	pop bc
	pop hl
.next
	inc c
	ld a, c
	cp NUM_BATTLER_SLOTS
	jr nz, .loop
	ld hl, wDoublesSpeedOrder
	ld e, 1
	; fallthrough

DoublesSortSlots:
; Sort the b entries at hl (e bytes each, the slot first) by their keys
; (wDoublesOrderKeys), highest first.
	ld a, b
	cp 2
	ret c
	dec a
	ld d, a ; comparisons per pass
	ld b, a ; passes
.pass
	push bc
	push hl
	ld c, d
.pair
	push bc
	push de
	push hl
	ld b, [hl]
	ld a, l
	add e
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, b
	ld b, [hl]
	call DoublesCompareKeys
	pop hl
	pop de
	jr nc, .no_swap
	push hl
	push de
	ld b, e
	ld a, l
	add e
	ld e, a
	ld a, h
	adc 0
	ld d, a
.swap
	ld a, [de]
	ld c, [hl]
	ld [hli], a
	ld a, c
	ld [de], a
	inc de
	dec b
	jr nz, .swap
	pop de
	pop hl
.no_swap
	ld a, l
	add e
	ld l, a
	adc h
	sub l
	ld h, a
	pop bc
	dec c
	jr nz, .pair
	pop hl
	pop bc
	dec b
	jr nz, .pass
	ret

DoublesCompareKeys:
; Carry if slot b goes before slot a: higher keys, or equal keys and a coin flip.
; Preserves bc.
	push bc
	call DoublesKeyAddr
	ld d, h
	ld e, l
	ld a, b
	call DoublesKeyAddr
	ld b, 4
.loop
	ld a, [de]
	cp [hl]
	jr nz, .done
	inc de
	inc hl
	dec b
	jr nz, .loop
	call BattleRandom
	cp 50 percent + 1
.done
	pop bc
	ret

DoublesKeyAddr:
; hl = the keys of slot a. Preserves bc and de.
	slot_bits
	cp BATTLER_SLOT_E1
	jr c, .got_index
	dec a
.got_index
	add a
	add a
	add LOW(wDoublesOrderKeys)
	ld l, a
	adc HIGH(wDoublesOrderKeys)
	sub l
	ld h, a
	ret

DoublesSpeedKeys:
; Keys of slot a for the Speed order: 0, 0, Speed.
	call DoublesLoadForKeys
	xor a
	ld [hli], a
	ld [hli], a
	jr DoublesSpeedKey

DoublesTurnKeys:
; Keys of slot a for the turn order: move class ($ff: a switch or an item, else the move's
; priority with Prankster/Gale Wings), Quick Claw (1 if it activated), Speed.
	call DoublesLoadForKeys
	push hl
	ld b, 0
	ld hl, wDoublesActions
	add hl, bc
	ld a, [hl]
	and a ; BATTLEPLAYERACTION_USEMOVE?
	ld a, $ff
	jr nz, .got_class
	ldh a, [hBattleTurn]
	and a
	ld a, [wCurPlayerMove]
	ld hl, wBattleMonAbility
	jr z, .got_move
	ld a, [wCurEnemyMove]
	ld hl, wEnemyMonAbility
.got_move
	push hl
	push af
	call GetMovePriority
	ld b, a
	pop af
	pop hl
	call ApplyPrankster
	ld a, b
.got_class
	pop hl
	ld [hli], a
	push hl
	ld a, HELD_QUICK_CLAW
	farcall UserHasHeldEffect
	jr nz, .no_claw
	call BattleRandom
	cp c
	ld a, 1
	jr c, .got_claw
.no_claw
	xor a
.got_claw
	pop hl
	ld [hli], a
DoublesSpeedKey:
	push hl
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonSpeed
	jr z, .got_speed
	ld hl, wEnemyMonSpeed
.got_speed
	call GetTurnOrderSpeed
	farcall TrickRoomKey ; the slower ones first in Trick Room
	pop hl
	ld a, b
	ld [hli], a
	ld [hl], c
	ret

DoublesLoadForKeys:
; Load slot a and set hBattleTurn to its side; hl = its keys, c = the slot.
	ld c, a
	call DoublesSwapIn
	call DoublesSetTurn
	ld a, c
	jr DoublesKeyAddr

; ---------------------------------------------------------------- running the turn

DoublesRunActions:
; Run the action list in order. Carry if the battle ended.
	xor a
	ld [wCurBattleAction], a
	ld [wDoublesActed], a
.loop
	ld a, [wCurBattleAction]
	ld hl, wNumBattleActions
	cp [hl]
	jr z, .done
	add a
	ld hl, wBattleActions
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hli]
	ld c, a
	ld b, [hl]
	call DoublesRunAction
	ret c
	call DoublesBreakAttack
	ret c
	ld hl, wCurBattleAction
	inc [hl]
	jr .loop

.done
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ret

DoublesRunAction:
; Slot c's action b: its move against its target (if it hasn't fainted), the faints, then
; its residual damage (a raid boss's after its last action). Carry if the battle ended.
	farcall RaidStartAction
DoublesRunMove:
	ld a, c
	call DoublesIsSlotEmpty
	ret nz ; nc: it fainted earlier this turn
	call DoublesSwapIn
	push bc
	call DoublesLoadTarget
	pop bc
	jr nc, .got_target
	ld b, BATTLEPLAYERACTION_USEITEM ; no foe is out: no move
.got_target
	call DoublesSetWentFirst
	farcall RaidBossActsAgain
	jr c, .not_done ; (it can still flinch)
	ld a, c
	call DoublesSlotMask
	ld hl, wDoublesActed
	or [hl]
	ld [hl], a
.not_done
	farcall DoublesSpreadSetup
	push bc
	call DrawLoadedBattlers
	pop bc
	push bc
	bit BATTLER_SLOT_ENEMY_F, c
	jr nz, .enemy
	ld a, b
	ld [wBattlePlayerAction], a
	call SetPlayerTurn
	call EndUserDestinyBond
	farcall DoPlayerTurn
	jr .moved

.enemy
	ld a, b
	and a ; BATTLEPLAYERACTION_USEMOVE?
	jr nz, .moved
	call SetEnemyTurn
	call EndUserDestinyBond
	farcall DoEnemyTurn
.moved
	pop bc
	farcall EndCrossLoad ; a move aimed at its ally
	call DoublesSpreadPasses
	xor a
	ld [wDoublesSpread], a
	call DoublesSetTurn
	farcall PostMoveHeldItems ; Life Orb, Shell Bell
	ld a, [wForcedSwitch]
	and a
	jr nz, .ended
	call DoublesSetTurn
	push bc
	call DoublesCheckFaints
	pop bc
	ret c
	; the user's residual damage
	ld a, c
	call DoublesIsSlotEmpty
	ret nz ; nc
	call DoublesSwapIn
	farcall RaidBossActsAgain
	jr c, .no_residual
	call DoublesResidualDamage
	call DoublesSetTurn
	call DoublesCheckFaints
	ret c
.no_residual
	call RefreshBattleHuds
	and a
	ret

.ended
	scf
	ret

DoublesBreakAttack:
; A raid boss's break attack, if one is waiting (RaidBreakAttack). Carry if the battle ended.
	farcall RaidBreakAttack
	ret nc
	call DoublesRunMove
	push af
	farcall RaidBreakAttackDone
	pop af
	ret

DoublesResidualDamage:
; ResidualDamage of the battler in slot c (loaded), with a foe loaded: the one that seeded it
; (Leech Seed heals whoever is in the seeder's slot; nobody is drained if that slot is empty),
; else the default foe. Preserves bc.
	ld a, c
	call DoublesLoadFoeFor
	call DoublesSetTurn
	ld hl, wPlayerSubStatus4
	ld de, wPlayerBattlerLinks + BATTLER_LINK_SEEDED_BY
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_side
	ld hl, wEnemySubStatus4
	ld de, wEnemyBattlerLinks + BATTLER_LINK_SEEDED_BY
.got_side
	bit SUBSTATUS_LEECH_SEED, [hl]
	jr z, .run
	ld a, [de]
	call DoublesMaskToSlot
	jr c, .run
	call DoublesIsSlotEmpty
	jr nz, .no_seeder
	call DoublesLoadOpposite
.run
	push bc
	call ResidualDamage
	pop bc
	farjp EndCrossLoad ; (its ally seeded it)

.no_seeder
	res SUBSTATUS_LEECH_SEED, [hl]
	push hl
	push bc
	call ResidualDamage
	pop bc
	pop hl
	set SUBSTATUS_LEECH_SEED, [hl]
	ret

DoublesLoadFutureSightTarget:
; HandleFutureSight, the attack is about to hit: in a double battle, load the battler in the
; target's slot (if it's empty, the foe already loaded is hit). Preserves bc, de and hl.
	ld a, [wDoubleBattle]
	and a
	ret z
	push hl
	ld hl, wPlayerFutureSightTarget
	ldh a, [hBattleTurn]
	and a
	jr z, .got_user
	ld hl, wEnemyFutureSightTarget
.got_user
	ld a, [hl]
	pop hl
	call DoublesMaskToSlot
	ret c
	call DoublesIsSlotEmpty
	ret nz
	jmp DoublesSwapIn

DoublesEnemyActed:
; nz in a double battle if the enemy's battler has already used its move this turn (Pursuit
; on a switching battler sets it to $ff), so ParseEnemyAction leaves it. z in singles.
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, [wCurEnemyMove]
	cp $ff
	jr z, .acted
	xor a
	ret

.acted
	or a ; nz
	ret

DoublesPursuitSwitch:
; The player's battler is switching out (BattleMonEntrance): PursuitSwitch for a foe that
; chose Pursuit. In a double battle, each foe that targeted the switcher's slot (it moves
; now, and not again this turn). Carry if the switcher fainted.
	ld a, [wDoubleBattle]
	and a
	jr nz, .doubles
	call SetEnemyTurn
	jmp PursuitSwitch

.doubles
	ld a, [wAreaSlots]
	call DoublesSlotMask
	ld [wDoublesTemp], a
	ld a, [wAreaSlots + 1]
	push af ; the foe loaded now
	ld c, BATTLER_SLOT_E1
.loop
	ld a, c
	call DoublesIsSlotEmpty
	jr nz, .next
	call DoublesSwapIn
	ld a, [wDoublesTemp]
	ld hl, wEnemyBattlerLinks + BATTLER_LINK_TARGET
	and [hl]
	jr z, .next
	push bc
	call SetEnemyTurn
	call PursuitSwitch
	pop bc
	jr c, .fainted
.next
	inc c
	ld a, c
	cp NUM_BATTLER_SLOTS
	jr nz, .loop
	pop af
	call DoublesSwapIn
	and a
	ret

.fainted
	pop af
	call DoublesSwapIn
	scf
	ret

AIPursuitSwitch:
; The enemy's battler is switching out (AI_Switch): PursuitSwitch for a player's battler
; that chose Pursuit this turn (not last turn's move, if it used an item or switched). In a
; double battle, each player battler whose target is the switcher's slot. A switcher it
; knocks out gets the usual enemy-faint handling (EXP). Carry if the switcher fainted.
	xor a
	ldh [hBattleTurn], a
	ld a, [wDoubleBattle]
	and a
	jr nz, .doubles
	ld a, [wBattlePlayerAction]
	and a ; BATTLEPLAYERACTION_USEMOVE?
	ret nz ; nc
	call PursuitSwitch
	jr .check

.doubles
	ld a, [wAreaSlots + 1]
	call DoublesSlotMask
	ld [wDoublesTemp], a
	ld a, [wAreaSlots]
	push af ; the player's battler loaded now
	ld c, BATTLER_SLOT_P1
.loop
	ld a, c
	call DoublesIsSlotEmpty
	jr nz, .next
	ld hl, wDoublesActions
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a ; BATTLEPLAYERACTION_USEMOVE?
	jr nz, .next
	ld a, c
	call DoublesSwapIn
	ld a, [wDoublesTemp]
	ld hl, wPlayerBattlerLinks + BATTLER_LINK_TARGET
	and [hl]
	jr z, .next
	push bc
	call SetPlayerTurn
	call PursuitSwitch
	pop bc
	jr c, .fainted
.next
	inc c
	ld a, c
	cp BATTLER_SLOT_P1 + BATTLER_SIDE_SLOTS
	jr nz, .loop
	pop af
	call DoublesSwapIn
	and a
	ret

.fainted
	pop af
	call DoublesSwapIn
	scf
.check
	ret nc
	ld a, 1 ; the player's battler is handled on its own
	ld [wWhichMonFaintedFirst], a
	call UpdateBattleStateAndExperienceAfterEnemyFaint
	scf
	ret

DoublesSetWentFirst:
; "Did the target act first" (CheckOpponentWentFirst) for the battler in slot c against the
; target loaded opposite it: wEnemyGoesFirst = (the target has acted this turn) XOR (the
; user's side). Preserves bc and de.
	ld hl, wAreaSlots + 1
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_target_area
	dec hl
.got_target_area
	ld a, [hl]
	call DoublesSlotMask
	ld hl, wDoublesActed
	and [hl]
	jr z, .got_acted
	ld a, 1
.got_acted
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_first
	xor 1
.got_first
	ld [wEnemyGoesFirst], a
	ret

DoublesSpreadPasses:
; After the first pass of the move of the battler in slot c: if it was a spread move that
; started (DOUBLES_SPREAD_ARMED), run it again against each other foe out, then against each
; of its allies out (DOUBLES_SPREAD_ALLY), loaded into the foes' area for that pass. The user
; must still be standing, unless it used Selfdestruct or Explosion. Preserves bc.
	ld a, [wDoublesSpread]
	bit DOUBLES_SPREAD_ARMED_F, a
	ret z
	; the other foes
	ld hl, wAreaSlots + 1
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_target_area
	dec hl
.got_target_area
	ld a, [hl]
	call .others
	ld a, d
	call .foe
	ret c
	ld a, e
	call .foe
	ret c
	; its allies
	ld a, [wDoublesSpread]
	bit DOUBLES_SPREAD_ALLY_F, a
	ret z
	ld a, c
	call .others
	ld a, d
	call .ally
	ret c
	ld a, e
.ally
	call DoublesIsSlotEmpty
	ret nz ; (no carry)
	call .next_pass
	ret c
	push de
	farcall CrossLoadAlly
	call .pass
	farcall EndCrossLoad
	pop de
	and a
	ret

.foe
	call DoublesIsSlotEmpty
	ret nz ; (no carry)
	call .next_pass
	ret c
	call DoublesSwapIn
	push de
	call .pass
	pop de
	and a
	ret

.others
; d, e = the other two slots on slot a's side. Preserves bc.
	push bc
	farcall OtherSideSlots
	ld d, b
	ld e, c
	pop bc
	ret

.next_pass
; Carry if the user can't go on. Else the flags of a later pass. Preserves a.
	push af
	call DoublesSetTurn
	ld hl, wBattleMonHP
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_hp
	ld hl, wEnemyMonHP
.got_hp
	ld a, [hli]
	or [hl]
	jr nz, .standing
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_SELFDESTRUCT
	jr z, .standing
	pop af
	scf
	ret

.standing
	ld hl, wDoublesSpread
	ld a, [wAttackMissed]
	and a
	jr nz, .missed
	set DOUBLES_SPREAD_HIT_F, [hl]
.missed
	set DOUBLES_SPREAD_PASS2_F, [hl]
	pop af
	and a
	ret

.pass
	call DoublesSetWentFirst
	push bc
	call DrawLoadedBattlers
	pop bc
	call DoublesSetTurn
	push bc
	farcall DoublesSpreadPass
	pop bc
	ret

DoublesLoadTarget:
; Load the target of the battler in slot c: its chosen target (BATTLER_LINK_TARGET), or the
; other foe if that slot is empty; a random foe for RANDOM_FOE moves. b = its action.
; Carry if no foe is out.
	ld a, b
	and a ; BATTLEPLAYERACTION_USEMOVE?
	jp nz, .default
	ld a, [wCurPlayerMove]
	ld hl, wPlayerBattlerLinks + BATTLER_LINK_TARGET
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_user
	ld a, [wCurEnemyMove]
	ld hl, wEnemyBattlerLinks + BATTLER_LINK_TARGET
.got_user
	push hl
	farcall GetMoveTarget
	pop hl
	cp MOVE_TARGET_RANDOM_FOE
	jp z, .random
	cp MOVE_TARGET_COUNTER
	jr z, .last_attacker
	; Bide, unleashing: whoever hit the user last
	push hl
	ld hl, wPlayerSubStatus3
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_substatus
	ld hl, wEnemySubStatus3
.got_substatus
	bit SUBSTATUS_BIDE, [hl]
	pop hl
	jr nz, .last_attacker
	ld a, [hl]
	call DoublesMaskToSlot
	jp c, .default
	ld b, a
	slot_same_side_c
	jr z, .ally
	ld a, b
	call DoublesIsSlotEmpty
	jr z, .redirect
	; its target is gone: another foe (a random one of two)
	push bc
	farcall RandomSideSlot
	pop bc
	ret c
	jr .redirect

.ally
; aimed at its ally: loaded into the foes' area (until the move is over). If the ally is
; gone, the move goes to a foe, unless it's one that helps its target (AllyGoneFails). It
; fails if it can't be used on an ally (AllyTargetFails).
	ld a, b
	cp c
	jp z, .default
	call DoublesIsSlotEmpty
	jr z, .ally_out
	farcall AllyGoneFails
	jr c, .no_target
	jp .default

.ally_out
	push bc
	farcall AllyTargetFails
	pop bc
	jr c, .no_target
	ld a, b
	farcall CrossLoadAlly
	and a
	ret

.no_target
	call DoublesSetTurn
	farcall AllyTargetFailed
	scf
	ret

.redirect
	; Follow Me / Rage Powder, else Lightning Rod / Storm Drain on the target's ally
	farcall FollowMeRedirect
	jr c, .load
	farcall DoublesRedirectTarget
	jr .load

.last_attacker
; Counter, Mirror Coat, Bide: the battler that last hit the user, with that hit's damage this
; turn in wCurDamage (none: the default foe, no damage, so Counter fails).
	xor a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ld de, BATTLER_LINK_LAST_ATTACKER - BATTLER_LINK_TARGET
	add hl, de
	ld a, [hl]
	call DoublesMaskToSlot
	jr c, .default
	call DoublesIsSlotEmpty
	jr nz, .default
	ld e, a
	slot_same_side_c
	jr z, .default ; its ally hit it: not countered
	ld a, e
	ld hl, wPlayerLastDamage
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_damage
	ld hl, wEnemyLastDamage
.got_damage
	ld e, a
	ld a, [hli]
	ld [wCurDamage], a
	ld a, [hl]
	ld [wCurDamage + 1], a
	ld a, e
	jr .load

.random
	ld a, c
	slot_opposite
	push bc
	farcall RandomSideSlot
	ld d, b
	pop bc
	jr c, .default
	dec d
	jr z, .default ; the only foe out
	farcall FollowMeRedirect
.load
	call DoublesSwapIn
	and a
	ret

.default
	ld a, c
	jmp DoublesLoadFoeFor

DoublesMaskToSlot:
; a = the slot of the lowest bit set in mask a; carry if none. Preserves bc, de and hl.
	and a
	scf
	ret z
	push bc
	ld b, -1
.loop
	inc b
	rrca
	jr nc, .loop
	ld a, b
	pop bc
	and a
	ret

; ---------------------------------------------------------------- end of turn

DoublesBetweenTurnEffects:
; HandleBetweenTurnEffects for double battles: the same handlers, run per battler in Speed
; order by the doubles iterators, with the faint check after each damaging one. Protect and
; Endure end with the turn. Carry if the battle ended.
	ld hl, .end_protect
	call DoublesForEachSlot
	call DoublesComputeSpeedOrder
	call .faints
	ret c
	call HandleFutureSight
	call .faints
	ret c
	call HandleWeather
	call .faints
	ret c
	call HandleWrap
	call .faints
	ret c
	call HandleBlackSludge
	call .faints
	ret c
	call HandlePerishSong
	call .faints
	ret c
	farcall DoublesHealEffects ; Leftovers to Mysteryberry, battler by battler
	call HandleSafeguard
	call HandleScreens
	farcall HandleFieldMoves ; Tailwind, Trick Room, the terrain
	farcall DoublesItemEffects ; healing items, status orbs
	call DoublesUpdatePlayersInParty
	call LoadTilemapToTempTilemap
	farcall DoublesCountEffects ; Encore, Taunt, Yawn
	and a
	ret

.faints
	call SetEnemyTurn ; the player's battlers first
	call DoublesCheckFaints
	ret c
	jmp DoublesBreakAttack

.end_protect
	ld hl, wPlayerSubStatus1
	res SUBSTATUS_PROTECT, [hl]
	res SUBSTATUS_ENDURE, [hl]
	ld hl, wEnemySubStatus1
	res SUBSTATUS_PROTECT, [hl]
	res SUBSTATUS_ENDURE, [hl]
	ret

; ---------------------------------------------------------------- faints (2C)

DoublesCheckFaints:
; Faint every battler on the field with no HP left: hBattleTurn's foes first, then its own
; side. The slot is marked empty (refilled at the end of the turn). Carry if the battle ended.
	ldh a, [hBattleTurn]
	push af
	xor 1
	call .side
	pop bc
	ret c
	ld a, b
.side
rept BATTLER_SLOT_ENEMY_F
	add a ; the side's first slot
endr
	ld c, a
	call .slot
	ret c
	inc c
	call .slot
	ret c
	inc c
.slot
	ld a, c
	call DoublesIsSlotEmpty
	ret nz ; nc
	call DoublesSlotHasNoHP
	ret nz ; nc
	push bc
	call DoublesFaintSlot
	pop bc
	ret

DoublesFaintSlot:
; The battler in slot a has fainted: the animation and text, EXP (enemy), its slot is marked
; empty, and the battle ends if its side has no mon left. Carry if the battle ended.
	ld c, a
	call DoublesSwapIn
	push bc
	call DrawLoadedBattlers
	pop bc
	bit BATTLER_SLOT_ENEMY_F, c
	jr nz, .enemy
	call FaintYourPokemon
	call UpdateFaintedPlayerMon
	xor a ; the player's area
	farcall BattlerLeavesField
	ld a, [wAreaSlots]
	call MarkBattlerSlotEmpty
	ld a, [wCurBattleMon]
	call DoublesRemoveParticipant ; (swaps the other battlers in)
	call CheckPlayerPartyForFitMon
	ld a, d
	and a
	jr nz, .continue
	call LostBattle
	scf
	ret

.enemy
	farcall BossBarBreak ; a boss with a bar left takes it instead
	jr nc, .enemy_faints
	ld a, [wBattleEnded] ; (caught on its last bar)
	and a
	ret z ; nc
	scf
	ret

.enemy_faints
	call FaintEnemyPokemon
	ld a, 1 ; the player's battler is handled on its own
	ld [wWhichMonFaintedFirst], a
	call UpdateBattleStateAndExperienceAfterEnemyFaint
	ld a, [wAreaSlots + 1]
	call MarkBattlerSlotEmpty
	call CheckWildDouble
	jr c, .wild
	call CheckEnemyTrainerDefeated
	jr nz, .continue
	call WinTrainerBattle
	scf
	ret

.wild
	call CheckWildFoesDefeated
	jr nz, .continue
	ld a, 1
	ld [wBattleEnded], a
	scf
	ret

.continue
	and a
	ret

CheckWildFoesDefeated:
; z if a wild double battle is won: no foe left, or the boss of a wild boss double battle
; (OT party mon 0, the loaded foe) is down, its allies or not.
	ld a, [wBossID]
	and a
	jr z, .foes
	ld a, [wCurOTMon]
	and a
	ret z
.foes
	jmp CheckEnemyTrainerDefeated

PartyMonsThatCanBattle:
; a = wPartyCount, less the Pokémon caught in this wild double battle: they're at the end of
; the party and can't battle until it ends (MON_WILD_JOINED). Preserves bc, de and hl.
	push bc
	ld a, [wPartyCount]
	ld b, a
	call CheckWildDouble
	jr nc, .done
	ld a, [wOTPartyMon1 + MON_WILD_JOINED]
	and a
	jr z, .second
	dec b
.second
	ld a, [wOTPartyMon2 + MON_WILD_JOINED]
	and a
	jr z, .done
	dec b
.done
	ld a, b
	pop bc
	ret

WildDoubleBallTarget::
; A ball thrown in a wild double battle: the battle screen comes back and the foe it's thrown
; at is loaded (if both are out, the player picks; the default is the loaded one, opposite
; the chooser). Carry if B was pressed.
	farcall _ReturnToBattle_UseBall
	ld a, [wBossID]
	and a
	ld a, BATTLER_SLOT_E1
	jr nz, .boss ; a boss double battle or a raid: only the boss can be caught
	ld a, [wAreaSlots + 1]
	ld c, a
	slot_partner
	call DoublesIsSlotEmpty
	ld a, c
	jr nz, .load ; the other foe is gone
	ld a, [wCurPlayerMove]
	push af
	xor a
	ld [wCurPlayerMove], a ; (the menu's ball mode)
	ld a, c
	farcall DoublesTargetMenu
	pop bc
	push af
	ld a, b
	ld [wCurPlayerMove], a
	pop af
	ret c
.load
	call DoublesSwapIn
	and a
	ret

.boss
	call DoublesWildBossSlot
	jr .load

DoublesWildBossSlot:
; a = the wild boss's slot: E1 in a double battle, the raid screen's in a raid.
	ld a, [wRaidFlags]
	and a
	ld a, BATTLER_SLOT_E1
	ret z
	ld a, RAID_BOSS_SLOT
	ret

WildDoubleCaught:
; A wild Pokémon was caught (wWildMon). Carry if it was a wild double battle's foe and the
; other one is still out: the caught one's slot empties and the battle goes on. If its catch
; used the area's Nuzlocke catch, the other one can't be caught now. (Exp was given as in a
; wild single.)
	call CheckWildDouble
	ret nc
	ld a, [wBossID]
	and a
	ret nz ; (no carry) a boss double battle ends with the boss's catch (allies can't be caught)
	; d = 1 if the catch used the area's
	ld d, 0
	ld a, [wNuzlockeEncounter]
	cp NUZLOCKE_CATCHABLE
	jr nz, .got_used
	call .Exempt
	jr nz, .got_used
	inc d
.got_used
	; it's gone: no HP (CheckEnemyTrainerDefeated, DoublesSideHasBench)
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1HP
	call GetPartyLocation
	xor a
	ld [hli], a
	ld [hl], a
	ld [wEnemyMonHP], a
	ld [wEnemyMonHP + 1], a
	inc a ; the enemy's area
	farcall BattlerLeavesField
	push de
	ld a, [wAreaSlots + 1]
	call MarkBattlerSlotEmpty
	call CheckEnemyTrainerDefeated
	pop de
	ret z ; nc: no foe is left
	ld a, [wAreaSlots + 1]
	slot_partner
	call DoublesSwapIn
	ld a, d
	and a
	jr z, .done
	ld a, [wNuzlockeEncounter]
	cp NUZLOCKE_CATCHABLE
	jr nz, .done
	call .Exempt
	jr nz, .done
	ld a, NUZLOCKE_AREA_USED
	ld [wNuzlockeEncounter], a
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1 + MON_WILD_RULE
	call GetPartyLocation
	ld [hl], NUZLOCKE_AREA_USED
.done
	scf
	ret

.Exempt:
; nz if the loaded foe is always catchable (MON_WILD_EXEMPT). Preserves de.
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1 + MON_WILD_EXEMPT
	call GetPartyLocation
	ld a, [hl]
	and a
	ret

WildBossDoublesSetup:
; Wild double battles, after the leads' entrance abilities: a boss's aura (an ally it calls
; joins at once).
	call CheckWildDouble
	ret nc
	ld a, BATTLER_SLOT_E2
	call DoublesIsSlotEmpty
	jr z, .e2_loaded
	; a boss alone: E2 never held a mon, so it points at the boss (not at the bench)
	call DoublesSwapIn
	xor a
	ld [wCurOTMon], a
.e2_loaded
	call DoublesWildBossSlot
	call DoublesSwapIn
	call SetEnemyTurn
	farcall BossAura
	xor a
	ld [wBattleHasJustStarted], a ; (else the AI sends in OT party mon 0, the boss)
	jp DoublesReplaceFainted

DoublesReplaceFainted:
; End of the turn: refill each empty slot whose side has a mon left that isn't on the field
; (the player picks; the AI picks for the enemy; no Shift prompt). Then Spikes and the entrance
; abilities of the new battlers in Speed order. Carry if the battle ended.
.again
	xor a
	ld [wDoublesNewMons], a
	ld c, BATTLER_SLOT_P1
.loop
	ld a, c
	call DoublesIsSlotEmpty
	jr z, .next
	call DoublesSlotMask
	ld b, a
	farcall ClosedBattlerSlots
	and b
	jr nz, .next
	ld a, c
	call DoublesSideHasBench
	jr nc, .next
	push bc
	bit BATTLER_SLOT_ENEMY_F, c
	jr nz, .enemy
	call DoublesPlayerSendIn
	jr .sent
.enemy
	call DoublesEnemySendIn
.sent
	pop bc
	ld a, c
	call DoublesSlotMask
	ld hl, wDoublesNewMons
	or [hl]
	ld [hl], a
.next
	inc c
	ld a, c
	cp NUM_BATTLER_SLOTS
	jr nz, .loop
	ld a, [wDoublesNewMons]
	and a
	ret z ; nc
	call DoublesAddFieldParticipants
	call DoublesEntrances
	call SetEnemyTurn
	call DoublesCheckFaints
	ret c
	jr .again ; Spikes may have fainted one

DoublesSideHasBench:
; Carry if slot a's side has a mon with HP that isn't on the field. Preserves bc.
	push bc
	ld hl, wPartyMon1HP
	ld de, wPartyCount
	ld b, 0
	bit BATTLER_SLOT_ENEMY_F, a
	jr z, .got_side
	ld hl, wOTPartyMon1HP
	ld de, wOTPartyCount
	inc b
.got_side
	ld a, b
	ld [wDoublesTemp], a
	ld a, [de]
	ld c, a
	ld a, b
	and a
	ld a, c
	call z, PartyMonsThatCanBattle ; (not the ones caught in this battle)
	ld b, a
	ld c, 0
.loop
	ld a, [hli]
	or [hl]
	dec hl
	jr z, .next
	push hl
	ld a, [wDoublesTemp]
	and a
	ld a, c
	jr nz, .enemy
	farcall IsPlayerMonOnField
	jr .checked
.enemy
	farcall IsEnemyMonOnField
.checked
	pop hl
	jr nz, .yes
.next
	ld de, PARTYMON_STRUCT_LENGTH
	add hl, de
	inc c
	dec b
	jr nz, .loop
	pop bc
	and a
	ret

.yes
	pop bc
	scf
	ret

DoublesPlayerSendIn:
; The player picks a mon for empty slot c (not one on the field) and sends it in.
; The entrance ability waits for DoublesEntrances.
	ld a, c
	call DoublesSwapIn
	ld a, c
	call DoublesLoadFoeFor
	call EmptyBattleTextbox
	call LoadStandardMenuHeader
	call SetUpBattlePartyMenu
.pick
	call ForcePickPartyMonInBattle
	ld a, [wCurPartyMon]
	farcall IsPlayerMonOnField
	jr nz, .picked
	call PrintMonIsAlreadyOut
	jr .pick

.picked
	ld a, [wAreaSlots]
	call DoublesSlotMask
	cpl
	ld hl, wEmptyBattlerSlots
	and [hl]
	ld [hl], a
	call ClearSprites
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	call InitBattleMon
	call ResetPlayerStatLevels
	call ClearPalettes
	call DelayFrame
	call _LoadHPBar
	call CloseWindow
	call GetMemSGBLayout
	call SetDefaultBGPAndOBP
	ld a, 1
	ld [wDoublesDeferEntrance], a
	call SendOutMonText
	call PreparePlayerSendIn
	call PlayerMonEntersField
	xor a
	ld [wDoublesDeferEntrance], a
	ret

DoublesEnemySendIn:
; The AI picks a mon for empty slot c (not one on the field) and sends it in.
	ld a, c
	call DoublesSwapIn
	ld a, c
	call DoublesLoadFoeFor
	ld a, [wAreaSlots + 1]
	call DoublesSlotMask
	cpl
	ld hl, wEmptyBattlerSlots
	and [hl]
	ld [hl], a
	xor a
	ld [wEnemySwitchMonIndex], a
	call PrepareEnemySendIn
	call EnemySwitch_SetMode
	xor a
	ld [wEnemyIsSwitching], a
	ld [wEnemyMoveStruct + MOVE_ANIM], a
	farjp UpdateFieldMons

DoublesEntrances:
; Spikes, then the entrance ability, for each battler in wDoublesNewMons, in Speed order.
; The screen is redrawn after a battler's turn only when it changed (text, an animation).
	call DoublesComputeSpeedOrder
	call DrawLoadedBattlers
	ld c, 0
.loop
	push bc
	ld hl, wDoublesSpeedOrder
	ld b, 0
	add hl, bc
	ld a, [hl]
	cp $ff
	jr z, .next
	ld c, a
	call DoublesSlotMask
	ld hl, wDoublesNewMons
	and [hl]
	jr z, .next
	ld a, c
	call DoublesSwapIn
	call DoublesLoadFoeFor
	push bc
	farcall DoublesScreenSum
	pop bc
	push de
	call DoublesSetTurn
	call SpikesDamage
	call HasUserFainted
	jr z, .redraw_if_changed
	farcall Check_Entrance_Ability
.redraw_if_changed
	farcall DoublesScreenSum
	pop hl
	ld a, h
	cp d
	jr nz, .redraw
	ld a, l
	cp e
	jr z, .next
.redraw
	call DrawLoadedBattlers ; (an animation draws where singles has the pics)
.next
	pop bc
	inc c
	ld a, c
	cp NUM_BATTLERS
	jr nz, .loop
	xor a
	ld [wDoublesNewMons], a
	ret

; ---------------------------------------------------------------- slot helpers

DoublesSlotMask:
; a = 1 << slot a. Preserves bc, de and hl.
	push bc
	slot_bits
	ld b, a
	ld a, 1
	jr z, .done
.loop
	add a
	dec b
	jr nz, .loop
.done
	pop bc
	ret

DoublesIsSlotEmpty:
; nz if slot a has no battler. Preserves a, bc, de and hl.
	push bc
	ld c, a
	call DoublesSlotMask
	ld b, a
	ld a, [wEmptyBattlerSlots]
	and b
	ld a, c
	pop bc
	ret

DoublesIsLoaded:
; z if slot a's battler is loaded; then carry if it's in the enemy's area (an ally loaded as a
; target is in the other side's). Preserves a, bc, de and hl.
	push hl
	ld hl, wAreaSlots
	cp [hl]
	jr z, .done
	inc hl
	cp [hl]
	jr nz, .done
	scf
.done
	pop hl
	ret

DoublesSwapIn:
; Load slot a into its side's area (SwapInBattlerSlot). Preserves a, bc, de and hl.
	push af
	push bc
	push de
	push hl
	farcall SwapInBattlerSlot
	pop hl
	pop de
	pop bc
	pop af
	ret

DoublesLoadOpposite:
; Load slot a as the battler opposite slot c's (loaded): a foe into its own side's area, or
; c's ally into the foes' area (CrossLoadAlly, until EndCrossLoad). Preserves a, bc, de, hl.
	push af
	slot_same_side_c
	jr z, .ally
	pop af
	jr DoublesSwapIn

.ally
	pop af
	farjp CrossLoadAlly

DoublesSetTurn:
; hBattleTurn = the side of slot c. Preserves bc, de and hl.
	bit BATTLER_SLOT_ENEMY_F, c
	jmp nz, SetEnemyTurn
	jmp SetPlayerTurn

DoublesLoadFoeFor:
; Load the default foe of slot a into the other area (DefaultFoeSlot). a = the foe's slot;
; carry if no foe is out. Preserves bc, de and hl.
	farcall DefaultFoeSlot
	ret c
	call DoublesSwapIn
	and a
	ret

DoublesSlotHasNoHP:
; z if the battler in slot a has no HP (live if loaded, else stored). Preserves bc, de, hl.
	push bc
	push de
	push hl
	ld c, a
	call DoublesIsLoaded
	jr nz, .stored
	ld hl, wBattleMonHP
	jr nc, .live
	ld hl, wEnemyMonHP
.live
	ld a, [hli]
	or [hl]
	jr .done

.stored
	ld hl, BSLOT_MON + BATTLEMON_HP
	farcall ReadBattlerSlotByte
	ld b, a
	ld a, c
	ld hl, BSLOT_MON + BATTLEMON_HP + 1
	farcall ReadBattlerSlotByte
	or b
.done
	ld a, c
	pop hl
	pop de
	pop bc
	ret
