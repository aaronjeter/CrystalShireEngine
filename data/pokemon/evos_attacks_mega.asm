SECTION "Evolutions and Attacks Mega", ROMX

EvosAttacksPointersMega::
	dw Bayleef2EvosAttacks
	dw Meganium2EvosAttacks
	dw DragonitexEvosAttacks
	dw DragoniteyEvosAttacks
	dw VenusaurxEvosAttacks
	dw CharizardxEvosAttacks
	dw CharizardyEvosAttacks
	dw BlastoisexEvosAttacks
	dw BeedrillxEvosAttacks
	dw AlakazamxEvosAttacks
	dw SlowbroxEvosAttacks
	dw GengarxEvosAttacks
	dw PinsirxEvosAttacks
	dw GyaradosxEvosAttacks
	dw AerodactylxEvosAttacks
	dw AmpharosxEvosAttacks
	dw SteelixxEvosAttacks
	dw ScizorxEvosAttacks
	dw HeracrossxEvosAttacks
	dw HoundoomxEvosAttacks
	dw TyranitarxEvosAttacks
	dw AggronxEvosAttacks
	dw CameruptxEvosAttacks
	dw AltariaxEvosAttacks
	dw AbsolxEvosAttacks
	dw GlaliexEvosAttacks
	dw SalamencexEvosAttacks
	dw MetagrossxEvosAttacks
	dw KinglerxEvosAttacks
	dw TropiusxEvosAttacks
	dw SwalotxEvosAttacks
	dw FlygonxEvosAttacks
	dw ChimechoxEvosAttacks
	dw VictreebelxEvosAttacks
	dw UnownxEvosAttacks	
	dw ButterfreexEvosAttacks
	dw LedianxEvosAttacks
	dw MagcargoxEvosAttacks
	dw SceptilexEvosAttacks
	dw BlazikenxEvosAttacks
	dw SwampertxEvosAttacks
	dw GardevoirxEvosAttacks
	dw PidgeotxEvosAttacks
	dw MercuryEvosAttacks
	dw VenusEvosAttacks
	dw MarsEvosAttacks
	dw JupiterEvosAttacks
.IndirectEnd::

Bayleef2EvosAttacks:
	dbbw EVOLVE_LEVEL, 32, MEGANIUM2
	dbww EVOLVE_ITEM, LEAF_STONE, BAYLEEF
	db 0 ; no more evolutions
	learnset_of Chikorita2

Meganium2EvosAttacks:
	dbww EVOLVE_ITEM, LEAF_STONE, MEGANIUM
	db 0 ; no more evolutions
	learnset_of Chikorita2

DragonitexEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Dragonite

DragoniteyEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, WING_ATTACK
	dbw 1, WRAP
	dbw 1, LEER
	dbw 4, THUNDER_WAVE
	dbw 8, TWISTER
	dbw 12, AQUA_JET
	dbw 16, WATER_PULSE
	dbw 20, DRAGON_RAGE
	dbw 24, SLAM
	dbw 28, AGILITY
	dbw 31, AQUA_TAIL
	dbw 34, SAFEGUARD
	dbw 37, DRAGONBREATH
	dbw 40, DRAGON_CLAW
	dbw 43, CRUNCH
	dbw 46, EXTREMESPEED
	dbw 50, DETECT
	dbw 55, DRAGON_DANCE
	dbw 60, OUTRAGE
	dbw 65, HYPER_BEAM
	dbw 70, SKY_ATTACK
	dbw 75, HYPER_VOICE
	dbw 78, FAERIEGLEAM
	dbw 80, SCALD
	db 0 ; no more level-up moves

VenusaurxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Bulbasaur

CharizardxEvosAttacks:
	db 0 ; no more evolutions	
	dbw 1, SCRATCH
	dbw 1, GROWL
	dbw 4, EMBER
	dbw 7, SMOKESCREEN
	dbw 10, METAL_CLAW
	dbw 13, SCARY_FACE
	dbw 16, FLAME_CHARGE
	dbw 20, DRAGON_RAGE
	dbw 22, FIRE_FANG
	dbw 25, FIRE_SPIN
	dbw 28, BREAKING_SWIPE
	dbw 31, AIR_CUTTER
	dbw 34, ACROBATICS
	dbw 37, MYSTICAL_FIRE
	dbw 40, FLAMETHROWER
	dbw 43, DRAGONBREATH
	dbw 46, DRAGON_CLAW
	dbw 49, DRAGON_DANCE
	dbw 52, SUNNY_DAY
	dbw 55, SOLARBEAM
	dbw 58, HEAT_CRASH
	dbw 61, FIRE_BLAST
	dbw 64, OUTRAGE
	dbw 68, HURRICANE
	dbw 72, HEAT_WAVE
	dbw 76, BLAST_BURN
	dbw 80, SACRED_FIRE
	db 0 ; no more level-up moves

CharizardyEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, SCRATCH
	dbw 1, GROWL
	dbw 4, EMBER
	dbw 7, SMOKESCREEN
	dbw 10, METAL_CLAW
	dbw 13, SCARY_FACE
	dbw 16, FLAME_CHARGE
	dbw 20, DRAGON_RAGE
	dbw 22, FIRE_FANG
	dbw 25, FIRE_SPIN
	dbw 28, BREAKING_SWIPE
	dbw 31, AIR_CUTTER
	dbw 34, ACROBATICS
	dbw 37, MYSTICAL_FIRE
	dbw 40, FLAMETHROWER
	dbw 43, DRAGONBREATH
	dbw 46, DRAGON_CLAW
	dbw 49, DRAGON_DANCE
	dbw 52, SUNNY_DAY
	dbw 55, SOLARBEAM
	dbw 58, HEAT_CRASH
	dbw 61, FIRE_BLAST
	dbw 64, OUTRAGE
	dbw 68, HURRICANE
	dbw 72, HEAT_WAVE
	dbw 76, BLAST_BURN
	dbw 78, SKY_ATTACK
	dbw 80, SACRED_FIRE
	db 0 ; no more level-up moves

BlastoisexEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Squirtle

BeedrillxEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, STRING_SHOT
	dbw 1, POISON_STING
	dbw 10, FURY_ATTACK
	dbw 13, QUICK_ATTACK
	dbw 16, TWINEEDLE
	dbw 19, FOCUS_ENERGY
	dbw 22, PURSUIT
	dbw 25, KNOCK_OFF
	dbw 28, ACROBATICS
	dbw 31, U_TURN
	dbw 34, POISON_JAB
	dbw 37, SWORDS_DANCE
	dbw 40, NIGHT_SLASH
	dbw 43, SUCKER_PUNCH
	dbw 46, COUP_DE_GRACE
	dbw 49, DRAGON_DANCE
	dbw 52, TOXIC
	dbw 55, BRICK_BREAK
	dbw 58, DOUBLE_EDGE
	dbw 61, MEGAHORN
	dbw 65, EXTREMESPEED
	dbw 75, BEAT_UP
	db 0 ; no more level-up moves

AlakazamxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Abra

SlowbroxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Slowpoke

GengarxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Gastly

PinsirxEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, SCRATCH
	dbw 1, HARDEN
	dbw 4, FOCUS_ENERGY
	dbw 7, BIND
	dbw 10, FURY_ATTACK
	dbw 13, SEISMIC_TOSS
	dbw 16, TWINEEDLE
	dbw 19, FALSE_SWIPE
	dbw 22, PURSUIT
	dbw 25, KNOCK_OFF
	dbw 28, SLASH
	dbw 31, FURY_CUTTER
	dbw 34, SWORDS_DANCE
	dbw 37, VITAL_THROW
	dbw 40, VICEGRIP
	dbw 43, THRASH
	dbw 46, SUBMISSION
	dbw 50, DRAGON_DANCE
	dbw 55, MEGAHORN
	dbw 60, DOUBLE_EDGE
	dbw 65, GUILLOTINE
	dbw 70, SKY_ATTACK
	db 0 ; no more level-up moves

GyaradosxEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, TACKLE
	dbw 1, LEER
	dbw 1, TWISTER
	dbw 1, THRASH
	dbw 20, BITE
	dbw 23, AQUA_JET
	dbw 26, SCARY_FACE
	dbw 29, ICE_FANG
	dbw 32, AQUA_TAIL
	dbw 35, FIRE_FANG
	dbw 38, THUNDER_FANG
	dbw 41, RAIN_DANCE
	dbw 44, DRAGON_CLAW
	dbw 47, CRUNCH
	dbw 50, DRAGON_DANCE
	dbw 55, HYDRO_PUMP
	dbw 60, HYPER_BEAM
	dbw 65, OUTRAGE
	dbw 70, BEAT_UP
	db 0 ; no more level-up moves

AerodactylxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Aerodactyl

AmpharosxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Mareep

SteelixxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Onix

ScizorxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Scizor

HeracrossxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Heracross

HoundoomxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Houndour

TyranitarxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Larvitar

AggronxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Aron

CameruptxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Numel

AltariaxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Swablu

AbsolxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Absol

GlaliexEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Snorunt

SalamencexEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Bagon

MetagrossxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Beldum

KinglerxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Krabby

TropiusxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Tropius

SwalotxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Gulpin

FlygonxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Trapinch

ChimechoxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Chimecho

VictreebelxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Bellsprout

UnownxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Unown

ButterfreexEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Butterfree

LedianxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Ledyba

MagcargoxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Slugma

SceptilexEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Treecko

BlazikenxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Torchic

SwampertxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Mudkip

GardevoirxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Ralts

PidgeotxEvosAttacks:
	db 0 ; no more evolutions
	learnset_of Pidgey

MercuryEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, BUBBLE
	dbw 1, POWDER_SNOW
	dbw 5, GROWL
	dbw 9, PIXIE_DUST
	dbw 13, WATER_PULSE
	dbw 17, FROSTBITE
	dbw 20, LIFE_DEW
	dbw 21, AQUA_RING
	dbw 24, BUBBLEBEAM
	dbw 27, AURORA_BEAM
	dbw 30, DRAININGKISS
	dbw 33, RAIN_DANCE
	dbw 34, MISTY_TERRAIN
	dbw 36, RECOVER
	dbw 39, CALM_MIND
	dbw 42, SCALD
	dbw 45, MIST_BALL
	dbw 48, ICE_BEAM
	dbw 50, AURORA_VEIL
	dbw 51, HEAL_BELL
	dbw 54, SAFEGUARD
	dbw 57, FAERIEGLEAM
	dbw 60, HYDRO_PUMP
	dbw 65, BLIZZARD
	dbw 70, MOONBLAST
	db 0 ; no more level-up moves

VenusEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, SAND_ATTACK
	dbw 1, LEECH_SEED
	dbw 1, JUNGLE_HEALING
	dbw 5, VINE_WHIP
	dbw 9, ROCK_THROW
	dbw 13, MUD_SLAP
	dbw 17, STUN_SPORE
	dbw 21, BULLDOZE
	dbw 24, NEEDLE_ARM
	dbw 27, ROCK_TOMB
	dbw 28, STEALTH_ROCK
	dbw 30, SPIKES
	dbw 33, SANDSTORM
	dbw 34, GRASSY_TERRAIN
	dbw 36, RECOVER
	dbw 39, BULK_UP
	dbw 42, SWORDS_DANCE
	dbw 45, EARTHQUAKE
	dbw 48, LEAF_BLADE
	dbw 51, HEAL_BELL
	dbw 54, ROCK_SLIDE
	dbw 57, TOXIC
	dbw 60, PETAL_DANCE
	dbw 65, STONE_EDGE
	dbw 70, FISSURE
	db 0 ; no more level-up moves

MarsEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, EMBER
	dbw 1, TWISTER
	dbw 1, HOWL
	dbw 5, GROWL
	dbw 9, SMOKESCREEN
	dbw 13, DRAGON_RAGE
	dbw 17, WILLOWISP
	dbw 21, FIRE_SPIN
	dbw 24, SNARL
	dbw 27, MYSTICAL_FIRE
	dbw 30, REFLECT
	dbw 33, SUNNY_DAY
	dbw 36, RECOVER
	dbw 39, CALM_MIND
	dbw 42, DRAGONBREATH
	dbw 45, FLAMETHROWER
	dbw 48, DARK_PULSE
	dbw 51, LIGHT_SCREEN
	dbw 54, LAVA_PLUME
	dbw 57, SOLARBEAM
	dbw 60, FIRE_BLAST
	dbw 65, HEAT_WAVE
	db 0 ; no more level-up moves

JupiterEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, THUNDERSHOCK
	dbw 1, GUST
	dbw 5, GROWL
	dbw 9, CONFUSION
	dbw 13, THUNDER_WAVE
	dbw 17, SHOCK_WAVE
	dbw 21, AIR_CUTTER
	dbw 24, PSYBEAM
	dbw 27, CHARGE_BEAM
	dbw 30, LIGHT_SCREEN
	dbw 30, TAILWIND
	dbw 33, RAIN_DANCE
	dbw 36, RECOVER
	dbw 39, CALM_MIND
	dbw 42, THUNDERBOLT
	dbw 45, RAZOR_WIND
	dbw 48, PSYCHIC_M
	dbw 51, CHARGE
	dbw 54, DISCHARGE
	dbw 57, AGILITY
	dbw 60, THUNDER
	dbw 65, HURRICANE
	dbw 75, AEROBLAST
	db 0 ; no more level-up moves

ENDSECTION