	compress_descriptions

AbilityDescriptions:
; entries correspond to ABILITY_* constants
	table_width 2
	dw NoAbilityDesc
	dw DrizzleDesc
	dw DroughtDesc
	dw SandStreamDesc
	dw SnowWarningDesc
	dw IntimidateDesc
	dw MystifyDesc
	dw SnareDesc
	dw HasteDesc
	dw AimDesc
	dw FocusDesc
	dw VeiledDesc
	dw InvisibleWallDesc
	dw ImpostorDesc
	dw DebrisDesc
	dw DauntDesc
	dw LevitateDesc
	dw WaterproofDesc
	dw ElementalFistDesc
	dw ElementalFangDesc
	dw ElementalBladeDesc
	dw StabilityDesc
	dw RegenerationDesc
	dw RainDishDesc
	dw SunbaskDesc
	dw SandBodyDesc
	dw IceBodyDesc
	dw SwiftSwimDesc
	dw ChlorophyllDesc
	dw SandRushDesc
	dw SlushRushDesc
	dw ThickFatDesc
	dw DurableDesc
	dw PranksterDesc
	dw SereneGraceDesc
	dw TechnicianDesc
	dw GutsDesc
	dw ShedSkinDesc
	dw StaticDesc
	dw FlameBodyDesc
	dw PoisonPointDesc
	dw FrigidDesc
	dw EffectSporeDesc
	dw MagicGuardDesc
	dw ClearBodyDesc
	dw SharpnessDesc
	dw IronFistDesc
	dw StrongJawDesc
	dw LimberDesc
	dw InsomniaDesc
	dw ImmunityDesc
	dw WaterVeilDesc
	dw MagmaArmorDesc
	dw OwnTempoDesc
	dw InnerFocusDesc
	dw MultiscaleDesc
	dw BlazeDesc
	dw TorrentDesc
	dw OvergrowDesc
	dw SwarmDesc
	dw ToughClawsDesc
	dw ShieldDustDesc
	dw RoughSkinDesc
	dw RockHeadDesc
	dw GaleWingsDesc
	dw LightningRodDesc
	dw StormDrainDesc
	dw KeenEyeDesc
	dw SpeedBoostDesc
	dw SniperDesc
	dw InsulatedDesc
	dw PlusDesc
	dw MinusDesc
	dw TelepathyDesc
	dw AirLockDesc
	dw FriendGuardDesc
	dw WaterAbsorbDesc
	dw VoltAbsorbDesc
	dw SapSipperDesc
	dw FlashFireDesc
	dw SturdyDesc
	dw IronBarbsDesc
	dw CloudNineDesc
	dw NaturalCureDesc
	dw PoisonTouchDesc
	dw CuteCharmDesc
	dw GooeyDesc
	dw MoldBreakerDesc
	dw RegeneratorDesc
	dw PixilateDesc
	dw GalvanizeDesc
	dw AerilateDesc
	dw RefrigerateDesc
	dw DragonizeDesc
	dw NormalizeDesc
	dw ImmolateDesc
	dw HydrateDesc
	dw ContaminateDesc
	dw VerdifyDesc
	dw HydrationDesc
	dw TintedLensDesc
	dw ScrappyDesc
	dw SheerForceDesc
	dw ShadowTagDesc
	dw ArenaTrapDesc
	dw MagnetPullDesc
	dw BattleArmorDesc
	dw SynchronizeDesc
	dw ShellArmorDesc
	dw PoisonHealDesc
	dw ElectricSurgeDesc
	dw GrassySurgeDesc
	dw MistySurgeDesc
	dw PsychicSurgeDesc
	assert_table_length NUM_ABILITIES

NoAbilityDesc:
	desc  "No special"
	next  "ability.@"

DroughtDesc:
	desc  "Causes harsh sun"
	next  "upon entrance.@"

DrizzleDesc:
	desc  "Causes heavy rain"
	next  "upon entrance.@"

SandStreamDesc:
	desc  "Causes a sandstorm"
	next  "upon entrance.@"

SnowWarningDesc:
	desc  "Makes it snow"
	next  "upon entrance.@"

IntimidateDesc:
	desc  "Cuts the foe's"
	next  "Attack.@"

MystifyDesc:
	desc  "Cuts the foe's"
	next  "Sp. Atk.@"

SnareDesc:
	desc  "Cuts the foe's"
	next  "Speed.@"

LevitateDesc:
	desc  "Protects against"
	next  "Ground moves.@"

WaterproofDesc:
	desc  "Protects against"
	next  "Water moves.@"

ElementalFistDesc:
	desc  "Boosts off-type"
	next  "Punch moves.@"

ElementalFangDesc:
	desc  "Boosts off-type"
	next  "Fang moves.@"

ElementalBladeDesc:
	desc  "Boosts off-type"
	next  "Slice moves.@"

StabilityDesc:
	desc  "Boosts same-type"
	next  "Attack moves.@"

RegenerationDesc:
	desc  "Heals a little"
	next  "each turn.@"

RainDishDesc:
	desc  "Heals during"
	next  "Rain.@"

SunbaskDesc:
	desc  "Heals during"
	next  "Sun.@"

SandBodyDesc:
	desc  "Heals during"
	next  "Sandstorm.@"

IceBodyDesc:
	desc  "Heals during"
	next  "snow.@"

HasteDesc:
	desc  "Boosts speed"
	next  "upon entrance.@"

AimDesc:
	desc  "Boosts accuracy"
	next  "upon entrance.@"

FocusDesc:
	desc  "Boosts critial"
	next  "hit ratio.@"

VeiledDesc:
	desc  "Sets Safeguard"
	next  "on entrance.@"

InvisibleWallDesc:
	desc  "Sets Reflect"
	next  "on entrance.@"

ImpostorDesc:
	desc  "Uses Transform"
	next  "on entrance.@"

DebrisDesc:
	desc  "Scatters Spikes"
	next  "on entrance.@"

SwiftSwimDesc:
	desc  "Doubles Speed"
	next  "in Rain.@"

ChlorophyllDesc:
	desc  "Doubles Speed"
	next  "in Sun.@"

SandRushDesc:
	desc  "Doubles Speed"
	next  "in Sandstorm.@"

SlushRushDesc:
	desc  "Doubles Speed"
	next  "in snow.@"

DauntDesc:
	desc  "Cuts the foe's"
	next  "Def.@"

ThickFatDesc:
	desc  "Halves Fire and"
	next  "Ice damage taken.@"

DurableDesc:
	desc  "Weakens super-"
	next  "effective hits.@"

PranksterDesc:
	desc  "Gives priority to"
	next  "Status moves.@"

SereneGraceDesc:
	desc  "Doubles the odds"
	next  "of added effects.@"

TechnicianDesc:
	desc  "Boosts moves with"
	next  "60 power or less.@"

GutsDesc:
	desc  "Status boosts Atk"
	next  "and ignores burn.@"

ShedSkinDesc:
	desc  "May cure its own"
	next  "status each turn.@"

StaticDesc:
	desc  "Contact may"
	next  "paralyze attacker.@"

FlameBodyDesc:
	desc  "Contact may burn"
	next  "the attacker.@"

PoisonPointDesc:
	desc  "Contact may"
	next  "poison attacker.@"

MagicGuardDesc:
	desc  "Only takes damage"
	next  "from attacks.@"

ClearBodyDesc:
	desc  "Foes can't lower"
	next  "its stats.@"

FrigidDesc:
	desc  "Contact may"
	next  "frostbite foe.@"

EffectSporeDesc:
	desc  "Contact may cause"
	next  "PSN, PAR or SLP.@"

SharpnessDesc:
	desc  "Boosts slicing"
	next  "moves.@"

IronFistDesc:
	desc  "Boosts punching"
	next  "moves.@"

StrongJawDesc:
	desc  "Boosts biting"
	next  "moves.@"

LimberDesc:
	desc  "Prevents"
	next  "paralysis.@"

InsomniaDesc:
	desc  "Prevents"
	next  "sleep.@"

ImmunityDesc:
	desc  "Prevents"
	next  "poisoning.@"

WaterVeilDesc:
	desc  "Prevents"
	next  "burns.@"

MagmaArmorDesc:
	desc  "Prevents"
	next  "frostbite.@"

OwnTempoDesc:
	desc  "Prevents"
	next  "confusion.@"

InnerFocusDesc:
	desc  "Prevents"
	next  "flinching.@"

MultiscaleDesc:
	desc  "Halves damage"
	next  "while HP is full.@"

BlazeDesc:
	desc  "Powers up Fire"
	next  "moves in a pinch.@"

TorrentDesc:
	desc  "Powers up Water"
	next  "moves in a pinch.@"

OvergrowDesc:
	desc  "Powers up Grass"
	next  "moves in a pinch.@"

SwarmDesc:
	desc  "Powers up Bug"
	next  "moves in a pinch.@"

ToughClawsDesc:
	desc  "Boosts contact"
	next  "moves.@"

ShieldDustDesc:
	desc  "Blocks added"
	next  "effects of moves.@"

RoughSkinDesc:
	desc  "Hurts foes that"
	next  "make contact.@"

RockHeadDesc:
	desc  "Protects from"
	next  "recoil damage.@"

GaleWingsDesc:
	desc  "Gives priority to"
	next  "Flying moves.@"

LightningRodDesc:
	desc  "Draws in and"
	next  "absorbs Electric.@"

StormDrainDesc:
	desc  "Draws in and"
	next  "absorbs Water.@"

KeenEyeDesc:
	desc  "Raises accuracy;"
	next  "can't lose it.@"

SpeedBoostDesc:
	desc  "Raises Speed"
	next  "each turn.@"

SniperDesc:
	desc  "Crits more often"
	next  "and much harder.@"

InsulatedDesc:
	desc  "Halves Water and"
	next  "Electric damage.@"

PlusDesc:
	desc  "Ups Sp.Atk with a"
	next  "Plus/Minus ally.@"

MinusDesc:
	desc  "Ups Sp.Atk with a"
	next  "Plus/Minus ally.@"

TelepathyDesc:
	desc  "Avoids attacks"
	next  "from its ally.@"

AirLockDesc:
	desc  "Clears weather"
	next  "and blocks it.@"

FriendGuardDesc:
	desc  "Cuts damage done"
	next  "to its ally.@"

WaterAbsorbDesc:
	desc  "Heals when hit by"
	next  "Water moves.@"

VoltAbsorbDesc:
	desc  "Heals when hit by"
	next  "Electric moves.@"

SapSipperDesc:
	desc  "Grass moves raise"
	next  "its Attack.@"

FlashFireDesc:
	desc  "Fire moves raise"
	next  "its Sp.Atk.@"

SturdyDesc:
	desc  "Survives a hit"
	next  "at full HP.@"

IronBarbsDesc:
	desc  "Hurts foes that"
	next  "make contact.@"

CloudNineDesc:
	desc  "Clears weather"
	next  "and blocks it.@"

NaturalCureDesc:
	desc  "Heals status when"
	next  "switching out.@"

PoisonTouchDesc:
	desc  "May poison foes"
	next  "it touches.@"

CuteCharmDesc:
	desc  "Contact may cause"
	next  "infatuation.@"

GooeyDesc:
	desc  "Contact lowers"
	next  "the foe's Speed.@"

MoldBreakerDesc:
	desc  "Moves ignore the"
	next  "foe's abilities.@"

RegeneratorDesc:
	desc  "Heals 1/3 HP when"
	next  "switching out.@"

PixilateDesc:
	desc  "Normal moves"
	next  "become Fairy.@"

GalvanizeDesc:
	desc  "Normal moves"
	next  "become Electric.@"

AerilateDesc:
	desc  "Normal moves"
	next  "become Flying.@"

RefrigerateDesc:
	desc  "Normal moves"
	next  "become Ice.@"

DragonizeDesc:
	desc  "Normal moves"
	next  "become Dragon.@"

NormalizeDesc:
	desc  "All its moves"
	next  "become Normal.@"

ImmolateDesc:
	desc  "Normal moves"
	next  "become Fire.@"

HydrateDesc:
	desc  "Normal moves"
	next  "become Water.@"

ContaminateDesc:
	desc  "Normal moves"
	next  "become Poison.@"

VerdifyDesc:
	desc  "Normal moves"
	next  "become Grass.@"

HydrationDesc:
	desc  "Heals its status"
	next  "in the rain.@"

TintedLensDesc:
	desc  "Powers up"
	next  "resisted moves.@"

ScrappyDesc:
	desc  "Normal/Fighting"
	next  "moves hit Ghosts.@"

SheerForceDesc:
	desc  "No added effects,"
	next  "but more power.@"

ShadowTagDesc:
	desc  "Foes can't"
	next  "switch or flee.@"

ArenaTrapDesc:
	desc  "Grounded foes"
	next  "can't escape.@"

MagnetPullDesc:
	desc  "Steel-type foes"
	next  "can't escape.@"

BattleArmorDesc:
	desc  "Blocks critical"
	next  "hits.@"

SynchronizeDesc:
	desc  "Shares burns,"
	next  "poison, paralysis@"

ShellArmorDesc:
	desc  "Blocks critical"
	next  "hits.@"

PoisonHealDesc:
	desc  "Poison restores HP"
	next  "instead of hurting.@"

ElectricSurgeDesc:
	desc  "Sets Electric"
	next  "Terrain on entry.@"

GrassySurgeDesc:
	desc  "Sets Grassy"
	next  "Terrain on entry.@"

MistySurgeDesc:
	desc  "Sets Misty"
	next  "Terrain on entry.@"

PsychicSurgeDesc:
	desc  "Sets Psychic"
	next  "Terrain on entry.@"

	end_compress_descriptions
