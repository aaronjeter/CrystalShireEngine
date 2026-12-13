; base data struct members (see data/pokemon/base_stats/*.asm)
rsreset
DEF BASE_SPECIES            rb
DEF BASE_STATS              rb NUM_STATS
rsset BASE_STATS
DEF BASE_HP                 rb
DEF BASE_ATK                rb
DEF BASE_DEF                rb
DEF BASE_SPD                rb
DEF BASE_SAT                rb
DEF BASE_SDF                rb
DEF BASE_EVS                rw
rsset BASE_EVS
DEF BASE_HP_ATK_DEF_SPD_EVS rb
DEF BASE_SAT_SDF_EVS        rb
DEF BASE_TYPES              rw
rsset BASE_TYPES
DEF BASE_TYPE_1             rb
DEF BASE_TYPE_2             rb
DEF BASE_CATCH_RATE         rb
DEF BASE_EXP                rb
DEF BASE_ITEMS              rw 2
rsset BASE_ITEMS
DEF BASE_ITEM_1             rw
DEF BASE_ITEM_2             rw
DEF BASE_GENDER             rb
DEF BASE_EGG_STEPS          rb
DEF BASE_PIC_SIZE           rb
DEF BASE_FRONTPIC           rw ; unused (beta front pic)
DEF BASE_GROWTH_RATE        rb
DEF BASE_EGG_GROUPS         rb
DEF BASE_TMHM               rb (NUM_TM_HM_TUTOR + 7) / 8
DEF BASE_DATA_SIZE EQU _RS

; gender ratio constants
DEF GENDER_F0      EQU   0 percent
DEF GENDER_F12_5   EQU  12 percent + 1
DEF GENDER_F25     EQU  25 percent
DEF GENDER_F50     EQU  50 percent
DEF GENDER_F75     EQU  75 percent
DEF GENDER_F100    EQU 100 percent - 1
DEF GENDER_UNKNOWN EQU -1

; wBaseGrowthRate values
; GrowthRates indexes (see data/growth_rates.asm)
	const_def
	const GROWTH_MEDIUM_FAST
	const GROWTH_SLIGHTLY_FAST
	const GROWTH_SLIGHTLY_SLOW
	const GROWTH_MEDIUM_SLOW
	const GROWTH_FAST
	const GROWTH_SLOW
DEF NUM_GROWTH_RATES EQU const_value

; wBaseEggGroups values
	const_def 1
	const EGG_MONSTER       ; 1
	const EGG_WATER_1       ; 2 (Amphibian)
	const EGG_BUG           ; 3
	const EGG_FLYING        ; 4
	const EGG_GROUND        ; 5 (Field)
	const EGG_FAIRY         ; 6
	const EGG_PLANT         ; 7 (Grass)
	const EGG_HUMANSHAPE    ; 8 (Human-Like)
	const EGG_WATER_3       ; 9 (Invertebrate)
	const EGG_MINERAL       ; a
	const EGG_INDETERMINATE ; b (Amorphous)
	const EGG_WATER_2       ; c (Fish)
	const EGG_DITTO         ; d
	const EGG_DRAGON        ; e
	const EGG_NONE          ; f (Undiscovered)

; party_struct members (see macros/ram.asm)
rsreset
DEF MON_SPECIES            rb
DEF MON_ITEM               rb
DEF MON_MOVES              rb NUM_MOVES
DEF MON_OT_ID              rw
DEF MON_EXP                rb 3
DEF MON_EVS                rb NUM_STATS
rsset MON_EVS
DEF MON_HP_EV              rb
DEF MON_ATK_EV             rb
DEF MON_DEF_EV             rb
DEF MON_SPD_EV             rb
DEF MON_SAT_EV             rb
DEF MON_SDF_EV             rb
DEF MON_ABILITY_SLOT       rb ; bits 0-1: ABILITY_SLOT_* (ABILITY_SLOT_MASK); bits 2-6: Hidden Power (MON_HIDDEN_POWER_MASK); bit 7: shiny (MON_SHINY_F)
DEF MON_MARKS              rb ; MON_*_F flags below
DEF MON_CAUGHTTIME         rb ; bits 0-2: the time of day caught + 1 (0: unknown); bits 3-7: the ball (CAUGHT_BALL_MASK)
DEF MON_COLOR              rb ; MONCOLOR_* (0: the species' colors) + MON_COLOR_INVERT_F; right before the DVs
DEF MON_DVS                rw
DEF MON_PP                 rb NUM_MOVES
DEF MON_HAPPINESS          rb
DEF MON_FLAGS              rb ; MON_ALPHA_F
DEF MON_CAUGHTDATA         rw
rsset MON_CAUGHTDATA
DEF MON_CAUGHTLEVEL        rb ; also the OT's gender (CAUGHT_GENDER_MASK)
DEF MON_CAUGHTLOCATION     rb
DEF MON_CAUGHTGENDER       EQU MON_CAUGHTLEVEL
DEF MON_LEVEL              rb
DEF BOXMON_STRUCT_LENGTH EQU _RS
DEF MON_STATUS             rb
DEF MON_CHARM              rb ; party only: the charm it wears (CHARM_*; 0: none). Not stored in boxes
DEF MON_HP                 rw
DEF MON_MAXHP              rw
DEF MON_STATS              rw NUM_BATTLE_STATS
rsset MON_STATS
DEF MON_ATK                rw
DEF MON_DEF                rw
DEF MON_SPD                rw
DEF MON_SAT                rw
DEF MON_SDF                rw
DEF PARTYMON_STRUCT_LENGTH EQU _RS

; savemon_struct members (see macros/wram.asm)
rsreset
DEF SAVEMON_SPECIES_LOW        rb
DEF SAVEMON_ITEM_LOW           rb
DEF SAVEMON_MOVES_LOW          rb NUM_MOVES
DEF SAVEMON_ID                 rw
DEF SAVEMON_EXP                rb 3
rsset SAVEMON_EXP
DEF SAVEMON_IS_EGG             rb ; EGG is stored in the most significant EXP bit.
                               rb_skip
                               rb_skip
DEF SAVEMON_EVS                rb NUM_STATS
rsset SAVEMON_EVS
DEF SAVEMON_HP_EV              rb
DEF SAVEMON_ATK_EV             rb
DEF SAVEMON_DEF_EV             rb
DEF SAVEMON_SPD_EV             rb
DEF SAVEMON_SAT_EV             rb
DEF SAVEMON_SDF_EV             rb
DEF SAVEMON_ABILITY_SLOT       rb ; same as MON_ABILITY_SLOT
DEF SAVEMON_MARKS              rb ; same as MON_MARKS
DEF SAVEMON_CAUGHTTIME         rb ; same as MON_CAUGHTTIME
DEF SAVEMON_COLOR              rb ; same as MON_COLOR
DEF SAVEMON_DVS                rw
; savemon_struct is identical to party_struct before this point
DEF SAVEMON_MOVES_HIGH         rb NUM_MOVES
rsset SAVEMON_MOVES_HIGH
DEF SAVEMON_PP_UPS             rb NUM_MOVES
; savemon_struct is shifted from party_struct beyond this point
DEF SAVEMON_HAPPINESS          rb
DEF SAVEMON_FLAGS              rb ; same as MON_FLAGS
DEF SAVEMON_CAUGHTDATA         rw
rsset SAVEMON_CAUGHTDATA
DEF SAVEMON_CAUGHTLEVEL        rb
DEF SAVEMON_CAUGHTLOCATION     rb
DEF SAVEMON_CAUGHTGENDER       EQU SAVEMON_CAUGHTLEVEL
DEF SAVEMON_LEVEL              rb
; savemon_struct is different from party_struct beyond this point
DEF SAVEMON_SPECIES_HIGH       rb
DEF SAVEMON_ITEM_HIGH          rb
DEF SAVEMON_NICKNAME           rb MON_NAME_LENGTH - 1
DEF SAVEMON_OT                 rb PLAYER_NAME_LENGTH - 1
DEF SAVEMON_STRUCT_LENGTH EQU _RS

DEF NICKNAMED_MON_STRUCT_LENGTH EQU PARTYMON_STRUCT_LENGTH + MON_NAME_LENGTH
DEF REDMON_STRUCT_LENGTH EQU 44

; MON_FLAGS bits
DEF MON_ALPHA_F EQU 0 ; caught as an alpha (engine/events/alphas.asm)

; MON_MARKS bits
DEF MON_FAVORITE_F EQU 0 ; follows the player (one party Pokémon at most; cleared when boxed)
DEF MON_GENDER_SET_F EQU 1 ; the gender is stored here (else GetGender uses the DVs)
DEF MON_FEMALE_F     EQU 2 ; the stored gender is female
DEF MON_GENDER_MASK  EQU (1 << MON_GENDER_SET_F) | (1 << MON_FEMALE_F)
DEF MON_NATURE_MASK  EQU %11111000 ; the nature (engine/pokemon/natures.asm)
DEF MON_NATURE_SHIFT EQU 3
DEF NUM_NATURE_STATS EQU 5 ; Attack, Defense, Speed, Sp. Atk, Sp. Def
DEF NUM_NATURES      EQU NUM_NATURE_STATS * NUM_NATURE_STATS ; raised stat * NUM_NATURE_STATS + lowered stat

; savemon Exp masks
DEF IS_EGG_MASK EQU %10000000
DEF EXP_MASK    EQU %01111111

DEF IS_EGG_F EQU 7

; savemon Move High Mask
DEF MOVES_HIGH_MASK EQU %00111111
; SAVEMON_SPECIES_HIGH's top bits mark how a Pokémon was stored (DecodeBufferMon
; brings an older one up to date when it's read):
; bit 7: since MON_FLAGS replaced the Pokérus byte (without it: MON_FLAGS = 0)
; bit 6: since shininess is MON_SHINY_F (without it: shiny if its spd/spc DV byte is SHINY_SPDSPC_DV)
DEF SAVEMON_FORMAT_F EQU 7
DEF SAVEMON_SHINY_FORMAT_F EQU 6
DEF SAVEMON_FORMAT_MASK EQU 1 << SAVEMON_FORMAT_F | 1 << SAVEMON_SHINY_FORMAT_F
; wMonFlagsFormat: the same steps for the saved party-side Pokémon (UpgradeMonFlags)
DEF MON_FLAGS_FORMAT EQU 2

; caught data

; MON_CAUGHTLEVEL: the level caught (0: a gift, an event or no data) and the
; OT's gender; MON_CAUGHTLOCATION: the landmark; MON_CAUGHTTIME: the time of day + 1
DEF CAUGHT_LEVEL_MASK  EQU %01111111
DEF CAUGHT_GENDER_MASK EQU %10000000
; MON_CAUGHTTIME: the time of day + 1 and the ball: its number among the ball
; items (from FIRST_BALL_ITEM) + 1; 0 (none stored) shows as CAUGHT_BALL_DEFAULT
DEF CAUGHT_TIME_MASK   EQU %00000111
DEF CAUGHT_BALL_MASK   EQU %11111000
DEF CAUGHT_BALL_SHIFT  EQU 3
DEF CAUGHT_BALL_DEFAULT EQU (LOW(POKE_BALL) + 1) << CAUGHT_BALL_SHIFT
DEF CAUGHT_BALL_PARK    EQU (LOW(PARK_BALL) + 1) << CAUGHT_BALL_SHIFT
	assert LOW(FIRST_BALL_ITEM) == 0 && NUM_BALL_ITEM_POCKET < 1 << (8 - CAUGHT_BALL_SHIFT)
; MON_CAUGHTTIME relative to MON_CAUGHTLEVEL (the same in both structs)
DEF CAUGHT_TIME_OFFSET EQU MON_CAUGHTTIME - MON_CAUGHTLEVEL
	assert SAVEMON_CAUGHTTIME - SAVEMON_CAUGHTLEVEL == CAUGHT_TIME_OFFSET

DEF CAUGHT_BY_UNKNOWN EQU 0
DEF CAUGHT_BY_GIRL    EQU 1
DEF CAUGHT_BY_BOY     EQU 2

DEF CAUGHT_EGG_LEVEL EQU 1

DEF MON_CRY_LENGTH EQU 6

; maximum number of party pokemon
DEF PARTY_LENGTH EQU 6

; boxes
DEF MONS_PER_BOX EQU 20

DEF MONDB_ENTRIES   EQU 160
DEF MIN_MONDB_SLACK EQU 10
DEF NUM_BOXES       EQU (MONDB_ENTRIES * 2 - MIN_MONDB_SLACK) / MONS_PER_BOX ; 15

; hall of fame
; hof_mon: species, id, dvs, level, nicknames
DEF HOF_MON_LENGTH EQU 2 + 2 + 2 + 1 + (MON_NAME_LENGTH - 1)
; hall_of_fame: win count, party, terminator
DEF HOF_LENGTH EQU 1 + HOF_MON_LENGTH * PARTY_LENGTH + 2
DEF NUM_HOF_TEAMS EQU 20

; evolution types (used in data/pokemon/evos_attacks.asm)
	const_def 1
	const EVOLVE_LEVEL
	const EVOLVE_ITEM
	const EVOLVE_TRADE
	const EVOLVE_HAPPINESS
	const EVOLVE_STAT

; in place of a level-up move list: the list is another species' (see learnset_of)
DEF LEARNSET_LINK EQU $ff

; EVOLVE_HAPPINESS triggers
	const_def 1
	const TR_ANYTIME
	const TR_MORNDAY
	const TR_EVENITE

; EVOLVE_STAT triggers
	const_def 1
	const ATK_GT_DEF
	const ATK_LT_DEF
	const ATK_EQ_DEF

; wild data

DEF NUM_GRASSMON EQU 7 ; data/wild/*_grass.asm table size
DEF NUM_WATERMON EQU 3 ; data/wild/*_water.asm table size

DEF GRASS_WILDDATA_LENGTH EQU 2 + (1 + NUM_GRASSMON * 3) * 3
DEF WATER_WILDDATA_LENGTH EQU 2 + (1 + NUM_WATERMON * 3) * 1
DEF FISHGROUP_DATA_LENGTH EQU 1 + 2 * 3

DEF NUM_ROAMMON_MAPS EQU 16 ; RoamMaps table size (see game/data/wild/roammon_maps.asm)

; treemon sets
; TreeMons indexes (see game/data/wild/treemons.asm)
	const_def
	const TREEMON_SET_CITY
	const TREEMON_SET_CANYON
	const TREEMON_SET_TOWN
	const TREEMON_SET_ROUTE
	const TREEMON_SET_KANTO
	const TREEMON_SET_LAKE
	const TREEMON_SET_FOREST
	const TREEMON_SET_ROCK
	const TREEMON_SET_ROCK_CAVE
	const TREEMON_SET_ROCK_KANTO
	const TREEMON_SET_ROCK_HOENN
	const TREEMON_SET_SNOW
DEF NUM_TREEMON_SETS EQU const_value

; treemon scores
	const_def
	const TREEMON_SCORE_BAD  ; 0
	const TREEMON_SCORE_GOOD ; 1
	const TREEMON_SCORE_RARE ; 2

; ChangeHappiness arguments (see data/events/happiness_changes.asm)
	const_def 1
	const HAPPINESS_GAINLEVEL         ; 01
	const HAPPINESS_USEDITEM          ; 02
	const HAPPINESS_USEDXITEM         ; 03
	const HAPPINESS_GYMBATTLE         ; 04
	const HAPPINESS_LEARNMOVE         ; 05
	const HAPPINESS_FAINTED           ; 06
	const HAPPINESS_POISONFAINT       ; 07
	const HAPPINESS_BEATENBYSTRONGFOE ; 08
	const HAPPINESS_OLDERCUT1         ; 09
	const HAPPINESS_OLDERCUT2         ; 0a
	const HAPPINESS_OLDERCUT3         ; 0b
	const HAPPINESS_YOUNGCUT1         ; 0c
	const HAPPINESS_YOUNGCUT2         ; 0d
	const HAPPINESS_YOUNGCUT3         ; 0e
	const HAPPINESS_BITTERPOWDER      ; 0f
	const HAPPINESS_ENERGYROOT        ; 10
	const HAPPINESS_REVIVALHERB       ; 11
	const HAPPINESS_GROOMING          ; 12
	const HAPPINESS_GAINLEVELATHOME   ; 13
DEF NUM_HAPPINESS_CHANGES EQU const_value - 1

; significant happiness values
DEF BASE_HAPPINESS        EQU 70
DEF FRIEND_BALL_HAPPINESS EQU 200
DEF HAPPINESS_TO_EVOLVE   EQU 220
DEF HAPPINESS_THRESHOLD_1 EQU 100
DEF HAPPINESS_THRESHOLD_2 EQU 200

; PP
DEF PP_UP_MASK EQU %11000000
DEF PP_UP_ONE  EQU %01000000
DEF PP_MASK    EQU %00111111

; significant EV values
DEF MAX_EV EQU 252
DEF MAX_TOTAL_EV EQU 510
DEF VITAMIN_EV_CAP EQU 200 ; vitamins raise an EV up to this

; A Pokémon is shiny if MON_SHINY_F is set in its MON_ABILITY_SLOT byte.
DEF MON_SHINY_F EQU 7
; a rolled spd/spc DV byte of this value makes a wild Pokémon or an overworld spawn shiny
; (it then gets a new byte); Pokémon from older saves were shiny by this DV byte
DEF SHINY_SPDSPC_DV EQU $ff
; Hall of Fame records (hof_mon): the species index's high byte
DEF HOF_SHINY_KNOWN_F EQU 7 ; set: HOF_SHINY_F holds the shininess (else: by the DVs, as before)
DEF HOF_SHINY_F EQU 6
DEF HOF_SPECIES_HIGH_MASK EQU %00111111
DEF SHINY_CHARM_REROLLS EQU 3 ; extra tries at a shiny Speed/Special DV byte with the Shiny Charm (x4 odds)
DEF HP_SPDSPC_DV EQU $fe ; trainer parties: a spd/spc DV byte marking a dvs HP_<TYPE> preset (SetTrainerMonHiddenPower)

; Hidden Power's type is stored with the Pokémon: bits 2-6 of MON_ABILITY_SLOT
; hold its type number (HP_TYPE_*) + 1. 0 (none stored) is DEFAULT_HIDDEN_POWER.
; See engine/pokemon/mon_colors.asm.
DEF MON_HIDDEN_POWER_MASK EQU %01111100
	const_def
	const HP_TYPE_FIGHTING
	const HP_TYPE_FLYING
	const HP_TYPE_POISON
	const HP_TYPE_GROUND
	const HP_TYPE_ROCK
	const HP_TYPE_BUG
	const HP_TYPE_GHOST
	const HP_TYPE_STEEL
	const HP_TYPE_FIRE
	const HP_TYPE_WATER
	const HP_TYPE_GRASS
	const HP_TYPE_ELECTRIC
	const HP_TYPE_PSYCHIC
	const HP_TYPE_ICE
	const HP_TYPE_DRAGON
	const HP_TYPE_DARK
	const HP_TYPE_FAIRY
DEF NUM_HIDDEN_POWER_TYPES EQU const_value
DEF DEFAULT_HIDDEN_POWER EQU HP_TYPE_DARK
DEF HP_TYPE_COLOR_F EQU 7 ; trainer parties: with the type number, also give the type's colors

; MON_COLOR values (data/pokemon/mon_colors.asm): 0 keeps the species' colors
	const_def 1
	const MONCOLOR_FIGHTING ; the Hidden Power types, in their order
	const MONCOLOR_FLYING
	const MONCOLOR_POISON
	const MONCOLOR_GROUND
	const MONCOLOR_ROCK
	const MONCOLOR_BUG
	const MONCOLOR_GHOST
	const MONCOLOR_STEEL
	const MONCOLOR_FIRE
	const MONCOLOR_WATER
	const MONCOLOR_GRASS
	const MONCOLOR_ELECTRIC
	const MONCOLOR_PSYCHIC
	const MONCOLOR_ICE
	const MONCOLOR_DRAGON
	const MONCOLOR_DARK
	const MONCOLOR_FAIRY
DEF MONCOLOR_FIRST_BLESSING EQU const_value
	const MONCOLOR_RAYQUAZA ; the shrines' legendary "blessings"
	const MONCOLOR_KYOGRE
	const MONCOLOR_GROUDON
	const MONCOLOR_JIRACHI
	const MONCOLOR_HO_OH
	const MONCOLOR_LUGIA
	const MONCOLOR_CELEBI
	const MONCOLOR_MEWTWO
	const MONCOLOR_MEW
DEF NUM_BLESSINGS EQU const_value - MONCOLOR_FIRST_BLESSING
	const MONCOLOR_ALPHA ; alphas (engine/events/alphas.asm)
DEF NUM_MONCOLORS EQU const_value - 1

; MON_COLOR bits
DEF MON_COLOR_MASK     EQU %01111111 ; MONCOLOR_*
DEF MON_COLOR_INVERT_F EQU 7         ; its light and dark colors change places
	assert NUM_MONCOLORS <= MON_COLOR_MASK
	assert MONCOLOR_FAIRY == NUM_HIDDEN_POWER_TYPES
; a wild shiny gets a random blessing with a 1 in WILD_BLESSING_ODDS chance
DEF WILD_BLESSING_ODDS EQU 32

; wild build quality tiers (engine/pokemon/wild_quality.asm, game/data/wild/build_quality_maps.asm)
	const_def
	const WILDQUALITY_NONE     ; 0: as in the original game
	const WILDQUALITY_SEASONED ; 1: caves and forests unless listed
	const WILDQUALITY_VETERAN  ; 2
	const WILDQUALITY_ELITE    ; 3: alphas too
DEF NUM_WILDQUALITY_TIERS EQU const_value

; alphas (engine/events/alphas.asm)
DEF ALPHA_SPAWN_ODDS EQU 64 ; 1 in this many spawns with a sprite slot of their own
DEF ALPHA_LEVEL_BONUS EQU 2 ; at least this many above the spawn's level (AlphaSpawnLevel)
DEF ALPHA_CAP_GAP EQU 3 ; a random alpha's level: this many under the level cap
; wWildAlpha bits
DEF WILD_ALPHA_F EQU 0 ; placing an alpha spawn, or battling one
DEF WILD_ALPHA_BEATEN_F EQU 1 ; the alpha fainted (not caught): Exp x1.5 and a drop
DEF WILD_ALPHA_CAUGHT_F EQU 2 ; the alpha was caught
; alpha spots (game/data/wild/alpha_spots.asm)
DEF MAX_ALPHA_SPOTS EQU 4 ; on the map at once
DEF ALPHA_SPOT_MIN_DISTANCE EQU 2 ; steps from the player on arrival (else it's skipped)
DEF ALPHA_RANDOM EQU 0 ; alpha_spot species: from the map's spawn table
DEF ALPHA_PLUS EQU $80 ; alpha_spot level ALPHA_PLUS + n: the map's spawn level + n (not past the level cap)
DEF ALPHA_NO_FLAG EQU -1 ; alpha_spot condition or gone flag: none
	const_def
	const ALPHA_IF_SET   ; the condition flag must be set
	const ALPHA_IF_CLEAR ; the condition flag must not be set
; alpha_spot entries
rsreset
DEF ALPHA_SPOT_GROUP     rb
DEF ALPHA_SPOT_MAP       rb
DEF ALPHA_SPOT_X         rb ; map object coordinates (+ 4)
DEF ALPHA_SPOT_Y         rb
DEF ALPHA_SPOT_SPECIES   rw ; index, or ALPHA_RANDOM
DEF ALPHA_SPOT_LEVEL     rb ; or 0: the map's spawn level + ALPHA_LEVEL_BONUS; or ALPHA_PLUS + n
DEF ALPHA_SPOT_CHANCE    rb ; percent, rolled on each arrival
DEF ALPHA_SPOT_FLAG      rw ; or ALPHA_NO_FLAG
DEF ALPHA_SPOT_RULE      rb ; ALPHA_IF_SET or ALPHA_IF_CLEAR
DEF ALPHA_SPOT_GONE_FLAG rw ; set when it's beaten or caught; or ALPHA_NO_FLAG
DEF ALPHA_SPOT_LENGTH EQU _RS
; a wild spawn sprite slot's species index: bit 15 shiny, bit 14 alpha
DEF SPAWN_SLOT_ALPHA_F EQU 6 ; in the high byte
; any other wild Pokemon gets a random type's colors (and its Hidden Power DVs)
; with a 1 in WILD_TYPE_COLORS_ODDS chance
DEF WILD_TYPE_COLORS_ODDS EQU 100
DEF WILD_TYPE_COLORS_CHANCE EQU 65536 / WILD_TYPE_COLORS_ODDS

; wild double battles: a wild foe's own data, in fields its OT party struct doesn't use
DEF MON_WILD_RULE   EQU MON_OT_ID     ; its wNuzlockeEncounter
DEF MON_WILD_EXEMPT EQU MON_OT_ID + 1 ; nonzero: always catchable (forced, shiny, legendary)
DEF MON_WILD_JOINED EQU MON_EXP       ; nonzero: caught into the party (it can't battle yet)
