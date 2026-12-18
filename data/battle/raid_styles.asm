; Raids for any species: the six styles (their auras and phases, BOSS_BRUTE_1 to
; BOSS_TRICKSTER_3 in BossRecords), the species with moves of their own (RaidSpecies), and the
; weather or terrain of each type.

RaidRankLevels::
; a raid's level over wWildLevel, by rank
	db 2, 5, 8
	assert @ - RaidRankLevels == NUM_RAID_RANKS

; ---------------------------------------------------------------- Brute: hits harder and harder

BruteAura:
	boss_text BruteText
	boss_moves BOSS_OWN_MOVES
	boss_end
Brute1Phases:
	dw .bar1
.bar1
	boss_stat BOSS_OWN_ATTACK, 1
	boss_guard 80
	boss_end
Brute2Phases:
	dw .bar1, .bar2
.bar1
	boss_move BOSS_OWN_BREAK_MOVE
	boss_end
.bar2
	boss_actions 2
	boss_stat BOSS_OWN_ATTACK, 1
	boss_guard 80
	boss_end
Brute3Phases:
	dw .bar1, .bar2, .bar3
.bar1
	boss_move BOSS_OWN_BREAK_MOVE
	boss_end
.bar2
	boss_actions 2
	boss_stat BOSS_OWN_ATTACK, 1
	boss_end
.bar3
	boss_stat BOSS_OWN_ATTACK, 2
	boss_guard 80
	boss_move BOSS_OWN_BREAK_MOVE
	boss_end

; ---------------------------------------------------------------- Wall: guards itself, then lets go

WallAura:
	boss_text WallText
	boss_moves BOSS_OWN_MOVES
	boss_guard 75
	boss_end
Wall1Phases:
	dw .bar1
.bar1
	boss_stat BOSS_OWN_ATTACK, 1
	boss_guard 100
	boss_end
Wall2Phases:
	dw .bar1, .bar2
.bar1
	boss_guard 60
	boss_move BOSS_OWN_BREAK_MOVE
	boss_end
.bar2
	boss_guard 100
	boss_actions 2
	boss_end
Wall3Phases:
	dw .bar1, .bar2, .bar3
.bar1
	boss_stat BOSS_WEAKER_DEFENSE, 1
	boss_guard 60
	boss_end
.bar2
	boss_stat BOSS_WEAKER_DEFENSE, 1
	boss_move BOSS_OWN_BREAK_MOVE
	boss_end
.bar3
	boss_stat BOSS_OWN_ATTACK, 1
	boss_guard 100
	boss_actions 2
	boss_end

; ---------------------------------------------------------------- Speedster: more and more actions

SpeedsterAura:
	boss_text SpeedsterText
	boss_moves BOSS_OWN_MOVES
	boss_stat SPEED, 1
	boss_end
Speedster1Phases:
	dw .bar1
.bar1
	boss_stat SPEED, 1
	boss_stat BOSS_OWN_ATTACK, 1
	boss_guard 125
	boss_end
Speedster2Phases:
	dw .bar1, .bar2
.bar1
	boss_actions 2
	boss_stat SPEED, 1
	boss_move BOSS_OWN_BREAK_MOVE
	boss_end
.bar2
	boss_stat SPEED, 1
	boss_stat BOSS_OWN_ATTACK, 1
	boss_guard 125
	boss_end
Speedster3Phases:
	dw .bar1, .bar2, .bar3
.bar1
	boss_actions 2
	boss_stat SPEED, 1
	boss_end
.bar2
	boss_stat SPEED, 1
	boss_move BOSS_OWN_BREAK_MOVE
	boss_end
.bar3
	boss_actions 3
	boss_stat SPEED, 1
	boss_guard 125
	boss_end

; ---------------------------------------------------------------- Elementalist: its types' weather or terrain

ElementalistAura:
	boss_text ElementalistText
	boss_moves BOSS_OWN_MOVES
	boss_weather BOSS_TYPE_FIELD, 255
	boss_end
Elementalist1Phases:
	dw .bar1
.bar1
	boss_weather BOSS_TYPE_FIELD, 255
	boss_stat BOSS_OWN_ATTACK, 1
	boss_end
Elementalist2Phases:
	dw .bar1, .bar2
.bar1
	boss_weather BOSS_TYPE_FIELD, 255
	boss_move BOSS_OWN_BREAK_MOVE
	boss_end
.bar2
	boss_weather BOSS_TYPE_FIELD, 255
	boss_actions 2
	boss_stat BOSS_OWN_ATTACK, 1
	boss_end
Elementalist3Phases:
	dw .bar1, .bar2, .bar3
.bar1
	boss_weather BOSS_TYPE_FIELD, 255
	boss_move BOSS_OWN_BREAK_MOVE
	boss_end
.bar2
	boss_weather BOSS_TYPE_FIELD, 255
	boss_actions 2
	boss_stat BOSS_WEAKER_DEFENSE, 1
	boss_end
.bar3
	boss_weather BOSS_TYPE_FIELD, 255
	boss_stat BOSS_OWN_ATTACK, 1
	boss_stat BOSS_WEAKER_DEFENSE, 1
	boss_move BOSS_OWN_BREAK_MOVE
	boss_end

; ---------------------------------------------------------------- Pack leader: calls its partner, then fights on alone

PackLeaderAura:
	boss_text PackLeaderText
	boss_moves BOSS_OWN_MOVES
	boss_call BOSS_OWN_PARTNER
	boss_end
PackLeader1Phases:
	dw .bar1
.bar1
	boss_stat BOSS_OWN_ATTACK, 1
	boss_guard 80
	boss_end
PackLeader2Phases:
	dw .bar1, .bar2
.bar1
	boss_guard 75
	boss_call BOSS_OWN_PARTNER
	boss_end
.bar2
	boss_guard 100
	boss_actions 2
	boss_move BOSS_OWN_BREAK_MOVE
	boss_end
PackLeader3Phases:
	dw .bar1, .bar2, .bar3
.bar1
	boss_guard 75
	boss_call BOSS_OWN_PARTNER
	boss_end
.bar2
	boss_call BOSS_OWN_PARTNER
	boss_move BOSS_OWN_BREAK_MOVE
	boss_end
.bar3
	boss_guard 100
	boss_actions 2
	boss_stat BOSS_OWN_ATTACK, 1
	boss_end

; ---------------------------------------------------------------- Trickster: status moves when a bar breaks

TricksterAura:
	boss_text TricksterText
	boss_moves BOSS_OWN_MOVES
	boss_end
Trickster1Phases:
	dw .bar1
.bar1
	boss_move BOSS_OWN_TRICK_1
	boss_end
Trickster2Phases:
	dw .bar1, .bar2
.bar1
	boss_move BOSS_OWN_TRICK_1
	boss_end
.bar2
	boss_actions 2
	boss_move BOSS_OWN_TRICK_2
	boss_end
Trickster3Phases:
	dw .bar1, .bar2, .bar3
.bar1
	boss_move BOSS_OWN_TRICK_1
	boss_end
.bar2
	boss_actions 2
	boss_move BOSS_OWN_TRICK_2
	boss_end
.bar3
	boss_stat BOSS_OWN_ATTACK, 1
	boss_stat BOSS_WEAKER_DEFENSE, 1
	boss_move BOSS_OWN_BREAK_MOVE
	boss_end

BruteText:
	text "It's itching"
	line "for a fight!"
	prompt

WallText:
	text "It's guarding"
	line "itself fiercely!"
	prompt

SpeedsterText:
	text "It's darting about"
	line "restlessly!"
	prompt

ElementalistText:
	text "The air around it"
	line "is changing!"
	prompt

PackLeaderText:
	text "It's keeping its"
	line "companions close!"
	prompt

TricksterText:
	text "It's plotting"
	line "something!"
	prompt

RaidTypeFields:
; type, its WEATHER_*, or its TERRAIN_* with RAID_FIELD_TERRAIN_F set (the other types have none)
	db FIRE,         WEATHER_SUN
	db WATER,        WEATHER_RAIN
	db ICE,          WEATHER_SNOW
	db ROCK,         WEATHER_SANDSTORM
	db GROUND,       WEATHER_SANDSTORM
	db STEEL,        WEATHER_SANDSTORM
	db ELECTRIC,     1 << RAID_FIELD_TERRAIN_F | TERRAIN_ELECTRIC
	db GRASS,        1 << RAID_FIELD_TERRAIN_F | TERRAIN_GRASSY
	db PSYCHIC_TYPE, 1 << RAID_FIELD_TERRAIN_F | TERRAIN_PSYCHIC
	db FAIRY,        1 << RAID_FIELD_TERRAIN_F | TERRAIN_MISTY
	db -1

MACRO raid_species
; species, RAID_* styles, partner (0 if it can't be a Pack leader), four moves, its break
; attack[, two status moves (a Trickster's)]
	dw \1
	db \2
	dw \3
	dw \4, \5, \6, \7
	dw \8
	if (\2) & RAID_TRICKSTER
		assert _NARG == 10, "a Trickster needs two status moves"
		dw \9, \<10>
	else
		assert _NARG == 8, "only a Trickster has status moves"
		dw 0, 0
	endc
	if (\2) & RAID_PACK_LEADER
		assert \3 != 0, "a Pack leader needs a partner"
	endc
ENDM

RaidSpecies::
; The raid Pokémon with moves of their own. Others keep the moves they're built with.
	table_width RAIDMON_LENGTH
	raid_species MACHAMP,    RAID_BRUTE | RAID_PACK_LEADER, HITMONCHAN, CROSS_CHOP, KNOCK_OFF, ROCK_SLIDE, THUNDERPUNCH, DYNAMICPUNCH
	raid_species TYRANITAR,  RAID_BRUTE | RAID_WALL | RAID_ELEMENTALIST, 0, CRUNCH, ROCK_SLIDE, EARTHQUAKE, FIRE_PUNCH, STONE_EDGE
	raid_species URSARING,   RAID_BRUTE | RAID_WALL, 0, BODY_SLAM, CRUNCH, PLAY_ROUGH, EARTHQUAKE, DYNAMICPUNCH
	raid_species SALAMENCE,  RAID_BRUTE | RAID_SPEEDSTER, 0, DRAGON_CLAW, AERIAL_ACE, CRUNCH, HEAT_WAVE, HURRICANE
	raid_species GYARADOS,   RAID_BRUTE | RAID_ELEMENTALIST, 0, WATERFALL, CRUNCH, ICE_FANG, DRAGON_CLAW, EARTHQUAKE
	raid_species RHYPERIOR,  RAID_BRUTE | RAID_WALL, 0, ROCK_SLIDE, DRAGON_CLAW, EARTHQUAKE, POISON_JAB, MEGAHORN
	raid_species STEELIX,    RAID_WALL | RAID_ELEMENTALIST, 0, IRON_TAIL, EARTHQUAKE, ROCK_SLIDE, BODY_PRESS, FISSURE
	raid_species SNORLAX,    RAID_WALL | RAID_BRUTE, 0, BODY_SLAM, CRUNCH, EARTHQUAKE, ICE_PUNCH, DYNAMICPUNCH
	raid_species UMBREON,    RAID_WALL | RAID_TRICKSTER, 0, DARK_PULSE, MOONBLAST, PSYCHIC_M, SHADOW_BALL, FAERIEGLEAM, TOXIC, CONFUSE_RAY
	raid_species AGGRON,     RAID_WALL | RAID_BRUTE, 0, IRON_TAIL, ROCK_SLIDE, EARTHQUAKE, BODY_PRESS, STONE_EDGE
	raid_species MILOTIC,    RAID_WALL | RAID_ELEMENTALIST, 0, SURF, ICE_BEAM, DRAGONBREATH, FAERIEGLEAM, HYDRO_PUMP
	raid_species DUSCLOPS,   RAID_WALL | RAID_TRICKSTER, 0, SHADOW_PUNCH, BRICK_BREAK, ICE_PUNCH, EARTHQUAKE, SHADOW_FORCE, WILLOWISP, CONFUSE_RAY
	raid_species CROBAT,     RAID_SPEEDSTER | RAID_PACK_LEADER | RAID_TRICKSTER, GOLBAT, WING_ATTACK, SLUDGE_BOMB, CRUNCH, ZEN_HEADBUTT, SKY_ATTACK, TOXIC, CONFUSE_RAY
	raid_species ELECTRODE,  RAID_SPEEDSTER | RAID_ELEMENTALIST | RAID_TRICKSTER, 0, THUNDERBOLT, FAERIEGLEAM, POWER_GEM, FLASHCANNON, THUNDER, THUNDER_WAVE, SCREECH
	raid_species WEAVILE,    RAID_SPEEDSTER | RAID_BRUTE, 0, ICICLE_CRASH, NIGHT_SLASH, POISON_JAB, PSYCHO_CUT, DYNAMICPUNCH
	raid_species SCEPTILE,   RAID_SPEEDSTER | RAID_ELEMENTALIST, 0, LEAF_BLADE, DRAGON_CLAW, NIGHT_SLASH, ROCK_SLIDE, FRENZY_PLANT
	raid_species AERODACTYL, RAID_SPEEDSTER | RAID_BRUTE, 0, ROCK_SLIDE, DRILL_PECK, CRUNCH, FIRE_FANG, STONE_EDGE
	raid_species JOLTEON,    RAID_SPEEDSTER | RAID_ELEMENTALIST, 0, THUNDERBOLT, SHADOW_BALL, FAERIEGLEAM, TRI_ATTACK, THUNDER
	raid_species ARCANINE,   RAID_ELEMENTALIST | RAID_BRUTE | RAID_SPEEDSTER, 0, FLAME_WHEEL, CRUNCH, EXTREMESPEED, PLAY_ROUGH, SACRED_FIRE
	raid_species LAPRAS,     RAID_ELEMENTALIST | RAID_WALL, 0, SURF, FREEZE_DRY, PSYCHIC_M, THUNDERBOLT, HYDRO_PUMP
	raid_species AMPHAROS,   RAID_ELEMENTALIST | RAID_WALL, 0, THUNDERBOLT, POWER_GEM, DRAGONBREATH, AURA_SPHERE, THUNDER
	raid_species TORKOAL,    RAID_ELEMENTALIST | RAID_WALL, 0, FLAMETHROWER, EARTHQUAKE, ROCK_SLIDE, BODY_PRESS, FIRE_BLAST
	raid_species GARDEVOIR,  RAID_ELEMENTALIST | RAID_TRICKSTER, 0, PSYCHIC_M, MOONBLAST, SHADOW_BALL, THUNDERBOLT, LUSTER_PURGE, HYPNOSIS, WILLOWISP
	raid_species VENUSAUR,   RAID_ELEMENTALIST | RAID_WALL | RAID_TRICKSTER, 0, LEAF_BLADE, SLUDGE_BOMB, EARTHQUAKE, KNOCK_OFF, FRENZY_PLANT, SLEEP_POWDER, TOXIC_SPIKES
	raid_species MIGHTYENA,  RAID_PACK_LEADER | RAID_SPEEDSTER, HOUNDOOM, CRUNCH, PLAY_ROUGH, FIRE_FANG, EXTREMESPEED, IRON_TAIL
	raid_species BEEDRILL,   RAID_PACK_LEADER | RAID_SPEEDSTER, BEEDRILL, POISON_JAB, NIGHT_SLASH, AERIAL_ACE, BRICK_BREAK, MEGAHORN
	raid_species NIDOKING,   RAID_PACK_LEADER | RAID_BRUTE, NIDOQUEEN, POISON_JAB, EARTHQUAKE, ROCK_SLIDE, ICE_PUNCH, MEGAHORN
	raid_species KANGASKHAN, RAID_PACK_LEADER | RAID_BRUTE, KANGASKHAN, BODY_SLAM, CRUNCH, ICE_PUNCH, BRICK_BREAK, DYNAMICPUNCH
	raid_species HONCHKROW,  RAID_PACK_LEADER | RAID_TRICKSTER, MURKROW, DRILL_PECK, NIGHT_SLASH, STEEL_WING, SHADOW_BALL, SKY_ATTACK, GLARE, TOXIC
	raid_species HOUNDOOM,   RAID_PACK_LEADER | RAID_SPEEDSTER | RAID_ELEMENTALIST, MIGHTYENA, FLAMETHROWER, DARK_PULSE, SLUDGE_BOMB, SHADOW_BALL, FIRE_BLAST
	raid_species GENGAR,     RAID_TRICKSTER | RAID_SPEEDSTER, 0, SHADOW_BALL, SLUDGE_WAVE, THUNDERBOLT, DARK_PULSE, HYPER_BEAM, HYPNOSIS, WILLOWISP
	raid_species ALAKAZAM,   RAID_TRICKSTER | RAID_SPEEDSTER | RAID_BRUTE, 0, PSYCHIC_M, SHADOW_BALL, AURA_SPHERE, MOONBLAST, FUTURE_SIGHT, HYPNOSIS, TOXIC
	raid_species SLOWKING,   RAID_TRICKSTER | RAID_WALL | RAID_ELEMENTALIST, 0, SURF, PSYCHIC_M, ICE_BEAM, SHADOW_BALL, HYDRO_PUMP, YAWN, TOXIC
	raid_species SABLEYE,    RAID_TRICKSTER | RAID_WALL, 0, SHADOW_CLAW, KNOCK_OFF, ZEN_HEADBUTT, BRICK_BREAK, SHADOW_FORCE, WILLOWISP, CONFUSE_RAY
	raid_species WEEZING,    RAID_TRICKSTER | RAID_WALL, 0, SLUDGE_WAVE, FLAMETHROWER, THUNDERBOLT, DARK_PULSE, FIRE_BLAST, TOXIC_SPIKES, WILLOWISP
	raid_species EXEGGUTOR,  RAID_TRICKSTER | RAID_ELEMENTALIST, 0, PSYCHIC_M, MAGICAL_LEAF, SLUDGE_BOMB, ANCIENTPOWER, EGG_BOMB, SLEEP_POWDER, STUN_SPORE
DEF NUM_RAID_SPECIES EQU (@ - RaidSpecies) / RAIDMON_LENGTH
	assert NUM_RAID_SPECIES < 255
