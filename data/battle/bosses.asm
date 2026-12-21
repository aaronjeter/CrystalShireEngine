MACRO boss
; extra bars, flags, aura, phases[, WILDAI_* profile (default WILDAI_BOSS)[, ABILITY_* it
; has in the battle (default: its own; the one that's caught keeps its own)]]
	assert \1 >= 1 && \1 <= BOSS_MAX_EXTRA_BARS, "a boss needs 1 to {d:BOSS_MAX_EXTRA_BARS} extra bars"
	db \1, \2
	dw \3, \4
	if _NARG > 4
		db \5
	else
		db WILDAI_BOSS
	endc
	if _NARG > 5
		db \6
	else
		db 0
	endc
ENDM

MACRO boss_stat
; stat (or BOSS_OWN_ATTACK, BOSS_WEAKER_DEFENSE), stages
	assert \2 >= 1 && \2 <= 6, "boss_stat raises 1 to 6 stages"
	db BOSSCMD_STAT, \1, \2
ENDM

MACRO boss_weather
; WEATHER_* (or BOSS_TYPE_FIELD: the weather or terrain of its types), turns (255: until
; replaced)
	db BOSSCMD_WEATHER, \1, \2
ENDM

MACRO boss_text
	db BOSSCMD_TEXT
	dw \1
ENDM

MACRO boss_call
; The boss calls for help: the ally (a boss_ally or boss_ally_map record) joins the
; battle, in the boss's empty spot (at the end of the turn), or when that spot frees up.
; Only for a wild boss with BOSS_DOUBLE or BOSS_RAID; at most PARTY_LENGTH - 1 allies.
; BOSS_OWN_PARTNER: its partner in RaidSpecies, or one of the map's wild Pokémon.
	db BOSSCMD_CALL
	dw \1
ENDM

MACRO boss_actions
; a raid boss's actions a turn, from the next turn: 1 to BOSS_MAX_ACTIONS, or
; BOSS_ACTIONS_PER_FOE. It has 1 until its aura or a phase sets more.
	assert \1 >= 1 && \1 <= BOSS_ACTIONS_PER_FOE, "a boss has 1 to {d:BOSS_MAX_ACTIONS} actions, or BOSS_ACTIONS_PER_FOE"
	db BOSSCMD_ACTIONS, \1, 0
ENDM

MACRO boss_guard
; the percentage of damage the boss takes from now on (moves, status, weather, traps...),
; 1 to 200: less than 100 is a guard (a shield in its HP box), more an opening
	assert \1 >= 1 && \1 <= 200, "boss_guard is 1 to 200 percent"
	db BOSSCMD_GUARD, \1, 0
ENDM

MACRO boss_moves
; a raid boss's moves from now on, with full PP: the label of a boss_moveset. The one the
; player catches has its own. BOSS_OWN_MOVES: its moves in RaidSpecies, or no change if it
; isn't there.
	db BOSSCMD_MOVES
	dw \1
ENDM

MACRO boss_moveset
; 1 to NUM_MOVES moves
	assert _NARG >= 1 && _NARG <= NUM_MOVES, "boss_moveset takes 1 to {d:NUM_MOVES} moves"
	rept _NARG
		dw \1
		shift
	endr
	ds (NUM_MOVES - _NARG) * 2, 0
ENDM

MACRO boss_move
; a raid boss's break attack: it uses the move once, besides its actions, as soon as what
; broke the bar is over. It needn't know the move, and no PP is used. BOSS_OWN_BREAK_MOVE: its
; break attack in RaidSpecies, or its strongest move; BOSS_OWN_TRICK_1 and _2: its status moves.
	db BOSSCMD_MOVE
	dw \1
ENDM

MACRO boss_sleep
; the boss falls asleep for this many turns (1 to 7); losing a bar wakes it
	assert \1 >= 1 && \1 <= SLP_MASK, "boss_sleep is 1 to {d:SLP_MASK} turns"
	db BOSSCMD_SLEEP, \1, 0
ENDM

MACRO boss_ally
; species, level: a boss_call's ally (the level is scaled like loadwildmon's)
	dw \1
	db \2
ENDM

MACRO boss_ally_map
; levels below the boss (0: the map's own level): a boss_call's ally, one of the map's
; wild Pokémon (its grass/cave table)
	dw 0
	db \1
ENDM

MACRO boss_end
	db BOSSCMD_END
ENDM

DEF BOSS_WEATHER_TURNS EQU 8

BossRecords:
; indexed by BOSS_* - 1
; BOSS_AUTO_CATCH for the one-time encounters; the others come back (their map
; object has no event flag, or it's cleared after the League) and use balls.
; The last argument picks how it chooses its moves (WILDAI_BOSS if left out).
	table_width BOSS_RECORD_SIZE
	boss 1, BOSS_AUTO_CATCH, RedGyaradosAura, RedGyaradosPhases, WILDAI_FERAL   ; BOSS_RED_GYARADOS
	boss 1, BOSS_AUTO_CATCH, UnownXAura,      UnownXPhases,      WILDAI_CUNNING ; BOSS_UNOWN_X
	boss 1, 0, ArticunoAura,    ArticunoPhases    ; BOSS_ARTICUNO
	boss 1, 0, ZapdosAura,      ZapdosPhases      ; BOSS_ZAPDOS
	boss 1, 0, MoltresAura,     MoltresPhases     ; BOSS_MOLTRES
	boss 1, 0, RegirockAura,    RegirockPhases    ; BOSS_REGIROCK
	boss 1, 0, RegiceAura,      RegicePhases      ; BOSS_REGICE
	boss 1, 0, RegisteelAura,   RegisteelPhases   ; BOSS_REGISTEEL
	boss 2, 0, MewtwoAura,      MewtwoPhases      ; BOSS_MEWTWO
	boss 2, 0, KyogreAura,      KyogrePhases      ; BOSS_KYOGRE
	boss 2, 0, GroudonAura,     GroudonPhases     ; BOSS_GROUDON
	boss 2, 0, RayquazaAura,    RayquazaPhases    ; BOSS_RAYQUAZA
	boss 2, BOSS_AUTO_CATCH, HoOhAura,        HoOhPhases        ; BOSS_HO_OH
	boss 2, BOSS_AUTO_CATCH, LugiaAura,       LugiaPhases       ; BOSS_LUGIA
	boss 1, 0, TDSilverAura,   TDSilverPhases   ; BOSS_TD_SILVER
	boss 1, 0, TDGreenAura,    TDGreenPhases    ; BOSS_TD_GREEN
	boss 1, 0, TDWallyAura,    TDWallyPhases    ; BOSS_TD_WALLY
	boss 1, 0, LanceAura,      LancePhases      ; BOSS_LANCE
	boss 1, 0, AgathaAura,     AgathaPhases     ; BOSS_AGATHA
	boss 1, 0, StevenAura,     StevenPhases     ; BOSS_STEVEN
	boss 1, 0, TDTateLizaAura, TDTateLizaPhases ; BOSS_TD_TATE_LIZA
	boss 1, 0, TDKimonoAura,   TDKimonoPhases   ; BOSS_TD_KIMONO
	boss 1, 0, TDTwinsAura,    TDTwinsPhases    ; BOSS_TD_TWINS
	boss 1, 0, TDAceDuoAura,   TDAceDuoPhases   ; BOSS_TD_ACE_DUO
	boss 2, 0, RedAura,        RedPhases        ; BOSS_RED
	boss 1, 0, ArcherAura,     ArcherPhases     ; BOSS_ARCHER
	boss 1, 0, JaneAura,       JanePhases       ; BOSS_JANE
	boss 2, 0, EnteiAura,       EnteiPhases       ; BOSS_ENTEI
	boss 1, 0, TowerHeadAura,  TowerHeadPhases  ; BOSS_TOWER_HEAD
	boss 2, 0, TDGiovanniAura, TDGiovanniPhases ; BOSS_TD_GIOVANNI
	boss 1, 0, PetraAura,      PetraPhases      ; BOSS_PETRA
	boss 1, BOSS_AUTO_CATCH, PorygonZAura, PorygonZPhases, WILDAI_CUNNING ; BOSS_SILPH_PORYGONZ
	boss 1, 0, TDMarinaAura, TDMarinaPhases ; BOSS_TD_MARINA
	boss 1, 0, TDJessAura, TDJessPhases ; BOSS_TD_JESS
	boss 1, 0, TDRonaldAura, TDRonaldPhases ; BOSS_TD_RONALD
	boss 1, 0, TDKlutchAura, TDKlutchPhases ; BOSS_TD_KLUTCH
	boss 1, 0, TDAmayaAura, TDAmayaPhases ; BOSS_TD_AMAYA
	boss 1, 0, TDDaloricAura, TDDaloricPhases ; BOSS_TD_DALORIC
	boss 1, 0, TDCrystalAura, TDCrystalPhases ; BOSS_TD_CRYSTAL
	boss 1, 0, TDRossolonAura, TDRossolonPhases ; BOSS_TD_ROSSOLON
	boss 1, 0, TDBartoAura, TDBartoPhases ; BOSS_TD_BARTO
	boss 1, 0, TDChaosAura, TDChaosPhases ; BOSS_TD_CHAOS
	boss 1, 0, TDEmmyAura, TDEmmyPhases ; BOSS_TD_EMMY
	boss 1, 0, TDDaveAura, TDDavePhases ; BOSS_TD_DAVE
	boss 1, 0, TDAccadAura, TDAccadPhases ; BOSS_TD_ACCAD
	boss 1, 0, TDJeffAura, TDJeffPhases ; BOSS_TD_JEFF
	boss 1, 0, TDKyleAura, TDKylePhases ; BOSS_TD_KYLE
	boss 1, 0, TDAaronAura, TDAaronPhases ; BOSS_TD_AARON
	boss 2, BOSS_RAID | BOSS_CATCH, RaidMewtwoAura, RaidMewtwoPhases, WILDAI_BOSS, ABILITY_MAGIC_GUARD ; BOSS_RAID_MEWTWO
	boss 3, BOSS_RAID | BOSS_CATCH, RaidHoOhAura, RaidHoOhPhases, WILDAI_BOSS, ABILITY_FLAME_BODY ; BOSS_RAID_HO_OH
	boss 1, 0, StoryArcherAura, StoryArcherPhases ; BOSS_STORY_ARCHER
	boss 1, 0, StoryPetraAura, StoryPetraPhases ; BOSS_STORY_PETRA
	boss 1, 0, StoryJaneAura, StoryJanePhases ; BOSS_STORY_JANE
	boss 3, BOSS_RAID | BOSS_CATCH, RaidLugiaAura, RaidLugiaPhases, WILDAI_BOSS, ABILITY_MULTISCALE ; BOSS_RAID_LUGIA
	boss 3, BOSS_RAID | BOSS_CATCH, RaidKyogreAura, RaidKyogrePhases, WILDAI_BOSS, ABILITY_DRIZZLE ; BOSS_RAID_KYOGRE
	boss 3, BOSS_RAID | BOSS_CATCH, RaidGroudonAura, RaidGroudonPhases, WILDAI_BOSS, ABILITY_DROUGHT ; BOSS_RAID_GROUDON
	boss 2, BOSS_RAID | BOSS_CATCH, RaidRayquazaAura, RaidRayquazaPhases, WILDAI_BOSS, ABILITY_AIR_LOCK ; BOSS_RAID_RAYQUAZA
	boss 1, BOSS_RAID | BOSS_CATCH, BruteAura, Brute1Phases ; BOSS_BRUTE_1
	boss 2, BOSS_RAID | BOSS_CATCH, BruteAura, Brute2Phases ; BOSS_BRUTE_2
	boss 3, BOSS_RAID | BOSS_CATCH, BruteAura, Brute3Phases ; BOSS_BRUTE_3
	boss 1, BOSS_RAID | BOSS_CATCH, WallAura, Wall1Phases ; BOSS_WALL_1
	boss 2, BOSS_RAID | BOSS_CATCH, WallAura, Wall2Phases ; BOSS_WALL_2
	boss 3, BOSS_RAID | BOSS_CATCH, WallAura, Wall3Phases ; BOSS_WALL_3
	boss 1, BOSS_RAID | BOSS_CATCH, SpeedsterAura, Speedster1Phases ; BOSS_SPEEDSTER_1
	boss 2, BOSS_RAID | BOSS_CATCH, SpeedsterAura, Speedster2Phases ; BOSS_SPEEDSTER_2
	boss 3, BOSS_RAID | BOSS_CATCH, SpeedsterAura, Speedster3Phases ; BOSS_SPEEDSTER_3
	boss 1, BOSS_RAID | BOSS_CATCH, ElementalistAura, Elementalist1Phases ; BOSS_ELEMENTALIST_1
	boss 2, BOSS_RAID | BOSS_CATCH, ElementalistAura, Elementalist2Phases ; BOSS_ELEMENTALIST_2
	boss 3, BOSS_RAID | BOSS_CATCH, ElementalistAura, Elementalist3Phases ; BOSS_ELEMENTALIST_3
	boss 1, BOSS_RAID | BOSS_CATCH, PackLeaderAura, PackLeader1Phases ; BOSS_PACK_LEADER_1
	boss 2, BOSS_RAID | BOSS_CATCH, PackLeaderAura, PackLeader2Phases ; BOSS_PACK_LEADER_2
	boss 3, BOSS_RAID | BOSS_CATCH, PackLeaderAura, PackLeader3Phases ; BOSS_PACK_LEADER_3
	boss 1, BOSS_RAID | BOSS_CATCH, TricksterAura, Trickster1Phases ; BOSS_TRICKSTER_1
	boss 2, BOSS_RAID | BOSS_CATCH, TricksterAura, Trickster2Phases ; BOSS_TRICKSTER_2
	boss 3, BOSS_RAID | BOSS_CATCH, TricksterAura, Trickster3Phases ; BOSS_TRICKSTER_3
	boss 2, BOSS_RAID | BOSS_CATCH, RaidGyaradosAura, RaidGyaradosPhases, WILDAI_FERAL ; BOSS_RAID_GYARADOS
	boss 2, BOSS_RAID | BOSS_CATCH, RaidSnorlaxAura, RaidSnorlaxPhases, WILDAI_BOSS, ABILITY_THICK_FAT ; BOSS_RAID_SNORLAX
	boss 2, BOSS_RAID | BOSS_CATCH, RaidUnownXAura, RaidUnownXPhases, WILDAI_CUNNING ; BOSS_RAID_UNOWN_X
	boss 3, BOSS_RAID, RaidRattataAura, RaidRattataPhases, WILDAI_BOSS, ABILITY_STRONG_JAW ; BOSS_RAID_RATTATA
	boss 2, BOSS_RAID | BOSS_CATCH, RaidDelibirdAura, RaidDelibirdPhases, WILDAI_BOSS, ABILITY_SNOW_WARNING ; BOSS_RAID_DELIBIRD
	boss 3, BOSS_RAID | BOSS_CATCH, RaidIronbundleAura, RaidIronbundlePhases ; BOSS_RAID_IRONBUNDLE
	assert_table_length NUM_BOSSES - 1

; Phase tables: one entry per extra bar in the record, in break order.

RedGyaradosAura:
	boss_stat ATTACK, 1
	boss_end
RedGyaradosPhases:
	dw .bar1
.bar1
	boss_weather WEATHER_RAIN, BOSS_WEATHER_TURNS
	boss_stat DEFENSE, 1
	boss_end

UnownXAura:
	boss_stat SP_ATTACK, 1
	boss_end
UnownXPhases:
	dw .bar1
.bar1
	boss_text BossRuinsText
	boss_stat SP_DEFENSE, 1
	boss_end

ArticunoAura:
	boss_stat SP_DEFENSE, 1
	boss_end
ArticunoPhases:
	dw .bar1
.bar1
	boss_weather WEATHER_SNOW, BOSS_WEATHER_TURNS
	boss_end

ZapdosAura:
	boss_stat DEFENSE, 1
	boss_end
ZapdosPhases:
	dw .bar1
.bar1
	boss_weather WEATHER_RAIN, BOSS_WEATHER_TURNS
	boss_end

MoltresAura:
	boss_stat SP_ATTACK, 1
	boss_end
MoltresPhases:
	dw .bar1
.bar1
	boss_weather WEATHER_SUN, BOSS_WEATHER_TURNS
	boss_end

RegirockAura:
	boss_stat DEFENSE, 2
	boss_end
RegirockPhases:
	dw .bar1
.bar1
	boss_stat ATTACK, 2
	boss_end

RegiceAura:
	boss_stat SP_DEFENSE, 2
	boss_end
RegicePhases:
	dw .bar1
.bar1
	boss_stat SP_ATTACK, 2
	boss_end

RegisteelAura:
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end
RegisteelPhases:
	dw .bar1
.bar1
	boss_stat ATTACK, 2
	boss_end

MewtwoAura:
	boss_stat SP_ATTACK, 1
	boss_stat SP_DEFENSE, 1
	boss_end
MewtwoPhases:
	dw .bar1, .bar2
.bar1
	boss_stat SP_ATTACK, 1
	boss_stat SP_DEFENSE, 1
	boss_end
.bar2
	boss_stat SP_ATTACK, 1
	boss_stat SP_DEFENSE, 1
	boss_stat DEFENSE, 1
	boss_end

RaidMewtwoAura:
	boss_moves .Moves
	boss_stat SP_ATTACK, 1
	boss_guard 75
	boss_end
.Moves
	boss_moveset PSYCHIC_M, AURA_SPHERE, ICE_BEAM, SWIFT
RaidMewtwoPhases:
	dw .bar1, .bar2
.bar1
	boss_moves .Moves1
	boss_actions 2
	boss_move FUTURE_SIGHT
	boss_end
.Moves1
	boss_moveset PSYCHIC_M, AURA_SPHERE, SHADOW_BALL, THUNDERBOLT
.bar2
	boss_moves .Moves2
	boss_actions 3
	boss_stat SP_ATTACK, 1
	boss_guard 125
	boss_move HYPER_BEAM
	boss_end
.Moves2
	boss_moveset PSYCHIC_M, SHADOW_BALL, BLIZZARD, SWIFT

RaidHoOhAura:
	boss_moves .Moves
	boss_weather WEATHER_SUN, 255
	boss_end
.Moves
	boss_moveset FLAMETHROWER, DRILL_PECK, EXTRASENSORY, FIRE_SPIN
RaidHoOhPhases:
	dw .bar1, .bar2, .bar3
.bar1
	boss_moves .Moves1
	boss_guard 60
	boss_call .Raikou
	boss_end
.Moves1
	boss_moveset FLAMETHROWER, DRILL_PECK, EXTRASENSORY, WILLOWISP
.Raikou
	boss_ally RAIKOU, 5
.bar2
	boss_moves .Moves2
	boss_guard 100
	boss_actions 2
	boss_move SACRED_FIRE
	boss_end
.Moves2
	boss_moveset SACRED_FIRE, DRILL_PECK, EARTHQUAKE, EXTRASENSORY
.bar3
	boss_moves .Moves3
	boss_guard 80
	boss_stat ATTACK, 1
	boss_end
.Moves3
	boss_moveset SACRED_FIRE, HEAT_WAVE, DRILL_PECK, ROCK_SLIDE

RaidLugiaAura:
	boss_moves .Moves
	boss_end
.Moves
	boss_moveset EXTRASENSORY, AIR_CUTTER, MIST_BALL, WHIRLPOOL
RaidLugiaPhases:
	dw .bar1, .bar2, .bar3
.bar1
	boss_moves .Moves1
	boss_guard 60
	boss_actions 2
	boss_end
.Moves1
	boss_moveset ICY_WIND, AIR_CUTTER, MIST_BALL, EXTRASENSORY
.bar2
	boss_moves .Moves2
	boss_guard 100
	boss_move AEROBLAST
	boss_end
.Moves2
	boss_moveset AEROBLAST, SURF, ICE_BEAM, EXTRASENSORY
.bar3
	boss_moves .Moves3
	boss_weather WEATHER_RAIN, 255
	boss_guard 80
	boss_stat SP_ATTACK, 1
	boss_end
.Moves3
	boss_moveset HURRICANE, SURF, THUNDER, EXTRASENSORY

RaidKyogreAura:
	boss_moves .Moves
	boss_weather WEATHER_RAIN, 255
	boss_guard 50
	boss_end
.Moves
	boss_moveset WATER_PULSE, ICE_BEAM, MUDDY_WATER, ANCIENTPOWER
RaidKyogrePhases:
	dw .bar1, .bar2, .bar3
.bar1
	boss_moves .Moves1
	boss_guard 100
	boss_actions 2
	boss_move AQUA_RING
	boss_end
.Moves1
	boss_moveset SCALD, ICE_BEAM, MUDDY_WATER, THUNDERBOLT
.bar2
	boss_moves .Moves2
	boss_move WATER_SPOUT
	boss_end
.Moves2
	boss_moveset SURF, ICE_BEAM, THUNDER, ICY_WIND
.bar3
	boss_moves .Moves3
	boss_guard 80
	boss_stat SP_ATTACK, 1
	boss_end
.Moves3
	boss_moveset HYDRO_PUMP, SURF, THUNDER, BLIZZARD

RaidGroudonAura:
	boss_moves .Moves
	boss_weather WEATHER_SUN, 255
	boss_guard 75
	boss_end
.Moves
	boss_moveset EARTHQUAKE, FIRE_PUNCH, ROCK_SLIDE, DRAGON_CLAW
RaidGroudonPhases:
	dw .bar1, .bar2, .bar3
.bar1
	boss_moves .Moves1
	boss_move STEALTH_ROCK
	boss_end
.Moves1
	boss_moveset EARTHQUAKE, LAVA_PLUME, STONE_EDGE, DRAGON_CLAW
.bar2
	boss_moves .Moves2
	boss_guard 100
	boss_actions 2
	boss_move ERUPTION
	boss_end
.Moves2
	boss_moveset EARTHQUAKE, FIRE_PUNCH, STONE_EDGE, ROCK_SLIDE
.bar3
	boss_moves .Moves3
	boss_guard 65
	boss_stat ATTACK, 1
	boss_end
.Moves3
	boss_moveset EARTHQUAKE, LAVA_PLUME, STONE_EDGE, FIRE_PUNCH

RaidRayquazaAura:
	boss_moves .Moves
	boss_weather WEATHER_NONE, 0
	boss_guard 75
	boss_actions 2
	boss_end
.Moves
	boss_moveset DRAGON_CLAW, EXTREMESPEED, BREAKING_SWIPE, DRAGONBREATH
RaidRayquazaPhases:
	dw .bar1, .bar2
.bar1
	boss_moves .Moves1
	boss_actions 3
	boss_move HURRICANE
	boss_end
.Moves1
	boss_moveset DRAGON_CLAW, EXTREMESPEED, HYPER_VOICE, EARTHQUAKE
.bar2
	boss_moves .Moves2
	boss_guard 125
	boss_end
.Moves2
	boss_moveset OUTRAGE

RaidGyaradosAura:
	boss_moves .Moves
	boss_end
.Moves
	boss_moveset AQUA_TAIL, BITE, ICE_FANG, TWISTER
RaidGyaradosPhases:
	dw .bar1, .bar2
.bar1
	boss_text RaidGyaradosAngryText
	boss_moves .Moves1
	boss_weather WEATHER_RAIN, 255
	boss_move SURF
	boss_end
.Moves1
	boss_moveset WATERFALL, CRUNCH, ICE_FANG, DRAGON_CLAW
.bar2
	boss_text RaidGyaradosFuryText
	boss_moves .Moves2
	boss_stat ATTACK, 1
	boss_guard 130
	boss_actions 2
	boss_end
.Moves2
	boss_moveset AQUA_TAIL, CRUNCH, THUNDER_FANG, DRAGON_CLAW

RaidSnorlaxAura:
	boss_moves .Moves
	boss_guard 50
	boss_sleep 7
	boss_text RaidSnorlaxAsleepText
	boss_end
.Moves
	boss_moveset SNORE, SLEEP_TALK, BODY_SLAM, CRUNCH
RaidSnorlaxPhases:
	dw .bar1, .bar2
.bar1
	boss_text RaidSnorlaxAwakeText
	boss_moves .Moves1
	boss_guard 100
	boss_actions 2
	boss_end
.Moves1
	boss_moveset BODY_SLAM, CRUNCH, EARTHQUAKE, ICE_PUNCH
.bar2
	boss_moves .Moves2
	boss_actions 1
	boss_move BELLY_DRUM
	boss_end
.Moves2
	boss_moveset BODY_SLAM, CRUNCH, EARTHQUAKE, HEAVY_SLAM

RaidUnownXAura:
	boss_moves .Moves
	boss_call .Unown
	boss_end
.Moves
	boss_moveset CONFUSE_RAY, WILLOWISP, HEX, DARK_PULSE
.Unown:
	boss_ally UNOWN, 0
RaidUnownXPhases:
	dw .bar1, .bar2
.bar1
	boss_text BossRuinsText
	boss_moves .Moves1
	boss_guard 65
	boss_call RaidUnownXAura.Unown
	boss_call RaidUnownXAura.Unown
	boss_end
.Moves1
	boss_moveset SHADOW_BALL, DARK_PULSE, PSYCHIC_M, POWER_GEM
.bar2
	boss_moves .Moves2
	boss_guard 100
	boss_actions 2
	boss_move SHADOW_FORCE
	boss_end
.Moves2
	boss_moveset SHADOW_BALL, NIGHT_SLASH, PSYCHIC_M, SHADOW_CLAW

RaidRattataAura:
	boss_moves .Moves
	boss_guard 25
	boss_end
.Moves
	boss_moveset TACKLE, TAIL_WHIP
RaidRattataPhases:
	dw .bar1, .bar2, .bar3
.bar1
	boss_text RaidRattataTopText
	boss_moves .Moves1
	boss_stat ATTACK, 1
	boss_guard 35
	boss_actions 2
	boss_end
.Moves1
	boss_moveset HYPER_FANG, CRUNCH, SUCKER_PUNCH, QUICK_ATTACK
.bar2
	boss_moves .Moves2
	boss_stat ATTACK, 1
	boss_actions 3
	boss_move SUPER_FANG
	boss_end
.Moves2
	boss_moveset FIRE_FANG, ICE_FANG, THUNDER_FANG, POISON_FANG
.bar3
	boss_text RaidRattataLastText
	boss_moves .Moves3
	boss_stat ATTACK, 2
	boss_guard 75
	boss_actions 2
	boss_end
.Moves3
	boss_moveset EXTREMESPEED, HYPER_FANG, CRUNCH, DOUBLE_EDGE

RaidDelibirdAura:
	boss_moves .Moves
	boss_weather WEATHER_SNOW, 255
	boss_guard 75
	boss_end
.Moves
	boss_moveset PRESENT
RaidDelibirdPhases:
	dw .bar1, .bar2
.bar1
	boss_text RaidDelibirdScatterText
	boss_moves .Moves1
	boss_guard 60
	boss_call .Helper
	boss_move SPIKES
	boss_end
.Moves1
	boss_moveset PRESENT, ICY_WIND, AURORA_BEAM, WING_ATTACK
.Helper
	boss_ally DELIBIRD, 2
.bar2
	boss_moves .Moves2
	boss_stat ATTACK, 1
	boss_guard 90
	boss_actions 2
	boss_move BLIZZARD
	boss_end
.Moves2
	boss_moveset ICICLE_CRASH, DRILL_PECK, ICE_BEAM, PRESENT

RaidIronbundleAura:
	boss_text RaidIronbundleBootText
	boss_moves .Moves
	boss_guard 60
	boss_end
.Moves
	boss_moveset POWDER_SNOW, WHIRLPOOL, AURORA_BEAM, DRILL_PECK
RaidIronbundlePhases:
	dw .bar1, .bar2, .bar3
.bar1
	boss_moves .Moves1
	boss_guard 75
	boss_actions 2
	boss_move ELECTRIC_TERRAIN
	boss_end
.Moves1
	boss_moveset FREEZE_DRY, SCALD, TRI_ATTACK, DRILL_PECK
.bar2
	boss_moves .Moves2
	boss_stat SPEED, 1
	boss_guard 100
	boss_actions 3
	boss_move HYDRO_PUMP
	boss_end
.Moves2
	boss_moveset FREEZE_DRY, SCALD, AURORA_BEAM, TRI_ATTACK
.bar3
	boss_text RaidIronbundleHotText
	boss_moves .Moves3
	boss_stat SP_ATTACK, 1
	boss_guard 130
	boss_actions 2
	boss_end
.Moves3
	boss_moveset BLIZZARD, HYDRO_PUMP, FREEZE_DRY, HYPER_VOICE

RaidGyaradosAngryText:
	text "It's lashing out"
	line "in a rage!"
	prompt

RaidGyaradosFuryText:
	text "It's lost control"
	line "of itself!"
	prompt

RaidSnorlaxAsleepText:
	text "It's still fast"
	line "asleep…"
	prompt

RaidSnorlaxAwakeText:
	text "Now it's wide"
	line "awake!"
	prompt

RaidRattataTopText:
	text "Joey: See? Top"
	line "percentage!"
	prompt

RaidRattataLastText:
	text "Joey: It's giving"
	line "it everything!"
	prompt

RaidDelibirdScatterText:
	text "It's scattering"
	line "presents!"
	prompt

RaidIronbundleBootText:
	text "It's booting up…"
	prompt

RaidIronbundleHotText:
	text "It's starting to"
	line "overheat!"
	prompt

KyogreAura:
	boss_weather WEATHER_RAIN, 255
	boss_stat SP_ATTACK, 1
	boss_end
KyogrePhases:
	dw .bar1, .bar2
.bar1
	boss_stat SP_ATTACK, 1
	boss_end
.bar2
	boss_stat SP_ATTACK, 1
	boss_stat SP_DEFENSE, 1
	boss_end

GroudonAura:
	boss_weather WEATHER_SUN, 255
	boss_stat ATTACK, 1
	boss_end
GroudonPhases:
	dw .bar1, .bar2
.bar1
	boss_stat ATTACK, 1
	boss_end
.bar2
	boss_stat ATTACK, 1
	boss_stat DEFENSE, 1
	boss_end

EnteiAura:
	boss_weather WEATHER_SUN, 255
	boss_stat SP_DEFENSE, 1
	boss_end
EnteiPhases:
	dw .bar1, .bar2
.bar1
	boss_stat ATTACK, 1
	boss_end
.bar2
	boss_stat ATTACK, 1
	boss_stat DEFENSE, 1
	boss_end

RayquazaAura:
	boss_weather WEATHER_NONE, 0
	boss_end
RayquazaPhases:
	dw .bar, .bar
.bar
	boss_stat ATTACK, 1
	boss_stat SP_DEFENSE, 1
	boss_end

HoOhAura:
	boss_weather WEATHER_SUN, BOSS_WEATHER_TURNS
	boss_stat SP_DEFENSE, 1
	boss_end
HoOhPhases:
	dw .bar1, .bar2
.bar1
	boss_stat ATTACK, 1
	boss_end
.bar2
	boss_stat ATTACK, 1
	boss_stat SP_DEFENSE, 1
	boss_end

LugiaAura:
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end
LugiaPhases:
	dw .bar1, .bar2
.bar1
	boss_stat SP_DEFENSE, 1
	boss_end
.bar2
	boss_stat SP_ATTACK, 1
	boss_stat SP_DEFENSE, 1
	boss_end

BossRuinsText:
	text "The ruins' power"
	line "surges through it!"
	prompt

; Trainers' bosses: the aura runs each time the boss comes in; a bar break
; brings the trainer's line and the phase.

TDSilverAura:
	boss_stat ATTACK, 1
	boss_end
TDSilverPhases:
	dw .bar1
.bar1
	boss_text BossSilverText
	boss_stat ATTACK, 1
	boss_stat DEFENSE, 1
	boss_end

TDGreenAura:
	boss_stat SP_ATTACK, 1
	boss_end
TDGreenPhases:
	dw .bar1
.bar1
	boss_text BossGreenText
	boss_weather WEATHER_RAIN, BOSS_WEATHER_TURNS
	boss_stat SP_DEFENSE, 1
	boss_end

TDWallyAura:
	boss_stat SP_ATTACK, 1
	boss_end
TDWallyPhases:
	dw .bar1
.bar1
	boss_text BossWallyText
	boss_stat SP_ATTACK, 1
	boss_stat DEFENSE, 1
	boss_end

LanceAura:
	boss_stat ATTACK, 1
	boss_end
LancePhases:
	dw .bar1
.bar1
	boss_text BossLanceText
	boss_stat SP_DEFENSE, 1
	boss_stat DEFENSE, 1
	boss_end

AgathaAura:
	boss_stat SP_ATTACK, 1
	boss_end
AgathaPhases:
	dw .bar1
.bar1
	boss_text BossAgathaText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

StevenAura:
	boss_stat DEFENSE, 1
	boss_end
StevenPhases:
	dw .bar1
.bar1
	boss_text BossStevenText
	boss_stat ATTACK, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDTateLizaAura:
	boss_stat SP_DEFENSE, 1
	boss_end
TDTateLizaPhases:
	dw .bar1
.bar1
	boss_text BossTateLizaText
	boss_stat SP_ATTACK, 1
	boss_stat DEFENSE, 1
	boss_end

TDKimonoAura:
	boss_stat SP_DEFENSE, 1
	boss_end
TDKimonoPhases:
	dw .bar1
.bar1
	boss_text BossKimonoText
	boss_stat SP_ATTACK, 1
	boss_stat DEFENSE, 1
	boss_end

TDTwinsAura:
	boss_stat DEFENSE, 1
	boss_end
TDTwinsPhases:
	dw .bar1
.bar1
	boss_text BossTwinsText
	boss_stat ATTACK, 2
	boss_end

TDAceDuoAura:
	boss_stat ATTACK, 1
	boss_end
TDAceDuoPhases:
	dw .bar1
.bar1
	boss_text BossAceDuoText
	boss_weather WEATHER_SANDSTORM, BOSS_WEATHER_TURNS
	boss_stat DEFENSE, 1
	boss_end

RedAura:
	boss_stat DEFENSE, 1
	boss_end
RedPhases:
	dw .bar1, .bar2
.bar1
	boss_text BossRedText
	boss_stat ATTACK, 1
	boss_stat SP_ATTACK, 1
	boss_end
.bar2
	boss_text BossRedText2
	boss_weather WEATHER_RAIN, BOSS_WEATHER_TURNS
	boss_stat SP_DEFENSE, 1
	boss_stat ATTACK, 1
	boss_stat SP_ATTACK, 1
	boss_end

TDGiovanniAura:
	boss_stat SP_ATTACK, 1
	boss_end
TDGiovanniPhases:
	dw .bar1, .bar2
.bar1
	boss_text BossGiovanniText
	boss_stat SP_DEFENSE, 1
	boss_end
.bar2
	boss_text BossGiovanniText2
	boss_stat DEFENSE, 1
	boss_stat SP_ATTACK, 1
	boss_end

ArcherAura:
	boss_stat SP_ATTACK, 1
	boss_end
ArcherPhases:
	dw .bar1
.bar1
	boss_text BossArcherText
	boss_weather WEATHER_SUN, BOSS_WEATHER_TURNS
	boss_stat DEFENSE, 1
	boss_end

TowerHeadAura:
	boss_stat SP_DEFENSE, 1
	boss_end
TowerHeadPhases:
	dw .bar1
.bar1
	boss_text BossTowerHeadText
	boss_stat SP_ATTACK, 1
	boss_stat DEFENSE, 1
	boss_end

PetraAura:
	boss_stat ATTACK, 1
	boss_end
PetraPhases:
	dw .bar1
.bar1
	boss_text BossPetraText
	boss_stat ATTACK, 1
	boss_stat DEFENSE, 1
	boss_end

PorygonZAura:
	boss_stat SP_ATTACK, 1
	boss_end
PorygonZPhases:
	dw .bar1
.bar1
	boss_text BossPorygonZText
	boss_stat DEFENSE, 1
	boss_end

TDMarinaAura:
	boss_stat SP_ATTACK, 1
	boss_end
TDMarinaPhases:
	dw .bar1
.bar1
	boss_text BossTDMarinaText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDJessAura:
	boss_stat ATTACK, 1
	boss_end
TDJessPhases:
	dw .bar1
.bar1
	boss_text BossTDJessText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDRonaldAura:
	boss_stat SP_ATTACK, 1
	boss_end
TDRonaldPhases:
	dw .bar1
.bar1
	boss_text BossTDRonaldText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDKlutchAura:
	boss_stat ATTACK, 1
	boss_end
TDKlutchPhases:
	dw .bar1
.bar1
	boss_text BossTDKlutchText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDAmayaAura:
	boss_stat ATTACK, 1
	boss_end
TDAmayaPhases:
	dw .bar1
.bar1
	boss_text BossTDAmayaText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDDaloricAura:
	boss_stat ATTACK, 1
	boss_end
TDDaloricPhases:
	dw .bar1
.bar1
	boss_text BossTDDaloricText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDCrystalAura:
	boss_stat SP_ATTACK, 1
	boss_end
TDCrystalPhases:
	dw .bar1
.bar1
	boss_text BossTDCrystalText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDRossolonAura:
	boss_stat ATTACK, 1
	boss_end
TDRossolonPhases:
	dw .bar1
.bar1
	boss_text BossTDRossolonText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDBartoAura:
	boss_stat DEFENSE, 1
	boss_end
TDBartoPhases:
	dw .bar1
.bar1
	boss_text BossTDBartoText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDChaosAura:
	boss_stat SP_ATTACK, 1
	boss_end
TDChaosPhases:
	dw .bar1
.bar1
	boss_text BossTDChaosText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDEmmyAura:
	boss_stat SP_ATTACK, 1
	boss_end
TDEmmyPhases:
	dw .bar1
.bar1
	boss_text BossTDEmmyText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDDaveAura:
	boss_stat SP_ATTACK, 1
	boss_end
TDDavePhases:
	dw .bar1
.bar1
	boss_text BossTDDaveText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDAccadAura:
	boss_stat ATTACK, 1
	boss_end
TDAccadPhases:
	dw .bar1
.bar1
	boss_text BossTDAccadText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDJeffAura:
	boss_stat SP_ATTACK, 1
	boss_end
TDJeffPhases:
	dw .bar1
.bar1
	boss_text BossTDJeffText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDKyleAura:
	boss_stat ATTACK, 1
	boss_end
TDKylePhases:
	dw .bar1
.bar1
	boss_text BossTDKyleText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

TDAaronAura:
	boss_stat SP_ATTACK, 1
	boss_end
TDAaronPhases:
	dw .bar1
.bar1
	boss_text BossTDAaronText
	boss_stat DEFENSE, 1
	boss_stat SP_DEFENSE, 1
	boss_end

JaneAura:
	boss_stat SP_DEFENSE, 1
	boss_end
JanePhases:
	dw .bar1
.bar1
	boss_text BossJaneText
	boss_stat SP_ATTACK, 1
	boss_stat DEFENSE, 1
	boss_end

; The Rocket executives' main game fights: fewer boosts than their title defense ones.

StoryArcherAura:
	boss_stat DEFENSE, 1
	boss_end
StoryArcherPhases:
	dw .bar1
.bar1
	boss_text BossArcherText
	boss_weather WEATHER_SUN, BOSS_WEATHER_TURNS
	boss_end

StoryPetraAura:
	boss_stat DEFENSE, 1
	boss_end
StoryPetraPhases:
	dw .bar1
.bar1
	boss_text BossPetraText
	boss_stat SP_DEFENSE, 1
	boss_end

StoryJaneAura:
	boss_stat SP_DEFENSE, 1
	boss_end
StoryJanePhases:
	dw .bar1
.bar1
	boss_text BossJaneText
	boss_stat SP_ATTACK, 1
	boss_end

BossSilverText:
	text "Silver: Get up!"
	line "We're not done!"
	prompt

BossGreenText:
	text "Green: Show 'em"
	line "what we've got!"
	prompt

BossWallyText:
	text "Wally: Gardevoir,"
	line "together!"
	prompt

BossLanceText:
	text "Lance: Dragonite,"
	line "rise!"
	prompt

BossAgathaText:
	text "Agatha: Hehehe…"
	line "Not yet, dearie!"
	prompt

BossStevenText:
	text "Steven: Metagross,"
	line "stand firm!"
	prompt

BossTateLizaText:
	text "Tate: Now, Liza!"
	line "Liza: Together!"
	prompt

BossKimonoText:
	text "Zuki: Keep"
	line "dancing, Sylveon!"
	prompt

BossTwinsText:
	text "Amy & May: Don't"
	line "give up, Ledian!"
	prompt

BossAceDuoText:
	text "Rin: Tyranitar,"
	line "shake the arena!"
	prompt

BossRedText:
	text "Red: …!"
	prompt

BossRedText2:
	text "Red: ……!!"
	prompt

BossGiovanniText:
	text "Giovanni: Show"
	line "them, Mewtwo."
	prompt

BossGiovanniText2:
	text "Giovanni: This"
	line "power answers to"
	cont "no one but me!"
	prompt

BossArcherText:
	text "Archer: Team"
	line "Rocket never"
	cont "yields!"
	prompt

BossTowerHeadText:
	text "Aaron: Mew isn't"
	line "done playing yet!"
	prompt

BossPetraText:
	text "Petra: Absol, cut"
	line "them down!"
	prompt

BossPorygonZText:
	text "Porygon-Z rewrote"
	line "its own code!"
	prompt

BossTDMarinaText:
	text "Marina: Froslass,"
	line "freeze them solid!"
	prompt

BossTDJessText:
	text "Jess: Annihilape,"
	line "show them your"
	cont "rage!"
	prompt

BossTDRonaldText:
	text "Ronald: Ninetales,"
	line "let it snow!"
	prompt

BossTDKlutchText:
	text "Klutch: Gyarados,"
	line "rampage!"
	prompt

BossTDAmayaText:
	text "Amaya: Metagross,"
	line "crush them!"
	prompt

BossTDDaloricText:
	text "Daloric:"
	line "Tyranitar, stand"
	cont "your ground!"
	prompt

BossTDCrystalText:
	text "Crystal: Noctowl,"
	line "the night is ours!"
	prompt

BossTDRossolonText:
	text "Rossolon:"
	line "Salamence, take to"
	cont "the skies!"
	prompt

BossTDBartoText:
	text "Barto: Azumarill,"
	line "drum it up!"
	prompt

BossTDChaosText:
	text "Chaos: Mars, burn"
	line "it all!"
	prompt

BossTDEmmyText:
	text "Emmy: Gardevoir,"
	line "shine bright!"
	prompt

BossTDDaveText:
	text "Dave: Alakazam,"
	line "see the future!"
	prompt

BossTDAccadText:
	text "Accad: Kingler,"
	line "ride the storm!"
	prompt

BossTDJeffText:
	text "Jeff: Akueria,"
	line "make a splash!"
	prompt

BossTDKyleText:
	text "Kyle: Snorlax,"
	line "wake up and win!"
	prompt

BossTDAaronText:
	text "Aaron: Ironbundle,"
	line "give them the cold"
	cont "shoulder!"
	prompt

BossJaneText:
	text "Jane: Latias!"
	line "The desert is"
	cont "ours!"
	prompt
