SECTION "Evolutions and Attacks 4", ROMX

EvosAttacksPointers4::

;gen4+ mons 30
	dw TogekissEvosAttacks
	dw MamoswineEvosAttacks
	dw SylveonEvosAttacks
	dw LeafeonEvosAttacks
	dw GlaceonEvosAttacks
	dw GliscorEvosAttacks
	dw GalladeEvosAttacks
	dw FroslassEvosAttacks
	dw HonchkrowEvosAttacks
	dw WeavileEvosAttacks
	dw MagnezoneEvosAttacks
	dw TangrowthEvosAttacks
	dw ElectivireEvosAttacks
	dw MagmortarEvosAttacks
	dw WyrdeerEvosAttacks
	dw PorygonzEvosAttacks
	dw AnnihilapeEvosAttacks
	dw KleavorEvosAttacks
	dw RoseradeEvosAttacks
	dw AmbipomEvosAttacks
	dw MismagiusEvosAttacks
	dw LickilickyEvosAttacks
	dw RhyperiorEvosAttacks
	dw YanmegaEvosAttacks
	dw ProbopassEvosAttacks
	dw DusknoirEvosAttacks
	dw MrRimeEvosAttacks
	dw UrsalunaEvosAttacks
	dw FarigirafEvosAttacks
	dw SirfetchdEvosAttacks
	;alt forms 21
	dw AraichuEvosAttacks
	dw AmarowakEvosAttacks
	dw AgrimerEvosAttacks
	dw AmukEvosAttacks
	dw AsandshrewEvosAttacks
	dw AsandslashEvosAttacks
	dw AvulpixEvosAttacks
	dw AninetalesEvosAttacks
	dw AgeodudeEvosAttacks
	dw AgravelerEvosAttacks
	dw AgolemEvosAttacks
	dw HvoltorbEvosAttacks
	dw HelectrodeEvosAttacks
	dw HgrowlitheEvosAttacks
	dw HarcanineEvosAttacks
	dw GponytaEvosAttacks
	dw GrapidashEvosAttacks
	dw AdiglettEvosAttacks
	dw AdugtrioEvosAttacks
	dw GweezingEvosAttacks
	dw IronbundleEvosAttacks
	;reddit mons 26
	dw Voltorb2EvosAttacks
	dw Electrode2EvosAttacks
	dw Exeggcute2EvosAttacks
	dw Exeggutor2EvosAttacks
	dw Furret2EvosAttacks
	dw Noctowl2EvosAttacks
	dw Octillery2EvosAttacks
	dw Yanma2EvosAttacks
	dw Scyther2EvosAttacks
	dw Scizor2EvosAttacks
	dw Tentacool2EvosAttacks
	dw Tentacruel2EvosAttacks
	dw Ponyta2EvosAttacks
	dw Rapidash2EvosAttacks
	dw Vulpix2EvosAttacks
	dw Ninetales2EvosAttacks
	dw Abra2EvosAttacks
	dw Kadabra2EvosAttacks
	dw Alakazam2EvosAttacks
	dw Skarmory2EvosAttacks
	dw Totodile2EvosAttacks
	dw Croconaw2EvosAttacks
	dw Feraligatr2EvosAttacks
	dw Cyndaquil2EvosAttacks
	dw Quilava2EvosAttacks
	dw Typhlosion2EvosAttacks
	;beta mons 16
	dw HanamoleEvosAttacks
	dw HonobeaEvosAttacks
	dw BorubeaEvosAttacks
	dw DynabeaEvosAttacks
	dw KurusuEvosAttacks
	dw AkuaEvosAttacks
	dw AkueriaEvosAttacks
	dw HaneeiEvosAttacks
	dw Chikorita2EvosAttacks
	dw KotoraEvosAttacks
	dw RaitoraEvosAttacks
	dw AshibombEvosAttacks
	dw SunbouEvosAttacks
	dw IkariEvosAttacks
	dw FroslassxEvosAttacks
	dw GorochuEvosAttacks	
.IndirectEnd::

TogekissEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Togepi

MamoswineEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Swinub

SylveonEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, TACKLE
	dbw 1, TAIL_WHIP
	dbw 1, PIXIE_DUST
	dbw 1, HELPING_HAND
	dbw 4, SAND_ATTACK
	dbw 7, QUICK_ATTACK
	dbw 10, CHARM
	dbw 13, FAE_VOICE
	dbw 16, DRAININGKISS
	dbw 19, SWIFT
	dbw 22, LIGHT_SCREEN
	dbw 25, MAGICAL_LEAF
	dbw 28, BATON_PASS
	dbw 31, PSYCH_UP
	dbw 34, HYPER_VOICE
	dbw 35, MISTY_TERRAIN
	dbw 37, CALM_MIND
	dbw 40, MOONBLAST
	dbw 43, FAERIEGLEAM
	dbw 46, SHADOW_BALL
	dbw 50, RECOVER
	dbw 55, MIST_BALL
	dbw 60, LUSTER_PURGE
	dbw 65, PLAY_ROUGH
	db 0 ; no more level-up moves

LeafeonEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, TACKLE
	dbw 1, TAIL_WHIP
	dbw 1, VINE_WHIP
	dbw 1, HELPING_HAND
	dbw 4, SAND_ATTACK
	dbw 7, QUICK_ATTACK
	dbw 10, LEECH_SEED
	dbw 13, BITE
	dbw 16, RAZOR_LEAF
	dbw 19, FURY_CUTTER
	dbw 22, SYNTHESIS
	dbw 25, STUN_SPORE
	dbw 28, BATON_PASS
	dbw 31, BRICK_BREAK
	dbw 34, PSYCHO_CUT
	dbw 37, NATURE_POWER
	dbw 40, LEAF_BLADE
	dbw 43, SWORDS_DANCE
	dbw 46, KNOCK_OFF
	dbw 50, BULK_UP
	dbw 55, NIGHT_SLASH
	dbw 60, SUBMISSION
	dbw 65, PETAL_DANCE
	db 0 ; no more level-up moves

GlaceonEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, TACKLE
	dbw 1, TAIL_WHIP
	dbw 1, POWDER_SNOW
	dbw 1, HELPING_HAND
	dbw 4, SAND_ATTACK
	dbw 7, QUICK_ATTACK
	dbw 10, BITE
	dbw 13, ICY_WIND
	dbw 16, FROSTBITE
	dbw 19, AURORA_BEAM
	dbw 22, WATER_PULSE
	dbw 25, MUD_SHOT
	dbw 28, BATON_PASS
	dbw 31, BARRIER
	dbw 34, HYPER_VOICE
	dbw 37, CALM_MIND
	dbw 40, ICE_BEAM
	dbw 43, MIRROR_COAT
	dbw 46, FREEZE_DRY
	dbw 50, RECOVER
	dbw 50, AURORA_VEIL
	dbw 55, SNOWSCAPE
	dbw 60, BLIZZARD
	dbw 65, AURA_SPHERE
	db 0 ; no more level-up moves

GliscorEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Gligar

GalladeEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, GROWL
	dbw 1, LEER
	dbw 1, PIXIE_DUST
	dbw 1, CONFUSION
	dbw 1, LIFE_DEW
	dbw 4, TELEPORT
	dbw 7, FURY_CUTTER
	dbw 9, HELPING_HAND
	dbw 10, FALSE_SWIPE
	dbw 12, FEINT
	dbw 13, CONFUSE_RAY
	dbw 14, LUCKY_CHANT
	dbw 16, MACH_PUNCH
	dbw 19, AERIAL_ACE
	dbw 22, PSYCHO_CUT
	dbw 25, SLASH
	dbw 28, BULK_UP
	dbw 31, SUCKER_PUNCH
	dbw 32, COACHING
	dbw 34, NIGHT_SLASH
	dbw 37, SWORDS_DANCE
	dbw 40, LEAF_BLADE
	dbw 43, ZEN_HEADBUTT
	dbw 45, TRICK_ROOM
	dbw 46, CROSS_CHOP
	dbw 49, RECOVER
	dbw 49, HEAL_PULSE
	dbw 52, DRAIN_PUNCH
	dbw 55, PLAY_ROUGH
	dbw 56, QUICK_GUARD
	dbw 56, WIDE_GUARD
	dbw 58, DRAGON_DANCE
	dbw 60, SUBMISSION
	dbw 65, GUILLOTINE
	db 0 ; no more level-up moves

FroslassEvosAttacks:
	dbww EVOLVE_ITEM, HOENNITE_X, FROSLASSX
	db 0 ; no more evolutions
FroslassLearnset:
	dbw 1, POWDER_SNOW
	dbw 1, LEER
	dbw 1, ASTONISH
	dbw 5, CONFUSE_RAY
	dbw 9, FROSTBITE
	dbw 13, NIGHT_SHADE
	dbw 17, ICY_WIND
	dbw 21, HEX
	dbw 25, WILLOWISP
	dbw 28, SPIKES
	dbw 31, TAUNT
	dbw 34, SNOWSCAPE
	dbw 37, CALM_MIND
	dbw 40, ICE_BEAM
	dbw 43, SHADOW_BALL
	dbw 46, FREEZE_DRY
	dbw 49, PROTECT
	dbw 52, DESTINY_BOND
	dbw 54, AURORA_VEIL
	dbw 55, PERISH_SONG
	dbw 60, BLIZZARD
	db 0 ; no more level-up moves

HonchkrowEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Murkrow

WeavileEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Sneasel

MagnezoneEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Magnemite

TangrowthEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Tangela

ElectivireEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Electabuzz

MagmortarEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Magmar

WyrdeerEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Stantler

PorygonzEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Porygon

AnnihilapeEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, SCRATCH
	dbw 1, LOW_KICK
	dbw 1, LEER
	dbw 1, SHADOWSNEAK
	dbw 4, FOCUS_ENERGY
	dbw 7, KARATE_CHOP
	dbw 10, FURY_SWIPES
	dbw 13, SEISMIC_TOSS
	dbw 16, PURSUIT
	dbw 19, MACH_PUNCH
	dbw 22, BULLDOZE
	dbw 25, SCREECH
	dbw 28, THRASH
	dbw 31, DRAIN_PUNCH
	dbw 32, COACHING
	dbw 34, SHADOW_PUNCH
	dbw 37, TAUNT
	dbw 40, CROSS_CHOP
	dbw 42, SHADOW_CLAW
	dbw 43, EARTHQUAKE
	dbw 46, ROCK_SLIDE
	dbw 49, BULK_UP
	dbw 52, OUTRAGE
	dbw 55, COUP_DE_GRACE
	dbw 60, STONE_EDGE
	dbw 65, HI_JUMP_KICK
	dbw 70, SHADOW_FORCE
	db 0 ; no more level-up moves

KleavorEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, QUICK_ATTACK
	dbw 1, LEER
	dbw 1, STRING_SHOT
	dbw 4, FOCUS_ENERGY
	dbw 7, FALSE_SWIPE
	dbw 10, FURY_CUTTER
	dbw 13, ROCK_THROW
	dbw 16, PURSUIT
	dbw 19, ROCK_TOMB
	dbw 20, STRUGGLE_BUG
	dbw 22, AGILITY
	dbw 25, SLASH
	dbw 28, U_TURN
	dbw 31, KNOCK_OFF
	dbw 34, AERIAL_ACE
	dbw 37, PSYCHO_CUT
	dbw 40, ROCK_SLIDE
	dbw 43, NIGHT_SLASH
	dbw 46, LEAF_BLADE
	dbw 50, SWORDS_DANCE
	dbw 55, SHADOW_CLAW
	dbw 60, STONE_EDGE
	dbw 61, FEINT
	dbw 65, GUILLOTINE
	db 0 ; no more level-up moves

AraichuEvosAttacks:
	dbww EVOLVE_ITEM, DRAGON_FANG, GOROCHU
	dbww EVOLVE_ITEM, DRAGON_SCALE, GOROCHU
	db 0 ; no more evolutions
	dbw 1, THUNDERSHOCK
	dbw 1, PSYWAVE
	dbw 1, TAIL_WHIP
	dbw 1, QUICK_ATTACK
	dbw 1, FEINT
	dbw 10, THUNDER_WAVE
	dbw 13, CONFUSION
	dbw 16, DOUBLE_TEAM
	dbw 19, CHARGE_BEAM
	dbw 22, PSYBEAM
	dbw 25, CHARM
	dbw 28, ELECTRO_BALL
	dbw 31, AGILITY
	dbw 34, DISCHARGE
	dbw 37, EXTRASENSORY
	dbw 40, THUNDERBOLT
	dbw 43, CALM_MIND
	dbw 46, LIGHT_SCREEN
	dbw 49, SURF
	dbw 52, PSYCHIC_M
	dbw 55, GRASS_KNOT
	dbw 60, THUNDER
	dbw 65, FUTURE_SIGHT
	dbw 72, VOLT_TACKLE
	db 0 ; no more level-up moves

AmarowakEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, GROWL
	dbw 1, ASTONISH
	dbw 4, TAIL_WHIP
	dbw 7, SAND_ATTACK
	dbw 10, FALSE_SWIPE
	dbw 13, LEER
	dbw 16, BONE_CLUB
	dbw 19, FLAME_CHARGE
	dbw 22, FOCUS_ENERGY
	dbw 25, WILLOWISP
	dbw 28, BONEMERANG
	dbw 31, HEX
	dbw 34, SHADOW_CLAW
	dbw 37, BONE_RUSH
	dbw 40, FLAME_WHEEL
	dbw 43, SWORDS_DANCE
	dbw 46, DOUBLE_EDGE
	dbw 50, CURSE
	dbw 55, THRASH
	dbw 60, SHADOW_FORCE
	dbw 65, BELLY_DRUM
	dbw 70, SACRED_FIRE
	db 0 ; no more level-up moves

AgrimerEvosAttacks:
	dbbw EVOLVE_LEVEL, 30, AMUK
	db 0 ; no more evolutions
AgrimerLearnset:
	dbw 1, POUND
	dbw 1, POISON_GAS
	dbw 1, HARDEN
	dbw 4, BITE
	dbw 7, DISABLE
	dbw 10, ACID_SPRAY
	dbw 13, MINIMIZE
	dbw 16, POISON_FANG
	dbw 19, SHADOWSNEAK
	dbw 22, TOXIC
	dbw 25, BODY_SLAM
	dbw 29, KNOCK_OFF
	dbw 32, CRUNCH
	dbw 35, SCREECH
	dbw 38, CURSE
	dbw 41, POISON_JAB
	dbw 44, ACID_ARMOR
	dbw 47, REST
	dbw 48, MEMENTO
	dbw 50, SLUDGE_BOMB
	dbw 53, FACADE
	dbw 60, DOUBLE_EDGE
	db 0 ; no more level-up moves

AmukEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Agrimer

AsandshrewEvosAttacks:
	dbbw EVOLVE_LEVEL, 22, ASANDSLASH
	db 0 ; no more evolutions
AsandshrewLearnset:
	dbw 1, SCRATCH
	dbw 1, DEFENSE_CURL
	dbw 4, POWDER_SNOW
	dbw 7, METAL_CLAW
	dbw 10, MIST
	dbw 13, ICE_BALL
	dbw 16, RAPID_SPIN
	dbw 19, FROSTBITE
	dbw 22, ROCK_TOMB
	dbw 25, ICICLE_SPEAR
	dbw 28, SNOWSCAPE
	dbw 31, SLASH
	dbw 34, GYRO_BALL
	dbw 37, SWORDS_DANCE
	dbw 40, ICICLE_CRASH
	dbw 43, NIGHT_SLASH
	dbw 46, VICEGRIP
	dbw 49, KNOCK_OFF
	dbw 50, AURORA_VEIL
	dbw 52, EARTHQUAKE
	dbw 56, GUILLOTINE
	dbw 60, METEOR_MASH
	dbw 70, SKULL_BASH
	db 0 ; no more level-up moves

AsandslashEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Asandshrew

AvulpixEvosAttacks:
	dbbw EVOLVE_LEVEL, 30, ANINETALES
	dbww EVOLVE_ITEM, WATER_STONE, VULPIX2
	dbww EVOLVE_ITEM, FIRE_STONE, VULPIX
	db 0 ; no more evolutions
AvulpixLearnset:
	dbw 1, POWDER_SNOW
	dbw 1, PIXIE_DUST
	dbw 1, TAIL_WHIP
	dbw 4, QUICK_ATTACK
	dbw 7, DISABLE
	dbw 10, SPITE
	dbw 13, ICY_WIND
	dbw 16, FROSTBITE
	dbw 19, DRAININGKISS
	dbw 22, AURORA_BEAM
	dbw 25, HEX
	dbw 28, SNOWSCAPE
	dbw 31, FREEZE_DRY
	dbw 34, HYPNOSIS
	dbw 37, MIST
	dbw 40, ICE_BEAM
	dbw 43, FAERIEGLEAM
	dbw 44, AURORA_VEIL
	dbw 46, EXTRASENSORY
	dbw 49, CALM_MIND
	dbw 52, DESTINY_BOND
	dbw 55, ENCORE
	dbw 60, BLIZZARD
	dbw 70, LUSTER_PURGE
	db 0 ; no more level-up moves

AninetalesEvosAttacks:
	dbww EVOLVE_ITEM, FIRE_STONE, NINETALES
	dbww EVOLVE_ITEM, WATER_STONE, NINETALES2 
	db 0 ; no more evolutions	
	learnset_of Avulpix

AgeodudeEvosAttacks:
	dbbw EVOLVE_LEVEL, 25, AGRAVELER
	db 0 ; no more evolutions
AgeodudeLearnset:
	dbw 1, TACKLE
	dbw 1, DEFENSE_CURL
	dbw 4, THUNDERSHOCK
	dbw 7, ROCK_THROW
	dbw 10, ROLLOUT
	dbw 13, SPARK
	dbw 16, BULLDOZE
	dbw 19, SELFDESTRUCT
	dbw 22, ROCK_BLAST
	dbw 25, BODY_SLAM
	dbw 28, CURSE
	dbw 28, STEALTH_ROCK
	dbw 31, VOLT_SWITCH
	dbw 34, ROCK_SLIDE
	dbw 37, GYRO_BALL
	dbw 40, CHARGE
	dbw 43, BODY_PRESS
	dbw 46, DOUBLE_EDGE
	dbw 49, HEAVY_SLAM
	dbw 52, SHOCKSLAM
	dbw 56, STONE_EDGE
	dbw 65, ZAP_CANNON
	dbw 70, EXPLOSION
	db 0 ; no more level-up moves

AgravelerEvosAttacks:
	dbbw EVOLVE_LEVEL, 40, AGOLEM
	db 0 ; no more evolutions
	learnset_of Ageodude

AgolemEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Ageodude

HvoltorbEvosAttacks:
	dbbw EVOLVE_LEVEL, 30, HELECTRODE
	db 0 ; no more evolutions
HvoltorbLearnset:
	dbw 1, TACKLE
	dbw 1, THUNDERSHOCK
	dbw 4, ABSORB
	dbw 7, STUN_SPORE
	dbw 10, BULLET_SEED
	dbw 13, CHARGE_BEAM
	dbw 16, SELFDESTRUCT
	dbw 19, SPARK
	dbw 22, ELECTRO_BALL
	dbw 25, RAZOR_LEAF
	dbw 28, LEECH_SEED
	dbw 31, LIGHT_SCREEN
	dbw 34, HYPER_VOICE
	dbw 37, DISCHARGE
	dbw 40, THUNDERBOLT
	dbw 43, GIGA_DRAIN
	dbw 46, MIRROR_COAT
	dbw 50, CHARGE
	dbw 50, GRASSY_TERRAIN
	dbw 55, EXPLOSION
	dbw 60, THUNDER
	dbw 65, POWER_GEM
	dbw 70, SOLARBEAM
	db 0 ; no more level-up moves

HelectrodeEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Hvoltorb

HgrowlitheEvosAttacks:
	dbww EVOLVE_ITEM, FIRE_STONE, HARCANINE
	dbbw EVOLVE_LEVEL, 36, HARCANINE
	db 0 ; no more evolutions
HgrowlitheLearnset:
	dbw 1, BITE
	dbw 1, EMBER
	dbw 4, ROAR
	dbw 4, HOWL
	dbw 7, ROCK_THROW
	dbw 10, QUICK_ATTACK
	dbw 13, FLAME_CHARGE
	dbw 16, FIRE_SPIN
	dbw 16, HELPING_HAND
	dbw 19, DOUBLE_KICK
	dbw 22, FIRE_FANG
	dbw 25, TAKE_DOWN
	dbw 28, ROCK_BLAST
	dbw 31, FLAME_WHEEL
	dbw 34, CRUNCH
	dbw 37, ROCK_SLIDE
	dbw 40, MORNING_SUN
	dbw 43, BULLDOZE
	dbw 46, DOUBLE_EDGE
	dbw 49, HEAT_CRASH
	dbw 52, PURSUIT
	dbw 56, SKULL_BASH
	dbw 60, STONE_EDGE
	dbw 65, EXTREMESPEED
	dbw 70, SACRED_FIRE
	db 0 ; no more level-up moves

HarcanineEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Hgrowlithe

GponytaEvosAttacks:
	dbww EVOLVE_ITEM, FIRE_STONE, PONYTA
	dbww EVOLVE_ITEM, THUNDERSTONE, PONYTA2
	dbbw EVOLVE_LEVEL, 30, GRAPIDASH
	db 0 ; no more evolutions
GponytaLearnset:
	dbw 1, POUND
	dbw 1, GROWL
	dbw 4, TAIL_WHIP
	dbw 7, CONFUSION
	dbw 10, QUICK_ATTACK
	dbw 13, SWIFT
	dbw 16, DOUBLE_KICK
	dbw 19, STOMP
	dbw 22, PSYBEAM
	dbw 25, AGILITY
	dbw 28, TAKE_DOWN
	dbw 31, PSYCHO_CUT
	dbw 34, SAFEGUARD
	dbw 35, HEAL_PULSE
	dbw 37, ZEN_HEADBUTT
	dbw 40, PLAY_ROUGH
	dbw 43, MORNING_SUN
	dbw 46, DOUBLE_EDGE
	dbw 49, DRAGON_DANCE
	dbw 52, MEGAHORN
	dbw 55, MEGA_KICK
	dbw 60, LUSTER_PURGE
	dbw 70, FUTURE_SIGHT
	db 0 ; no more level-up moves

GrapidashEvosAttacks:
	dbww EVOLVE_ITEM, FIRE_STONE, RAPIDASH
	dbww EVOLVE_ITEM, THUNDERSTONE, RAPIDASH2
	db 0 ; no more evolutions
	learnset_of Gponyta

AdiglettEvosAttacks:
	dbbw EVOLVE_LEVEL, 26, ADUGTRIO
	db 0 ; no more evolutions
AdiglettLearnset:
	dbw 1, METAL_CLAW
	dbw 1, SAND_ATTACK
	dbw 4, GROWL
	dbw 7, ASTONISH
	dbw 10, MAGNITUDE
	dbw 13, ROCK_THROW
	dbw 16, BULLDOZE
	dbw 19, SUCKER_PUNCH
	dbw 22, PURSUIT
	dbw 25, SANDSTORM
	dbw 28, TRI_ATTACK
	dbw 31, SPIKE_CANNON
	dbw 34, VICEGRIP
	dbw 37, EARTHQUAKE
	dbw 40, ROCK_SLIDE
	dbw 43, SWORDS_DANCE
	dbw 46, METEOR_MASH
	dbw 49, KNOCK_OFF
	dbw 52, NIGHT_SLASH
	dbw 55, FISSURE
	dbw 60, STONE_EDGE
	dbw 65, HEAVY_SLAM
	dbw 70, IRON_TAIL
	db 0 ; no more level-up moves

AdugtrioEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Adiglett

GweezingEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, TACKLE
	dbw 1, POISON_GAS
	dbw 1, AROMATIC_MIST
	dbw 1, DEFOG
	dbw 4, EMBER
	dbw 7, SMOG
	dbw 10, SMOKESCREEN
	dbw 13, SELFDESTRUCT
	dbw 16, ACID_SPRAY
	dbw 19, VENOSHOCK
	dbw 22, SLUDGE
	dbw 25, SWEET_KISS
	dbw 28, WILLOWISP
	dbw 31, GYRO_BALL
	dbw 34, MIST
	dbw 37, HYPER_VOICE
	dbw 40, MOONBLAST
	dbw 43, SLUDGE_WAVE
	dbw 46, PAIN_SPLIT
	dbw 50, EXPLOSION
	dbw 55, HAZE
	dbw 56, MEMENTO
	dbw 60, HEAT_WAVE
	dbw 65, FAERIEGLEAM
	dbw 68, MISTY_TERRAIN
	dbw 70, DESTINY_BOND
	db 0 ; no more level-up moves

IronbundleEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, PRESENT
	dbw 1, POWDER_SNOW
	dbw 1, GUST
	dbw 1, ELECTRIC_TERRAIN
	dbw 7, ENCORE
	dbw 11, AURORA_BEAM
	dbw 14, WHIRLPOOL
	dbw 18, SPIKES
	dbw 21, TAKE_DOWN
	dbw 24, FROSTBITE
	dbw 28, DRILL_PECK
	dbw 31, RAZOR_WIND
	dbw 34, REFLECT
	dbw 35, HELPING_HAND
	dbw 37, TRI_ATTACK
	dbw 40, SURF
	dbw 42, FREEZE_DRY
	dbw 45, HYPER_VOICE
	dbw 48, FLIP_TURN
	dbw 51, AGILITY
	dbw 54, CALM_MIND
	dbw 56, ICE_BEAM
	dbw 58, BATON_PASS
	dbw 60, BLIZZARD
	dbw 65, HYDRO_PUMP
	dbw 70, HYPER_BEAM
	dbw 84, AURORA_VEIL
	db 0 ; no more level-up moves

Voltorb2EvosAttacks:
	dbbw EVOLVE_LEVEL, 30, ELECTRODE2
	db 0 ; no more evolutions
Voltorb2Learnset:
	dbw 1, TACKLE
	dbw 1, THUNDERSHOCK
	dbw 5, METAL_CLAW
	dbw 9, THUNDER_WAVE
	dbw 13, SONICBOOM
	dbw 16, SPARK
	dbw 19, SPIKES
	dbw 22, SELFDESTRUCT
	dbw 25, ROLLOUT
	dbw 28, SPIKE_CANNON
	dbw 31, VOLT_SWITCH
	dbw 34, TAUNT
	dbw 37, LIGHT_SCREEN
	dbw 40, REFLECT
	dbw 43, THUNDERBOLT
	dbw 46, FLASHCANNON
	dbw 49, CHARGE
	dbw 55, EXPLOSION
	dbw 60, ZAP_CANNON
	db 0 ; no more level-up moves

Electrode2EvosAttacks:
	db 0 ; no more evolutions
	learnset_of Voltorb2

Exeggcute2EvosAttacks:
	dbww EVOLVE_ITEM, LEAF_STONE, EXEGGUTOR2
	dbbw EVOLVE_LEVEL, 36, EXEGGUTOR2
	db 0 ; no more evolutions
Exeggcute2Learnset:
	dbw 1, VINE_WHIP
	dbw 1, LEECH_SEED
	dbw 1, BITE
	dbw 1, LUCKY_CHANT
	dbw 5, TWISTER
	dbw 9, RAZOR_LEAF
	dbw 13, STUN_SPORE
	dbw 17, BULLET_SEED
	dbw 21, BREAKING_SWIPE
	dbw 24, POISON_FANG
	dbw 27, FIRE_FANG
	dbw 30, ICE_FANG
	dbw 33, THUNDER_FANG
	dbw 36, DRAGON_CLAW
	dbw 39, CRUNCH
	dbw 42, SYNTHESIS
	dbw 45, LEAF_BLADE
	dbw 48, BULK_UP
	dbw 52, DRAGON_DANCE
	dbw 60, OUTRAGE
	dbw 65, PETAL_DANCE
	db 0 ; no more level-up moves

Exeggutor2EvosAttacks:
	db 0 ; no more evolutions
	learnset_of Exeggcute2

Furret2EvosAttacks:
	db 0 ; no more evolutions
	learnset_of Sentret

Noctowl2EvosAttacks:
	db 0 ; no more evolutions
	learnset_of Hoothoot

Octillery2EvosAttacks:
	db 0 ; no more evolutions
	learnset_of Remoraid

Yanma2EvosAttacks:
	db 0 ; no more evolutions
	dbw 1, TACKLE
	dbw 1, STRING_SHOT
	dbw 1, TWISTER
	dbw 4, QUICK_ATTACK
	dbw 7, FURY_CUTTER
	dbw 10, SUPERSONIC
	dbw 13, WING_ATTACK
	dbw 16, MUD_SHOT
	dbw 19, DETECT
	dbw 20, STRUGGLE_BUG
	dbw 22, BREAKING_SWIPE
	dbw 25, AERIAL_ACE
	dbw 28, ANCIENTPOWER
	dbw 31, U_TURN
	dbw 34, SCREECH
	dbw 37, DRAGON_CLAW
	dbw 38, FEINT
	dbw 40, STEEL_WING
	dbw 43, DRAGON_DANCE
	dbw 46, EARTHQUAKE
	dbw 49, POISON_JAB
	dbw 55, MEGAHORN
	dbw 60, OUTRAGE
	dbw 65, FISSURE
	db 0 ; no more level-up moves

Scyther2EvosAttacks:
	dbww EVOLVE_ITEM, METAL_COAT, SCIZOR2
	db 0 ; no more evolutions
	learnset_of Scyther

Scizor2EvosAttacks:
	dbww EVOLVE_ITEM, JOHTOITE_X, SCIZORX
	db 0 ; no more evolutions
	dbw 1, BULLET_PUNCH
	dbw 1, LEER
	dbw 1, STRING_SHOT
	dbw 1, FEINT
	dbw 4, FOCUS_ENERGY
	dbw 7, FALSE_SWIPE
	dbw 10, FURY_CUTTER
	dbw 13, METAL_CLAW
	dbw 16, BITE
	dbw 19, AERIAL_ACE
	dbw 20, STRUGGLE_BUG
	dbw 22, SLASH
	dbw 25, PROTECT
	dbw 28, COSMIC_POWER
	dbw 31, KNOCK_OFF
	dbw 34, LEAF_BLADE
	dbw 37, VICEGRIP
	dbw 40, NIGHT_SLASH
	dbw 43, REST
	dbw 46, SWORDS_DANCE
	dbw 49, PSYCHO_CUT
	dbw 52, BATON_PASS
	dbw 55, HEAVY_SLAM
	dbw 60, MEGAHORN
	dbw 65, IRON_TAIL
	db 0 ; no more level-up moves

Tentacool2EvosAttacks:
	dbbw EVOLVE_LEVEL, 30, TENTACRUEL2
	db 0 ; no more evolutions
Tentacool2Learnset:
	dbw 1, POISON_STING
	dbw 1, ROCK_THROW
	dbw 1, SUPERSONIC
	dbw 5, WRAP
	dbw 9, ACID
	dbw 13, ROCK_TOMB
	dbw 13, TOXIC_SPIKES
	dbw 17, ANCIENTPOWER
	dbw 21, VENOSHOCK
	dbw 25, SPIKES
	dbw 28, SANDSTORM
	dbw 28, STEALTH_ROCK
	dbw 31, TOXIC
	dbw 34, COSMIC_POWER
	dbw 37, POWER_GEM
	dbw 40, SLUDGE_WAVE
	dbw 43, SIGNAL_BEAM
	dbw 46, GIGA_DRAIN
	dbw 50, INGRAIN
	dbw 55, MIRROR_COAT
	dbw 60, EARTHPOWER
	db 0 ; no more level-up moves

Tentacruel2EvosAttacks:
	db 0 ; no more evolutions
	learnset_of Tentacool2

Ponyta2EvosAttacks:
	dbww EVOLVE_ITEM, DAWN_STONE, GPONYTA
	dbww EVOLVE_ITEM, FIRE_STONE, PONYTA
	dbbw EVOLVE_LEVEL, 30, RAPIDASH2
	db 0 ; no more evolutions
Ponyta2Learnset:
	dbw 1, THUNDERSHOCK
	dbw 1, GROWL
	dbw 4, TAIL_WHIP
	dbw 7, THUNDER_WAVE
	dbw 10, QUICK_ATTACK
	dbw 13, TWISTER
	dbw 16, DOUBLE_KICK
	dbw 19, SHOCK_WAVE
	dbw 22, SPARK
	dbw 25, AGILITY
	dbw 28, CHARGE_BEAM
	dbw 31, DRAGONBREATH
	dbw 34, RAIN_DANCE
	dbw 37, DISCHARGE
	dbw 40, THUNDERBOLT
	dbw 43, CHARGE
	dbw 46, CALM_MIND
	dbw 49, ELECTRO_BALL
	dbw 52, MORNING_SUN
	dbw 55, EXTREMESPEED
	dbw 60, THUNDER
	dbw 65, HURRICANE
	dbw 70, ZAP_CANNON
	db 0 ; no more level-up moves

Rapidash2EvosAttacks:
	dbww EVOLVE_ITEM, DAWN_STONE, GRAPIDASH
	dbww EVOLVE_ITEM, FIRE_STONE, RAPIDASH
	db 0 ; no more evolutions
	learnset_of Ponyta2

Vulpix2EvosAttacks:
    dbbw EVOLVE_LEVEL, 30, NINETALES2
	dbww EVOLVE_ITEM, FIRE_STONE, VULPIX
	dbww EVOLVE_ITEM, ICE_STONE, AVULPIX
	db 0 ; no more evolutions
Vulpix2Learnset:
	dbw 1, BUBBLE
	dbw 1, EMBER
	dbw 1, TAIL_WHIP
	dbw 1, HOWL
	dbw 1, MEMENTO
	dbw 4, QUICK_ATTACK
	dbw 7, DISABLE
	dbw 10, ACID
	dbw 13, WATER_PULSE
	dbw 16, FIRE_SPIN
	dbw 19, WILLOWISP
	dbw 22, BUBBLEBEAM
	dbw 25, HEX
	dbw 27, ACID_SPRAY
	dbw 28, RAIN_DANCE
	dbw 31, VENOSHOCK
	dbw 34, HYPNOSIS
	dbw 37, AQUA_RING
	dbw 40, SCALD
	dbw 43, FLAMETHROWER
	dbw 46, SLUDGE_WAVE
	dbw 49, CALM_MIND
	dbw 52, DESTINY_BOND
	dbw 55, MIST_BALL
	dbw 60, FIRE_BLAST
	dbw 65, HYDRO_PUMP
	dbw 70, HEAT_WAVE
	db 0 ; no more level-up moves

Ninetales2EvosAttacks:
	dbww EVOLVE_ITEM, FIRE_STONE, NINETALES
	dbww EVOLVE_ITEM, ICE_STONE, ANINETALES 
	db 0 ; no more evolutions
	learnset_of Vulpix2

Abra2EvosAttacks:
	dbbw EVOLVE_LEVEL, 16, KADABRA2
	dbww EVOLVE_ITEM, SUN_STONE, ABRA
	db 0 ; no more evolutions
Abra2Learnset:
	dbw 1, TELEPORT
	dbw 1, CONFUSION
	dbw 1, PARTING_SHOT
	dbw 5, HYPNOSIS
	dbw 9, SNARL
	dbw 11, ENERVATE
	dbw 13, DISABLE
	dbw 16, PSYBEAM
	dbw 19, TAUNT
	dbw 22, NIGHTMARE
	dbw 25, LIGHT_SCREEN
	dbw 28, ANCIENTPOWER
	dbw 31, SPITE
	dbw 34, CALM_MIND
	dbw 37, DARK_PULSE
	dbw 40, SHADOW_BALL
	dbw 43, PSYCHIC_M
	dbw 46, MEDITATE
	dbw 49, DESTINY_BOND
	dbw 52, MOONBLAST
	dbw 55, MIRROR_COAT
	dbw 60, DREAM_EATER
	dbw 65, FUTURE_SIGHT
	db 0 ; no more level-up moves

HanamoleEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, ABSORB
	dbw 1, TAIL_WHIP
	dbw 1, AROMATIC_MIST
	dbw 5, MUD_SLAP
	dbw 9, TWISTER
	dbw 13, LEECH_SEED
	dbw 17, STUN_SPORE
	dbw 21, MEGA_DRAIN
	dbw 24, COTTON_SPORE
	dbw 27, MAGICAL_LEAF
	dbw 30, CHARM
	dbw 33, DRAGONBREATH
	dbw 36, SYNTHESIS
	dbw 39, GIGA_DRAIN
	dbw 42, EARTHPOWER
	dbw 45, SUNNY_DAY
	dbw 48, HEAL_BELL
	dbw 51, CALM_MIND
	dbw 54, LIGHT_SCREEN
	dbw 57, INGRAIN
	dbw 60, SOLARBEAM
	db 0 ; no more level-up moves

HonobeaEvosAttacks:
	dbbw EVOLVE_LEVEL, 16, BORUBEA
	db 0 ; no more evolutions
HonobeaLearnset:
	dbw 1, SCRATCH
	dbw 1, GROWL
	dbw 4, EMBER
	dbw 4, HOWL
	dbw 7, FURY_SWIPES
	dbw 10, METAL_CLAW
	dbw 13, ROCK_SMASH
	dbw 16, FLAME_CHARGE
	dbw 19, MACH_PUNCH
	dbw 22, FIRE_FANG
	dbw 25, SCARY_FACE
	dbw 28, FIRE_PUNCH
	dbw 31, BRICK_BREAK
	dbw 34, SLASH
	dbw 36, BULK_UP
	dbw 39, THUNDERPUNCH
	dbw 42, ICE_PUNCH
	dbw 45, FACADE
	dbw 48, DRAIN_PUNCH
	dbw 51, ROAR
	dbw 54, BELLY_DRUM
	dbw 57, CROSS_CHOP
	dbw 60, HEAT_CRASH
	dbw 64, DYNAMICPUNCH
	dbw 68, FIRE_BLAST
	dbw 72, BLAST_BURN
	db 0 ; no more level-up moves

BorubeaEvosAttacks:
	dbbw EVOLVE_LEVEL, 36, DYNABEA
	db 0 ; no more evolutions
	learnset_of Honobea

DynabeaEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Honobea

KurusuEvosAttacks:
	dbbw EVOLVE_LEVEL, 18, AKUA
	db 0 ; no more evolutions
KurusuLearnset:
	dbw 1, BUBBLE
	dbw 1, TAIL_WHIP
	dbw 4, GROWL
	dbw 7, WATER_GUN
	dbw 10, BITE
	dbw 13, ICY_WIND
	dbw 15, LIFE_DEW
	dbw 16, WATER_PULSE
	dbw 18, AQUA_RING
	dbw 21, BUBBLEBEAM
	dbw 24, AGILITY
	dbw 27, AURORA_BEAM
	dbw 30, WHIRLPOOL
	dbw 33, RAIN_DANCE
	dbw 36, SCALD
	dbw 39, MIRROR_COAT
	dbw 40, MIST_BALL
	dbw 42, SURF
	dbw 45, ICE_BEAM
	dbw 48, CALM_MIND
	dbw 51, REST
	dbw 54, HAZE
	dbw 57, FREEZE_DRY
	dbw 60, HYDRO_PUMP
	dbw 66, BLIZZARD
	dbw 72, HYDRO_CANNON
	db 0 ; no more level-up moves

AkuaEvosAttacks:
	dbbw EVOLVE_LEVEL, 36, AKUERIA
	db 0 ; no more evolutions
	learnset_of Kurusu

AkueriaEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Kurusu

HaneeiEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, ASTONISH
	dbw 1, BUBBLE
	dbw 1, MEMENTO
	dbw 1, TAILWIND
	dbw 5, WATER_GUN
	dbw 9, CONFUSE_RAY
	dbw 13, NIGHT_SHADE
	dbw 17, HYPNOSIS
	dbw 20, HEX
	dbw 23, BUBBLEBEAM
	dbw 26, WILLOWISP
	dbw 29, CURSE
	dbw 32, PAIN_SPLIT
	dbw 35, DREAM_EATER
	dbw 38, SCALD
	dbw 41, MIST_BALL
	dbw 44, SHADOW_BALL
	dbw 47, SURF
	dbw 50, HAZE
	dbw 53, REST
	dbw 56, DESTINY_BOND
	dbw 58, BATON_PASS
	dbw 60, HYDRO_PUMP
	db 0 ; no more level-up moves

Chikorita2EvosAttacks:
	dbbw EVOLVE_LEVEL, 16, BAYLEEF2
	dbww EVOLVE_ITEM, LEAF_STONE, CHIKORITA
	db 0 ; no more evolutions
Chikorita2Learnset:
	dbw 1, TACKLE
	dbw 1, GROWL
	dbw 1, HEAL_PULSE
	dbw 1, JUNGLE_HEALING
	dbw 4, BUBBLE
	dbw 7, ABSORB
	dbw 10, LEECH_SEED
	dbw 13, MAGICAL_LEAF
	dbw 16, BUBBLEBEAM
	dbw 19, AQUA_RING
	dbw 20, LIFE_DEW
	dbw 22, RAZOR_LEAF
	dbw 25, SYNTHESIS
	dbw 28, RAIN_DANCE
	dbw 31, SUNNY_DAY
	dbw 32, GRASSY_TERRAIN
	dbw 34, AURORA_BEAM
	dbw 37, SAFEGUARD
	dbw 40, GIGA_DRAIN
	dbw 43, SCALD
	dbw 46, COSMIC_POWER
	dbw 49, CALM_MIND
	dbw 52, MIST_BALL
	dbw 55, RECOVER
	dbw 58, ICE_BEAM
	dbw 61, MIRROR_COAT
	dbw 64, SOLARBEAM
	dbw 68, HYDRO_PUMP
	dbw 72, FRENZY_PLANT
	db 0 ; no more level-up moves

KotoraEvosAttacks:
	dbbw EVOLVE_LEVEL, 30, RAITORA
	db 0 ; no more evolutions
KotoraLearnset:
	dbw 1, THUNDERSHOCK
	dbw 1, GROWL
	dbw 1, BITE
	dbw 1, FAKE_OUT
	dbw 4, HOWL
	dbw 5, QUICK_ATTACK
	dbw 9, THUNDER_WAVE
	dbw 13, SPARK
	dbw 17, SNARL
	dbw 20, THUNDER_FANG
	dbw 23, FAINT_ATTACK
	dbw 26, ICE_FANG
	dbw 29, FIRE_FANG
	dbw 30, CRUNCH
	dbw 33, VOLT_SWITCH
	dbw 36, POISON_FANG
	dbw 39, SUCKER_PUNCH
	dbw 42, THUNDERBOLT
	dbw 45, DARK_PULSE
	dbw 48, DRAGON_DANCE
	dbw 51, PLAY_ROUGH
	dbw 55, KNOCK_OFF
	dbw 60, SHOCKSLAM
	dbw 65, THUNDER
	dbw 70, VOLT_TACKLE
	db 0 ; no more level-up moves

RaitoraEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Kotora

AshibombEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, WATER_GUN
	dbw 1, GROWL
	dbw 1, FAKE_OUT
	dbw 1, HELPING_HAND
	dbw 4, EMBER
	dbw 7, TAIL_WHIP
	dbw 10, AQUA_JET
	dbw 13, ENCORE
	dbw 16, FLAME_CHARGE
	dbw 19, FIRE_SPIN
	dbw 22, WILLOWISP
	dbw 25, BUBBLEBEAM
	dbw 28, AQUA_RING
	dbw 31, MYSTICAL_FIRE
	dbw 34, REST
	dbw 37, MIRROR_COAT
	dbw 40, FLAMETHROWER
	dbw 43, LAVA_PLUME
	dbw 46, PERISH_SONG
	dbw 50, AMNESIA
	dbw 55, SAFEGUARD
	dbw 60, HYDRO_PUMP
	dbw 65, FIRE_BLAST
	dbw 70, MEGAHORN
	db 0 ; no more level-up moves

SunbouEvosAttacks:
	dbbw EVOLVE_LEVEL, 30, IKARI
	db 0 ; no more evolutions
SunbouLearnset:
	dbw 1, CLAMP
	dbw 1, WATER_GUN
	dbw 1, WIDE_GUARD
	dbw 5, BITE
	dbw 9, METAL_CLAW
	dbw 13, AQUA_JET
	dbw 17, ICE_FANG
	dbw 21, FIRE_FANG
	dbw 24, AGILITY
	dbw 27, RAZORSHELL
	dbw 30, VICEGRIP
	dbw 33, THUNDER_FANG
	dbw 36, RAIN_DANCE
	dbw 39, WATERFALL
	dbw 42, CRUNCH
	dbw 45, DRAGON_DANCE
	dbw 48, HEAVY_SLAM
	dbw 52, AQUA_TAIL
	dbw 60, IRON_TAIL
	db 0 ; no more level-up moves

IkariEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Sunbou

RoseradeEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Roselia

AmbipomEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Aipom

MismagiusEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Misdreavus

LickilickyEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Lickitung

RhyperiorEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Rhyhorn

YanmegaEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Yanma

ProbopassEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Nosepass

DusknoirEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Duskull

MrRimeEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, POUND
	dbw 1, BARRIER
	dbw 1, PIXIE_DUST
	dbw 1, MISTY_TERRAIN
	dbw 4, CONFUSION
	dbw 7, DOUBLESLAP
	dbw 10, RAPID_SPIN
	dbw 13, PSYWAVE
	dbw 16, ENCORE
	dbw 19, DIZZY_PUNCH
	dbw 22, MEDITATE
	dbw 25, PSYBEAM
	dbw 28, LIGHT_SCREEN
	dbw 31, REFLECT
	dbw 34, SUBSTITUTE
	dbw 37, ICY_WIND
	dbw 40, PSYCHIC_M
	dbw 43, FREEZE_DRY
	dbw 45, TRICK_ROOM
	dbw 46, ICE_BEAM
	dbw 50, MOONBLAST
	dbw 55, CALM_MIND
	dbw 60, RECOVER
	dbw 65, BLIZZARD
	dbw 70, FUTURE_SIGHT
	db 0 ; no more level-up moves

UrsalunaEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Teddiursa

FarigirafEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Girafarig

SirfetchdEvosAttacks:
	db 0 ; no more evolutions
	learnset_of FarfetchD

FroslassxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Froslass

GorochuEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, THUNDERSHOCK
	dbw 1, GROWL
	dbw 1, TAIL_WHIP
	dbw 1, QUICK_ATTACK
	dbw 1, FAKE_OUT
	dbw 5, THUNDER_WAVE
	dbw 9, TWISTER
	dbw 13, SPARK
	dbw 16, FEINT
	dbw 17, CHARGE_BEAM
	dbw 21, BREAKING_SWIPE
	dbw 25, ELECTRO_BALL
	dbw 28, AGILITY
	dbw 31, DRAGONBREATH
	dbw 34, VOLT_SWITCH
	dbw 37, DRAGON_CLAW
	dbw 40, THUNDERBOLT
	dbw 43, BRICK_BREAK
	dbw 46, DRAGON_DANCE
	dbw 49, KNOCK_OFF
	dbw 52, SURF
	dbw 55, DISCHARGE
	dbw 60, SHOCKSLAM
	dbw 65, THUNDER
	dbw 70, OUTRAGE
	dbw 75, VOLT_TACKLE
	db 0 ; no more level-up moves

Totodile2EvosAttacks:
	dbbw EVOLVE_LEVEL, 18, CROCONAW2
	db 0 ; no more evolutions
Totodile2Learnset:
	dbw 1, SCRATCH
	dbw 1, LEER
	dbw 4, WATER_GUN
	dbw 7, THUNDERSHOCK
	dbw 10, BITE
	dbw 13, THUNDER_WAVE
	dbw 16, WATER_PULSE
	dbw 19, SHOCK_WAVE
	dbw 22, BUBBLEBEAM
	dbw 25, CHARGE_BEAM
	dbw 28, THUNDER_FANG
	dbw 31, SNARL
	dbw 34, CHARGE
	dbw 37, MIST_BALL
	dbw 40, THUNDERBOLT
	dbw 43, CALM_MIND
	dbw 46, SCALD
	dbw 49, RAIN_DANCE
	dbw 52, ICE_BEAM
	dbw 55, VOLT_SWITCH
	dbw 58, DARK_PULSE
	dbw 62, THUNDER
	dbw 66, HYDRO_PUMP
	dbw 70, HYDRO_CANNON
	db 0 ; no more level-up moves

Croconaw2EvosAttacks:
	dbbw EVOLVE_LEVEL, 30, FERALIGATR2
	db 0 ; no more evolutions
	learnset_of Totodile2

Feraligatr2EvosAttacks:
	db 0 ; no more evolutions
	learnset_of Totodile2

Cyndaquil2EvosAttacks:
	dbbw EVOLVE_LEVEL, 14, QUILAVA2
	db 0 ; no more evolutions
Cyndaquil2Learnset:
	dbw 1, TACKLE
	dbw 1, LEER
	dbw 1, HOWL
	dbw 1, PARTING_SHOT
	dbw 4, EMBER
	dbw 7, BITE
	dbw 10, SMOKESCREEN
	dbw 13, QUICK_ATTACK
	dbw 16, SNARL
	dbw 19, FLAME_CHARGE
	dbw 22, FAINT_ATTACK
	dbw 25, FIRE_FANG
	dbw 28, COUP_DE_GRACE
	dbw 31, KNOCK_OFF
	dbw 34, FLAME_WHEEL
	dbw 36, CRUNCH
	dbw 39, SUCKER_PUNCH
	dbw 42, DARK_PULSE
	dbw 45, FLAMETHROWER
	dbw 48, NIGHT_SLASH
	dbw 51, DRAGON_DANCE
	dbw 54, WILLOWISP
	dbw 57, BLAZE_KICK
	dbw 60, FIRE_BLAST
	dbw 64, THRASH
	dbw 68, BEAT_UP
	dbw 72, BLAST_BURN
	db 0 ; no more level-up moves

Quilava2EvosAttacks:
	dbbw EVOLVE_LEVEL, 36, TYPHLOSION2
	db 0 ; no more evolutions
	learnset_of Cyndaquil2

Typhlosion2EvosAttacks:
	db 0 ; no more evolutions
	learnset_of Cyndaquil2

Kadabra2EvosAttacks:
	dbbw EVOLVE_LEVEL, 42, ALAKAZAM2
	dbww EVOLVE_ITEM, SUN_STONE, KADABRA
	db 0 ; no more evolutions
	learnset_of Abra2

Alakazam2EvosAttacks:
	dbww EVOLVE_ITEM, SUN_STONE, ALAKAZAM
	db 0 ; no more evolutions
	learnset_of Abra2

Skarmory2EvosAttacks:
	db 0 ; no more evolutions
	learnset_of Skarmory

ENDSECTION