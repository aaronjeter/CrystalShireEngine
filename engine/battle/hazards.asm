; Entry hazards: Spikes (1-3 layers), Toxic Spikes (1-2 layers), Stealth Rock and Sticky Web on
; each side (wSideHazards, HAZARD_* in constants/battle_constants.asm); Rapid Spin and Defog.

ReadSideHazards::
; a = side (0: the player's, 1: the enemy's) -> a = its hazards. Preserves bc, de and hl.
	push hl
	push de
	call HazardsByte
	ld e, [hl]
	jr FinishHazardsByte

WriteSideHazards::
; The hazards of side a (0: the player's, 1: the enemy's) = c. Preserves bc, de and hl.
	push hl
	push de
	call HazardsByte
	ld [hl], c
	ld e, c
	; fallthrough

FinishHazardsByte:
	ld a, d
	ldh [rSVBK], a
	ld a, e
	pop de
	pop hl
	ret

HazardsByte:
; hl = the hazards byte of side a, in its WRAM bank; d = the bank to go back to.
	and 1
	ld e, a
	ldh a, [rSVBK]
	ld d, a
	ld a, BANK(wSideHazards)
	ldh [rSVBK], a
	ld hl, wSideHazards
	ld a, e
	and a
	ret z
	inc hl
	ret

ClearBattleHazards::
; The start of a battle: no hazards on either side.
	ld c, 0
	xor a
	call WriteSideHazards
	ld a, 1
	jr WriteSideHazards

_BattleCommand_Hazard::
; Spikes, Toxic Spikes, Stealth Rock and Sticky Web (by the move's effect): one more layer on
; the target's side. Fails at the most layers.
	call GetTargetSide
	ld d, a
	call ReadSideHazards
	ld c, a
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_TOXIC_SPIKES
	jr z, .toxic_spikes
	cp EFFECT_STEALTH_ROCK
	jr z, .stealth_rock
	cp EFFECT_STICKY_WEB
	jr z, .sticky_web
	; Spikes
	ld a, c
	and HAZARD_SPIKES_MASK
	cp MAX_SPIKES_LAYERS
	jp z, SupportFail
	inc c
	ld hl, SpikesText
	jr .set

.toxic_spikes
	ld a, c
	and HAZARD_TOXIC_SPIKES_MASK
	cp MAX_TOXIC_SPIKES_LAYERS * HAZARD_TOXIC_SPIKES_1
	jp z, SupportFail
	ld a, c
	add HAZARD_TOXIC_SPIKES_1
	ld c, a
	ld hl, ToxicSpikesText
	jr .set

.stealth_rock
	bit HAZARD_STEALTH_ROCK_F, c
	jp nz, SupportFail
	set HAZARD_STEALTH_ROCK_F, c
	ld hl, StealthRockText
	jr .set

.sticky_web
	bit HAZARD_STICKY_WEB_F, c
	jp nz, SupportFail
	set HAZARD_STICKY_WEB_F, c
	ld hl, StickyWebText
.set
	ld a, d
	call WriteSideHazards
	push hl
	farcall AnimateCurrentMove
	pop hl
	jp StdBattleTextbox

EntryHazards::
; A battler came in (it is the user): the hazards on its side, in the order Spikes, Stealth
; Rock, Toxic Spikes, Sticky Web. None with Heavy-Duty Boots. Spikes, Toxic Spikes and Sticky
; Web only reach a battler on the ground (UserGrounded); Magic Guard takes no damage.
	call UserHazards
	and a
	ret z
	ld a, HELD_HEAVY_BOOTS
	farcall UserHasHeldEffect
	ret z

; Spikes: 1/8, 1/6, 1/4 of its HP by layers
	call UserHazards
	and HAZARD_SPIKES_MASK
	jr z, .stealth_rock
	ld e, a
	call UserGrounded
	jr nc, .stealth_rock
	farcall CheckMagicGuardUser
	jr c, .stealth_rock
	push de
	ld hl, BattleText_UserHurtBySpikes
	call StdBattleTextbox
	farcall GetMaxHP
	pop de
	ld a, e
	call SpikesLayerDamage
	call .Damage
	farcall HasUserFainted
	ret z

.stealth_rock
; Stealth Rock: 1/8 of its HP by how Rock moves hit its types; 1/4 at the most
	call UserHazards
	bit HAZARD_STEALTH_ROCK_F, a
	jr z, .toxic_spikes
	farcall CheckMagicGuardUser
	jr c, .toxic_spikes
	ld hl, HurtByStealthRockText
	call StdBattleTextbox
	farcall GetMaxHP
	call HeldItemsUserTypes
	call StealthRockDamage
	call .Damage
	farcall HasUserFainted
	ret z

.toxic_spikes
; Toxic Spikes: poison, or bad poison with two layers; a Poison type takes them away
	call UserHazards
	and HAZARD_TOXIC_SPIKES_MASK
	jr z, .sticky_web
	ld e, a
	call UserGrounded
	jr nc, .sticky_web
	call HeldItemsUserIsPoisonType
	jr nz, .poison
	call UserHazards
	and ~HAZARD_TOXIC_SPIKES_MASK
	ld c, a
	call GetUserSide
	call WriteSideHazards
	ld hl, AbsorbedToxicSpikesText
	call StdBattleTextbox
	jr .sticky_web

.poison
	push de
	call .CanBePoisoned
	pop de
	jr c, .sticky_web
	ld a, e
	push af
	farcall BattleCommand_SwitchTurn ; the battler that came in is now the opponent
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	ld [hl], 1 << PSN
	pop af
	ld hl, WasPoisonedText
	cp HAZARD_TOXIC_SPIKES_1
	jr z, .poisoned
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	set SUBSTATUS_TOXIC, [hl]
	ld hl, wEnemyToxicCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_count
	ld hl, wPlayerToxicCount
.got_count
	ld [hl], 0
	ld hl, BadlyPoisonedText
.poisoned
	push hl
	call UpdateOpponentInParty
	ld de, ANIM_PSN
	farcall PlayOpponentBattleAnim
	call RefreshBattleHuds
	pop hl
	call StdBattleTextbox
	farcall BattleCommand_SwitchTurn

.sticky_web
; Sticky Web: its Speed falls
	call UserHazards
	bit HAZARD_STICKY_WEB_F, a
	ret z
	call UserGrounded
	ret nc
	ld hl, CaughtInStickyWebText
	call StdBattleTextbox
	farcall BattleCommand_SwitchTurn
	ld a, [wAttackMissed]
	push af
	ld a, [wEffectFailed]
	push af
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	farcall BattleCommand_SpeedDown
	ld a, [wFailedMessage]
	and a
	jr nz, .web_blocked
	farcall BattleCommand_StatDownMessage
	farcall WhiteHerbOpponent
	jr .web_done
.web_blocked
	farcall BattleCommand_StatDownFailText
.web_done
	pop af
	ld [wEffectFailed], a
	pop af
	ld [wAttackMissed], a
	farjp BattleCommand_SwitchTurn

.CanBePoisoned:
; Carry if the user can't be poisoned: it has a status, it is a Steel type, Safeguard is up,
; or its ability or the terrain stops it.
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and a
	jr nz, .cant
	call HeldItemsUserTypes
	ld a, [hli]
	cp STEEL
	jr z, .cant
	ld a, [hl]
	cp STEEL
	jr z, .cant
	call GetUserScreens
	bit SCREENS_SAFEGUARD, [hl]
	jr nz, .cant
	ld b, 1 << PSN
	ld hl, .AbilityBlocks
	call ForEachUserAbility
	ret c
	ld b, 1 << PSN
	jp TerrainBlocksStatusUser
.cant
	scf
	ret

.AbilityBlocks:
; a = an ability, b = status bits -> carry if it prevents any of them
	ld c, a
	farjp AbilityBlocksStatus

.Damage:
; The user loses bc HP.
	farcall SubtractHPFromTarget
	call UpdateUserInParty
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_hud
	farcall UpdatePlayerHUD
	jp WaitBGMap
.enemy_hud
	farcall UpdateEnemyHUD
	jp WaitBGMap

SpikesLayerDamage:
; bc = the damage of a layers of Spikes (1-3: 1/8, 1/6, 1/4) to max HP bc; at least 1.
	dec a
	jr z, HazardEighth
	dec a
	jr nz, HazardQuarter
	ld hl, 0
.div6
	ld a, c
	sub 6
	ld c, a
	ld a, b
	sbc 0
	ld b, a
	jr c, .div6_done
	inc hl
	jr .div6
.div6_done
	ld b, h
	ld c, l
	jr HazardAtLeast1

StealthRockDamage:
; bc = Stealth Rock's damage to max HP bc for the types at hl: 1/8 by how Rock moves hit
; them (1/32, 1/16, 1/8), 1/4 at the most. Preserves de.
	ld a, ROCK
	farcall CheckTypeMatchup
	ld a, [wTypeMatchup]
	cp EFFECTIVE + 1
	jr nc, HazardQuarter
	cp EFFECTIVE
	jr z, HazardEighth
	cp NOT_VERY_EFFECTIVE
	jr nc, .sixteenth
	srl b
	rr c
.sixteenth
	srl b
	rr c
	; fallthrough

HazardEighth:
	srl b
	rr c
	; fallthrough

HazardQuarter:
	srl b
	rr c
	srl b
	rr c
	; fallthrough

HazardAtLeast1:
	ld a, b
	or c
	ret nz
	inc c
	ret

HazardSwitchDamage::
; The switch AI: bc = the HP the hazards on the enemy's side would take from one of its
; Pokemon coming in, with max HP bc, the types at de and ability a. (Not: a held item.)
	cp ABILITY_MAGIC_GUARD
	jr z, .none
	push bc
	ld h, a
	ld a, 1
	call ReadSideHazards
	ld l, a
	; not on the ground: no Spikes
	ld a, h
	cp ABILITY_LEVITATE
	jr z, .air
	ld a, [de]
	cp FLYING
	jr z, .air
	inc de
	ld a, [de]
	dec de
	cp FLYING
	jr nz, .ground
.air
	ld a, l
	and ~HAZARD_SPIKES_MASK
	ld l, a
.ground
	pop bc
	push bc
	push hl
	bit HAZARD_STEALTH_ROCK_F, l
	ld hl, 0
	jr z, .no_rock
	ld h, d
	ld l, e
	call StealthRockDamage
	ld h, b
	ld l, c
.no_rock
	pop de ; e = the hazards
	pop bc
	ld a, e
	and HAZARD_SPIKES_MASK
	jr z, .done
	push hl
	call SpikesLayerDamage
	pop hl
	add hl, bc
.done
	ld b, h
	ld c, l
	ret
.none
	ld bc, 0
	ret

UserHazards:
; a = the hazards on the side of the battler whose turn it is. Preserves bc, de and hl.
	call GetUserSide
	jp ReadSideHazards

AddSpikesLayer::
; The Debris ability: carry if the target's side already has Spikes; else it gets one layer.
	call GetTargetSide
	ld d, a
	call ReadSideHazards
	ld c, a
	and HAZARD_SPIKES_MASK
	scf
	ret nz
	inc c
	ld a, d
	call WriteSideHazards
	and a
	ret

ClearUserHazards::
; Rapid Spin: the hazards on the user's side are gone, with a text if there were any.
	call GetUserSide
	ld d, a
	call ReadSideHazards
	and a
	ret z
	ld c, 0
	ld a, d
	call WriteSideHazards
	ld hl, BlewHazardsText
	jp StdBattleTextbox

_BattleCommand_Defog::
; Defog: the target's side loses Reflect, Light Screen, Aurora Veil and Safeguard, and both
; sides lose their hazards. (The move's script lowers the target's evasion afterwards.)
; A protected target stops all of it.
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVar
	bit SUBSTATUS_PROTECT, a
	jr z, .not_protected
	ld a, 1
	ld [wAttackMissed], a
	ld hl, ProtectingItselfText
	jp StdBattleTextbox
.not_protected
	farcall AnimateCurrentMove
	call GetTargetScreens
	ld a, [hl]
	and 1 << SCREENS_REFLECT | 1 << SCREENS_LIGHT_SCREEN | 1 << SCREENS_AURORA_VEIL | 1 << SCREENS_SAFEGUARD
	jr z, .no_screens
	ld a, [hl]
	and ~(1 << SCREENS_REFLECT | 1 << SCREENS_LIGHT_SCREEN | 1 << SCREENS_AURORA_VEIL | 1 << SCREENS_SAFEGUARD)
	ld [hl], a
	xor a
	ld [de], a ; Safeguard
	inc de
	ld [de], a ; Light Screen
	inc de
	ld [de], a ; Reflect
	inc de
	ld [de], a ; Aurora Veil
	ld hl, DefogScreensText
	call StdBattleTextbox
.no_screens
	xor a
	call ReadSideHazards
	ld b, a
	ld a, 1
	call ReadSideHazards
	or b
	ret z
	call ClearBattleHazards
	ld hl, DefogHazardsText
	jp StdBattleTextbox
	assert wPlayerLightScreenCount == wPlayerSafeguardCount + 1 && wPlayerReflectCount == wPlayerSafeguardCount + 2 && wPlayerAuroraVeilCount == wPlayerSafeguardCount + 3
