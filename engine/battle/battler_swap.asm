; Battler slots for double battles.
;
; The battle engine only works on the live "player" and "enemy" variables. In a double battle,
; each of the four battlers (slots P1, P2, E1, E2) keeps its own copy of every per-battler
; variable in wBattlerSlots, and is copied in and out of the live variables of its side:
;   SaveBattlerSlot: live variables of slot a's side -> slot a
;   LoadBattlerSlot: slot a -> live variables of its side
;
; BattlerSwapList names every per-battler variable: its field in the slot (BSLOT_*, defined in
; constants/battle_constants.asm), size, player address, enemy address.
; A variable that only one side has uses 0 for the other side's address (its bytes in the
; slot stay unused). Every slot has the same layout, BATTLER_SLOT_SIZE bytes.
; Everything else in wBattle is shared: per-action and per-turn temporaries, side state
; (screens, Spikes, Safeguard), field state (weather), trainer and reward data.
; tools/claude_emu/battle_test.py (`check`) verifies that every wBattle byte is either listed
; here or named in its SHARED list, and that each pair's bytes match by name.

DEF BATTLER_SWAP_TOTAL = 0

; What swap_entry makes: 0 = BattlerSwapList, 1 = BattlerCopyListPlayer, 2 = BattlerCopyListEnemy.
DEF SWAP_MODE = 0

; BattlerCopyList*: one side's fields in slot order, for BattlerSlotCopy.
; db size, dw live address; size | COPY_BANKED: the live variable is in WRAMX;
; db size | COPY_SKIP: the side has no such variable; COPY_PAIRS_END before the first field
; only one side has; 0 ends the list.
DEF COPY_BANKED_F EQU 6
DEF COPY_SKIP_F   EQU 7
DEF COPY_BANKED   EQU 1 << COPY_BANKED_F
DEF COPY_SKIP     EQU 1 << COPY_SKIP_F
DEF COPY_PAIRS_END EQU $ff

MACRO copy_entry ; size, live address or 0
	assert (\1) < COPY_BANKED
	if !STRCMP("\2", "0")
		db (\1) | COPY_SKIP
	else
		assert HIGH(\2) < $d0 || BANK(\2) == BANK(wEnemyMon), "\2 must be in WRAM0 or wEnemyMon's bank"
		db (\1) | ((HIGH(\2) & $10) << 2) ; COPY_BANKED from $d000 on
		dw \2
	endc
ENDM

MACRO swap_entry ; BSLOT_* field, size, player address, enemy address
if SWAP_MODE == 0
	assert BATTLER_SWAP_TOTAL == \1, "BattlerSwapList: \1 is out of order or the size before it is wrong"
	db \2
	dw \3, \4
	DEF BATTLER_SWAP_TOTAL += \2
else
	if !STRCMP("\3", "0") || !STRCMP("\4", "0")
		if !SWAP_ONE_SIDED
			db COPY_PAIRS_END
			DEF SWAP_ONE_SIDED = 1
		endc
	else
		assert !SWAP_ONE_SIDED, "BattlerSwapList: \1 must come before the fields only one side has"
	endc
	if SWAP_MODE == 1
		copy_entry \2, \3
	else
		copy_entry \2, \4
	endc
endc
ENDM

MACRO swap_pair ; BSLOT_* field, player, enemy, size
	swap_entry \1, \4, \2, \3
ENDM

MACRO swap_player ; BSLOT_* field, player, size
	swap_entry \1, \3, \2, 0
ENDM

MACRO swap_enemy ; BSLOT_* field, enemy, size
	swap_entry \1, \3, 0, \2
ENDM

DEF BATTLER_SWAP_ENTRY_LENGTH EQU 5

MACRO battler_swap_fields
	swap_pair BSLOT_MOVE_STRUCT,         wPlayerMoveStruct,        wEnemyMoveStruct,        MOVE_LENGTH
	swap_pair BSLOT_NICKNAME,            wBattleMonNickname,       wEnemyMonNickname,       MON_NAME_LENGTH
	swap_pair BSLOT_MON,                 wBattleMon,               wEnemyMon,               BATTLE_STRUCT_LENGTH
	swap_pair BSLOT_ABILITY,             wBattleMonAbility,        wEnemyMonAbility,        1
	swap_pair BSLOT_PARTY_INDEX,         wCurBattleMon,            wCurOTMon,               1
	swap_pair BSLOT_TEMP_SPECIES,        wTempBattleMonSpecies,    wTempEnemyMonSpecies,    1
	swap_pair BSLOT_SUBSTATUS,           wPlayerSubStatus1,        wEnemySubStatus1,        5
	swap_pair BSLOT_COUNTS,              wPlayerRolloutCount,      wEnemyRolloutCount,      8 ; through the Protect count
	swap_pair BSLOT_DAMAGE_TAKEN,        wPlayerDamageTaken,       wEnemyDamageTaken,       2
	swap_pair BSLOT_STATS,               wPlayerStats,             wEnemyStats,             NUM_BATTLE_STATS * 2 + 1 ; + padding
	swap_pair BSLOT_STAT_LEVELS,         wPlayerStatLevels,        wEnemyStatLevels,        NUM_LEVEL_STATS
	swap_pair BSLOT_TURNS_TAKEN,         wPlayerTurnsTaken,        wEnemyTurnsTaken,        1
	swap_pair BSLOT_SUBSTITUTE_HP,       wPlayerSubstituteHP,      wEnemySubstituteHP,      1
	swap_pair BSLOT_CUR_MOVE,            wCurPlayerMove,           wCurEnemyMove,           1
	swap_pair BSLOT_CUR_MOVE_NUM,        wCurMoveNum,              wCurEnemyMoveNum,        1
	swap_pair BSLOT_DISABLED_MOVE,       wDisabledMove,            wEnemyDisabledMove,      1
	swap_pair BSLOT_LAST_COUNTER_MOVE,   wLastPlayerCounterMove,   wLastEnemyCounterMove,   1
	swap_pair BSLOT_MINIMIZED,           wPlayerMinimized,         wEnemyMinimized,         1
	swap_pair BSLOT_IS_SWITCHING,        wPlayerIsSwitching,       wEnemyIsSwitching,       1
	swap_pair BSLOT_LAST_MOVE,           wLastPlayerMove,          wLastEnemyMove,          1
	swap_pair BSLOT_FUTURE_SIGHT_COUNT,  wPlayerFutureSightCount,  wEnemyFutureSightCount,  1
	swap_pair BSLOT_FUTURE_SIGHT_DAMAGE, wPlayerFutureSightDamage, wEnemyFutureSightDamage, 2
	swap_pair BSLOT_RAGE_COUNTER,        wPlayerRageCounter,       wEnemyRageCounter,       1
	swap_pair BSLOT_TRAPPING_MOVE,       wPlayerTrappingMove,      wEnemyTrappingMove,      1
	swap_pair BSLOT_WRAP_COUNT,          wPlayerWrapCount,         wEnemyWrapCount,         1
	swap_pair BSLOT_CHARGING,            wPlayerCharging,          wEnemyCharging,          1
	swap_pair BSLOT_JUST_GOT_FROZEN,     wPlayerJustGotFrozen,     wEnemyJustGotFrozen,     1
	swap_pair BSLOT_LINKS,               wPlayerBattlerLinks,      wEnemyBattlerLinks,      NUM_BATTLER_LINKS
	swap_pair BSLOT_LAST_DAMAGE,         wPlayerLastDamage,        wEnemyLastDamage,        2
	swap_pair BSLOT_FUTURE_SIGHT_TARGET, wPlayerFutureSightTarget, wEnemyFutureSightTarget, 1
	swap_pair BSLOT_CHOICE_MOVE,        wPlayerChoiceMove,        wEnemyChoiceMove,        1
	swap_pair BSLOT_METRONOME_COUNT,    wPlayerMetronomeCount,    wEnemyMetronomeCount,    1
	swap_player BSLOT_USED_MOVES,          wPlayerUsedMoves, NUM_MOVES ; what the AI has seen this battler use
	swap_player BSLOT_LAST_PLAYER_MON,     wLastPlayerMon, 1
	swap_enemy BSLOT_BASE_STATS,          wEnemyMonBaseStats, NUM_EXP_STATS + 2 ; base stats, catch rate, base EXP
	swap_enemy BSLOT_ABILITY_SLOT,        wEnemyAbilitySlot, 1
	swap_enemy BSLOT_BACKUP_DVS,          wEnemyBackupDVs, 2 ; while transformed
	swap_enemy BSLOT_AI_SWITCH,           wEnemyAISwitchScore, 3 ; switch score, param, index
	swap_enemy BSLOT_BACKUP_BASE_STATS,   wBackupEnemyMonBaseStats, NUM_EXP_STATS + 2
	swap_enemy BSLOT_PARTICIPANTS,        wBattleParticipantsNotFainted, 1 ; the player's mons this battler has faced
	swap_enemy BSLOT_PARTICIPANTS_ALL,    wBattleParticipantsIncludingFainted, 1
	swap_enemy BSLOT_HP_AT_PLAYER_SWITCH, wEnemyHPAtTimeOfPlayerSwitch, 2
	swap_enemy BSLOT_AI_ITEM_STATE,       wEnemyItemState, 1 ; trainer AI item use for this battler
	swap_enemy BSLOT_WILD_MOVES,          wWildMonMoves, NUM_MOVES ; a wild foe's own moves and PP
	swap_enemy BSLOT_WILD_PP,             wWildMonPP, NUM_MOVES
	swap_enemy BSLOT_WILD_MON,            wWildMonEVs, NUM_STATS + 7 ; its EVs, ability slot, marks, color, DVs, Nuzlocke rule
ENDM

BattlerSwapList:
	battler_swap_fields
	db 0 ; end

DEF SWAP_MODE = 1
DEF SWAP_ONE_SIDED = 0
BattlerCopyListPlayer:
	battler_swap_fields
	db 0 ; end

DEF SWAP_MODE = 2
DEF SWAP_ONE_SIDED = 0
BattlerCopyListEnemy:
	battler_swap_fields
	db 0 ; end

	assert BATTLER_SWAP_TOTAL == BATTLER_SLOT_SIZE, \
		"BATTLER_SLOT_SIZE (constants/battle_constants.asm) must be {d:BATTLER_SWAP_TOTAL}"
	assert wBattleMonStructEnd - wBattleMon == BATTLE_STRUCT_LENGTH
	assert wBattleMonHP - wBattleMon == BATTLEMON_HP
	assert wBattleMonType1 - wBattleMon == BATTLEMON_TYPE1
	assert wEnemyMonHP - wEnemyMon == BATTLEMON_HP
	assert wEnemyMonMoves - wEnemyMon == BATTLEMON_MOVES
	assert wEnemyMonStructEnd - wEnemyMon == BATTLE_STRUCT_LENGTH
	assert wEnemyMonEnd - wEnemyMonBaseStats == NUM_EXP_STATS + 2
	assert wBackupEnemyMonBaseExp + 1 - wBackupEnemyMonBaseStats == NUM_EXP_STATS + 2
	assert wPlayerProtectCount + 1 - wPlayerRolloutCount == 8
	assert wEnemyProtectCount + 1 - wEnemyRolloutCount == 8
	assert wEnemySwitchMonIndex + 1 - wEnemyAISwitchScore == 3
	assert wNuzlockeEncounter + 1 - wWildMonEVs == NUM_STATS + 7

GetBattlerSlotAddress::
; hl = the address of field hl (BSLOT_*) of slot a, in WRAMX bank BANK(wBattlerSlots).
; Preserves bc and de.
	push de
	ld de, BATTLER_SLOT_SIZE
	call BattlerSlotIndex
	jr z, .got_slot
.loop
	add hl, de
	dec a
	jr nz, .loop
.got_slot
	ld de, wBattlerSlots
	add hl, de
	pop de
	ret

BattlerSlotIndex:
; a = the place of slot a among the stored slots (P1-P3: 0-2, E1-E3: 3-5); z if 0.
; Preserves bc, de and hl.
	slot_bits
	cp BATTLER_SLOT_E1
	jr c, .got_index
	dec a
.got_index
	and a
	ret

ReadBattlerSlotByte::
; a = field hl (BSLOT_*) of slot a. Preserves bc and de.
	call GetBattlerSlotAddress
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBattlerSlots)
	ldh [rSVBK], a
	ld l, [hl]
	pop af
	ldh [rSVBK], a
	ld a, l
	ret

WriteBattlerSlotByte::
; Field hl (BSLOT_*) of slot a = e. Preserves bc and de.
	call GetBattlerSlotAddress
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBattlerSlots)
	ldh [rSVBK], a
	ld [hl], e
	pop af
	ldh [rSVBK], a
	ret

CopyFromBattlerSlot::
; Copy c bytes of field hl (BSLOT_*) of slot a to de (any WRAM). Clobbers bc.
	call GetBattlerSlotAddress
	ldh a, [rSVBK]
	push af
.loop
	ld a, BANK(wBattlerSlots)
	ldh [rSVBK], a
	ld a, [hli]
	ld b, a
	pop af
	push af
	ldh [rSVBK], a
	ld a, b
	ld [de], a
	inc de
	dec c
	jr nz, .loop
	pop af
	ldh [rSVBK], a
	ret

BattlerSlotMask::
; a = 1 << slot a. Preserves bc, de and hl.
	push hl
	slot_bits
	add LOW(.masks)
	ld l, a
	adc HIGH(.masks)
	sub l
	ld h, a
	ld a, [hl]
	pop hl
	ret

.masks
	db 1 << 0, 1 << 1, 1 << 2, 1 << 3, 1 << 4, 1 << 5, 1 << 6, 1 << 7

WildDoubleFleeSpeed::
; Fleeing a wild double battle: hEnemyMonSpeed = the faster foe's Speed.
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE
	ret nz
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, [wAreaSlots + 1]
	slot_partner ; the other foe
	ld b, a
	call BattlerSlotMask
	ld hl, wEmptyBattlerSlots
	and [hl]
	ret nz
	ld a, b
	ld hl, BSLOT_MON + wEnemyMonSpeed - wEnemyMon
	call ReadBattlerSlotByte
	ld d, a
	ld a, b
	ld hl, BSLOT_MON + wEnemyMonSpeed + 1 - wEnemyMon
	call ReadBattlerSlotByte
	ld e, a
	ldh a, [hEnemyMonSpeed]
	cp d
	jr c, .faster
	ret nz
	ldh a, [hEnemyMonSpeed + 1]
	cp e
	ret nc
.faster
	ld a, d
	ldh [hEnemyMonSpeed], a
	ld a, e
	ldh [hEnemyMonSpeed + 1], a
	ret

SwapInBattlerSlot::
; Load slot a into its side's area (wAreaSlots), saving the battler that was loaded there.
; Returns a = the slot that was loaded before (a itself if it already was), so calling this
; again with that slot restores it. Clobbers bc, de and hl.
; If the battler loaded there was an ally of the other side's, loaded as a target
; (CrossLoadAlly), it goes back to its slot and BATTLER_SLOT_ALLY_F of the slot returned is
; set: calling this with it loads that ally into the other side's area again.
	bit BATTLER_SLOT_ALLY_F, a
	jr nz, .ally
	ld c, a
	call BattlerSlotArea
	jr c, .stored
	; loaded: in its own side's area?
	ld b, a
	ld a, c
	slot_side
	cp b
	ld a, c
	ret z
	call EndCrossLoad ; it was its ally's target: back to its slot first
.stored
	ld hl, wAreaSideFlip
	ld de, wAreaSlots
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_area
	inc hl
	inc de
.got_area
	ld a, [hl]
	and a
	ld a, [de]
	jr z, .swap
	; an ally of the other side's is loaded there
	or 1 << BATTLER_SLOT_ALLY_F
	call EndCrossLoad
	ld b, a
	ld a, [de]
	cp c
	ld a, b
	ret z
.swap
	push af
	push bc
	ld a, [de]
	ld b, a
	ld a, c
	ld [de], a
	ld a, b
	call SaveBattlerSlot
	pop bc
	ld a, c
	call LoadBattlerSlot
	pop af
	ret

.ally
	slot_bits
	ld c, a
	call BattlerSlotArea
	ld a, c
	ret nc ; (loaded already)
	; the battler it replaces
	ld a, c
	slot_side
	xor 1
	ld hl, wAreaSlots
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld b, [hl]
	ld a, c
	call CrossLoadAlly
	ld a, b
	ret

BattlerSlotArea::
; a = slot -> a = the area its battler is loaded in (0: the player's, 1: the enemy's);
; carry if it isn't loaded. Preserves bc, de and hl.
	push hl
	ld hl, wAreaSlots
	cp [hl]
	jr z, .player_area
	inc hl
	cp [hl]
	jr z, .enemy_area
	pop hl
	scf
	ret

.player_area
	pop hl
	xor a
	ret

.enemy_area
	pop hl
	ld a, 1
	and a
	ret

CrossLoadAlly::
; Double battles: load the battler in slot a, an ally of the one loaded in its side's area,
; into the other side's area, as its target. The foe loaded there is saved. Until EndCrossLoad,
; wAreaSideFlip marks that area (GetAreaSide gives the ally's real side) and the ally's
; party struct stands in the other party at its own index, so code that writes "the
; target's party mon" reaches it. Preserves bc, de and hl.
	push bc
	push de
	push hl
	call EndCrossLoad
	ld e, a ; the ally's slot
	; d = the area it goes to
	slot_side
	xor 1
	ld d, a
	ld hl, wAreaSlots
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ld [hl], e
	push de
	push af
	call SaveBattlerSlot ; the foe that was there
	pop af
	pop de
	add a
	inc a ; the foe's slot * 2 + 1
	ld hl, wAreaSideFlip
	ld c, d
	ld b, 0
	add hl, bc
	ld [hl], a
	push de
	ld a, e
	or $a0 ; load, other side
	ld c, a
	call BattlerSlotCopy
	pop de
	ld a, d
	call SwapCrossPartyStruct
	pop hl
	pop de
	pop bc
	ret

OtherSideSlots::
; a = slot -> b, c = the two other slots on its side: the next one (the first after the
; last) and the one after it. Preserves de and hl.
	slot_bits
	ld c, a
	slot_side_first
	ld b, a
	ld a, c
	sub b
	call .next
	push af
	call .next
	add b
	ld c, a
	pop af
	add b
	ld b, a
	ret

.next
	inc a
	cp BATTLER_SIDE_SLOTS
	ret c
	xor a
	ret

FirstOtherSlot::
; a = slot -> a = the first other slot on its side with a battler (in OtherSideSlots' order).
; Carry if neither has one; then a = the lower of the two. Preserves bc, de and hl.
	push bc
	call OtherSideSlots
	ld a, b
	call IsBattlerSlotEmpty
	jr z, .done
	ld a, c
	call IsBattlerSlotEmpty
	jr z, .done
	cp b
	jr c, .none
	ld a, b
.none
	scf
.done
	pop bc
	ret

IsBattlerSlotEmpty::
; nz if slot a has no battler. Preserves a, bc, de and hl.
	push bc
	ld c, a
	call BattlerSlotMask
	ld b, a
	ld a, [wEmptyBattlerSlots]
	and b
	ld a, c
	pop bc
	ret

RandomSideSlot::
; a = a slot -> a = a random slot with a battler on that slot's side, b = how many have one.
; Carry if none. One battler: no random number is used; two: one bit (0: the lower slot).
; Preserves de and hl.
	push de
	slot_bits
	slot_side_first
	ld e, a
	; b = how many
	lb bc, 0, BATTLER_SIDE_SLOTS
.count
	call IsBattlerSlotEmpty
	jr nz, .not_out
	inc b
.not_out
	inc a
	dec c
	jr nz, .count
	ld a, b
	and a
	scf
	jr z, .done
	; d = which of them
	ld d, 0
	dec a
	jr z, .find
	dec a
	jr nz, .three
	call BattleRandom
	and 1
	jr .got_index
.three
	call BattleRandom
	and %11
	cp BATTLER_SIDE_SLOTS
	jr nc, .three
.got_index
	ld d, a
.find
	ld a, e
.find_loop
	call IsBattlerSlotEmpty
	jr nz, .find_next
	inc d
	dec d
	jr z, .found
	dec d
.find_next
	inc a
	jr .find_loop
.found
	and a
.done
	pop de
	ret

DefaultFoeSlot::
; a = slot -> a = the foe its moves go to by default; carry if no foe is out. In a double
; battle the slot facing it, else the other foe; in a triple battle the foes' centre slot,
; else their first, else their third. Preserves bc, de and hl.
	push bc
	slot_bits
	slot_opposite
	ld c, a
	ld a, [wDoubleBattle]
	cp BATTLE_TRIPLES
	ld a, c
	jr z, .triples
	call IsBattlerSlotEmpty
	jr z, .done
	slot_partner
	jr .last
.triples
	slot_side_first
	ld c, a
	inc a
	call IsBattlerSlotEmpty
	jr z, .done
	dec a
	call IsBattlerSlotEmpty
	jr z, .done
	add BATTLER_SIDE_SLOTS - 1
.last
	call IsBattlerSlotEmpty
	jr z, .done
	scf
.done
	pop bc
	ret

ClosedBattlerSlots::
; a = the mask of the slots that never hold a battler in this battle: a double battle's third
; slots; slot 3 and "slot 7" always (a triple battle marks them empty, so a slot_partner of a
; third slot is an empty slot). Preserves bc, de and hl.
	ld a, [wDoubleBattle]
	cp BATTLE_TRIPLES
	ld a, DOUBLES_CLOSED_SLOTS
	ret nz
	ld a, 1 << 3 | 1 << 7
	ret

InitBattlerSlots::
; A double or triple battle, before any lead is sent out: the closed slots are marked empty
; and every other slot gets the fresh live variables of its side.
	call ClosedBattlerSlots
	ld hl, wEmptyBattlerSlots
	or [hl]
	ld [hl], a
	ld c, NUM_BATTLER_SLOTS
.loop
	dec c
	ld a, c
	call IsBattlerSlotEmpty
	jr nz, .next
	push bc
	call SaveBattlerSlot
	pop bc
.next
	ld a, c
	and a
	jr nz, .loop
	ret

; wDoublesSpread, above its flags: a triple battle's spread move's targets, less 2
DEF DOUBLES_SPREAD_COUNT_SHIFT EQU 5
DEF DOUBLES_SPREAD_COUNT_MASK  EQU %11 << DOUBLES_SPREAD_COUNT_SHIFT
	assert DOUBLES_SPREAD_ALLY_F < DOUBLES_SPREAD_COUNT_SHIFT

DoublesSpreadSetup::
; The battler in slot c is about to use action b: wDoublesSpread = DOUBLES_SPREAD_ACTIVE if
; it's a move that hits every foe (BOTH_FOES) or everyone else (ALL_OTHERS: its allies too,
; DOUBLES_SPREAD_ALLY) and it has more than one target out, else 0. A triple battle also
; keeps how many (SpreadDamagePercent). Called moves (Metronome...) hit only the current
; target. Preserves bc.
	xor a
	ld [wDoublesSpread], a
	ld a, b
	and a ; BATTLEPLAYERACTION_USEMOVE?
	ret nz
	ld a, [wCurPlayerMove]
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_move
	ld a, [wCurEnemyMove]
.got_move
	call CountSpreadTargets
	ld a, e
	cp 2
	ret c
	ld a, [wDoubleBattle]
	cp BATTLE_TRIPLES
	ld a, 0
	jr nz, .got_count
	ld a, e
	sub 2
rept 8 - DOUBLES_SPREAD_COUNT_SHIFT
	rrca
endr
.got_count
	or d
	ld [wDoublesSpread], a
	ret

CountSpreadTargets:
; e = how many battlers move a of the battler in slot c would hit if it's a spread move (the
; foes out, its allies too for ALL_OTHERS), else 0; d = its DOUBLES_SPREAD_* flags. Preserves
; bc.
	push bc
	farcall GetMoveTarget
	pop bc
	lb de, 1 << DOUBLES_SPREAD_ACTIVE_F, 0 ; d = the flags, e = the targets
	cp MOVE_TARGET_BOTH_FOES
	jr z, .foes
	cp MOVE_TARGET_ALL_OTHERS
	ret nz
	push bc
	ld a, c
	call OtherSideSlots
	ld a, b
	call .count
	ld a, c
	call .count
	pop bc
	ld a, e
	and a
	jr z, .foes
	ld d, 1 << DOUBLES_SPREAD_ACTIVE_F | 1 << DOUBLES_SPREAD_ALLY_F
.foes
	ld a, c
	slot_opposite
	slot_side_first
rept BATTLER_SIDE_SLOTS
	call .count
	inc a
endr
	ret

.count
	call IsBattlerSlotEmpty
	ret nz
	inc e
	ret

SpreadDamagePercent::
; a = the percentage of its damage that a spread move with more than one target does: 75,
; and in a triple battle 75, 65, 55 or 50 with 2, 3, 4 or 5 targets out when it started.
; Preserves bc, de and hl.
	ld a, [wDoubleBattle]
	cp BATTLE_TRIPLES
	ld a, SPREAD_DAMAGE_PERCENT
	ret nz
	push hl
	ld a, [wDoublesSpread]
	and DOUBLES_SPREAD_COUNT_MASK
rept DOUBLES_SPREAD_COUNT_SHIFT
	rrca
endr
	add LOW(.Percents)
	ld l, a
	adc HIGH(.Percents)
	sub l
	ld h, a
	ld a, [hl]
	pop hl
	ret

.Percents:
	db SPREAD_DAMAGE_PERCENT, 65, 55, 50

AISpreadDamage::
; The AI, in a triple battle: wCurDamage, the estimate for wEnemyMoveStruct's move, as a
; spread move would do it with the targets out now (at least 1 if it wasn't 0). A double
; battle's estimates are left alone. Clobbers everything.
	ld a, [wDoubleBattle]
	cp BATTLE_TRIPLES
	ret nz
	ld a, [wAreaSlots + 1]
	ld c, a
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	call CountSpreadTargets
	ld a, e
	sub 2
	ret c
	ld e, a
	ld d, 0
	ld hl, SpreadDamagePercent.Percents
	add hl, de
	ld a, [hl]
	ldh [hMultiplier], a
	xor a
	ldh [hMultiplicand], a
	ld hl, wCurDamage
	ld a, [hli]
	ldh [hMultiplicand + 1], a
	ld b, a
	ld a, [hl]
	ldh [hMultiplicand + 2], a
	or b
	ret z
	call Multiply
	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	ld b, a
	ldh a, [hQuotient + 3]
	ld c, a
	or b
	jr nz, .store
	inc c
.store
	ld a, c
	ld [hld], a
	ld [hl], b
	ret

GetBattlerAllySlot::
; a = 0 or 1 -> a = that one of the two other slots on the side of the battler loaded in
; hBattleTurn's area (OtherSideSlots' order). Carry if a battler is in it (so it's stored, not
; loaded). Preserves de.
	push af
	ldh a, [hBattleTurn]
	ld c, a
	ld b, 0
	ld hl, wAreaSlots
	add hl, bc
	ld a, [hl]
	call OtherSideSlots
	pop af
	and a
	ld a, b
	jr z, .got_slot
	ld a, c
.got_slot
	call IsBattlerSlotEmpty
	ret nz ; (no carry)
	scf
	ret

DoublesChooseTarget::
; The loaded player battler chose a move: set its target (BATTLER_LINK_TARGET), its default
; foe (DefaultFoeSlot), or an ally for a move that helps its target (AllyDefaultTarget). If
; the move has one target and more than one of the others (the foes, its allies) is out, ask
; which. Carry if B was pressed.
	ld a, [wAreaSlots]
	call DefaultFoeSlot
	ld e, a
	; a triple battle: a move that helps an ally asks which, if two are out
	ld a, [wDoubleBattle]
	cp BATTLE_TRIPLES
	jr nz, .not_for_an_ally
	farcall HelpsAnAlly
	jr nc, .not_for_an_ally
	ld a, [wAreaSlots]
	call OtherSideSlots
	ld a, b
	call IsBattlerSlotEmpty
	jr nz, .not_for_an_ally
	ld a, c
	call IsBattlerSlotEmpty
	jr nz, .not_for_an_ally
	; (the lower slot first)
	ld a, b
	cp c
	jr c, .got_first_ally
	ld a, c
.got_first_ally
	or 1 << 7 ; TARGET_MENU_ALLIES_F
	farcall DoublesTargetMenu
	ret c
	ld e, a
	jr .set
.not_for_an_ally
	ld a, [wCurPlayerMove]
	farcall GetMoveTarget
	cp MOVE_TARGET_SELECTED
	jr nz, .set ; spread moves hit all their targets (DoublesSpreadPasses)
	; d = the battlers it can aim at, less one
	ld d, -1
	ld c, BATTLER_SLOT_E1
.foes
	ld a, c
	call .count
	inc c
	ld a, c
	cp BATTLER_SLOT_E1 + BATTLER_SIDE_SLOTS
	jr nz, .foes
	ld a, [wAreaSlots]
	call OtherSideSlots
	ld a, c
	call .count
	ld a, b
	call .count
	ld a, [wAreaSlots]
	call FirstOtherSlot
	jr c, .no_ally
	push af
	farcall AllyDefaultTarget
	jr nc, .not_for_ally
	pop af
	ld e, a
	jr .no_ally
.not_for_ally
	pop af
.no_ally
	ld a, d
	and a
	jr z, .set
	ld a, e ; the default
	push de
	farcall DoublesTargetMenu
	pop de
	ret c
	ld e, a
.set
	ld a, e
	call BattlerSlotMask
	ld [wPlayerBattlerLinks + BATTLER_LINK_TARGET], a
	and a
	ret

.count
	call IsBattlerSlotEmpty
	ret nz
	inc d
	ret

EndCrossLoad::
; Double battles: if an ally is loaded in the other side's area (CrossLoadAlly), save it
; back to its slot and load the foe that was there. Preserves all registers.
	push af
	ld a, [wAreaSideFlip]
	and a
	jr nz, .end
	ld a, [wAreaSideFlip + 1]
	and a
	jr nz, .end
	pop af
	ret

.end
	push bc
	push de
	push hl
	ld d, 0
	ld a, [wAreaSideFlip]
	and a
	jr nz, .got_area
	inc d
	ld a, [wAreaSideFlip + 1]
.got_area
	srl a
	ld e, a ; the foe's slot
	; the ally's level, status and HP to its party struct (it may have fainted)
	push de
	ld a, d
	and a
	jr nz, .enemy_area
	call UpdateBattleMonInParty
	jr .updated
.enemy_area
	call UpdateEnemyMonInParty
.updated
	pop de
	ld a, d
	call SwapCrossPartyStruct
	ld hl, wAreaSideFlip
	ld c, d
	ld b, 0
	add hl, bc
	ld [hl], b
	ld hl, wAreaSlots
	add hl, bc
	ld a, [hl] ; the ally's slot
	ld [hl], e
	push de
	or $20 ; save, other side
	ld c, a
	call BattlerSlotCopy
	pop de
	ld a, e
	call LoadBattlerSlot
	pop hl
	pop de
	pop bc
	pop af
	ret

SwapCrossPartyStruct:
; The ally loaded in area a: exchange its party struct with the other party's at the same
; index (the area's party index). Preserves de.
	and a
	ld a, [wCurBattleMon]
	jr z, .got_index
	ld a, [wCurOTMon]
.got_index
	push de
	push af
	ld hl, wPartyMon1
	call GetPartyLocation
	ld d, h
	ld e, l
	pop af
	ld hl, wOTPartyMon1
	call GetPartyLocation
	ld c, PARTYMON_STRUCT_LENGTH
.loop
	ld a, [de]
	ld b, [hl]
	ld [hli], a
	ld a, b
	ld [de], a
	inc de
	dec c
	jr nz, .loop
	pop de
	ret

SwapInPlayerPartyMon::
; a = party index. In a double battle, if that mon is out in the player's stored slot, load it
; into the player's area (the loaded battler is saved) and remember the swap for
; RestorePartyMonSwap. Code that edits a party mon and then updates the battle copy when
; it's wCurBattleMon then works for both of the player's battlers. One swap at a time.
; Preserves a, bc, de and hl.
	push bc
	push de
	push hl
	ld b, a
	ld a, [wDoubleBattle]
	and a
	jr z, .done
	ld a, [wPartyMonSwap]
	and a
	jr nz, .done
	ld a, [wCurBattleMon]
	cp b
	jr z, .done ; already loaded
	ld a, [wAreaSlots]
	ld d, b
	call OtherSideSlots
	ld e, c
	ld c, b
	ld b, d
	call .is_slots_mon
	jr z, .swap
	ld c, e
	call .is_slots_mon
	jr nz, .done
.swap
	push bc ; SwapInBattlerSlot clobbers bc (b = the party index, returned in a)
	ld a, c
	call SwapInBattlerSlot
	pop bc
	or $80
	ld [wPartyMonSwap], a
.done
	ld a, b
	pop hl
	pop de
	pop bc
	ret

SwapInPlayerPartyMon.is_slots_mon:
; z if slot c holds the player's party mon b. Preserves bc and de.
	ld a, c
	call IsBattlerSlotEmpty
	ret nz
	ld hl, BSLOT_PARTY_INDEX
	call ReadBattlerSlotByte
	cp b
	ret

RestorePartyMonSwap::
; Load back the battler that SwapInPlayerPartyMon replaced, if it swapped. Preserves bc, de and hl.
	ld a, [wPartyMonSwap]
	and a
	ret z
	push bc
	push de
	push hl
	ld b, a
	xor a
	ld [wPartyMonSwap], a
	ld a, b
	slot_bits
	call SwapInBattlerSlot
	pop hl
	pop de
	pop bc
	ret

IsPlayerMonOnField::
; z if the player's party mon a is on the field: the loaded battler (wCurBattleMon) or,
; in a double battle, any mon in wFieldMons. An empty loaded slot (its battler fainted)
; keeps its last mon in wCurBattleMon: then only wFieldMons counts.
; Preserves a, bc, de and hl.
	push hl
	push bc
	ld hl, wCurBattleMon
	ld bc, wFieldMons
	push af
	ld a, [wAreaSlots]
	jr _IsMonOnFieldCheckSlot

IsEnemyMonOnField::
; z if the enemy's party mon a is on the field (see IsPlayerMonOnField).
	push hl
	push bc
	ld hl, wCurOTMon
	ld bc, wFieldMons + 1
	push af
	ld a, [wAreaSlots + 1]
_IsMonOnFieldCheckSlot:
; a = the side's loaded slot; nz if it is an empty slot of a double battle
	push de
	ld d, a
	ld a, [wDoubleBattle]
	and a
	jr z, .got_empty
	ld a, [wEmptyBattlerSlots]
	inc d
.shift
	dec d
	jr z, .got_bit
	rrca
	jr .shift
.got_bit
	and 1
.got_empty
	pop de
	jr nz, .empty_slot
	pop af
	jr _IsMonOnField

.empty_slot
	pop af
	ld h, a
	jr _IsMonOnField.field_mons

_IsMonOnField:
	cp [hl]
	ld h, a
	jr z, .done
.field_mons
	ld a, [wDoubleBattle]
	and a
	jr z, .not_on_field
	ld a, [bc]
	ld l, h
	inc l
.shift
	dec l
	jr z, .got_bit
	rrca
	jr .shift
.got_bit
	and 1
	xor 1 ; z if the bit was set
	jr .done
.not_on_field
	or 1 ; nz
.done
	ld a, h
	pop bc
	pop hl
	ret

UpdateFieldMons::
; Double battles: wFieldMons = the party mons of the battlers on the field, per side.
; Preserves bc, de and hl.
	ld a, [wDoubleBattle]
	and a
	ret z
	push bc
	push de
	push hl
	xor a
	ld [wFieldMons], a
	ld [wFieldMons + 1], a
	ld c, NUM_BATTLER_SLOTS
.loop
	dec c
	ld a, c
	call BattlerSlotMask
	ld hl, wEmptyBattlerSlots
	and [hl]
	jr nz, .next
	; party index: the live one if this slot is loaded, else the stored one
	ld hl, BSLOT_PARTY_INDEX
	call ReadBattlerVar
	; set bit a in this side's mask
	ld b, a
	inc b
	xor a
	scf
.bit
	rla
	dec b
	jr nz, .bit
	ld hl, wFieldMons
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_mask
	inc hl
.got_mask
	or [hl]
	ld [hl], a
.next
	ld a, c
	and a
	jr nz, .loop
	pop hl
	pop de
	pop bc
	ret

BattlerLeavesField::
; Double battles: the battler in area a (0: the player's, 1: the enemy's) leaves the field,
; or a new one starts fresh there. Its own links (BATTLER_LINK_*) are cleared and its Lock-On
; ends. The other battlers' links to its slot that end when it leaves (trapped by, Mean Look
; by, attracted to, locked on to, last attacker) are cleared, with their effects: a Wrap it
; started, an attraction to it. Seeded by and the chosen targets stay: they go to whoever is
; in that slot. Preserves bc, de and hl.
	push de
	ld e, 0 ; no own links kept
	jr _BattlerLeavesField

BatonPassLeavesField::
; As BattlerLeavesField, for a battler leaving by Baton Pass: the links it passes on stay with
; its slot (the chosen target, seeded by, Mean Look by, locked on to). Preserves bc, de, hl.
	push de
	ld e, 1 << BATTLER_LINK_TARGET | 1 << BATTLER_LINK_SEEDED_BY | 1 << BATTLER_LINK_MEAN_LOOK_BY | 1 << BATTLER_LINK_LOCKED_ON_TO
_BattlerLeavesField:
	ld d, a
	ld a, [wDoubleBattle]
	and a
	jp z, .singles
	push bc
	push hl
	ld hl, wAreaSlots
	ld a, d
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld c, [hl] ; c = the leaving slot
	; its Lock-On ends (unless it's passed on): the target's SUBSTATUS_LOCK_ON
	bit BATTLER_LINK_LOCKED_ON_TO, e
	jr nz, .own_links
	ld hl, BSLOT_LINKS + BATTLER_LINK_LOCKED_ON_TO
	call ReadBattlerVar
	call BattlerMaskToSlot
	jr c, .own_links
	push bc
	ld c, a
	ld hl, BSLOT_SUBSTATUS + 4
	ld b, ~(1 << SUBSTATUS_LOCK_ON)
	call AndBattlerVar
	pop bc
.own_links
	ld hl, BSLOT_LINKS
	ld b, 0
	ld d, NUM_BATTLER_LINKS
.own_loop
	srl e
	call nc, AndBattlerVar
	inc hl
	dec d
	jr nz, .own_loop
	; every other battler on the field: d = ~(1 << the leaving slot)
	ld a, c
	call BattlerSlotMask
	cpl
	ld d, a
	ld e, c
	ld c, NUM_BATTLER_SLOTS
.loop
	dec c
	ld a, c
	cp e
	jr z, .next
	call BattlerSlotMask
	ld hl, wEmptyBattlerSlots
	and [hl]
	jr nz, .next
	; trapped by it: the Wrap ends
	ld hl, BSLOT_LINKS + BATTLER_LINK_TRAPPED_BY
	call ReadBattlerVar
	or d
	inc a
	jr nz, .not_trapped
	ld hl, BSLOT_WRAP_COUNT
	ld b, 0
	call AndBattlerVar
.not_trapped
	; attracted to it: the attraction ends
	ld hl, BSLOT_LINKS + BATTLER_LINK_ATTRACTED_TO
	call ReadBattlerVar
	or d
	inc a
	jr nz, .not_attracted
	ld hl, BSLOT_SUBSTATUS
	ld b, ~(1 << SUBSTATUS_IN_LOVE)
	call AndBattlerVar
.not_attracted
	ld hl, BSLOT_LINKS + BATTLER_LINK_TRAPPED_BY
	ld b, d
	call AndBattlerVar ; TRAPPED_BY
	inc hl
	call AndBattlerVar ; MEAN_LOOK_BY
	inc hl
	call AndBattlerVar ; ATTRACTED_TO
	inc hl
	call AndBattlerVar ; LOCKED_ON_TO
	inc hl
	call AndBattlerVar ; LAST_ATTACKER
.next
	ld a, c
	and a
	jr nz, .loop
	pop hl
	pop bc
.singles
	pop de
	ret

	assert BATTLER_LINK_MEAN_LOOK_BY == BATTLER_LINK_TRAPPED_BY + 1
	assert BATTLER_LINK_ATTRACTED_TO == BATTLER_LINK_TRAPPED_BY + 2
	assert BATTLER_LINK_LOCKED_ON_TO == BATTLER_LINK_TRAPPED_BY + 3
	assert BATTLER_LINK_LAST_ATTACKER == BATTLER_LINK_TRAPPED_BY + 4
	assert NUM_BATTLER_LINKS == BATTLER_LINK_LAST_ATTACKER + 1

BattlerMaskToSlot::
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

BattlerVarAddress:
; hl = the address of field hl (BSLOT_*, a field both sides have) of the battler in slot c:
; its live variable if the slot is loaded, else its slot storage. a = the WRAM bank to map.
; Preserves bc and de.
	push de
	push bc
	ld a, c
	call BattlerSlotArea
	jr c, .stored
	ld b, a ; the area it's loaded in
	; find the BattlerSwapList entry holding the field
	ld e, l ; slots are smaller than 256 bytes
	ld hl, BattlerSwapList
.scan
	ld a, e
	sub [hl]
	jr c, .found
	ld e, a
	inc hl
	inc hl
	inc hl
	inc hl
	inc hl
	jr .scan
.found
	inc hl
	dec b
	jr nz, .got_side
	inc hl
	inc hl
.got_side
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld d, 0
	add hl, de
	ld a, BANK(wEnemyMon) ; the live WRAMX variables
	jr .done
.stored
	ld a, c
	call GetBattlerSlotAddress
	ld a, BANK(wBattlerSlots)
.done
	pop bc
	pop de
	ret

	assert BATTLER_SLOT_SIZE < $100

ReadBattlerVar::
; a = field hl (BSLOT_*) of the battler in slot c (loaded or stored). Preserves bc, de, hl.
	push de
	push hl
	call BattlerVarAddress
	ld d, a
	ldh a, [rSVBK]
	ld e, a
	ld a, d
	ldh [rSVBK], a
	ld d, [hl]
	ld a, e
	ldh [rSVBK], a
	ld a, d
	pop hl
	pop de
	ret

AndBattlerVar::
; Field hl (BSLOT_*) of the battler in slot c &= b (b = 0 clears it). Preserves bc, de, hl.
	push de
	push hl
	call BattlerVarAddress
	ld d, a
	ldh a, [rSVBK]
	ld e, a
	ld a, d
	ldh [rSVBK], a
	ld a, [hl]
	and b
	ld [hl], a
	ld a, e
	ldh [rSVBK], a
	pop hl
	pop de
	ret

SetTargetLink::
; Double battles: link a (BATTLER_LINK_*) of the target (the battler loaded opposite
; hBattleTurn's) = the user's slot. Does nothing in singles. Preserves all registers.
	push hl
	push bc
	ld c, a
	ldh a, [hBattleTurn]
	call _AreaSlotMask ; the user's slot
	ld b, a
	ldh a, [hBattleTurn]
	xor 1
	jr _SetLink

SetUserLink::
; Double battles: link a (BATTLER_LINK_*) of the user (hBattleTurn's battler) = the target's
; slot. Does nothing in singles. Preserves all registers.
	push hl
	push bc
	ld c, a
	ldh a, [hBattleTurn]
	xor 1
	call _AreaSlotMask ; the target's slot
	ld b, a
	ldh a, [hBattleTurn]
_SetLink:
	; a = the area whose links change, b = the mask, c = the link
	ld hl, wPlayerBattlerLinks
	and a
	jr z, .got_links
	ld hl, wEnemyBattlerLinks
.got_links
	ld a, [wDoubleBattle]
	and a
	jr z, .done
	ld a, l
	add c
	ld l, a
	adc h
	sub l
	ld h, a
	ld [hl], b
.done
	ld a, c
	pop bc
	pop hl
	ret

DoublesCheckLockOn::
; Hit check: in a double battle, z unless the target is the one the user locked on to (then
; the user's lock-on is used up, and nz). Always nz in singles. Preserves bc, de and hl.
	ld a, [wDoubleBattle]
	and a
	jr z, .singles
	push hl
	push bc
	ldh a, [hBattleTurn]
	xor 1
	call _AreaSlotMask ; the target's slot
	ld b, a
	ld hl, wPlayerBattlerLinks + BATTLER_LINK_LOCKED_ON_TO
	ldh a, [hBattleTurn]
	and a
	jr z, .got_links
	ld hl, wEnemyBattlerLinks + BATTLER_LINK_LOCKED_ON_TO
.got_links
	ld a, [hl]
	and b
	jr z, .done
	ld [hl], 0
	or 1
.done
	pop bc
	pop hl
	ret

.singles
	inc a ; nz
	ret

DoublesNoteHit::
; A move of the user damages the target (wCurDamage): in a double battle, the target's last
; attacker is the user (BATTLER_LINK_LAST_ATTACKER) and its last damage this turn is
; wCurDamage (Counter, Mirror Coat). Preserves all registers.
	push af
	ld a, [wDoubleBattle]
	and a
	jr z, .done
	push hl
	ld a, BATTLER_LINK_LAST_ATTACKER
	call SetTargetLink
	ld hl, wEnemyLastDamage
	ldh a, [hBattleTurn]
	and a
	jr z, .got_damage
	ld hl, wPlayerLastDamage
.got_damage
	ld a, [wCurDamage]
	ld [hli], a
	ld a, [wCurDamage + 1]
	ld [hl], a
	pop hl
.done
	pop af
	ret

DoublesSetFutureSightTarget::
; The user foresaw an attack: in a double battle, it will hit the target's slot (whoever is
; there then). Preserves all registers.
	push af
	ld a, [wDoubleBattle]
	and a
	jr z, .done
	push bc
	push hl
	ldh a, [hBattleTurn]
	xor 1
	call _AreaSlotMask
	ld b, a
	ld hl, wPlayerFutureSightTarget
	ldh a, [hBattleTurn]
	and a
	jr z, .got_user
	ld hl, wEnemyFutureSightTarget
.got_user
	ld [hl], b
	pop hl
	pop bc
.done
	pop af
	ret

DoublesHazeStored::
; Haze in a double battle: the stat levels of the two battlers that aren't loaded are reset
; too (the move resets the loaded pair itself). Preserves bc, de and hl.
	ld a, [wDoubleBattle]
	and a
	ret z
	push bc
	push de
	push hl
	ld hl, .haze
	call _ForStoredBattlers
	pop hl
	pop de
	pop bc
	ret

.haze
	ld hl, wPlayerStatLevels
	ldh a, [hBattleTurn]
	and a
	jr z, .got_levels
	ld hl, wEnemyStatLevels
.got_levels
	ld a, BASE_STAT_LEVEL
	ld b, NUM_LEVEL_STATS
.fill
	ld [hli], a
	dec b
	jr nz, .fill
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy
	farjp CalcPlayerStats
.enemy
	farjp CalcEnemyStats

DoublesPerishStored::
; Perish Song in a double battle: the two battlers that aren't loaded hear it too (the move
; handles the loaded pair). a = 1 if it started a count on one of them, else 0 (and in
; singles). Preserves bc, de and hl.
	ld a, [wDoubleBattle]
	and a
	ret z
	push bc
	push de
	push hl
	xor a
	ld [wDoublesTemp], a
	ld hl, .perish
	call _ForStoredBattlers
	pop hl
	pop de
	pop bc
	ld a, [wDoublesTemp]
	ret

.perish
	ld hl, wPlayerSubStatus1
	ld de, wPlayerPerishCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_vars
	ld hl, wEnemySubStatus1
	ld de, wEnemyPerishCount
.got_vars
	bit SUBSTATUS_PERISH, [hl]
	ret nz
	set SUBSTATUS_PERISH, [hl]
	ld a, 4
	ld [de], a
	ld a, 1
	ld [wDoublesTemp], a
	ret

_ForStoredBattlers:
; Call hl for each battler on the field that isn't loaded, with it swapped in (c = its slot,
; hBattleTurn = its side). The battlers that were loaded are loaded back after each call.
	ldh a, [hBattleTurn]
	push af
	ld c, 0
.loop
	ld a, c
	call BattlerSlotMask
	push hl
	ld hl, wEmptyBattlerSlots
	and [hl]
	jr nz, .skip ; empty
	ld a, c
	call BattlerSlotArea
	jr nc, .skip ; loaded
	pop hl
	push bc
	push hl
	ld a, c
	call SwapInBattlerSlot
	pop hl
	pop bc
	push af ; the slot loaded before
	push bc
	push hl
	ld a, c
	slot_side
	ldh [hBattleTurn], a
	call _hl_
	pop hl
	pop bc
	pop af
	push bc
	push hl
	call SwapInBattlerSlot
	pop hl
	pop bc
	jr .next
.skip
	pop hl
.next
	inc c
	ld a, c
	cp NUM_BATTLER_SLOTS
	jr nz, .loop
	pop af
	ldh [hBattleTurn], a
	ret

_AreaSlotMask:
; a = 1 << the slot loaded in area a. Preserves bc, de.
	ld hl, wAreaSlots
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	jmp BattlerSlotMask

SaveBattlerSlot::
; Copy the live variables of slot a's side into slot a.
	ld c, a
	jr BattlerSlotCopy

LoadBattlerSlot::
; Copy slot a into the live variables of its side.
	or $80
	ld c, a
	; fallthrough

BattlerSlotCopy:
; c: slot in bits 0-2; bit 7 set: load (slot -> live), else save (live -> slot);
; bit 5 set: to or from the other side's live variables, only the fields both sides have.
; Live WRAMX variables are in BANK(wEnemyMon); the slots are in BANK(wBattlerSlots).
	ldh a, [rSVBK]
	push af
	; bit 4 = the live variables' side
	res 4, c
	ld a, c
rept 5 - BATTLER_SLOT_ENEMY_F
	rrca ; bit 5 -> the side's bit
endr
	xor c
	bit BATTLER_SLOT_ENEMY_F, a
	jr z, .got_live_side
	set 4, c
.got_live_side
	ld a, c
	call BattlerSlotIndex
	ld hl, wBattlerSlots
	ld de, BATTLER_SLOT_SIZE
	jr z, .got_slot
.slot_loop
	add hl, de
	dec a
	jr nz, .slot_loop
.got_slot
	ld d, h
	ld e, l
	ld a, BANK(wBattlerSlots)
	ldh [rSVBK], a
	ld hl, BattlerCopyListPlayer
	bit 4, c
	jr z, .entry
	ld hl, BattlerCopyListEnemy
.entry
	ld a, [hli]
	and a
	jr z, .done
	ld b, a
	and COPY_SKIP | COPY_BANKED
	jr nz, .special
	ld a, [hli]
	push hl
	ld h, [hl]
	ld l, a
	bit 7, c
	jr nz, .load
.save
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .save
.next
	pop hl
	inc hl
	jr .entry

.load
	ld a, [de]
	inc de
if DEF(SWAP_TEST)
	bit 6, c
	jr z, .not_wipe
	ld a, $a5
.not_wipe
endc
	ld [hli], a
	dec b
	jr nz, .load
	jr .next

.special
	ld a, b
	cp COPY_PAIRS_END
	jr nz, .not_pairs_end
	bit 5, c
	jr z, .entry
	jr .done

.not_pairs_end
	add a
	jr c, .skip
	; a live WRAMX variable: a bank switch for each byte
	res COPY_BANKED_F, b
	ld a, [hli]
	push hl
	ld h, [hl]
	ld l, a
	bit 7, c
	jr nz, .banked_load
.banked_save
	ld a, BANK(wEnemyMon)
	ldh [rSVBK], a
	ld a, [hli]
	push af
	ld a, BANK(wBattlerSlots)
	ldh [rSVBK], a
	pop af
	ld [de], a
	inc de
	dec b
	jr nz, .banked_save
	jr .next

.banked_load
	ld a, BANK(wBattlerSlots)
	ldh [rSVBK], a
	ld a, [de]
	inc de
if DEF(SWAP_TEST)
	bit 6, c
	jr z, .banked_not_wipe
	ld a, $a5
.banked_not_wipe
endc
	push af
	ld a, BANK(wEnemyMon)
	ldh [rSVBK], a
	pop af
	ld [hli], a
	dec b
	jr nz, .banked_load
	ld a, BANK(wBattlerSlots)
	ldh [rSVBK], a
	jr .next

.skip
	res COPY_SKIP_F, b
	ld a, e
	add b
	ld e, a
	jr nc, .entry
	inc d
	jr .entry

.done
	pop af
	ldh [rSVBK], a
	ret

if DEF(SWAP_TEST)
SwapTest::
; Test builds only (built with -D SWAP_TEST; see the harness README): send both sides through
; all four slots, wiping the live variables in between. Singles must play exactly as without it.
	ld a, BATTLER_SLOT_P1
	call .round_trip
	ld a, BATTLER_SLOT_P2
	call .round_trip
	ld a, BATTLER_SLOT_E1
	call .round_trip
	ld a, BATTLER_SLOT_E2
.round_trip
	push af
	call SaveBattlerSlot
	pop af
	push af
	or $c0 ; load with wipe: fill the live variables with $a5
	ld c, a
	call BattlerSlotCopy
	pop af
	jp LoadBattlerSlot
endc

SlotEmpty:
; nz if slot c has no battler. Preserves bc, de and hl.
	push bc
	ld a, c
	slot_bits
	ld b, a
	ld a, 1
	jr z, .got_mask
.mask_loop
	add a
	dec b
	jr nz, .mask_loop
.got_mask
	ld b, a
	ld a, [wEmptyBattlerSlots]
	and b
	pop bc
	ret

SnapshotTurnStartMons::
; At the start of a turn: wTurnStartMons = each slot's party index ($ff: empty).
; Preserves bc, de and hl.
	push bc
	push de
	push hl
	ld de, wTurnStartMons
	ld c, 0
.loop
	call SlotEmpty
	ld a, $ff
	jr nz, .store
	ld hl, BSLOT_PARTY_INDEX
	call ReadBattlerVar
.store
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTurnStartMons)
	ldh [rSVBK], a
	ld a, b
	ld [de], a
	pop af
	ldh [rSVBK], a
	inc de
	inc c
	ld a, c
	cp NUM_BATTLER_SLOTS
	jr nz, .loop
	pop hl
	pop de
	pop bc
	ret

EnteredThisTurn::
; Carry if hBattleTurn's battler wasn't in its slot when the turn started (it switched
; in, was dragged in or replaced a fainted mon this turn). Preserves bc, de and hl.
	push bc
	push hl
	ldh a, [hBattleTurn]
	ld c, a
	ld b, 0
	ld hl, wAreaSlots
	add hl, bc
	ld c, [hl]
	ld hl, wTurnStartMons
	add hl, bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTurnStartMons)
	ldh [rSVBK], a
	ld b, [hl]
	pop af
	ldh [rSVBK], a
	ldh a, [hBattleTurn]
	and a
	ld a, [wCurBattleMon]
	jr z, .got_index
	ld a, [wCurOTMon]
.got_index
	cp b
	pop hl
	pop bc
	scf
	ret nz
	and a
	ret

SlotAbility:
; a = the ability of the battler in slot c (loaded or stored); NO_ABILITY if the slot is
; empty. Preserves bc, de and hl.
	call SlotEmpty
	ld a, NO_ABILITY
	ret nz
	push hl
	ld hl, BSLOT_ABILITY
	call ReadBattlerVar
	pop hl
	ret

SlotCharmAbility:
; a = the ability of the charm of the battler in slot c, or NO_ABILITY (also if the slot is
; empty). Preserves bc, de and hl.
	call SlotEmpty
	ld a, NO_ABILITY
	ret nz
	push hl
	ld hl, BSLOT_MON + BATTLEMON_CHARM
	call ReadBattlerVar
	pop hl
	jmp CharmAbility

SlotHasAbility::
; z if the battler in slot c (loaded or stored) has ability a, its own or its charm's; nz if
; the slot is empty. Preserves a, bc, de and hl.
	push bc
	ld b, a
	call SlotAbility
	cp b
	call nz, SlotCharmAbility
	cp b
	ld a, b
	pop bc
	ret

ForEachSlotAbility:
; Call hl with a = each ability of the battler in slot c (NO_ABILITY if it's empty; its
; own, then its charm's) until it returns carry, and return that (no carry if none did). bc
; and de go to hl as they are.
	push hl
	call SlotCharmAbility
	push af
	call SlotAbility
	jmp ForEachAbilityThenCharm

TargetAllyHasAbility::
; z if the ally of the battler opposite hBattleTurn's (the move's target) has ability a: nz
; in a single battle, if that slot is empty, or if hBattleTurn's battler (the attacker) has
; Mold Breaker. Preserves a, bc, de and hl.
	push af
	ld a, ABILITY_MOLD_BREAKER
	call UserHasAbility
	jr z, AllyHasAbility.ignored
	ldh a, [hBattleTurn]
	xor 1
	jr AllyHasAbility.got_side

AllyHasAbility::
; z if an ally of hBattleTurn's battler has ability a: nz in a single battle or if no ally
; is out. Preserves a, bc, de and hl.
	push af
	ldh a, [hBattleTurn]
.got_side
; a = the side whose battler's ally is checked; the ability pushed
	push hl
	push bc
	ld c, a
	ld a, [wDoubleBattle]
	and a
	jr z, .single
	ld b, 0
	ld hl, wAreaSlots
	add hl, bc
	ld a, [hl]
	call OtherSideSlots ; its allies' slots
	ld hl, sp + 5 ; the pushed a
	ld a, [hl]
	push bc
	ld c, b
	call SlotHasAbility
	pop bc
	call nz, SlotHasAbility
	pop bc
	pop hl
	inc sp ; (the pushed af, keeping the flags)
	inc sp
	ret

.single
	pop bc
	pop hl
.ignored
	pop af
	or a ; nz (abilities aren't 0)
	ret

DoublesRedirectTarget::
; a = the target slot of the battler in slot c's move (wCurPlayerMove / wCurEnemyMove)
; -> a = the slot that takes it (RedirectTargetSlot; not for a Mold Breaker user).
; Preserves bc, de and hl.
	push de
	ld e, a
	ld a, ABILITY_MOLD_BREAKER
	call SlotHasAbility
	ld a, e
	jr z, .done
	ld a, [wCurPlayerMove]
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_move
	ld a, [wCurEnemyMove]
.got_move
	ld d, e
	ld e, a
	ld a, d
	call RedirectTargetSlot
.done
	pop de
	ret

RedirectTargetSlot::
; a = the target slot of single-target move e -> a = the slot that takes it: an ally of the
; target instead if the move is Electric (Water) and that ally has Lightning Rod (Storm
; Drain) but the target doesn't. Preserves bc, de and hl.
	push bc
	push hl
	ld c, a
	ld a, e
	farcall GetMoveTarget
	cp MOVE_TARGET_SELECTED
	jr nz, .keep
	ld l, e
	ld a, MOVE_TYPE
	call GetMoveAttribute
	and TYPE_MASK
	ld b, ABILITY_LIGHTNING_ROD
	cp ELECTRIC
	jr z, .check
	ld b, ABILITY_STORM_DRAIN
	cp WATER
	jr nz, .keep
.check
	ld a, b
	call SlotHasAbility
	jr z, .keep
	; an ally of the target with it takes the move
	push de
	ld d, c
	ld e, b
	ld a, c
	call OtherSideSlots
	ld a, e
	push bc
	ld c, b
	call SlotHasAbility
	pop bc
	jr z, .first_ally
	call SlotHasAbility
	jr z, .redirected
	ld c, d
	jr .redirected
.first_ally
	ld c, b
.redirected
	pop de
.keep
	ld a, c
	pop hl
	pop bc
	ret

AirLockOnField::
; Carry if a battler on the field has Air Lock or Cloud Nine. Preserves bc, de and hl.
	ld a, [wDoubleBattle]
	and a
	jr nz, .doubles
	push hl
	ld hl, wBattleMonAbility
	call .IsAirLockAt
	jr z, .single_yes
	ld hl, wEnemyMonAbility
	call .IsAirLockAt
.single_yes
	pop hl
	jr z, .yes
	and a
	ret

.IsAirLockAt:
; z if the battler whose ability variable is at hl has Air Lock or Cloud Nine
	ld a, ABILITY_AIR_LOCK
	call HasAbilityAt
	ret z
	ld a, ABILITY_CLOUD_NINE
	jmp HasAbilityAt

.doubles
	push bc
	ld c, NUM_BATTLER_SLOTS
.loop
	dec c
	ld a, ABILITY_AIR_LOCK
	call SlotHasAbility
	jr z, .found
	ld a, ABILITY_CLOUD_NINE
	call SlotHasAbility
	jr z, .found
	inc c
	dec c
	jr nz, .loop
	pop bc
	and a
	ret

.found
	pop bc
.yes
	scf
	ret

TrappedByAbility::
; Carry if the battler loaded in area a (0: the player's, 1: the enemy's) can't switch out or
; flee because of a foe's ability, or its own Ingrain: Shadow Tag (not a Shadow Tag holder itself), Arena Trap
; (not Flying types or Levitate), Magnet Pull (Steel types). Ghost types always escape.
; Preserves bc, de and hl.
	push bc
	push de
	push hl
	; b: bit 7 = the area, bit 0 = it has Shadow Tag, bit 1 = it has Levitate
	rrca
	and 1 << 7
	ld b, a
	ld a, GHOST
	call .HasType
	jr z, .no
	; Ingrain: its own roots trap it
	bit 7, b
	ld a, [wPlayerSubStatus2]
	jr z, .got_ingrain
	ld a, [wEnemySubStatus2]
.got_ingrain
	bit SUBSTATUS_INGRAIN, a
	scf
	jr nz, .done
	bit 7, b
	ld hl, wBattleMonAbility
	ld de, wEnemyMonAbility ; the foe's (single battles)
	jr z, .got_own
	ld hl, wEnemyMonAbility
	ld de, wBattleMonAbility
.got_own
	ld a, ABILITY_SHADOW_TAG
	call HasAbilityAt
	jr nz, .no_shadow_tag
	set 0, b
.no_shadow_tag
	ld a, ABILITY_LEVITATE
	call HasAbilityAt
	jr nz, .no_levitate
	set 1, b
.no_levitate
	ld hl, .Traps
	ld a, [wDoubleBattle]
	and a
	jr nz, .doubles
	call ForEachAbilityAtDE
	jr .done

.doubles
	; the foes' slots
	ld a, b
	rlca
	xor 1
	and 1
rept BATTLER_SLOT_ENEMY_F
	add a
endr
	ld c, a
	call ForEachSlotAbility
	jr c, .done
	inc c
	ld hl, .Traps
	call ForEachSlotAbility
	jr c, .done
	inc c
	ld hl, .Traps
	call ForEachSlotAbility
	jr .done

.no
	and a
.done
	pop hl
	pop de
	pop bc
	ret

.Traps:
; a = a foe's ability, b = as above -> carry if it traps the battler
	cp ABILITY_SHADOW_TAG
	jr nz, .arena_trap
	bit 0, b
	jr nz, .not_trapped
	scf
	ret
.arena_trap
	cp ABILITY_ARENA_TRAP
	jr nz, .magnet_pull
	ld a, FLYING
	call .HasType
	jr z, .not_trapped
	bit 1, b
	jr nz, .not_trapped
	scf
	ret
.magnet_pull
	cp ABILITY_MAGNET_PULL
	jr nz, .not_trapped
	ld a, STEEL
	call .HasType
	jr nz, .not_trapped
	scf
	ret
.not_trapped
	and a
	ret

.HasType:
; z if the battler in area (bit 7 of b) has type a. Preserves bc and de.
	push hl
	bit 7, b
	ld hl, wBattleMonType1
	jr z, .got_types
	ld hl, wEnemyMonType1
.got_types
	cp [hl]
	jr z, .got_type
	inc hl
	cp [hl]
.got_type
	pop hl
	ret
