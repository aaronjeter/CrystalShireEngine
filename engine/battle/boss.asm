; Boss battles: a Pokémon with extra health bars. A wild boss is picked by a
; script with loadboss before startbattle; a trainer's boss is marked in its
; party (boss_mon), and ReadTrainerParty sets wBossID and wBossSlot, its party
; index. wBossID = BOSS_NONE is a normal battle.
; Wild bosses: balls bounce off while it has extra bars left; a boss with
; BOSS_AUTO_CATCH is caught when its last bar runs out. The player can't run
; unless the record has BOSS_CAN_FLEE, and the boss never flees.
; A trainer's boss keeps the bars it has left when it's switched out; its aura
; runs each time it comes in.
; A wild boss with BOSS_RAID fights three of the player's Pokémon (engine/battle/raid.asm):
; it loses one bar a turn at most, a bar break resets its stat stages, and balls bounce off
; for the whole battle; with BOSS_CATCH, the player picks a ball for it once it's beaten.

BossInit::
; At the start of a battle. A wild boss gets its bars (BossSetBars) and is free
; under the Nuzlocke rules (like a forced battle). A trainer battle or an unknown
; ID clears wBossID (the trainer's party sets it).
	xor a
	ld [wRaidFlags], a ; (InitWildDouble sets it)
	ld [wBossBreakMove], a
	ld [wBossBreakMove + 1], a
	inc a
	ld [wBossActions], a
	ld a, BOSS_NO_GUARD
	ld [wBossGuard], a
	ld a, [wOtherTrainerClass]
	and a
	jr nz, .no_boss
	ld a, [wBossID]
	and a
	ret z
	cp NUM_BOSSES
	jr nc, .no_boss
	call BossSetBars
	ld a, NUZLOCKE_FORCED
	ld [wNuzlockeEncounter], a
	ret

.no_boss
	xor a
	ld [wBossID], a
	ret

BossSetBars::
; wBossBarsLeft = wBossBarsTotal = wBossID's extra bars, plus one in Hard mode
	call GetBossRecord
	ld b, [hl] ; BOSS_EXTRA_BARS
	ld a, [wHardMode]
	and a ; 0 = Hard
	jr nz, .got_bars
	inc b
.got_bars
	ld a, b
	ld [wBossBarsLeft], a
	ld [wBossBarsTotal], a
	ret

BossIsActive::
; nz if the enemy's loaded battler is the boss: a wild boss (in a wild boss double
; battle, OT party mon 0), or a trainer's boss whose party index is wCurOTMon
	ld a, [wBossID]
	and a
	ret z
	ld a, [wOtherTrainerClass]
	and a
	jr z, .wild
	ld a, [wBossSlot]
	ld b, a
	ld a, [wCurOTMon]
	cp b
	jr z, .yes
	xor a
	ret

.yes
	or 1
	ret

.wild
; a wild boss double battle (BOSS_DOUBLE): the boss is the OT party's first, its allies
; come after it
	ld a, [wDoubleBattle]
	and a
	jr z, .yes
	ld a, [wCurOTMon]
	and a
	jr z, .yes
	xor a
	ret

BossDoubleRecord::
; a = the BOSS_DOUBLE and BOSS_RAID flags of wBossID's record, nz if it has one
	call GetBossRecord
	inc hl ; BOSS_FLAGS
	ld a, [hl]
	and BOSS_DOUBLE | BOSS_RAID
	ret

BossSetAbility::
; LoadEnemyMon: a wild boss with a BOSS_ABILITY in its record has that ability in the battle
; (not its allies, OT party mons 1 and up). Its slot byte, which the caught one keeps, isn't
; changed. Preserves bc, de and hl.
	ld a, [wBossID]
	and a
	ret z
	ld a, [wOtherTrainerClass]
	and a
	ret nz
	ld a, [wDoubleBattle]
	and a
	jr z, .boss
	ld a, [wCurPartyMon]
	and a
	ret nz
.boss
	push hl
	push bc
	call GetBossRecord
	ld bc, BOSS_ABILITY
	add hl, bc
	ld a, [hl]
	and a
	jr z, .done
	ld [wEnemyMonAbility], a
.done
	pop bc
	pop hl
	ret

BossText:
; hl = the wild text at hl, or the trainer's at de
	ld a, [wOtherTrainerClass]
	and a
	ret z
	ld h, d
	ld l, e
	ret

BossGetAIProfile::
; a = the boss's WILDAI_* move-choice profile.
	call GetBossRecord
	ld bc, BOSS_AI
	add hl, bc
	ld a, [hl]
	ret

GetBossRecord::
; hl = wBossID's entry in BossRecords
	ld a, [wBossID]
	dec a
	ld hl, BossRecords
	ld bc, BOSS_RECORD_SIZE
	rst AddNTimes
	ret

BossHUDPips::
; Singles HUD: one pip per extra bar the boss has left, two to a tile, on the
; row under its name from column 2
	call BossIsActive
	ret z
	ld a, [wBossBarsLeft]
	hlcoord 2, 1
BossPlacePips::
; a pips from hl
.loop
	and a
	ret z
	ld b, BOSS_PIP_TILE + 1 ; two pips
	sub BOSS_PIPS_PER_TILE
	jr nc, .got_tile
	dec b ; one pip
	xor a
.got_tile
	ld [hl], b
	inc hl
	jr .loop

BossBarBreak::
; The enemy's mon is at 0 HP. A boss with an extra bar left takes it instead of
; fainting: its HP refills, its status and harmful volatile effects end (unless
; its record has BOSS_KEEP_STATUS) and its stat stages stay. On its last bar, a
; BOSS_AUTO_CATCH boss is caught instead (wBattleEnded is set).
; In a raid, a boss that already lost a bar this turn is left at 1 HP instead, and losing
; one resets its stat stages.
; Returns carry if it took a new bar, held on or was caught.
	call BossIsActive
	ret z
	ld hl, wRaidFlags
	bit RAID_BAR_LOST_F, [hl]
	jmp nz, BossHoldsOn
	ld a, [wBossBarsLeft]
	and a
	jmp z, .last_bar
	dec a
	ld [wBossBarsLeft], a
	ld hl, wRaidFlags
	bit RAID_BATTLE_F, [hl]
	jr z, .stages_kept
	set RAID_BAR_LOST_F, [hl]
	call BossResetStatLevels
.stages_kept
	call GetBossRecord
	inc hl ; BOSS_FLAGS
	bit BOSS_KEEP_STATUS_F, [hl]
	call z, BossClearStatus

	ld a, [wRaidFlags]
	and a
	jr nz, .raid
	ld de, ANIM_BOSS_BAR_BREAK
	call BossPlayAnim
	jr .refill
.raid
	ld a, [wBossBarsLeft]
	inc a
	ld c, a ; the block after those it has left
	farcall RaidBarBreakAnim

.refill
; its cry sounds while the HP bar fills from 0 to max HP, and goes on under the text
; (wCurHPAnim* are little-endian)
	call .Cry
	ld hl, wEnemyMonMaxHP
	ld a, [hli]
	ld [wEnemyMonHP], a
	ld [wCurHPAnimMaxHP + 1], a
	ld [wCurHPAnimNewHP + 1], a
	ld a, [hl]
	ld [wEnemyMonHP + 1], a
	ld [wCurHPAnimMaxHP], a
	ld [wCurHPAnimNewHP], a
	xor a
	ld [wCurHPAnimOldHP], a
	ld [wCurHPAnimOldHP + 1], a
	ld a, 1 ; the enemy's area
	farcall AnimateAreaHPBar
	farcall UpdateEnemyHUD
	ld a, 1
	ldh [hBGMapMode], a

	ld hl, BossNewBarText
	ld de, BossTrainerNewBarText
	call BossText
	call BossAutoTextbox
	call BossPhase
	scf
	ret

.Cry:
	ld a, $f
	ld [wCryTracks], a
	ld a, [wEnemyMonSpecies]
	jmp PlayStereoCry2

.last_bar
	call GetBossRecord
	inc hl ; BOSS_FLAGS
	bit BOSS_CATCH_F, [hl]
	jmp nz, BossCatchPhase
	bit BOSS_AUTO_CATCH_F, [hl]
	ret z ; carry is clear
	jmp BossAutoCatch

BossHoldsOn:
; A raid boss at 0 HP in a turn that already took a bar: 1 HP, and a text the first time
; (hl = wRaidFlags). Returns carry.
	xor a
	ld [wEnemyMonHP], a
	inc a
	ld [wEnemyMonHP + 1], a
	bit RAID_BAR_HELD_F, [hl]
	set RAID_BAR_HELD_F, [hl]
	push af
	farcall UpdateEnemyHUD
	ld a, 1
	ldh [hBGMapMode], a
	pop af
	ld hl, BossHoldingOnText
	call z, BossAutoTextbox
	scf
	ret

BossAutoTextbox:
; BattleTextbox, but the text goes on by itself, as a standard battle message does.
	push hl
	ld hl, wTextboxFlags
	set AUTO_PROMPT_F, [hl]
	pop hl
	call BattleTextbox
	ld hl, wTextboxFlags
	res AUTO_PROMPT_F, [hl]
	ret

BossResetStatLevels:
; The boss's stat stages go back to normal.
	ld a, BASE_STAT_LEVEL
	ld hl, wEnemyStatLevels
	ld b, NUM_LEVEL_STATS
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	jmp BossCalcStats

BossPhase:
; The phase for the bar just broken: entry BOSS_EXTRA_BARS - wBossBarsLeft - 1
; of the record's phase table. Hard mode's added bar breaks first, with none.
	call GetBossRecord
	ld a, [wBossBarsLeft]
	ld b, a
	ld a, [hli] ; BOSS_EXTRA_BARS
	sub b
	ret c
	ret z
	dec a
	inc hl
	inc hl
	inc hl ; BOSS_PHASES
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld h, d
	ld l, e
	ld c, a
	ld a, h
	or l
	ret z
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	or h
	ret z
; the stat-up animation plays once if the phase raises any stat
	push hl
.find_stat
	ld a, [hli]
	and a ; BOSSCMD_END
	jr z, .no_stat
	inc hl
	inc hl ; every command has two bytes of arguments
	cp BOSSCMD_STAT
	jr nz, .find_stat
	ld de, ANIM_BOSS_STAT_UP
	call BossPlayAnim
.no_stat
	pop hl
	jr BossRunCommandsAsEnemy

BossEntranceAura::
; Check_Entrance_Ability, after the entrance ability: a trainer's boss that just
; came in shows its aura
	ldh a, [hBattleTurn]
	and a
	ret z
	ld a, [wOtherTrainerClass]
	and a
	ret z
	call BossIsActive
	ret z
	jr BossAuraCommands

BossAura::
; At the start of a boss battle, after the wild Pokémon's entrance ability.
; Unless the record has BOSS_CAN_FLEE, a normal or held-item battle, or a raid the player may
; lose, becomes a BATTLETYPE_TRAP one (no running, Teleport, Roar or Whirlwind; the other
; battle types the bosses use already block them). Then "X's aura flared!" and
; the record's aura commands.
	ld a, [wOtherTrainerClass]
	and a
	ret nz ; a trainer's boss: BossEntranceAura
	ld a, [wBossID]
	and a
	ret z
	call GetBossRecord
	inc hl ; BOSS_FLAGS
	bit BOSS_CAN_FLEE_F, [hl]
	jr nz, BossAuraCommands
	ld a, [wBattleType]
	assert BATTLETYPE_NORMAL == 0
	and a
	jr z, .trap
	cp BATTLETYPE_FORCEITEM
	jr z, .trap
	cp BATTLETYPE_CANLOSE
	jr nz, BossAuraCommands
	ld hl, wRaidFlags
	bit RAID_BATTLE_F, [hl]
	jr z, BossAuraCommands
	set RAID_CAN_LOSE_F, [hl]
.trap
	ld a, BATTLETYPE_TRAP
	ld [wBattleType], a
BossAuraCommands:
	call GetBossRecord
	inc hl
	inc hl ; BOSS_AURA
	ld a, [hli]
	ld h, [hl]
	ld l, a
	or h
	ret z
	push hl
	farcall EmptyBattleTextbox
	ld de, ANIM_BOSS_AURA
	call BossPlayAnim
	jr nc, .aura_text
	ld de, SFX_SHINE
	call PlaySFX
.aura_text
	ld hl, BossAuraText
	ld de, BossTrainerAuraText
	call BossText
	call BossAutoTextbox
	call WaitSFX
	pop hl
BossRunCommandsAsEnemy:
; BossRunCommands on the enemy's turn (stat changes are the boss's own).
	ldh a, [hBattleTurn]
	push af
	ld a, 1
	ldh [hBattleTurn], a
	call BossRunCommands
	pop af
	ldh [hBattleTurn], a
	ret

BossRunCommands:
; Run the BOSSCMD_* list at hl.
	ld a, [hli]
	and a ; BOSSCMD_END
	ret z
	push hl
	ld hl, .commands
	dec a
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld b, h
	ld c, l
	pop hl
	push bc
	ret ; jump to the command with hl = its arguments; it returns hl after them

.commands
	assert BOSSCMD_STAT == 1
	dw .Stat
	dw .Weather
	dw .Text
	dw .Call
	dw .Actions
	dw .Guard
	dw .Moves
	dw .Move
	dw .Sleep

.Stat:
	ld a, [hli]
	call RaidStyleStat
	ld b, a ; stat
	ld a, [hli]
	ld c, a ; stages
	push hl
.stat_loop
	ld a, c
	and a
	jr z, .stat_done
	push bc
	cp 2
	jr c, .raise
	set 4, b ; two stages
.raise
	farcall HeldItemRaiseStat
	farcall BattleCommand_StatUpFailText ; "won't rise anymore!" at +6
	pop bc
	ld a, c
	sub 2
	jr nc, .next
	xor a
.next
	ld c, a
	jr .stat_loop
.stat_done
	pop hl
	jr BossRunCommands

.Weather:
	ld a, [hli]
	ld b, a ; weather
	ld a, [hli]
	ld c, a ; turns
	push hl
	ld a, b
	cp BOSS_TYPE_FIELD
	call z, RaidTypeField
	call c, .SetWeather ; a WEATHER_*
	pop hl
	jr BossRunCommands

.SetWeather:
	push bc
	farcall AirLockOnField
	pop bc
	ret c ; Air Lock: no weather changes
	ld a, b
	and a ; WEATHER_NONE
	jr z, .clear
; the same weather lasting until replaced (map weather) isn't shortened
	ld hl, wBattleWeather
	cp [hl]
	jr nz, .start
	ld a, [wWeatherCount]
	inc a
	ret z
	ld a, b
.start
	ld [wBattleWeather], a
	ld a, c
	ld [wWeatherCount], a
	; the field's colors fade to the weather's, then its text
	push bc
	farcall FadeFieldTint
	pop bc
	ld a, b
	dec a
	add a
	ld c, a
	ld b, 0
	ld hl, .weather_texts
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jmp StdBattleTextbox

.clear
	ld a, [wBattleWeather]
	and a
	ret z
	xor a
	ld [wBattleWeather], a
	ld [wWeatherCount], a
	farcall FadeFieldTint
	ld hl, BossWeatherClearedText
	jmp BossAutoTextbox

.weather_texts
	assert WEATHER_RAIN == 1 && WEATHER_SUN == 2 && WEATHER_SANDSTORM == 3 && WEATHER_SNOW == 4
	dw DownpourText
	dw SunGotBrightText
	dw SandstormBrewedText
	dw ItStartedToSnowText

.Text:
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	push hl
	ld h, d
	ld l, e
	ld a, [wOtherTrainerClass]
	and a
	push af
	call z, BossAutoTextbox
	pop af
	call nz, BattleTextbox ; a trainer speaks: it waits for a button
	pop hl
	jmp BossRunCommands

.Call:
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	push hl
	ld h, d
	ld l, e
	or e
	jr z, .own_partner
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a ; species (0: the map's)
	ld d, [hl] ; level
	jr .got_ally
.own_partner
	call RaidPartner
.got_ally
	farcall WildDoubleBossCall
	pop hl
	jmp BossRunCommands

.Actions:
; a raid boss's actions a turn; a text if it gets more
	ld a, [hli]
	inc hl
	push hl
	ld hl, wBossActions
	ld b, [hl] ; before
	ld [hl], a
	cp b
	jr z, .actions_done
	push af
	farcall UpdateEnemyHUD ; (its panel shows them)
	pop af
	jr c, .actions_done
	ld hl, BossActsTwiceText
	cp 2
	jr z, .got_actions_text
	ld hl, BossActs3TimesText
	cp 3
	jr z, .got_actions_text
	ld hl, BossActsNonstopText
.got_actions_text
	call BossAutoTextbox
.actions_done
	pop hl
	jmp BossRunCommands

.Guard:
; the percentage of damage the boss takes, with a text if it changes (a raid boss's panel
; shows it)
	ld a, [hli]
	inc hl
	push hl
	ld hl, wBossGuard
	cp [hl]
	ld [hl], a
	jr z, .guard_done
	ld hl, BossGuardRoseText
	jr c, .got_guard_text
	ld hl, BossGuardFellText
.got_guard_text
	push hl
	farcall UpdateEnemyHUD
	pop hl
	call BossAutoTextbox
.guard_done
	pop hl
	jmp BossRunCommands

.Moves:
; a raid boss's moves, with full PP; if it has yet to act this turn, it chooses from them
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [wRaidFlags]
	and a
	jmp z, BossRunCommands
	ld a, d
	or e
	call z, RaidOwnMoves
	jmp z, BossRunCommands
	ld a, [wRaidFlags]
	set RAID_BOSS_REPICKS_F, a
	ld [wRaidFlags], a
	push hl
	ld hl, wEnemyMonMoves
	ld c, NUM_MOVES
.move_loop
	push hl
	ld a, [de]
	inc de
	ld l, a
	ld a, [de]
	inc de
	ld h, a
	or l
	call nz, GetMoveIDFromIndex ; (0: an empty slot)
	pop hl
	ld [hl], a
	push hl
	push bc
	ld bc, wEnemyMonPP - wEnemyMonMoves
	add hl, bc
	and a
	jr z, .got_pp
	push hl
	ld l, a
	ld a, MOVE_PP
	call GetMoveAttribute
	pop hl
.got_pp
	ld [hl], a
	pop bc
	pop hl
	inc hl
	dec c
	jr nz, .move_loop
	pop hl
	jmp BossRunCommands

.Move:
; a raid boss's break attack (RaidBreakAttack)
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [wRaidFlags]
	and a
	jmp z, BossRunCommands
	call RaidOwnBreakMove
	ld a, e
	ld [wBossBreakMove], a
	ld a, d
	ld [wBossBreakMove + 1], a
	jmp BossRunCommands

.Sleep:
; the boss is asleep (a bar break wakes it: BossClearStatus)
	ld a, [hli]
	inc hl
	ld [wEnemyMonStatus], a
	push hl
	farcall UpdateEnemyHUD
	pop hl
	jmp BossRunCommands

BossBallBounces::
; Carry, after a message, if a ball can't be used: a boss with extra bars left, or a raid's.
	ld a, [wBossID]
	and a
	ret z
	ld a, [wBossBarsLeft]
	ld hl, wRaidFlags
	or [hl]
	ret z
	farcall _ReturnToBattle_UseBall
	ld de, ANIM_BOSS_BALL_BOUNCE
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	xor a
	ldh [hBattleTurn], a
	ld [wNumHits], a
	ld [wBattleAnimParam], a
	predef PlayBattleAnim
	ld hl, BossBallBouncedText
	call PrintText
	scf
	ret

BossPlayAnim:
; Play animation de on the boss's side. Returns carry, without playing it, if
; battle animations are off or the boss is out of sight (Fly, Dig).
	farcall CheckBattleScene
	ret c
	ldh a, [hBattleTurn]
	push af
	ld a, 1
	ldh [hBattleTurn], a
	ld a, [wEnemySubStatus3]
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	jr nz, .hidden
	xor a
	ld [wNumHits], a
	ld [wBattleAnimParam], a
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	predef PlayBattleAnim
	pop af
	ldh [hBattleTurn], a
	and a
	ret

.hidden
	pop af
	ldh [hBattleTurn], a
	scf
	ret

BossAutoCatch:
; The boss's last bar ran out: it's left at 1 HP and caught in a Poké Ball, as
; if one was thrown (the ball isn't taken from the Pack). With no room in the
; party or the box, it faints as usual (carry clear).
	call BossCatchRoom
	ret nc
	call BossExhausted
BossThrowPokeBall:
	ld hl, POKE_BALL
	call GetItemIDFromIndex
	ld [wCurItem], a
	ld [wBattleAnimParam], a
BossThrowBall:
; Catch the boss for sure with wCurItem, its ball animation in wBattleAnimParam; the battle
; ends. Returns carry.
	ld a, [wEnemyMonSpecies]
	ld [wWildMon], a
	ld de, ANIM_THROW_POKE_BALL
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	xor a
	ldh [hBattleTurn], a
	ld [wThrownBallWobbleCount], a
	ld [wNumHits], a
	predef PlayBattleAnim

; PokeBallEffect's caught sequence (Pokédex, nickname, party or box); as a
; BATTLETYPE_DEBUG battle it returns without tossing the ball
	ld a, [wBattleType]
	push af
	ld a, BATTLETYPE_DEBUG
	ld [wBattleType], a
	farcall PokeBallEffect.caught
	pop af
	ld [wBattleType], a

; the battle ends as after a catch (BattleMenu_Pack)
	call ClearBGPalettes
	call ClearTilemap
	xor a
	ld [wWildMon], a
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	ld [wBattleResult], a ; WIN
	call ClearWindowData
	call SetDefaultBGPAndOBP
	ld a, 1
	ld [wBattleEnded], a
	scf
	ret

BossCatchRoom:
; Carry if there's room for the boss in the party or the box.
	ld a, [wPartyCount]
	cp PARTY_LENGTH
	ret c
	farcall NewStorageBoxPointer
	ccf
	ret

BossExhausted:
; The boss is left at 1 HP.
	xor a
	ld [wEnemyMonHP], a
	inc a
	ld [wEnemyMonHP + 1], a
	ld hl, BossExhaustedText
	jmp BattleTextbox

BossCatchPhase:
; BOSS_CATCH: the boss's last bar ran out. It's left at 1 HP and the player picks a ball from
; the Pack, which catches it for sure (carry, as BossAutoCatch). Without a ball in the Pack
; it's caught in a Poké Ball. If the player leaves it be, or there's no room for it, it faints
; as usual (carry clear).
	ld c, 0 ; its last block
	farcall RaidBarBreakAnim
	call BossCatchRoom
	ret nc
	call BossExhausted
	ld a, [wNumBalls]
	and a
	jmp z, BossThrowPokeBall
.pick
	ld hl, BossPickBallText
	call BattleTextbox
	ld hl, wRaidFlags
	set RAID_CATCH_F, [hl]
	res RAID_BALL_PICKED_F, [hl]
	call LoadStandardMenuHeader
	ld a, BALL_POCKET
	ld [wLastPocket], a
	farcall BattlePack
	ld hl, wRaidFlags
	res RAID_CATCH_F, [hl]
	bit RAID_BALL_PICKED_F, [hl]
	jr nz, .picked

; backed out: the battle screen again (as BattleMenu_Pack)
	call ClearPalettes
	call DelayFrame
	farcall _LoadBattleFontsHPBar
	farcall GetBattleMonBackpic
	farcall GetEnemyMonFrontpic
	call ExitMenu
	call WaitBGMap
	farcall FinishBattleAnim
	call LoadTilemapToTempTilemap
	ld hl, BossLeaveText
	call BattleTextbox
	lb bc, 1, 8 ; (under the reinforcements' HP bars, whose tiles are in VRAM bank 1)
	call PlaceYesNoBox
	jr c, .pick ; No
	xor a
	ld [wEnemyMonHP], a
	ld [wEnemyMonHP + 1], a
	ret ; (no carry)

.picked
	farcall _ReturnToBattle_UseBall
	ld a, [wCurItem]
	ld [wNamedObjectIndex], a
	call GetItemName
	call CopyName1
	ld hl, BossBallUsedText
	call PrintText
	ld hl, wNumItems
	ld a, 1
	ld [wItemQuantityChange], a
	call TossItem
; (the other balls have no animation of their own: PokeBallEffect)
	ld a, [wCurItem]
	ld [wBattleAnimParam], a
	call GetItemIndexFromID
	cphl16 POKE_BALL + 1
	jmp c, BossThrowBall
	ld hl, POKE_BALL
	call GetItemIDFromIndex
	ld [wBattleAnimParam], a
	jmp BossThrowBall

BossPickBall::
; An item was used in the Pack while the player picks a ball for a beaten boss: a ball is
; only noted (RAID_BALL_PICKED_F; wCurItem); anything else can't be used.
	farcall CheckItemPocket
	ld a, [wItemAttributeValue]
	sub BALL
	ld a, 0 ; no-optimize a = 0
	jr nz, .got_result
	ld hl, wRaidFlags
	set RAID_BALL_PICKED_F, [hl]
	inc a
.got_result
	ld [wItemEffectSucceeded], a
	ret

BossClearStatus:
	xor a
	ld [wEnemyMonStatus], a
	ld [wEnemyConfuseCount], a
	ld [wEnemyToxicCount], a
	ld [wEnemyEncoreCount], a
	ld [wEnemyPerishCount], a
	ld [wEnemyDisableCount], a
	ld [wEnemyDisabledMove], a
	ld [wEnemyWrapCount], a ; the player's Wrap on it
	ld hl, wEnemySubStatus1
	ld a, [hl]
	and ~(1 << SUBSTATUS_NIGHTMARE | 1 << SUBSTATUS_CURSE | 1 << SUBSTATUS_IDENTIFIED | 1 << SUBSTATUS_PERISH | 1 << SUBSTATUS_IN_LOVE)
	ld [hli], a
	ld a, [hl]
	and ~(SUBSTATUS_TAUNT_MASK | SUBSTATUS_YAWN_MASK)
	ld [hli], a
	ld a, [hl]
	and ~(1 << SUBSTATUS_FLINCHED | 1 << SUBSTATUS_CONFUSED)
	ld [hli], a
	ld a, [hl]
	and ~(1 << SUBSTATUS_BINDING_BAND | 1 << SUBSTATUS_LEECH_SEED)
	ld [hli], a
	ld a, [hl]
	and ~(1 << SUBSTATUS_TOXIC | 1 << SUBSTATUS_ENCORED | 1 << SUBSTATUS_LOCK_ON | 1 << SUBSTATUS_DESTINY_BOND | 1 << SUBSTATUS_CANT_RUN)
	ld [hl], a
	assert wEnemySubStatus5 == wEnemySubStatus1 + 4
	; fallthrough

BossCalcStats:
; The boss's stats from its stat stages (after its status was cleared: without burn or
; paralysis): CalcEnemyStats applies status to the
; side opposite hBattleTurn after switching turns, so it starts on the enemy's
	ldh a, [hBattleTurn]
	push af
	ld a, 1
	ldh [hBattleTurn], a
	farcall CalcEnemyStats
	pop af
	ldh [hBattleTurn], a
	ret

BossAuraText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text "'s"
	line "aura flared!"
	prompt

BossWeatherClearedText:
	text "The weather"
	line "cleared up!"
	prompt

BossBallBouncedText:
	text "The ball bounced"
	line "off its aura!"
	prompt

BossExhaustedText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "is exhausted!"
	prompt

BossPickBallText:
	text "Pick a Ball to"
	line "catch it!"
	prompt

BossLeaveText:
	text "Leave it be?"
	done

BossBallUsedText:
	text_far _ItemUsedText
	text_end

BossHoldingOnText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "is holding on!"
	prompt

BossActsTwiceText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "now acts twice!"
	prompt

BossActs3TimesText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "now acts 3 times!"
	prompt

BossActsNonstopText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "now acts nonstop!"
	prompt

BossGuardRoseText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text "'s"
	line "guard went up!"
	prompt

BossGuardFellText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text "'s"
	line "guard dropped!"
	prompt

BossNewBarText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "is still standing!"
	prompt

BossTrainerNewBarText:
	text "Enemy @"
	text_ram wEnemyMonNickname
	text_start
	line "is still standing!"
	prompt

BossTrainerAuraText:
	text "Enemy @"
	text_ram wEnemyMonNickname
	text "'s"
	line "aura flared!"
	prompt

BossPipsGFX:
INCBIN "gfx/battle/boss_pips.2bpp"
