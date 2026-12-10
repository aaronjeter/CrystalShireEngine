AI_Redundant:
; Check if move effect c will fail because it's already been used.
; Return z if the move is a good choice.
; Return nz if the move is a bad choice.
	ld a, c
	ld de, 3
	ld hl, .Moves
	call IsInArray
	jmp nc, .NotRedundant
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.Moves:
	dbw EFFECT_DREAM_EATER,  .DreamEater
	dbw EFFECT_HEAL,         .Heal
	dbw EFFECT_LIGHT_SCREEN, .LightScreen
	dbw EFFECT_MIST,         .Mist
	dbw EFFECT_FOCUS_ENERGY, .FocusEnergy
	dbw EFFECT_CONFUSE,      .Confuse
	dbw EFFECT_TRANSFORM,    .Transform
	dbw EFFECT_REFLECT,      .Reflect
	dbw EFFECT_SUBSTITUTE,   .Substitute
	dbw EFFECT_LEECH_SEED,   .LeechSeed
	dbw EFFECT_DISABLE,      .Disable
	dbw EFFECT_ENCORE,       .Encore
	dbw EFFECT_TAUNT,        .Taunt
	dbw EFFECT_YAWN,         .Yawn
	dbw EFFECT_INGRAIN,      .Ingrain
	dbw EFFECT_AQUA_RING,    .AquaRing
	dbw EFFECT_SNORE,        .Snore
	dbw EFFECT_SLEEP_TALK,   .SleepTalk
	dbw EFFECT_MEAN_LOOK,    .MeanLook
	dbw EFFECT_NIGHTMARE,    .Nightmare
	dbw EFFECT_SPIKES,       .Spikes
	dbw EFFECT_TOXIC_SPIKES, .ToxicSpikes
	dbw EFFECT_STEALTH_ROCK, .StealthRock
	dbw EFFECT_STICKY_WEB,   .StickyWeb
	dbw EFFECT_FORESIGHT,    .Foresight
	dbw EFFECT_PERISH_SONG,  .PerishSong
	dbw EFFECT_SANDSTORM,    .Sandstorm
	dbw EFFECT_ATTRACT,      .Attract
	dbw EFFECT_SAFEGUARD,    .Safeguard
	dbw EFFECT_RAIN_DANCE,   .RainDance
	dbw EFFECT_SUNNY_DAY,    .SunnyDay
	dbw EFFECT_TELEPORT,     .Teleport
	dbw EFFECT_MORNING_SUN,  .MorningSun
	dbw EFFECT_SYNTHESIS,    .Synthesis
	dbw EFFECT_MOONLIGHT,    .Moonlight
	dbw EFFECT_SWAGGER,      .Swagger
	dbw EFFECT_FUTURE_SIGHT, .FutureSight
	dbw EFFECT_SNOWSCAPE,         .Snow
	dbw EFFECT_HELPING_HAND, .NeedsPartner
	dbw EFFECT_FOLLOW_ME,    .NeedsPartner
	dbw EFFECT_HEAL_PULSE,   .HealPulse
	dbw EFFECT_COACHING,     .AllyBoost
	dbw EFFECT_AROMATIC_MIST, .AllyBoost
	dbw EFFECT_LIFE_DEW,     .Heal
	dbw EFFECT_LUCKY_CHANT,  .LuckyChant
	dbw EFFECT_HOWL,         .Howl
	dbw EFFECT_JUNGLE_HEALING, .JungleHealing
	dbw EFFECT_WIDE_GUARD,   .WideGuard
	dbw EFFECT_FAKE_OUT,     .FakeOut
	dbw EFFECT_QUICK_GUARD,  .QuickGuard
	dbw EFFECT_TAILWIND,     .Tailwind
	dbw EFFECT_TRICK_ROOM,   .TrickRoom
	dbw EFFECT_AURORA_VEIL,  .AuroraVeil
	dbw EFFECT_TERRAIN,      .Terrain
	db -1

.LightScreen:
	ld a, [wEnemyScreens]
	bit SCREENS_LIGHT_SCREEN, a
	ret

.Mist:
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_MIST, a
	ret

.FocusEnergy:
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_FOCUS_ENERGY, a
	ret

.Confuse:
	ld a, [wPlayerSubStatus3]
	bit SUBSTATUS_CONFUSED, a
	ret nz
	ld a, [wPlayerScreens]
	bit SCREENS_SAFEGUARD, a
	ret

.Transform:
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	ret

.Reflect:
	ld a, [wEnemyScreens]
	bit SCREENS_REFLECT, a
	ret

.Substitute:
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ret

.LeechSeed:
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_LEECH_SEED, a
	ret

.Disable:
	ld a, [wPlayerDisableCount]
	and a
	ret

.Encore:
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	ret

.Taunt:
	ld a, [wPlayerSubStatus2]
	and SUBSTATUS_TAUNT_MASK
	ret

.Yawn:
	ld a, [wPlayerSubStatus2]
	and SUBSTATUS_YAWN_MASK
	ret

.Ingrain:
	ld a, [wEnemySubStatus2]
	and 1 << SUBSTATUS_INGRAIN
	ret

.AquaRing:
	ld a, [wEnemySubStatus2]
	and 1 << SUBSTATUS_AQUA_RING
	ret

.Snore:
.SleepTalk:
	ld a, [wEnemyMonStatus]
	and SLP_MASK
	jp z, .Redundant
	jp .NotRedundant

.MeanLook:
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_CANT_RUN, a
	ret

.Nightmare:
	ld a, [wBattleMonStatus]
	and a
	jp z, .Redundant
	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_NIGHTMARE, a
	ret

.Spikes:
	lb bc, HAZARD_SPIKES_MASK, MAX_SPIKES_LAYERS
	jr .Hazard

.ToxicSpikes:
	lb bc, HAZARD_TOXIC_SPIKES_MASK, MAX_TOXIC_SPIKES_LAYERS * HAZARD_TOXIC_SPIKES_1
	jr .Hazard

.StealthRock:
	lb bc, 1 << HAZARD_STEALTH_ROCK_F, 1 << HAZARD_STEALTH_ROCK_F
	jr .Hazard

.StickyWeb:
	lb bc, 1 << HAZARD_STICKY_WEB_F, 1 << HAZARD_STICKY_WEB_F
.Hazard:
; redundant at the most layers on the player's side
	xor a
	farcall ReadSideHazards
	and b
	cp c
	jp z, .Redundant
	xor a
	ret

.Foresight:
	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_IDENTIFIED, a
	ret

.PerishSong:
	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_PERISH, a
	ret

.Sandstorm:
	ld a, [wBattleWeather]
	cp WEATHER_SANDSTORM
	jr z, .Redundant
	jr .NotRedundant

.Attract:
	farcall CheckOppositeGender
	jr c, .Redundant
	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_IN_LOVE, a
	ret

.Safeguard:
	ld a, [wEnemyScreens]
	bit SCREENS_SAFEGUARD, a
	ret

.RainDance:
	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	jr z, .Redundant
	jr .NotRedundant

.SunnyDay:
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jr z, .Redundant
	jr .NotRedundant

.DreamEater:
	ld a, [wBattleMonStatus]
	and SLP_MASK
	jr z, .Redundant
	jr .NotRedundant

.Swagger:
	ld a, [wPlayerSubStatus3]
	bit SUBSTATUS_CONFUSED, a
	ret

.FutureSight:
	ld a, [wEnemyFutureSightCount]
	and a
	ret

.Howl:
; in a single battle, not once the user's Attack is at its highest
	ld a, [wDoubleBattle]
	and a
	jr nz, .NotRedundant
	ld a, [wEnemyAtkLevel]
	cp MAX_STAT_LEVEL
	jr nc, .Redundant
	jr .NotRedundant

.JungleHealing:
; in a single battle, not at full HP without a status problem
	ld a, [wDoubleBattle]
	and a
	jr nz, .NotRedundant
	ld a, [wEnemyMonStatus]
	and a
	jr nz, .NotRedundant
	jr .Heal

.Snow:
	ld a, [wBattleWeather]
	cp WEATHER_SNOW
	jr z, .Redundant
	jr .NotRedundant


.Heal:
.MorningSun:
.Synthesis:
.Moonlight:
	farcall AICheckEnemyMaxHP
	jr nc, .NotRedundant

.Teleport:
.Redundant:
	ld a, 1
	and a
	ret

.NotRedundant:
	xor a
	ret

; The support moves (move_effects/support_moves.asm)
.FakeOut:
; it fails after the enemy's first move since it came in
	ld a, [wEnemyTurnsTaken]
	and a
	ret

.QuickGuard:
; not if the side is guarded already
	ld a, [wEnemyScreens]
	bit SCREENS_QUICK_GUARD, a
	ret

.Tailwind:
; not if the side has a tailwind already
	ld a, [wTailwindCounts]
	and $f0
	ret

.AuroraVeil:
; only in snow, and not if the side has it already
	ld a, [wBattleWeather]
	cp WEATHER_SNOW
	ret nz
	ld a, [wEnemyScreens]
	bit SCREENS_AURORA_VEIL, a
	ret

.Terrain:
; its terrain is up already
	farjp AITerrainRedundant

.TrickRoom:
; to start it when the player's battler is faster, to end it when the enemy's is
	farcall AICompareSpeed ; carry if the enemy is faster
	ld a, [wTrickRoomCount]
	jr c, .enemy_faster
	and a
	ret ; nz: it's up already
.enemy_faster
	and a
	jr z, .Redundant
	jr .NotRedundant

.NeedsPartner:
; Helping Hand, Follow Me, Rage Powder: double battles with a partner out only
	farcall AISupportPartner
	jr c, .Redundant
	jr .NotRedundant

.AllyBoost:
; the partner must be out
	farcall AISupportPartner
	jp c, .Redundant
	jp .NotRedundant

.LuckyChant:
	push hl
	ld a, 1 ; the enemy's side
	farcall LuckyChantUp
	pop hl
	ret

.HealPulse:
; the partner must be out and hurt
	farcall AISupportPartnerHP
	jr c, .Redundant
	and a
	jr z, .Redundant
	jr .NotRedundant

.WideGuard:
; double battles only (no use against one foe); not if the side is guarded already
	ld a, [wDoubleBattle]
	and a
	jr z, .Redundant
	ld a, [wEnemyScreens]
	bit SCREENS_WIDE_GUARD, a
	ret
