; move ids
; indexes for:
; - Moves (see data/moves/moves.asm)
; - MoveNames (see data/moves/names.asm)
; - MoveDescriptions (see data/moves/descriptions.asm)
; - BattleAnimations (see data/moves/animations.asm)
	const_def
	const NO_MOVE      ; 00
	const POUND        ; 01
	const KARATE_CHOP  ; 02
	const DOUBLESLAP   ; 03
	const COMET_PUNCH  ; 04
	const MEGA_PUNCH   ; 05
	const PAY_DAY      ; 06
	const FIRE_PUNCH   ; 07
	const ICE_PUNCH    ; 08
	const THUNDERPUNCH ; 09
	const SCRATCH      ; 0a
	const VICEGRIP     ; 0b
	const GUILLOTINE   ; 0c
	const RAZOR_WIND   ; 0d
	const SWORDS_DANCE ; 0e
	const CUT          ; 0f
	const GUST         ; 10
	const WING_ATTACK  ; 11
	const WHIRLWIND    ; 12
	const FLY          ; 13
	const BIND         ; 14
	const SLAM         ; 15
	const VINE_WHIP    ; 16
	const STOMP        ; 17
	const DOUBLE_KICK  ; 18
	const MEGA_KICK    ; 19
	const JUMP_KICK    ; 1a
	const ROLLING_KICK ; 1b
	const SAND_ATTACK  ; 1c
	const HEADBUTT     ; 1d
	const HORN_ATTACK  ; 1e
	const FURY_ATTACK  ; 1f
	const HORN_DRILL   ; 20
	const TACKLE       ; 21
	const BODY_SLAM    ; 22
	const WRAP         ; 23
	const TAKE_DOWN    ; 24
	const THRASH       ; 25
	const DOUBLE_EDGE  ; 26
	const TAIL_WHIP    ; 27
	const POISON_STING ; 28
	const TWINEEDLE    ; 29
	const PIN_MISSILE  ; 2a
	const LEER         ; 2b
	const BITE         ; 2c
	const GROWL        ; 2d
	const ROAR         ; 2e
	const SING         ; 2f
	const SUPERSONIC   ; 30
	const SONICBOOM    ; 31
	const DISABLE      ; 32
	const ACID         ; 33
	const EMBER        ; 34
	const FLAMETHROWER ; 35
	const MIST         ; 36
	const WATER_GUN    ; 37
	const HYDRO_PUMP   ; 38
	const SURF         ; 39
	const ICE_BEAM     ; 3a
	const BLIZZARD     ; 3b
	const PSYBEAM      ; 3c
	const BUBBLEBEAM   ; 3d
	const AURORA_BEAM  ; 3e
	const HYPER_BEAM   ; 3f
	const PECK         ; 40
	const DRILL_PECK   ; 41
	const SUBMISSION   ; 42
	const LOW_KICK     ; 43
	const COUNTER      ; 44
	const SEISMIC_TOSS ; 45
	const STRENGTH     ; 46
	const ABSORB       ; 47
	const MEGA_DRAIN   ; 48
	const LEECH_SEED   ; 49
	const GROWTH       ; 4a
	const RAZOR_LEAF   ; 4b
	const SOLARBEAM    ; 4c
	const POISONPOWDER ; 4d
	const STUN_SPORE   ; 4e
	const SLEEP_POWDER ; 4f
	const PETAL_DANCE  ; 50
	const STRING_SHOT  ; 51
	const DRAGON_RAGE  ; 52
	const FIRE_SPIN    ; 53
	const THUNDERSHOCK ; 54
	const THUNDERBOLT  ; 55
	const THUNDER_WAVE ; 56
	const THUNDER      ; 57
	const ROCK_THROW   ; 58
	const EARTHQUAKE   ; 59
	const FISSURE      ; 5a
	const DIG          ; 5b
	const TOXIC        ; 5c
	const CONFUSION    ; 5d
	const PSYCHIC_M    ; 5e
	const HYPNOSIS     ; 5f
	const MEDITATE     ; 60
	const AGILITY      ; 61
	const QUICK_ATTACK ; 62
	const RAGE         ; 63
	const TELEPORT     ; 64
	const NIGHT_SHADE  ; 65
	const MIMIC        ; 66
	const SCREECH      ; 67
	const DOUBLE_TEAM  ; 68
	const RECOVER      ; 69
	const HARDEN       ; 6a
	const MINIMIZE     ; 6b
	const SMOKESCREEN  ; 6c
	const CONFUSE_RAY  ; 6d
	const WITHDRAW     ; 6e
	const DEFENSE_CURL ; 6f
	const BARRIER      ; 70
	const LIGHT_SCREEN ; 71
	const HAZE         ; 72
	const REFLECT      ; 73
	const FOCUS_ENERGY ; 74
	const BIDE         ; 75
	const METRONOME    ; 76
	const MIRROR_MOVE  ; 77
	const SELFDESTRUCT ; 78
	const EGG_BOMB     ; 79
	const LICK         ; 7a
	const SMOG         ; 7b
	const SLUDGE       ; 7c
	const BONE_CLUB    ; 7d
	const FIRE_BLAST   ; 7e
	const WATERFALL    ; 7f
	const CLAMP        ; 80
	const SWIFT        ; 81
	const SKULL_BASH   ; 82
	const SPIKE_CANNON ; 83
	const CONSTRICT    ; 84
	const AMNESIA      ; 85
	const KINESIS      ; 86
	const SOFTBOILED   ; 87
	const HI_JUMP_KICK ; 88
	const GLARE        ; 89
	const DREAM_EATER  ; 8a
	const POISON_GAS   ; 8b
	const BARRAGE      ; 8c
	const LEECH_LIFE   ; 8d
	const LOVELY_KISS  ; 8e
	const SKY_ATTACK   ; 8f
	const TRANSFORM    ; 90
	const BUBBLE       ; 91
	const DIZZY_PUNCH  ; 92
	const SPORE        ; 93
	const FLASH        ; 94
	const PSYWAVE      ; 95
	const SPLASH       ; 96
	const ACID_ARMOR   ; 97
	const CRABHAMMER   ; 98
	const EXPLOSION    ; 99
	const FURY_SWIPES  ; 9a
	const BONEMERANG   ; 9b
	const REST         ; 9c
	const ROCK_SLIDE   ; 9d
	const HYPER_FANG   ; 9e
	const SHARPEN      ; 9f
	const CONVERSION   ; a0
	const TRI_ATTACK   ; a1
	const SUPER_FANG   ; a2
	const SLASH        ; a3
	const SUBSTITUTE   ; a4
	const STRUGGLE     ; a5
DEF GEN1_MOVES EQU const_value - 1
	const SKETCH       ; a6
	const TRIPLE_KICK  ; a7
	const THIEF        ; a8
	const SPIDER_WEB   ; a9
	const MIND_READER  ; aa
	const NIGHTMARE    ; ab
	const FLAME_WHEEL  ; ac
	const SNORE        ; ad
	const CURSE        ; ae
	const FLAIL        ; af
	const CONVERSION2  ; b0
	const AEROBLAST    ; b1
	const COTTON_SPORE ; b2
	const REVERSAL     ; b3
	const SPITE        ; b4
	const POWDER_SNOW  ; b5
	const PROTECT      ; b6
	const MACH_PUNCH   ; b7
	const SCARY_FACE   ; b8
	const FAINT_ATTACK ; b9
	const SWEET_KISS   ; ba
	const BELLY_DRUM   ; bb
	const SLUDGE_BOMB  ; bc
	const MUD_SLAP     ; bd
	const OCTAZOOKA    ; be
	const SPIKES       ; bf
	const ZAP_CANNON   ; c0
	const FORESIGHT    ; c1
	const DESTINY_BOND ; c2
	const PERISH_SONG  ; c3
	const ICY_WIND     ; c4
	const DETECT       ; c5
	const BONE_RUSH    ; c6
	const LOCK_ON      ; c7
	const OUTRAGE      ; c8
	const SANDSTORM    ; c9
	const GIGA_DRAIN   ; ca
	const ENDURE       ; cb
	const CHARM        ; cc
	const ROLLOUT      ; cd
	const FALSE_SWIPE  ; ce
	const SWAGGER      ; cf
	const MILK_DRINK   ; d0
	const SPARK        ; d1
	const FURY_CUTTER  ; d2
	const STEEL_WING   ; d3
	const MEAN_LOOK    ; d4
	const ATTRACT      ; d5
	const SLEEP_TALK   ; d6
	const HEAL_BELL    ; d7
	const RETURN       ; d8
	const PRESENT      ; d9
	const FRUSTRATION  ; da
	const SAFEGUARD    ; db
	const PAIN_SPLIT   ; dc
	const SACRED_FIRE  ; dd
	const MAGNITUDE    ; de
	const DYNAMICPUNCH ; df
	const MEGAHORN     ; e0
	const DRAGONBREATH ; e1
	const BATON_PASS   ; e2
	const ENCORE       ; e3
	const PURSUIT      ; e4
	const RAPID_SPIN   ; e5
	const SWEET_SCENT  ; e6
	const IRON_TAIL    ; e7
	const METAL_CLAW   ; e8
	const VITAL_THROW  ; e9
	const MORNING_SUN  ; ea
	const SYNTHESIS    ; eb
	const MOONLIGHT    ; ec
	const HIDDEN_POWER ; ed
	const CROSS_CHOP   ; ee
	const TWISTER      ; ef
	const RAIN_DANCE   ; f0
	const SUNNY_DAY    ; f1
	const CRUNCH       ; f2
	const MIRROR_COAT  ; f3
	const PSYCH_UP     ; f4
	const EXTREMESPEED ; f5
	const ANCIENTPOWER ; f6
	const SHADOW_BALL  ; f7
	const FUTURE_SIGHT ; f8
	const ROCK_SMASH   ; f9
	const WHIRLPOOL    ; fa
	const BEAT_UP      ; fb
	const WILLOWISP    ; fc
	const PIXIE_DUST   ; fd
	const FAE_VOICE    ; ff
	const UPROAR       ; 0fd
	const HEAT_WAVE    ; 101
	const SNOWSCAPE         ; 102
	const FOCUS_PUNCH  ; 108
	const NATURE_POWER ; 10a
	const CHARGE       ; 10b
	const SUPERPOWER   ; 112
	const BRICK_BREAK  ; 116
	const ERUPTION     ; 11a
	const ARM_THRUST   ; 122
	const LUSTER_PURGE ; 125
	const MIST_BALL    ; 126
	const BLAZE_KICK   ; 129
	const ICE_BALL     ; 12b
	const NEEDLE_ARM   ; 12c
	const HYPER_VOICE  ; 12e
	const POISON_FANG  ; 12f
	const CRUSH_CLAW   ; 130
	const BLAST_BURN   ; 131
	const HYDRO_CANNON ; 132
	const METEOR_MASH  ; 133
	const ASTONISH     ; 134
	const AIR_CUTTER   ; 138
	const ROCK_TOMB    ; 13b
	const SILVER_WIND  ; 13c
	const COSMIC_POWER ; 140
	const WATER_SPOUT  ; 141
	const SIGNAL_BEAM  ; 142
	const SHADOW_PUNCH ; 143
	const EXTRASENSORY ; 144
	const MUDDY_WATER  ; 148
	const BULLET_SEED  ; 149
	const AERIAL_ACE   ; 14a
	const ICICLE_SPEAR ; 14b
	const DRAGON_CLAW  ; 14f
	const FRENZY_PLANT ; 150
	const BULK_UP      ; 151
	const MUD_SHOT     ; 153
	const POISON_TAIL  ; 154
	const VOLT_TACKLE  ; 156
	const MAGICAL_LEAF ; 157
	const CALM_MIND    ; 159
	const LEAF_BLADE   ; 15a
	const DRAGON_DANCE ; 15b
	const ROCK_BLAST   ; 15c
	const SHOCK_WAVE   ; 15d
	const WATER_PULSE  ; 15e
	const THUNDER_FANG ;
	const ICE_FANG	   ;
	const FIRE_FANG    ;
	const DRAININGKISS ;
	const MOONBLAST    ;
	const PLAY_ROUGH   ;
	const AURA_SPHERE  ;
	const SHADOW_CLAW  ;
	const ICICLE_CRASH ;
	const POISON_JAB   ;
	const POWER_GEM    ;
	const PSYCHO_CUT   ;
	const ZEN_HEADBUTT ;
	const FLASHCANNON  ;
	const AQUA_JET     ;
	const DARK_PULSE   ;
	const FAERIEGLEAM  ;
	const SLUDGE_WAVE  ;
	const BULLET_PUNCH ;
	const HURRICANE	   ;
	const SHADOWSNEAK  ;
	const SHADOW_FORCE ;
	const STONE_EDGE
	const SCALD
	const RAZORSHELL
	const EARTHPOWER
	const SHOCKSLAM
	const SNARL
	const HEX
	const VENOSHOCK
	const VOLT_SWITCH
	const U_TURN
	const FLIP_TURN
	const NIGHT_SLASH
	const WEATHER_BALL
	const FREEZE_DRY
	const FROSTBITE
	const ACROBATICS
	const COUP_DE_GRACE
	const KNOCK_OFF
	const DISCHARGE
	const BULLDOZE
	const ELECTRO_WEB
	const BREAKING_SWIPE
	const FACADE
	const SUCKER_PUNCH
	const LAVA_PLUME
	const TAUNT
	const CHARGE_BEAM
	const ELECTRO_BALL
	const BODY_PRESS
	const FLAME_CHARGE
	const MYSTICAL_FIRE
	const YAWN
	const STRENGTH_SAP
	const ENERVATE
	const AQUA_TAIL
	const GRASS_KNOT
	const GYRO_BALL
	const HEAVY_SLAM
	const HEAT_CRASH
	const INGRAIN
	const AQUA_RING
	const DRAIN_PUNCH
	const FORCE_PALM
	const ACID_SPRAY
	const HELPING_HAND
	const FOLLOW_ME
	const RAGE_POWDER
	const WIDE_GUARD
	const HEAL_PULSE
	const FAKE_OUT
	const QUICK_GUARD
	const TAILWIND
	const TRICK_ROOM
	const AURORA_VEIL
	const ELECTRIC_TERRAIN
	const GRASSY_TERRAIN
	const MISTY_TERRAIN
	const PSYCHIC_TERRAIN
	const STEALTH_ROCK
	const TOXIC_SPIKES
	const STICKY_WEB
	const DEFOG
	const COACHING
	const AROMATIC_MIST
	const HOWL
	const LIFE_DEW
	const JUNGLE_HEALING
	const LUCKY_CHANT
	const FEINT
	const STRUGGLE_BUG
	const PARTING_SHOT
	const MEMENTO

DEF GEN2_MOVES EQU const_value - 1

DEF NUM_ATTACKS EQU const_value - 1

	if NUM_ATTACKS > $3fff
		fail "Too many moves defined!"
	endc

; Battle animations use the same constants as the moves
	const ANIM_SWEET_SCENT_2     ; fc
; Animations with negative IDs will play even when animations are disabled
	const_def -1, -1
	const ANIM_HIT_CONFUSION     ;  -1 (ffff)
	const ANIM_SHAKE             ;  -2 (fffe)
	const ANIM_WOBBLE            ;  -3 (fffd)
	const ANIM_PLAYER_DAMAGE     ;  -4 (fffc)
	const ANIM_PLAYER_STAT_DOWN  ;  -5 (fffb)
	const ANIM_ENEMY_STAT_DOWN   ;  -6 (fffa)
	const ANIM_ENEMY_DAMAGE      ;  -7 (fff9)
	const ANIM_MISS              ;  -8 (fff8)
; battle anims
	const ANIM_IN_WHIRLPOOL      ;  -9 (fff7)
	const ANIM_IN_NIGHTMARE      ;  -a (fff6)
	const ANIM_IN_SANDSTORM      ;  -b (fff5)
	const ANIM_IN_LOVE           ;  -c (fff4)
	const ANIM_PAR               ;  -d (fff3)
	const ANIM_FRZ               ;  -e (fff2)
	const ANIM_SAP               ;  -f (fff1)
	const ANIM_PSN               ; -10 (fff0)
	const ANIM_BRN               ; -11 (ffef)
	const ANIM_SLP               ; -12 (ffee)
	const ANIM_CONFUSED          ; -13 (ffed)
	const ANIM_RETURN_MON        ; -14 (ffec)
	const ANIM_SEND_OUT_MON      ; -15 (ffeb)
	const ANIM_THROW_POKE_BALL   ; -16 (ffea)
	const ANIM_IN_SNOW           ; 
	const ANIM_BOSS_AURA         ; boss battles (engine/battle/boss.asm)
	const ANIM_BOSS_BAR_BREAK
	const ANIM_BOSS_STAT_UP
	const ANIM_BOSS_BALL_BOUNCE
	const ANIM_IN_ELECTRIC_TERRAIN ; the end of a turn on a terrain (HandleTerrainCount)
	const ANIM_IN_GRASSY_TERRAIN
	const ANIM_IN_MISTY_TERRAIN
	const ANIM_IN_PSYCHIC_TERRAIN
DEF NUM_BATTLE_ANIMS EQU -const_value - 1

; wNumHits uses offsets from ANIM_MISS
	const_def
	const BATTLEANIM_NONE
	const BATTLEANIM_ENEMY_DAMAGE
	const BATTLEANIM_ENEMY_STAT_DOWN
	const BATTLEANIM_PLAYER_STAT_DOWN
	const BATTLEANIM_PLAYER_DAMAGE
	const BATTLEANIM_WOBBLE
	const BATTLEANIM_SHAKE
	const BATTLEANIM_HIT_CONFUSION
