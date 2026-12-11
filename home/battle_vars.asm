GetBattleVar::
	push hl
	call GetBattleVarAddr
	pop hl
	ret

GetBattleVarAddr::
; Get variable from pair a, depending on whose turn it is.
; There are 23 variable pairs.
	push bc

	ld hl, BattleVarPairs
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc

	ld a, [hli]
	ld h, [hl]
	ld l, a

; Enemy turn uses the second byte instead.
; This lets battle variable calls be side-neutral.
	ldh a, [hBattleTurn]
	and a
	jr z, .getvar
	inc hl

.getvar
; var id
	ld a, [hl]
	ld c, a
	ld b, 0

	ld hl, BattleVarLocations
	add hl, bc
	add hl, bc

	ld a, [hli]
	ld h, [hl]
	ld l, a

	ld a, [hl]

	pop bc
	ret

BattleVarPairs:
; entries correspond to BATTLE_VARS_* constants
	table_width 2
	dw .Substatus1
	dw .Substatus2
	dw .Substatus3
	dw .Substatus4
	dw .Substatus5
	dw .Substatus1Opp
	dw .Substatus2Opp
	dw .Substatus3Opp
	dw .Substatus4Opp
	dw .Substatus5Opp
	dw .Status
	dw .StatusOpp
	dw .MoveAnim
	dw .MoveEffect
	dw .MovePower
	dw .MoveType
	dw .CurMove
	dw .LastCounter
	dw .LastCounterOpp
	dw .LastMove
	dw .LastMoveOpp
	dw .Ability
	dw .AbilityOpp
	assert_table_length NUM_BATTLE_VARS

;                   player                 enemy
.Substatus1:     db PLAYER_SUBSTATUS_1,    ENEMY_SUBSTATUS_1
.Substatus1Opp:  db ENEMY_SUBSTATUS_1,     PLAYER_SUBSTATUS_1
.Substatus2:     db PLAYER_SUBSTATUS_2,    ENEMY_SUBSTATUS_2
.Substatus2Opp:  db ENEMY_SUBSTATUS_2,     PLAYER_SUBSTATUS_2
.Substatus3:     db PLAYER_SUBSTATUS_3,    ENEMY_SUBSTATUS_3
.Substatus3Opp:  db ENEMY_SUBSTATUS_3,     PLAYER_SUBSTATUS_3
.Substatus4:     db PLAYER_SUBSTATUS_4,    ENEMY_SUBSTATUS_4
.Substatus4Opp:  db ENEMY_SUBSTATUS_4,     PLAYER_SUBSTATUS_4
.Substatus5:     db PLAYER_SUBSTATUS_5,    ENEMY_SUBSTATUS_5
.Substatus5Opp:  db ENEMY_SUBSTATUS_5,     PLAYER_SUBSTATUS_5
.Status:         db PLAYER_STATUS,         ENEMY_STATUS
.StatusOpp:      db ENEMY_STATUS,          PLAYER_STATUS
.MoveAnim:       db PLAYER_MOVE_ANIMATION, ENEMY_MOVE_ANIMATION
.MoveEffect:     db PLAYER_MOVE_EFFECT,    ENEMY_MOVE_EFFECT
.MovePower:      db PLAYER_MOVE_POWER,     ENEMY_MOVE_POWER
.MoveType:       db PLAYER_MOVE_TYPE,      ENEMY_MOVE_TYPE
.CurMove:        db PLAYER_CUR_MOVE,       ENEMY_CUR_MOVE
.LastCounter:    db PLAYER_COUNTER_MOVE,   ENEMY_COUNTER_MOVE
.LastCounterOpp: db ENEMY_COUNTER_MOVE,    PLAYER_COUNTER_MOVE
.LastMove:       db PLAYER_LAST_MOVE,      ENEMY_LAST_MOVE
.LastMoveOpp:    db ENEMY_LAST_MOVE,       PLAYER_LAST_MOVE
.Ability:        db PLAYER_ABILITY,        ENEMY_ABILITY
.AbilityOpp:     db ENEMY_ABILITY,         PLAYER_ABILITY

BattleVarLocations:
; entries correspond to PLAYER_* and ENEMY_* constants
	table_width 2 + 2
	dw wPlayerSubStatus1,          wEnemySubStatus1
	dw wPlayerSubStatus2,          wEnemySubStatus2
	dw wPlayerSubStatus3,          wEnemySubStatus3
	dw wPlayerSubStatus4,          wEnemySubStatus4
	dw wPlayerSubStatus5,          wEnemySubStatus5
	dw wBattleMonStatus,           wEnemyMonStatus
	dw wPlayerMoveStructAnimation, wEnemyMoveStructAnimation
	dw wPlayerMoveStructEffect,    wEnemyMoveStructEffect
	dw wPlayerMoveStructPower,     wEnemyMoveStructPower
	dw wPlayerMoveStructType,      wEnemyMoveStructType
	dw wCurPlayerMove,             wCurEnemyMove
	dw wLastPlayerCounterMove,     wLastEnemyCounterMove
	dw wLastPlayerMove,            wLastEnemyMove
	dw wBattleMonAbility,          wEnemyMonAbility
	assert_table_length NUM_BATTLE_VAR_LOCATION_PAIRS

; Ability checks in battle. A battler has its ability (wBattleMonAbility or
; wEnemyMonAbility; SlotHasAbility for a double battle's slots) and its charm's ability, if
; its charm is an ability charm: every battle check of a battler's abilities goes through
; these.

UserHasAbility::
; z if hBattleTurn's battler has ability a. Preserves a, bc, de and hl.
	push hl
	ld l, BATTLE_VARS_ABILITY
	jr _BattleVarHasAbility

OppHasAbility::
; z if the battler opposite hBattleTurn's has ability a. Preserves a, bc, de and hl.
	push hl
	ld l, BATTLE_VARS_ABILITY_OPP
_BattleVarHasAbility:
	push af
	ld a, l
	call GetBattleVarAddr
	pop af
	call HasAbilityAt
	pop hl
	ret

HasAbilityAt::
; z if the battler whose ability variable (wBattleMonAbility or wEnemyMonAbility) is at hl
; has ability a, its own or its charm's. Preserves a, bc, de and hl.
	cp [hl]
	ret z
	push bc
	ld b, a
	call AbilityVarCharm
	call CharmAbility
	cp b
	ld a, b
	pop bc
	ret

OppHasBreakableAbility::
; OppHasAbility for the abilities Mold Breaker ignores: nz if hBattleTurn's battler has Mold
; Breaker. Preserves a, bc, de and hl.
	push af
	ld a, ABILITY_MOLD_BREAKER
	call UserHasAbility
	jr z, .ignored
	pop af
	jr OppHasAbility

.ignored
	pop af
	or a ; nz (abilities aren't 0)
	ret

ForEachUserAbility::
; Call hl with a = each of hBattleTurn's battler's abilities (its own, then its charm's)
; until it returns carry, and return that (no carry if none did). bc and de go to hl as
; they are.
	ld a, BATTLE_VARS_ABILITY
	jr _ForEachBattleVarAbility

ForEachOppAbility::
; ForEachUserAbility for the battler opposite hBattleTurn's.
	ld a, BATTLE_VARS_ABILITY_OPP
_ForEachBattleVarAbility:
	push hl
	call GetBattleVarAddr ; a = its ability
	push af
	call AbilityVarCharm
	call CharmAbility
	pop hl ; h = its ability
	push af
	push hl
	ld hl, sp+4
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	jr ForEachAbilityThenCharm

ForEachAbilityAtDE::
; Call hl with a = each ability of the battler whose ability variable is at de until it
; returns carry, and return that (no carry if none did). bc and de go to hl as they are.
	push hl
	ld h, d
	ld l, e
	call AbilityVarCharm
	call CharmAbility
	pop hl
	push hl
	push af
	ld a, [de]
	; fallthrough

ForEachAbilityThenCharm::
; Call hl with a, then (unless it returned carry) with the charm's ability pushed last,
; unless that's NO_ABILITY; hl was pushed before it. Returns what the last call did.
	call _hl_
	jr c, .found
	pop af
	pop hl
	assert NO_ABILITY == 0
	and a
	ret z ; (no carry)
	jp hl

.found
	inc sp
	inc sp
	inc sp
	inc sp
	ret

ForEachBreakableOppAbility::
; ForEachOppAbility for the checks Mold Breaker ignores: none (no carry) if hBattleTurn's
; battler has Mold Breaker.
	ld a, ABILITY_MOLD_BREAKER
	call UserHasAbility
	jr nz, ForEachOppAbility
	and a
	ret

AbilityVarCharm:
; a = the charm (MON_CHARM byte) of the battler whose ability variable is at hl; 0 for any
; other address. Preserves bc, de and hl.
	ld a, l
	cp LOW(wBattleMonAbility)
	jr nz, .not_player
	ld a, h
	cp HIGH(wBattleMonAbility)
	ld a, [wBattleMonCharm]
	ret z
.not_player
	ld a, l
	cp LOW(wEnemyMonAbility)
	jr nz, .none
	ld a, h
	cp HIGH(wEnemyMonAbility)
	ld a, [wEnemyMonCharm]
	ret z
.none
	xor a
	ret

CharmAbility::
; a = the ability of charm a (a MON_CHARM byte), or NO_ABILITY. Preserves bc, de and hl.
	push bc
	call GetCharm
	cp CHARMKIND_ABILITY
	ld a, b
	pop bc
	ret z
	xor a ; NO_ABILITY
	ret

GetCharm::
; Charm a (a MON_CHARM byte): a = its kind (CHARMKIND_NONE without one), b and c = its
; parameters. Preserves de and hl.
	and CHARM_INDEX_MASK
	ret z
	cp NUM_CHARMS + 1
	jr nc, .none
	push hl
	ld l, a
	ld h, 0
	ld b, h
	ld c, l
	add hl, hl
	add hl, bc
	assert CHARM_ENTRY_LENGTH == 3
	ld bc, Charms - CHARM_ENTRY_LENGTH
	add hl, bc
	ld a, BANK(Charms)
	call GetFarByte
	push af
	inc hl
	ld a, BANK(Charms)
	call GetFarByte
	ld b, a
	inc hl
	ld a, BANK(Charms)
	call GetFarByte
	ld c, a
	pop af
	pop hl
	ret

.none
	xor a
	ret

; Held effects in battle (UserHasHeldEffect and the rest are in Effect Commands).

BattlerHasHeldEffect::
; For UserHasHeldEffect and the rest: the effect pushed (af), then b = the effect of the
; battler's held item, c = its parameter, hl = its item ID, a = the battler's side (0: the
; player's). z if its item or its charm has the effect (once, even if both do); then c =
; its parameter (a charm's: hl = the battler's charm byte). Returns a = the effect.
; Preserves de.
	push hl
	ld hl, wBattleMonCharm
	and a
	jr z, .got_side
	ld hl, wEnemyMonCharm
.got_side
	push hl
	ld hl, sp+5 ; the pushed effect
	ld a, [hl]
	pop hl
	cp b
	jr z, .item
	push de
	ld d, a
	ld a, [hl]
	call GetCharm
	cp CHARMKIND_HELD
	ld a, d
	pop de
	jr nz, .item ; (nz)
	cp b
	jr nz, .item
	inc sp
	inc sp
	jr .drop_effect

.item
	pop hl
.drop_effect
	inc sp
	inc sp
	ret

GetItemHeldEffect::
; Return the effect of item b in bc.
	ld a, b
	and a
	ret z

	push hl
	call GetItemIndexFromID
	ld b, h
	ld c, l
	ld a, BANK(ItemAttributes)
	ld hl, ItemAttributes
	call LoadIndirectPointer

	ld bc, ITEMATTR_EFFECT
	add hl, bc

	ld a, BANK(ItemAttributes)
	call GetFarByte

	ld b, a

	inc hl
	ld a, BANK(ItemAttributes)
	call GetFarByte

	ld c, a
	pop hl
	ret
