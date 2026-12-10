GetMoveTarget:
; a = move ID -> a = its MOVE_TARGET_* (MoveAttributes; MOVE_TARGET_SELECTED if none).
; Preserves bc, de and hl.
	push de
	ld d, 0
	jr _GetMoveAttributesByte

GetMoveFlags:
; a = move ID -> a = its MOVEFLAG_* bits (MoveAttributes; 0 if none). Preserves bc, de and hl.
	push de
	ld d, 1
_GetMoveAttributesByte:
	push hl
	push bc
	push de
	call GetMoveIndexFromID
	ld b, h
	ld c, l
	ld hl, MoveAttributes
	ld a, BANK(MoveAttributes)
	call LoadIndirectPointer
	pop de
	jr z, .none
	ld b, a
	ld a, l
	add d
	ld l, a
	jr nc, .got_byte
	inc h
.got_byte
	ld a, b
	call GetFarByte
	jr .done

.none
	xor a
.done
	pop bc
	pop hl
	pop de
	ret

CheckStabAbility:
; Return carry if the attacker's ability boosts the current move like STAB:
; Elemental Fist (punching moves), Elemental Fang (biting moves) or
; Elemental Blade (slicing moves).
; Preserves hl.
	push hl
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	ld h, MOVEFLAG_PUNCH
	cp ABILITY_ELEMENTAL_FIST
	jr z, .check_move
	ld h, MOVEFLAG_BITE
	cp ABILITY_ELEMENTAL_FANG
	jr z, .check_move
	ld h, MOVEFLAG_SLICING
	cp ABILITY_ELEMENTAL_BLADE
	jr z, .check_move
	pop hl
	and a
	ret

.check_move
; h = the MOVEFLAG_* mask; carry if the current move has it
	call GetAbilityMove
	call GetMoveFlags
	and h
	pop hl
	ret z
	scf
	ret

CheckMoveGroupBoost:
; Return carry if the attacker's ability boosts the current move by 25%:
; Iron Fist (punching moves), Strong Jaw (biting moves),
; Sharpness (slicing moves) or Tough Claws (contact moves).
; Preserves hl.
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp ABILITY_TOUGH_CLAWS
	jp z, CheckContactMove
	push hl
	ld h, MOVEFLAG_PUNCH
	cp ABILITY_IRON_FIST
	jr z, CheckStabAbility.check_move
	ld h, MOVEFLAG_BITE
	cp ABILITY_STRONG_JAW
	jr z, CheckStabAbility.check_move
	ld h, MOVEFLAG_SLICING
	cp ABILITY_SHARPNESS
	jr z, CheckStabAbility.check_move
	pop hl
	and a
	ret

CheckStabilityMon:
; Return carry if the attacker has Stability.
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp ABILITY_STABILITY
	scf
	ret z
	and a
	ret

GetAbilityMove:
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ret

ApplyThickFat:
; Halve the damage if the target has Thick Fat and the move is Fire or Ice type,
; or Insulated and the move is Water or Electric type. Preserves bc, de and hl.
	push bc
	push de
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	and TYPE_MASK
	ld b, a
	call GetBreakableOppAbility
	ld c, FIRE
	ld d, ICE
	cp ABILITY_THICK_FAT
	jr z, .check_type
	ld c, WATER
	ld d, ELECTRIC
	cp ABILITY_INSULATED
	jr nz, .done
.check_type
	ld a, b
	cp c
	jr z, .halve
	cp d
	jr nz, .done
.halve
	push hl
	call HalveDamage
	pop hl
.done
	pop de
	pop bc
	ret

KeenEyeIgnoreEvasion:
; Keen Eye: the target's evasion level c counts as no higher than normal.
; Returns a = c. Preserves b, de and hl.
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp ABILITY_KEEN_EYE
	ld a, c
	ret nz
	cp BASE_STAT_LEVEL + 1
	ret c
	ld a, BASE_STAT_LEVEL
	ld c, a
	ret

ApplyPlusMinus:
; hl = the user's Sp. Atk -> x1.5 if it has Plus or Minus and so does its ally
; (double battles only). Preserves bc and de.
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	call .IsPlusMinus
	ret nz
	farcall AllyAbility
	call .IsPlusMinus
	ret nz
	jr ApplyGuts.boost

.IsPlusMinus:
	cp ABILITY_PLUS
	ret z
	cp ABILITY_MINUS
	ret

ApplyMultiscale:
; Halve the damage if the target has Multiscale and full HP.
; Clobbers bc and hl.
	call GetBreakableOppAbility
	cp ABILITY_MULTISCALE
	ret nz

	ld hl, wEnemyMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wBattleMonHP
.got_hp
; HP and max HP are consecutive big-endian words.
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	cp b
	ret nz
	ld a, [hl]
	cp c
	ret nz
	jmp HalveDamage

CheckTechnician:
; Return carry if the attacker has Technician and the move's
; power is 60 or less. Moves with no power never qualify.
; in:  d = move power
; out: carry set if Technician applies
; Preserves bc, de and hl.
	ld a, d
	and a
	ret z
	cp 60 + 1
	ret nc

	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp ABILITY_TECHNICIAN
	scf
	ret z
	and a
	ret

ApplyGuts:
; Boost the attacker's Attack by 50% if it has Guts and a status condition.
; in:  hl = Attack stat
; out: hl = Attack stat (x1.5 if Guts applies)
; Preserves bc and de.
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar ; preserves hl, de, and bc
	and a
	ret z

	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp ABILITY_GUTS
	ret nz

.boost
	push bc
	ld b, h
	ld c, l
	srl b
	rr c
	add hl, bc
	pop bc
	ret

ApplyFriendGuard:
; Double battles: cut the damage by 25% if the target's ally has Friend Guard.
	farcall TargetAllyAbility
	cp ABILITY_FRIEND_GUARD
	ret nz
	jmp ReduceDamageByQuarter

ApplyDurable:
; Cut the damage by 25% if the move is super effective
; and the target has Durable.
; Must run after BattleCheckTypeMatchup has set wTypeMatchup.
	ld a, [wTypeMatchup]
	cp EFFECTIVE + 1
	ret c

	call GetBreakableOppAbility
	cp ABILITY_DURABLE
	ret nz
	jmp ReduceDamageByQuarter

ApplySereneGrace:
; Double a move's secondary effect chance if the attacker has Serene Grace.
; Chances of 50% or more become 100%.
; in:  a = effect chance
; out: a = effect chance (doubled if Serene Grace applies)
; Clobbers bc and hl. Preserves de.
	push de
	ld b, a
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp ABILITY_SERENE_GRACE
	ld a, b ; ld leaves the zero flag from the ability check alone
	jr nz, .done

	cp 50 percent
	jr c, .double
	ld a, 100 percent
	jr .done

.double
	add a
.done
	pop de
	ret

CheckContactMove:
; Return carry if the current attacker's move makes contact (MOVEFLAG_CONTACT).
; Preserves bc, de and hl.
	call GetAbilityMove
	call GetMoveFlags
	and MOVEFLAG_CONTACT
	ret z
	scf
	ret

; Contact status abilities ---------------------------------------------------
; Static, Flame Body, Poison Point and Frigid: when the holder is hit by a
; contact move, 30% chance to give the attacker a status condition.
; Effect Spore: 30% chance of poison, paralysis or sleep (not Grass types).
; The status itself is inflicted by _HandleContactStatusAbilities
; (engine/battle/ability_effects.asm), outside this full bank.

HandleContactStatusAbilities:
; Called after each hit, on the attacker's turn.
	ld a, [wAttackMissed]
	and a
	ret nz
	ld hl, wCurDamage
	ld a, [hli]
	or [hl]
	ret z
	call CheckSubstituteOpp
	ret nz
	call CheckContactMove
	ret nc

; Poison Touch: the attacker's contact moves may poison the target.
	call PoisonTouch

; Rough Skin and Iron Barbs hurt the attacker, whatever its status.
	ld a, BATTLE_VARS_ABILITY_OPP
	call GetBattleVar
	cp ABILITY_ROUGH_SKIN
	jr z, .rough_skin
	cp ABILITY_IRON_BARBS
	jr z, .rough_skin
	cp ABILITY_GOOEY
	jr z, .gooey
	cp ABILITY_CUTE_CHARM
	jr z, .cute_charm

; The attacker must not already have a status condition.
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and a
	ret nz

; Does the Pokemon that was hit have a contact status ability?
	ld a, BATTLE_VARS_ABILITY_OPP
	call GetBattleVar
	sub ABILITY_STATIC
	cp ABILITY_EFFECT_SPORE - ABILITY_STATIC + 1
	ret nc
	ld c, a
	farjp _HandleContactStatusAbilities

.rough_skin
	farjp RoughSkinDamage

.gooey
	farjp GooeyAbility

.cute_charm
	farjp CuteCharmAbility

HandleRockyHelmet:
; Called after each hit (after HandleContactStatusAbilities), on the attacker's turn.
	ld a, [wAttackMissed]
	and a
	ret nz
	ld hl, wCurDamage
	ld a, [hli]
	or [hl]
	ret z
	call CheckSubstituteOpp
	ret nz
	call CheckContactMove
	ret nc
	farjp RockyHelmetDamage

PoisonTouch:
; The attacker has Poison Touch: 30% chance to poison the target (not through Shield Dust;
; BattleCommand_PoisonTarget does the other checks: status, type, item, ability, Safeguard).
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp ABILITY_POISON_TOUCH
	ret nz
	ld a, BATTLE_VARS_ABILITY_OPP
	call GetBattleVar
	cp ABILITY_SHIELD_DUST
	ret z
	; not a target that fainted
	ld hl, wEnemyMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wBattleMonHP
.got_hp
	ld a, [hli]
	or [hl]
	ret z
	call BattleRandom
	cp 30 percent
	ret nc
	; the popup only for a target it can poison (BattleCommand_PoisonTarget still does all
	; the checks)
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and a
	ret nz
	ld hl, wEnemyMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .got_types
	ld hl, wBattleMonType1
.got_types
	ld a, [hli]
	cp POISON
	ret z
	cp STEEL
	ret z
	ld a, [hl]
	cp POISON
	ret z
	cp STEEL
	ret z
	farcall AbilityPopupUser
	; the move's own secondary effect (later in its script) keeps its roll
	ld a, [wEffectFailed]
	push af
	xor a
	ld [wEffectFailed], a
	call BattleCommand_PoisonTarget
	pop af
	ld [wEffectFailed], a
	farjp HideAbilityPopup

; Status immunity abilities ---------------------------------------------------

OppAbilityBlocksStatus:
; Return carry if the target's ability prevents status bits b (c = the ability), or the
; terrain does (c = $ff: Misty and Electric Terrain, terrain.asm).
; Preserves b, de and hl.
	farcall TerrainBlocksStatusOpp
	ld c, $ff
	ret c
	call GetBreakableOppAbility
	ld c, a
	; fallthrough

AbilityBlocksStatus::
; Return carry if ability c prevents any of status bits b
; (1 << PSN etc., or SLP_MASK for sleep).
; Preserves bc, de and hl.
	push hl
	ld hl, StatusImmunityAbilities
.loop
	ld a, [hli]
	and a
	jr z, .done ; end of list; and a cleared carry
	cp c
	ld a, [hli]
	jr nz, .loop
	and b
	jr z, .done ; and b cleared carry
	scf
.done
	pop hl
	ret

StatusImmunityAbilities:
	db ABILITY_LIMBER,      1 << PAR
	db ABILITY_INSOMNIA,    SLP_MASK
	db ABILITY_IMMUNITY,    1 << PSN
	db ABILITY_WATER_VEIL,  1 << BRN
	db ABILITY_MAGMA_ARMOR, 1 << FRZ
	db NO_ABILITY ; end

ApplyTintedLens:
; Not very effective hits do double damage if the attacker has Tinted Lens.
; Must run after BattleCheckTypeMatchup has set wTypeMatchup.
	ld a, [wTypeMatchup]
	and a
	ret z
	cp EFFECTIVE
	ret nc
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp ABILITY_TINTED_LENS
	ret nz
	jmp DoubleDamage

ForesightOrScrappy:
; nz if the type chart's Foresight entries are skipped (Normal and Fighting moves hit Ghost
; types): the target was identified (Foresight), or the attacker has Scrappy.
; Preserves bc, de and hl.
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp ABILITY_SCRAPPY
	jr nz, .foresight
	or 1
	ret
.foresight
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVar
	and 1 << SUBSTATUS_IDENTIFIED
	ret

SheerForceApplies:
; Carry if the attacker has Sheer Force and its move (with power) has an added effect
; (a chance), which then doesn't happen and the move does x1.3. Thief, Hex/Venoshock and
; plain hits with a stray chance don't count. Preserves bc, de and hl.
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp ABILITY_SHEER_FORCE
	jr nz, .no
	ld a, BATTLE_VARS_MOVE_POWER
	call GetBattleVar
	and a
	jr z, .no
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerMoveStruct + MOVE_CHANCE]
	jr z, .got_chance
	ld a, [wEnemyMoveStruct + MOVE_CHANCE]
.got_chance
	and a
	jr z, .no
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_THIEF
	jr z, .no
	cp EFFECT_NORMAL_HIT
	jr z, .no
	cp EFFECT_CONDITIONAL_BOOST
	jr z, .no
	scf
	ret
.no
	and a
	ret

GetBreakableOppAbility:
; a = the target's ability, for the checks Mold Breaker ignores: NO_ABILITY if the
; attacker (hBattleTurn's battler) has Mold Breaker. Preserves bc, de and hl.
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp ABILITY_MOLD_BREAKER
	ld a, NO_ABILITY
	ret z
	ld a, BATTLE_VARS_ABILITY_OPP
	jmp GetBattleVar

CheckOppAbility:
; Return z if the target has ability b. Preserves bc, de and hl.
	call GetBreakableOppAbility
	cp b
	ret

FailStatusMoveAbility:
; A status move was blocked by the target's ability: its popup, then
; "It doesn't affect <TARGET>!". With c = $ff (OppAbilityBlocksStatus) the terrain blocked it.
	inc c
	jr nz, .ability
	farjp FailStatusMoveTerrain
.ability
	farcall AbilityPopupTarget
	call AnimateFailedMove
	ld hl, ProtectedByAbilityText
	call StdBattleTextbox
	farjp HideAbilityPopup
