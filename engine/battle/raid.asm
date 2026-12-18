; Raids: the player's three against one wild boss with its full-size pic (BOSS_RAID in its
; record, data/battle/bosses.asm). The battle runs as a triple battle (wDoubleBattle =
; BATTLE_TRIPLES) with RAID_BATTLE set in wRaidFlags. The boss is OT party mon 0, in
; RAID_BOSS_SLOT; the slots beside it stay empty until an ally it calls is sent into one.
; The boss can act more than once a turn (wBossActions; boss_actions). Each extra action takes
; an empty enemy slot's place in the turn order, so the enemy side never has more than three:
; an ally that is out uses its own slot's.
; A bar break can also give it new moves (boss_moves), a break attack (boss_move) and a
; change in the damage it takes (boss_guard, for any boss).

RaidInitSlots::
; A raid's start, after InitBattlerSlots: the slots beside the boss's are empty (pointing at
; the boss, not at the bench) and the boss's is loaded, for the first enemy sent out.
	ld a, [wRaidFlags]
	and a
	ret z
	ld a, BATTLER_SLOT_E1
	call .empty
	ld a, BATTLER_SLOT_E3
	call .empty
	ld a, RAID_BOSS_SLOT
	farjp SwapInBattlerSlot

.empty
	push af
	farcall SwapInBattlerSlot
	xor a
	ld [wCurOTMon], a
	pop af
	farcall BattlerSlotMask
	ld hl, wEmptyBattlerSlots
	or [hl]
	ld [hl], a
	ret

RaidExtraAction::
; DoublesDetermineOrder, for the empty slot c: if one of a raid boss's extra actions takes its
; place, add the entry at hl (b = the entries so far) and the slot's order keys: normal
; priority, or that of the move the boss chose if it's lower (its own action comes first, in
; that move's place), at 2/3 of its Speed, or 1/3 for the second one. Returns hl and b for the
; next entry. Preserves c.
	ld a, [wRaidFlags]
	and a
	ret z
	ld d, 1 ; which extra action
	ld a, c
	cp BATTLER_SLOT_E1
	jr z, .got_extra
	cp BATTLER_SLOT_E3
	ret nz
	ld a, [wEmptyBattlerSlots]
	bit BATTLER_SLOT_E1, a
	jr z, .got_extra
	inc d
.got_extra
	ld a, [wEmptyBattlerSlots]
	bit RAID_BOSS_SLOT, a
	ret nz
	call RaidBossActions
	dec a
	cp d
	ret c
	ld [hl], c
	inc hl
	ld [hl], BATTLEPLAYERACTION_BOSS_EXTRA
	inc hl
	inc b
	push hl
	push bc
	push de
	ld a, RAID_BOSS_SLOT
	farcall SwapInBattlerSlot
	call SetEnemyTurn
	ld hl, wEnemyMonSpeed
	farcall GetTurnOrderSpeed
	; bc = a third of it
	xor a
	ldh [hDividend + 0], a
	ldh [hDividend + 1], a
	ld a, b
	ldh [hDividend + 2], a
	ld a, c
	ldh [hDividend + 3], a
	ld a, 3
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	ld b, a
	ldh a, [hQuotient + 3]
	ld c, a
	pop de
	dec d
	jr nz, .got_speed
	sla c
	rl b
.got_speed
	farcall TrickRoomKey
	ld d, b
	ld e, c
	push de
	ld a, [wCurEnemyMove]
	farcall GetMovePriority
	pop de
	cp BASE_PRIORITY
	jr c, .got_priority
	ld a, BASE_PRIORITY
.got_priority
	pop bc
	push bc
	push af
	ld a, c
	farcall DoublesKeyAddr
	pop af
	ld [hli], a
	xor a ; (no Quick Claw)
	ld [hli], a
	ld a, d
	ld [hli], a
	ld [hl], e
	pop bc
	pop hl
	ret

RaidBossActions::
; a = the raid boss's actions a turn. Preserves bc, de and hl.
	ld a, [wBossActions]
	cp BOSS_ACTIONS_PER_FOE
	ret nz
	push bc
	ld a, [wEmptyBattlerSlots]
	cpl
	ld b, a
	xor a
	assert BATTLER_SLOT_P1 == 0
rept BATTLER_SIDE_SLOTS
	rr b
	adc 0
endr
	pop bc
	ret

RaidStartAction::
; DoublesRunAction, before entry c, b (slot, action): a raid boss's extra action becomes the
; boss's own. Its first action of the turn uses the move it chose at the start of the turn;
; for each later one, or if its moves changed since, it chooses again now. Returns the slot
; and the action in c, b.
	ld a, [wRaidFlags]
	and a
	ret z
	ld a, b
	cp BATTLEPLAYERACTION_BOSS_EXTRA
	jr z, .boss
	ld a, c
	cp RAID_BOSS_SLOT
	ret nz
.boss
	ld a, [wDoublesActions + RAID_BOSS_SLOT]
	ld b, a
	ld c, RAID_BOSS_SLOT
	ld a, [wEmptyBattlerSlots]
	bit RAID_BOSS_SLOT, a
	ret nz
	ld hl, wRaidFlags
	bit RAID_BOSS_REPICKS_F, [hl]
	set RAID_BOSS_REPICKS_F, [hl]
	ret z
	call RaidChooseMove
	lb bc, BATTLEPLAYERACTION_USEMOVE, RAID_BOSS_SLOT
	ret

RaidChooseMove:
; The raid boss chooses a move and its target in the middle of a turn.
	; what it planned for its earlier actions is done with
	xor a
	ld [wDoublesAIDoomed], a
	ld hl, wDoublesAIPlan
rept BATTLER_SIDE_SLOTS
	ld [hli], a
endr
	ld a, RAID_BOSS_SLOT
	farcall SwapInBattlerSlot
	ld c, RAID_BOSS_SLOT
	farcall DoublesAIChooseMove
	ld a, RAID_BOSS_SLOT
	farcall DoublesLoadFoeFor
	call SetEnemyTurn
	farjp ParseEnemyAction

RaidBreakAttack::
; Between two actions, or after some end-of-turn damage: if a raid boss has a break attack
; waiting (wBossBreakMove), set it up as its action. Returns carry and the slot and action in
; c, b if it's to run now; it goes on waiting while no foe is out or the boss is out of sight
; (Fly, Dig).
	ld a, [wRaidFlags]
	and a
	ret z
	ld hl, wBossBreakMove
	ld a, [hli]
	or [hl]
	ret z
	ld a, [wEmptyBattlerSlots]
	ld b, a
	bit RAID_BOSS_SLOT, b
	jr nz, .not_now
	and %111 << BATTLER_SLOT_P1
	cp %111 << BATTLER_SLOT_P1
	jr z, .not_now
	ld a, RAID_BOSS_SLOT
	farcall SwapInBattlerSlot
	ld hl, wEnemySubStatus3
	ld a, [hl]
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	jr nz, .not_now
; it breaks off whatever it was locked into
	ld a, [hl]
	and ~(1 << SUBSTATUS_CHARGED | 1 << SUBSTATUS_RAMPAGE | 1 << SUBSTATUS_BIDE)
	ld [hl], a
	ld hl, wEnemySubStatus4
	res SUBSTATUS_RECHARGE, [hl]
	ld hl, wEnemySubStatus1
	res SUBSTATUS_ROLLOUT, [hl]
; the AI picks the target, as if it were the boss's only move
	ld hl, wEnemyMonMoves
	ld c, NUM_MOVES
	call .PushBytes
	ld hl, wEnemyMonPP
	ld c, NUM_MOVES
	call .PushBytes
	ld hl, wBossBreakMove
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call GetMoveIDFromIndex
	ld hl, wEnemyMonMoves
	ld [hli], a
	xor a
rept NUM_MOVES - 1
	ld [hli], a
endr
	ld [wBossBreakMove], a
	ld [wBossBreakMove + 1], a
	inc a
	ld [wEnemyMonPP], a
	call RaidChooseMove
	ld hl, wEnemyMonPP + NUM_MOVES - 1
	ld c, NUM_MOVES
	call .PopBytes
	ld hl, wEnemyMonMoves + NUM_MOVES - 1
	ld c, NUM_MOVES
	call .PopBytes
	ld hl, wRaidFlags
	set RAID_BREAK_MOVE_F, [hl]
	lb bc, BATTLEPLAYERACTION_USEMOVE, RAID_BOSS_SLOT
	scf
	ret

.not_now
	and a
	ret

.PushBytes:
; push the c bytes at hl
	pop de
.push_loop
	ld a, [hli]
	push af
	dec c
	jr nz, .push_loop
	push de
	ret

.PopBytes:
; pop c bytes to hl and down
	pop de
.pop_loop
	pop af
	ld [hld], a
	dec c
	jr nz, .pop_loop
	push de
	ret

RaidBreakAttackDone::
; The break attack is over; if the boss has yet to act this turn, it chooses its move again.
	ld hl, wRaidFlags
	res RAID_BREAK_MOVE_F, [hl]
	set RAID_BOSS_REPICKS_F, [hl]
	ret

BossGuardMove::
; BattleCommand_ApplyDamage: wCurDamage x wBossGuard percent (at least 1) if the player's
; move is hitting a boss.
	ldh a, [hBattleTurn]
	and a
	ret nz
	ld a, [wAreaSideFlip + 1]
	and a
	ret nz ; it's hitting its own ally
	ld hl, wCurDamage
	ld a, [hli]
	ld b, a
	ld c, [hl]
	call BossGuardDamage
	ld a, c
	ld [hld], a
	ld [hl], b
	ret

BossGuardResidual::
; Damage bc to hBattleTurn's battler outside a move: x wBossGuard percent (at least 1) if
; it's a boss.
	ldh a, [hBattleTurn]
	and a
	ret z
	; fallthrough

BossGuardDamage:
; bc x wBossGuard percent (at least 1 unless it's 0), if the enemy loaded is a boss.
; Preserves de and hl.
	ld a, [wBossGuard]
	cp BOSS_NO_GUARD
	ret z
	ld a, b
	or c
	ret z
	push hl
	push de
	push bc
	farcall BossIsActive
	pop bc
	jr z, .done
	xor a
	ldh [hMultiplicand + 0], a
	ld a, b
	ldh [hMultiplicand + 1], a
	ld a, c
	ldh [hMultiplicand + 2], a
	ld a, [wBossGuard]
	ldh [hMultiplier], a
	call Multiply
	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 1]
	and a
	ld bc, $ffff
	jr nz, .done
	ldh a, [hQuotient + 2]
	ld b, a
	ldh a, [hQuotient + 3]
	ld c, a
	or b
	jr nz, .done
	inc c
.done
	pop de
	pop hl
	ret

RaidBossActsAgain::
; Carry if slot c is a raid boss's and the turn's action list has another action of its after
; the current one, or it's using its break attack (which isn't one of its actions). Preserves
; bc, de and hl.
	ld a, [wRaidFlags]
	and a
	ret z
	bit RAID_BREAK_MOVE_F, a
	scf
	ret nz
	ld a, c
	cp RAID_BOSS_SLOT
	jr nz, .no
	push bc
	push hl
	ld a, [wCurBattleAction]
	ld b, a
	ld a, [wNumBattleActions]
	sub b
	ld b, a ; the entries from the current one on
	ld a, [wCurBattleAction]
	add a
	add LOW(wBattleActions)
	ld l, a
	adc HIGH(wBattleActions)
	sub l
	ld h, a
.loop
	dec b
	jr z, .none
	inc hl
	inc hl
	ld a, [hli]
	cp RAID_BOSS_SLOT
	jr z, .again
	ld a, [hld]
	cp BATTLEPLAYERACTION_BOSS_EXTRA
	jr nz, .loop
.again
	pop hl
	pop bc
	scf
	ret

.none
	pop hl
	pop bc
.no
	and a
	ret
