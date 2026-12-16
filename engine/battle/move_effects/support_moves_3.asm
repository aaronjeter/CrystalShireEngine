; The cheap group of support moves (Dec 10, 2026; claude/support-moves-3.md in the project):
; Coaching, Aromatic Mist, Howl, Life Dew, Jungle Healing, Lucky Chant, Feint and Memento.
; (Struggle Bug and Parting Shot are data and script only.) One command, `supportmove`,
; behind the BattleCommand_SupportMove stub; the move's effect picks the routine.

_BattleCommand_SupportMove::
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_COACHING
	jr z, DoCoaching
	cp EFFECT_AROMATIC_MIST
	jr z, DoAromaticMist
	cp EFFECT_HOWL
	jr z, DoHowl
	cp EFFECT_LIFE_DEW
	jp z, DoLifeDew
	cp EFFECT_JUNGLE_HEALING
	jp z, DoLifeDew
	cp EFFECT_LUCKY_CHANT
	jp z, DoLuckyChant
	cp EFFECT_FEINT
	jp z, DoFeint
	cp EFFECT_MEMENTO
	jp z, DoMemento
	ret

; ---------------------------------------------------------------- Coaching, Aromatic Mist

DoCoaching:
; The user's ally (loaded as its target): Attack and Defense up one stage each.
	call SupportTargetIsAlly
	jr nz, SupportFail3
	farcall AnimateCurrentMove
	farcall BattleCommand_SwitchTurn
	farcall BattleCommand_AttackUp
	farcall BattleCommand_StatUpMessage
	farcall BattleCommand_DefenseUp
	jr AllyStatDone

DoAromaticMist:
; The user's ally (loaded as its target): Special Defense up one stage.
	call SupportTargetIsAlly
	jr nz, SupportFail3
	farcall AnimateCurrentMove
	farcall BattleCommand_SwitchTurn
	farcall BattleCommand_SpecialDefenseUp
AllyStatDone:
	farcall BattleCommand_StatUpMessage
	farcall BattleCommand_StatUpFailText
	farjp BattleCommand_SwitchTurn

SupportFail3:
	farjp SupportFail

SupportTargetIsAlly:
; z if the user's target is on the user's own side (its ally, loaded opposite it).
	call GetUserSide
	ld b, a
	call GetTargetSide
	cp b
	ret

; ---------------------------------------------------------------- Howl

DoHowl:
; The user's Attack goes up one stage, and its partner's.
	farcall AnimateCurrentMove
	farcall BattleCommand_AttackUp
	farcall BattleCommand_StatUpMessage
	farcall BattleCommand_StatUpFailText
	ld hl, .Partner
	jp ForPartner

.Partner:
	farcall BattleCommand_AttackUp
	farjp BattleCommand_StatUpMessage

ForPartner:
; Double and triple battles: call hl with each of the user's allies out loaded in the user's
; place (as Heal Bell).
	ld a, [wDoubleBattle]
	and a
	ret z
	xor a
	call .ally
	ld a, 1
.ally
	push hl
	farcall GetBattlerAllySlot
	pop hl
	ret nc
	push hl
	farcall SwapInBattlerSlot
	pop hl
	push hl
	push af
	call .hl
	pop af
	farcall SwapInBattlerSlot
	pop hl
	ret

.hl
	jp hl

HealBellAllies::
; Heal Bell in a double or triple battle: the stored copies of the user's allies out (their
; party structs were cured).
	xor a
	call .ally
	ld a, 1
.ally
	farcall GetBattlerAllySlot
	ret nc
	farcall SwapInBattlerSlot
	push af
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	res SUBSTATUS_NIGHTMARE, [hl]
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	ld [hl], 0
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy
	farcall CalcPlayerStats
	jr .stats_done
.enemy
	farcall CalcEnemyStats
.stats_done
	pop af
	farjp SwapInBattlerSlot

; ---------------------------------------------------------------- Life Dew, Jungle Healing

DoLifeDew:
; The user and its partner regain 1/4 of their HP; Jungle Healing also cures their status.
; Fails if it would do nothing.
	ld a, TRUE
	ld [wEffectFailed], a ; until someone is helped
	call .Help
	ld hl, .Help
	call ForPartner
	ld hl, wEffectFailed
	ld a, [hl]
	ld [hl], FALSE
	and a
	ret z
	jmp SupportFail3

.Help:
; the battler whose turn it is
	ld hl, AICheckPlayerMaxHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_check
	ld hl, AICheckEnemyMaxHP
.got_check
	ld a, BANK(AICheckPlayerMaxHP) ; aka BANK(AICheckEnemyMaxHP)
	call FarCall_hl
	jr c, .status ; at full HP
	call .Helped
	farcall GetQuarterMaxHP
	farcall BattleCommand_SwitchTurn
	farcall RestoreHP ; (of the battler opposite hBattleTurn's)
	farcall BattleCommand_SwitchTurn
	call UpdateUserInParty
	ld hl, RegainedHealthText
	call StdBattleTextbox
.status
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_JUNGLE_HEALING
	ret nz
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	ld a, [hl]
	and a
	ret z
	ld [hl], 0
	call .Helped
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	res SUBSTATUS_NIGHTMARE, [hl]
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	res SUBSTATUS_TOXIC, [hl]
	call UpdateUserInParty
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_stats
	farcall CalcPlayerStats
	jr .cured
.enemy_stats
	farcall CalcEnemyStats
.cured
	call RefreshBattleHuds
	ld hl, JungleHealingCureText
	jp StdBattleTextbox

.Helped:
; the move's animation, before its first effect
	ld a, [wEffectFailed]
	and a
	ret z
	xor a
	ld [wEffectFailed], a
	farjp AnimateCurrentMove

; ---------------------------------------------------------------- Lucky Chant

DoLuckyChant:
; No critical hits against the user's side for LUCKY_CHANT_TURNS turns.
	call GetUserSide
	ld e, a
	call LuckyChantByte
	ld a, [hl]
	and a
	jr nz, .failed
	ld [hl], LUCKY_CHANT_TURNS
	call LuckyChantDone
	farcall AnimateCurrentMove
	ld hl, LuckyChantText
	jp StdBattleTextbox

.failed
	call LuckyChantDone
	jp SupportFail3

LuckyChantByte:
; hl = wLuckyChantCounts for side a, in its WRAM bank; d = the bank to go back to.
	and 1
	ld c, a
	ldh a, [rSVBK]
	ld d, a
	ld a, BANK(wLuckyChantCounts)
	ldh [rSVBK], a
	ld hl, wLuckyChantCounts
	ld b, 0
	add hl, bc
	ret

LuckyChantDone:
	ld a, d
	ldh [rSVBK], a
	ret

LuckyChantBlocksCrit::
; BattleCommand_Critical: nz if a Lucky Chant keeps the target's side from critical hits.
	call GetTargetSide
	call LuckyChantByte
	ld e, [hl]
	call LuckyChantDone
	ld a, e
	and a
	ret

LuckyChantUp::
; The AI: nz if side a has a Lucky Chant up.
	call LuckyChantByte
	ld e, [hl]
	call LuckyChantDone
	ld a, e
	and a
	ret

ClearLuckyChant::
; The start of a battle.
	xor a
	call LuckyChantByte
	xor a
	ld [hli], a
	ld [hl], a
	jr LuckyChantDone

HandleLuckyChant::
; The end of the turn (HandleFieldMoves): count each side's Lucky Chant down.
	xor a
	ld hl, LuckyChantEndedText
	call .Side
	ld a, 1
	ld hl, LuckyChantEnemyEndedText
.Side:
; side a, its end text at hl
	push hl
	call LuckyChantByte
	ld a, [hl]
	and a
	jr z, .still ; none up
	dec [hl]
	jr nz, .still
	call LuckyChantDone
	pop hl
	jp StdBattleTextbox

.still
	call LuckyChantDone
	pop hl
	ret

; ---------------------------------------------------------------- Feint

DoFeint:
; Before the hit check: the target's Protect or Detect is lifted for the rest of the turn.
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVarAddr
	bit SUBSTATUS_PROTECT, [hl]
	ret z
	res SUBSTATUS_PROTECT, [hl]
	ld hl, FeintText
	jp StdBattleTextbox

; ---------------------------------------------------------------- Memento

DoMemento:
; After the stat drops: the user faints, unless the move missed.
	ld a, [wAttackMissed]
	and a
	ret nz
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVarAddr
	res SUBSTATUS_LEECH_SEED, [hl]
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	res SUBSTATUS_DESTINY_BOND, [hl]
	ld hl, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wEnemyMonHP
.got_hp
	ld a, [hli]
	ld b, a
	ld c, [hl]
	farcall SubtractHPFromUser
	jp UpdateUserInParty
