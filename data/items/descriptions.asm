	compress_descriptions

ItemDescriptions:
	indirect_table 2, 1
	indirect_entries NUM_ITEM_POCKET, ItemDescriptions1
	indirect_entries FIRST_MEDICINE_ITEM - 1 ; sparse table
	indirect_entries (FIRST_MEDICINE_ITEM - 1) + NUM_MEDICINE_POCKET, ItemDescriptionsMedicine
	indirect_entries FIRST_BERRY_ITEM - 1 ; sparse table
	indirect_entries (FIRST_BERRY_ITEM - 1) + NUM_BERRY_POCKET, ItemDescriptionsBerries
	indirect_entries FIRST_HELD_ITEM - 1 ; sparse table
	indirect_entries (FIRST_HELD_ITEM - 1) + NUM_HELD_POCKET, ItemDescriptionsHeldItems
	indirect_entries FIRST_TRAINING_ITEM - 1 ; sparse table
	indirect_entries (FIRST_TRAINING_ITEM - 1) + NUM_TRAINING_POCKET, ItemDescriptionsTraining
	indirect_entries FIRST_TREASURE_ITEM - 1 ; sparse table
	indirect_entries (FIRST_TREASURE_ITEM - 1) + NUM_TREASURE_POCKET, ItemDescriptionsTreasures
	indirect_entries FIRST_KEY_ITEM - 1; sparse Table
	indirect_entries (FIRST_KEY_ITEM - 1) + NUM_KEY_ITEM_POCKET, ItemDescriptionsKeyItems
	indirect_entries FIRST_BALL_ITEM - 1 ; sparse Table
	indirect_entries (FIRST_BALL_ITEM - 1) + NUM_BALL_ITEM_POCKET, ItemDescriptionsBalls
	indirect_table_end

ItemDescriptions1:
; entries correspond to item ids (see constants/item_constants.asm)
	dw QuestionMarkDesc ; 0002
	dw MoonStoneDesc    ; 0003
	dw EscapeRopeDesc   ; 000E
	dw RepelDesc        ; 000F
	dw FireStoneDesc    ; 0011
	dw ThunderStoneDesc ; 0012
	dw WaterStoneDesc   ; 0013
	dw XAccuracyDesc    ; 001C
	dw LeafStoneDesc    ; 001D
	dw PokeDollDesc     ; 0020
	dw GuardSpecDesc    ; 0024
	dw SuperRepelDesc   ; 0025
	dw MaxRepelDesc     ; 0026
	dw DireHitDesc      ; 0027
	dw XAttackDesc      ; 002C
	dw XDefendDesc      ; 002E
	dw XSpeedDesc       ; 002F
	dw XSpecialDesc     ; 0030
	dw QuestionMarkDesc ; 0031
	dw ExpShareDesc     ; 0032
	dw DawnStoneDesc    ; 0075
	dw IceStoneDesc     ; 0076
	dw KantoiteXDesc    ; 007B
	dw KantoiteYDesc    ; 007C
	dw JohtoiteXDesc    ; 007D
	dw HoenniteXDesc    ; 0081
	dw NormalBoxDesc    ; 0088
	dw GorgeousBoxDesc  ; 0089
	dw SunStoneDesc     ; 008A
	dw MirrorScaleDesc  ; 008C
	dw QuestionMarkDesc ; 009C
	dw QuestionMarkDesc ; 009D
	dw QuestionMarkDesc ; 009E
	dw QuestionMarkDesc ; 009F
.IndirectEnd::

ItemDescriptionsMedicine:
	dw AntidoteDesc     ; 0004
	dw BurnHealDesc     ; 0005
	dw IceHealDesc      ; 0006
	dw AwakeningDesc    ; 0007
	dw ParlyzHealDesc   ; 0008
	dw FullRestoreDesc  ; 0009
	dw MaxPotionDesc    ; 000A
	dw HyperPotionDesc  ; 000B
	dw SuperPotionDesc  ; 000C
	dw PotionDesc       ; 000D
	dw MaxElixerDesc    ; 0010
	dw FullHealDesc     ; 0021
	dw ReviveDesc       ; 0022
	dw MaxReviveDesc    ; 0023
	dw FreshWaterDesc   ; 0029
	dw SodaPopDesc      ; 002A
	dw LemonadeDesc     ; 002B
	dw EtherDesc        ; 0035
	dw MaxEtherDesc     ; 0036
	dw ElixerDesc       ; 0037
	dw MoomooMilkDesc   ; 0038
	dw RageCandyBarDesc ; 0062
	dw EnergyPowderDesc ; 0067
	dw EnergyRootDesc   ; 0068
	dw HealPowderDesc   ; 0069
	dw RevivalHerbDesc  ; 006A
	dw BerryJuiceDesc   ; 0073
	dw SacredAshDesc    ; 0084
.IndirectEnd::

ItemDescriptionsBerries:
	dw PechaBerryDesc ; 003A
	dw CheriBerryDesc ; 003E
	dw AspearBerryDesc   ; 003F
	dw RawstBerryDesc     ; 0040
	dw PersimBerryDesc  ; 0043
	dw ChestoBerryDesc    ; 0044
	dw RedApricornDesc  ; 0045
	dw BluApricornDesc  ; 0049
	dw YlwApricornDesc  ; 004C
	dw GrnApricornDesc  ; 004D
	dw WhtApricornDesc  ; 0051
	dw BlkApricornDesc  ; 0053
	dw PnkApricornDesc  ; 0055
	dw LumBerryDesc ; 005D
	dw LeppaBerryDesc ; 007E
	dw LiechiBerryDesc   ; 0082
	dw GanlonBerryDesc    ; 0083
	dw SalacBerryDesc   ; 0086
	dw OranBerryDesc        ; 008E
	dw SitrusBerryDesc    ; 008F
	dw PetayaBerryDesc   ; 0090
	dw ApicotBerryDesc    ; 0091
.IndirectEnd::

ItemDescriptionsHeldItems:
	dw BrightpowderDesc ; 0001
	dw MarvelScaleDesc  ; 0014
	dw LuckyPunchDesc   ; 0019
	dw MetalPowderDesc  ; 001E
	dw QuickClawDesc    ; 0039
	dw SoftSandDesc     ; 003C
	dw SharpBeakDesc    ; 003D
	dw PoisonBarbDesc   ; 0041
	dw KingsRockDesc    ; 0042
	dw SilverPowderDesc ; 0048
	dw AmuletCoinDesc   ; 004B
	dw CleanseTagDesc   ; 004E
	dw MysticWaterDesc  ; 004F
	dw TwistedSpoonDesc ; 0050
	dw BlackbeltDesc    ; 0052
	dw BlackGlassesDesc ; 0056
	dw PinkBowDesc      ; 0058
	dw StickDesc        ; 0059
	dw SmokeBallDesc    ; 005A
	dw NeverMeltIceDesc ; 005B
	dw MagnetDesc       ; 005C
	dw EverStoneDesc    ; 0060
	dw SpellTagDesc     ; 0061
	dw MiracleSeedDesc  ; 0063
	dw ThickClubDesc    ; 0064
	dw FocusBandDesc    ; 0065
	dw HardStoneDesc    ; 006B
	dw LuckyEggDesc     ; 006C
	dw CharcoalDesc     ; 0072
	dw ScopeLensDesc    ; 0074
	dw MetalCoatDesc    ; 0077
	dw DragonFangDesc   ; 0078
	dw LeftoversDesc    ; 007A
	dw DragonScaleDesc  ; 007F
	dw BerserkGeneDesc  ; 0080
	dw LightBallDesc    ; 0087
	dw PolkadotBowDesc  ; 008B
	dw UpGradeDesc      ; 008D
	dw FlameOrbDesc    ; 00A2
	dw ToxicOrbDesc    ; 00A3
	dw EvioliteDesc    ; 00A4
	dw WideLensDesc    ; 00A5
	dw BlackSludgeDesc ; 00A6
	dw LifeOrbDesc     ; 00A7
	dw FocusSashDesc   ; 00A8
	dw RockyHelmetDesc ; 00A9
	dw ExpertBeltDesc  ; 00AA
	dw MuscleBandDesc  ; 00AB
	dw WiseGlassesDesc ; 00AC
	dw ShellBellDesc   ; 00AD
	dw BigRootDesc     ; 00AE
	dw BindingBandDesc ; 00AF
	dw MachoBraceDesc  ; 00B0
	dw PowerWeightDesc ; 00B5
	dw PowerBracerDesc ; 00B6
	dw PowerBeltDesc   ; 00B7
	dw PowerAnkletDesc ; 00B8
	dw PowerLensDesc   ; 00B9
	dw PowerBandDesc   ; 00BA
	dw ChoiceBandDesc ; 00BB
	dw ChoiceSpecsDesc ; 00BC
	dw ChoiceScarfDesc ; 00BD
	dw AssaultVestDesc ; 00BE
	dw WeaknessPolicyDesc ; 00BF
	dw AirBalloonDesc ; 00C0
	dw LightClayDesc ; 00C1
	dw WhiteHerbDesc ; 00C2
	dw MentalHerbDesc ; 00C3
	dw PowerHerbDesc ; 00C4
	dw MetronomeItemDesc ; 00C5
	dw LoadedDiceDesc ; 00C6
	dw AbsorbBulbDesc ; 00C7
	dw CellBatteryDesc ; 00C8
	dw SnowballDesc ; 00C9
	dw LuminousMossDesc ; 00CA
	dw SafetyGogglesDesc ; 00CB
	dw ZoomLensDesc ; 00CC
	dw HeavyBootsDesc ; 00CD
.IndirectEnd::

ItemDescriptionsTraining:
	dw HPUpDesc         ; 0015
	dw ProteinDesc      ; 0016
	dw IronDesc         ; 0017
	dw CarbosDesc       ; 0018
	dw CalciumDesc      ; 001A
	dw RareCandyDesc    ; 001B
	dw PPUpDesc         ; 0034
	dw ZincDesc         ; 0071
	dw AbilityCapsuleDesc ; 00A0
	dw AbilityPatchDesc   ; 00A1
	dw ExpCandySDesc   ; 00B1
	dw ExpCandyMDesc   ; 00B2
	dw ExpCandyLDesc   ; 00B3
	dw ExpCandyXLDesc  ; 00B4
	dw MintDesc
.IndirectEnd::

ItemDescriptionsTreasures:
	dw NuggetDesc       ; 001F
	dw HelixFossilDesc  ; 0028
	dw DomeFossilDesc   ; 002D
	dw SilverLeafDesc   ; 0033
	dw GoldLeafDesc     ; 003B
	dw TinyMushroomDesc ; 0046
	dw BigMushroomDesc  ; 0047
	dw OldAmberDesc     ; 004A
	dw RootFossilDesc   ; 0054
	dw SlowpokeTailDesc ; 0057
	dw PearlDesc        ; 005E
	dw BigPearlDesc     ; 005F
	dw ClawFossilDesc   ; 0066
	dw StardustDesc     ; 006D
	dw StarPieceDesc    ; 006E
	dw UrsaFossilDesc   ; 006F
	dw FinFossilDesc    ; 0070
	dw FangFossilDesc   ; 0079
	dw BrickPieceDesc   ; 0092
.IndirectEnd::

ItemDescriptionsKeyItems:
	dw BicycleDesc      ; 0100
	dw CoinCaseDesc     ; 0101
	dw ItemfinderDesc   ; 0102
	dw OldRodDesc       ; 0103
	dw GoodRodDesc      ; 0104
	dw SuperRodDesc     ; 0105
	dw RedScaleDesc     ; 0106
	dw SecretPotionDesc ; 0107
	dw SSTicketDesc     ; 0108
	dw MysteryEggDesc   ; 0109
	dw ClearBellDesc    ; 010A
	dw SilverWingDesc   ; 010B
	dw GSBallDesc       ; 010C
	dw BlueCardDesc     ; 010D
	dw CardKeyDesc      ; 010E
	dw MachinePartDesc  ; 010F
	dw EggTicketDesc    ; 0110
	dw LostItemDesc     ; 0111
	dw BasementKeyDesc  ; 0112
	dw PassDesc         ; 0113
	dw SquirtBottleDesc ; 0114
	dw RainbowWingDesc  ; 0115
	dw BirdWhistleDesc
	dw LanternDesc
	dw HatchetDesc
	dw PickaxeDesc
	dw FlippersDesc
	dw ShinyCharmDesc
	dw ElmParcelDesc
	dw OakParcelDesc
	dw BirchParcelDesc
	dw VsSeekerDesc
	dw FieldGuideDesc
.IndirectEnd:

ItemDescriptionsBalls:
	dw MasterBallDesc ; 0200
	dw UltraBallDesc  ; 0201
	dw GreatBallDesc  ; 0202
	dw PokeBallDesc   ; 0203
	dw HeavyBallDesc  ; 0204
	dw LevelBallDesc  ; 0205
	dw LureBallDesc   ; 0206
	dw FastBallDesc   ; 0207
	dw FriendBallDesc ; 0208
	dw MoonBallDesc   ; 0209
	dw LoveBallDesc   ; 020A
	dw ParkBallDesc   ; 020B
.IndirectEnd:

MasterBallDesc:
	desc "The best Ball. It"
	next "never misses.@"

UltraBallDesc:
	desc "A Ball with a high"
	next "rate of success.@"

BrightpowderDesc:
	desc "Lowers the foe's"
	next "accuracy. (Hold)@"

GreatBallDesc:
	desc "A Ball with a de-"
	next "cent success rate.@"

PokeBallDesc:
	desc "An item for catch-"
	next "ing #mon.@"

BicycleDesc:
	desc "A collapsible bike"
	next "for fast movement.@"

MoonStoneDesc:
	desc "Evolves certain"
	next "kinds of #mon.@"

AntidoteDesc:
	desc "Cures poisoned"
	next "#mon.@"

BurnHealDesc:
	desc "Heals burned"
	next "#mon.@"

IceHealDesc:
	desc "Heals frostbitten"
	next "#mon.@"

AwakeningDesc:
	desc "Awakens sleeping"
	next "#mon.@"

ParlyzHealDesc:
	desc "Heals paralyzed"
	next "#mon.@"

FullRestoreDesc:
	desc "Fully restores HP"
	next "& status.@"

MaxPotionDesc:
	desc "Fully restores"
	next "#mon HP.@"

HyperPotionDesc:
	desc "Restores #mon"
	next "HP by 120.@"

SuperPotionDesc:
	desc "Restores #mon"
	next "HP by 60.@"

PotionDesc:
	desc "Restores #mon"
	next "HP by 20.@"

EscapeRopeDesc:
	desc "Use for escaping"
	next "from caves, etc.@"

RepelDesc:
	desc "Repels weak #-"
	next "mon for 100 steps.@"

MaxElixerDesc:
	desc "Fully restores the"
	next "PP of one #mon.@"

FireStoneDesc:
	desc "Evolves certain"
	next "kinds of #mon.@"

ThunderStoneDesc:
	desc "Evolves certain"
	next "kinds of #mon.@"

WaterStoneDesc:
	desc "Evolves certain"
	next "kinds of #mon.@"

HPUpDesc:
	desc "Raises the Hp of"
	next "one #mon.@"

ProteinDesc:
	desc "Raises Attack of"
	next "one #mon.@"

IronDesc:
	desc "Raises Defense of"
	next "one #mon.@"

CarbosDesc:
	desc "Raises Speed of"
	next "one #mon.@"

LuckyPunchDesc:
	desc "Ups critical hit"
	next "ratio of Chansey.@"

CalciumDesc:
	desc "Raises Spcl.Atk"
	next "of one #mon.@"

RareCandyDesc:
	desc "Raises level of a"
	next "#mon by one.@"

XAccuracyDesc:
	desc "Raises accuracy."
	next "(1 BTL)@"

LeafStoneDesc:
	desc "Evolves certain"
	next "kinds of #mon.@"

MetalPowderDesc:
	desc "Raises Defense of"
	next "Ditto. (Hold)@"

NuggetDesc:
	desc "Made of pure gold."
	next "Sell high.@"

PokeDollDesc:
	desc "Use to escape from"
	next "a wild #mon.@"

FullHealDesc:
	desc "Eliminates all"
	next "status problems.@"

ReviveDesc:
	desc "Restores a fainted"
	next "#mon to 1/2 HP.@"

MaxReviveDesc:
	desc "Fully restores a"
	next "fainted #mon.@"

GuardSpecDesc:
	desc "Prevents stats"
	next "reduction. (1 Btl)@"

SuperRepelDesc:
	desc "Repels weak #-"
	next "mon for 200 steps.@"

MaxRepelDesc:
	desc "Repels weak #-"
	next "mon for 250 steps.@"

DireHitDesc:
	desc "Ups critical hit"
	next "ratio. (1 Btl)@"

FreshWaterDesc:
	desc "Restores #mon"
	next "HP by 50.@"

SodaPopDesc:
	desc "Restores #mon"
	next "HP by 60.@"

LemonadeDesc:
	desc "Restores #mon"
	next "HP by 80.@"

XAttackDesc:
	desc "Raises Attack."
	next "(1 BTL)@"

XDefendDesc:
	desc "Raises Defense."
	next "(1 Btl)@"

XSpeedDesc:
	desc "Raises Speed."
	next "(1 Btl)@"

XSpecialDesc:
	desc "Raises Special"
	next "Attack. (1 Btl)@"

CoinCaseDesc:
	desc "Holds up to 9,999"
	next "game coins.@"

ItemfinderDesc:
	desc "Checks for unseen"
	next "items in the area.@"

ExpShareDesc:
	desc "Shares battle Exp."
	next "Points. (Hold)@"

OldRodDesc:
	desc "Use by water to"
	next "fish for #mon.@"

GoodRodDesc:
	desc "A good Rod for"
	next "catching #mon.@"

SilverLeafDesc:
	desc "A strange, silver-"
	next "colored leaf.@"

SuperRodDesc:
	desc "The best Rod for"
	next "catching #mon.@"

PPUpDesc:
	desc "Raises max PP of"
	next "a selected move.@"

EtherDesc:
	desc "Restores PP of one"
	next "move by 10.@"

MaxEtherDesc:
	desc "Fully restores PP"
	next "of one move.@"

ElixerDesc:
	desc "Restores PP of all"
	next "moves by 10.@"

RedScaleDesc:
	desc "A scale from the"
	next "red Gyarados.@"

SecretPotionDesc:
	desc "Fully heals any"
	next "#mon.@"

SSTicketDesc:
	desc "A ticket for the"
	next "S.S.Aqua.@"

MysteryEggDesc:
	desc "An Egg obtained"
	next "from Mr.#mon.@"

ClearBellDesc:
	desc "Makes a gentle"
	next "ringing.@"

SilverWingDesc:
	desc "A strange, silver-"
	next "colored feather.@"

MoomooMilkDesc:
	desc "Restores #mon"
	next "HP by 100.@"

QuickClawDesc:
	desc "Raises 1st strike"
	next "ratio. (Hold)@"

PechaBerryDesc:
	desc "A self-cure for"
	next "poison. (Hold)@"

GoldLeafDesc:
	desc "A strange, gold-"
	next "colored leaf.@"

SoftSandDesc:
	desc "Powers up ground-"
	next "type moves. (Hold)@"

SharpBeakDesc:
	desc "Powers up flying-"
	next "type moves. (Hold)@"

CheriBerryDesc:
	desc "A self-cure for"
	next "paralysis. (Hold)@"

AspearBerryDesc:
	desc "A self-cure for"
	next "frostbite. (Hold)@"

RawstBerryDesc:
	desc "A self-heal for a"
	next "burn. (Hold)@"

PoisonBarbDesc:
	desc "Powers up poison-"
	next "type moves. (Hold)@"

KingsRockDesc:
	desc "May make the foe"
	next "flinch. (Hold)@"

PersimBerryDesc:
	desc "A self-cure for"
	next "confusion. (Hold)@"

ChestoBerryDesc:
	desc "A self-awakening"
	next "for sleep. (Hold)@"

RedApricornDesc:
	desc "A red Apricorn.@"

TinyMushroomDesc:
	desc "An ordinary mush-"
	next "room. Sell low.@"

BigMushroomDesc:
	desc "A rare mushroom."
	next "Sell high.@"

SilverPowderDesc:
	desc "Powers up bug-type"
	next "moves. (Hold)@"

BluApricornDesc:
	desc "A blue Apricorn.@"

AmuletCoinDesc:
	desc "Doubles monetary"
	next "earnings. (Hold)@"

YlwApricornDesc:
	desc "A yellow Apricorn.@"

GrnApricornDesc:
	desc "A green Apricorn.@"

CleanseTagDesc:
	desc "Helps repel wild"
	next "#mon. (Hold)@"

MysticWaterDesc:
	desc "Powers up water-"
	next "type moves. (Hold)@"

TwistedSpoonDesc:
	desc "Powers up psychic-"
	next "type moves. (Hold)@"

WhtApricornDesc:
	desc "A white Apricorn.@"

BlackbeltDesc:
	desc "Boosts fighting-"
	next "type moves. (Hold)@"

BlkApricornDesc:
	desc "A black Apricorn."
	next "@"

PnkApricornDesc:
	desc "A pink Apricorn."
	next "@"

BlackGlassesDesc:
	desc "Powers up dark-"
	next "type moves. (Hold)@"

SlowpokeTailDesc:
	desc "Very tasty. Sell"
	next "high.@"

PinkBowDesc:
	desc "Powers up normal-"
	next "type moves. (Hold)@"

StickDesc:
	desc "An ordinary stick."
	next "Sell low.@"

SmokeBallDesc:
	desc "Escape from wild"
	next "#mon. (Hold)@"

NeverMeltIceDesc:
	desc "Powers up ice-type"
	next "moves. (Hold)@"

MagnetDesc:
	desc "Boosts electric-"
	next "type moves. (Hold)@"

LumBerryDesc:
	desc "Cures all status"
	next "problems. (Hold)@"

PearlDesc:
	desc "A beautiful pearl."
	next "Sell low.@"

BigPearlDesc:
	desc "A big, beautiful"
	next "pearl. Sell high.@"

EverStoneDesc:
	desc "Stops evolution."
	next "(Hold)@"

SpellTagDesc:
	desc "Powers up ghost-"
	next "type moves. (Hold)@"

RageCandyBarDesc:
	desc "Restores #mon"
	next "HP by 20.@"

GSBallDesc:
	desc "The mysterious"
	next "Ball.@"

BlueCardDesc:
	desc "Card to save"
	next "points.@"

MiracleSeedDesc:
	desc "Powers up grass-"
	next "type moves. (Hold)@"

ThickClubDesc:
	desc "A bone of some"
	next "sort. Sell low.@"

FocusBandDesc:
	desc "May prevent faint-"
	next "ing. (Hold)@"

EnergyPowderDesc:
	desc "Restores #mon"
	next "HP by 90. Bitter.@"

EnergyRootDesc:
	desc "Restores #mon"
	next "HP by 200. Bitter.@"

HealPowderDesc:
	desc "Cures all status"
	next "problems. Bitter.@"

RevivalHerbDesc:
	desc "Revives fainted"
	next "#mon. Bitter.@"

HardStoneDesc:
	desc "Powers up rock-"
	next "type moves. (Hold)@"

LuckyEggDesc:
	desc "Earns extra EXP."
	next "points. (Hold)@"

CardKeyDesc:
	desc "Opens shutters in"
	next "the Radio Tower.@"

MachinePartDesc:
	desc "A machine part for"
	next "the Power Plant.@"

EggTicketDesc:
	desc "May use at Golden-"
	next "rod trade corner.@"

LostItemDesc:
	desc "The # Doll lost"
	next "by the Copycat.@"

StardustDesc:
	desc "Pretty, red sand."
	next "Sell high.@"

StarPieceDesc:
	desc "A hunk of red gem."
	next "Sell very high.@"

BasementKeyDesc:
	desc "Opens doors.@"

PassDesc:
	desc "A ticket for the"
	next "Magnet Train.@"

ZincDesc:
	desc "Raises Spcl.Def"
	next "of one #mon.@"

CharcoalDesc:
	desc "Powers up fire-"
	next "type moves. (Hold)@"

BerryJuiceDesc:
	desc "Restores #mon"
	next "HP by 20.@"

ScopeLensDesc:
	desc "Raises critical"
	next "hit ratio. (Hold)@"

DawnStoneDesc:
	desc "Evolves certain"
	next "kinds of #mon.@"

IceStoneDesc:
	desc "Evolves certain"
	next "kinds of #mon.@"

MetalCoatDesc:
	desc "Powers up steel-"
	next "type moves. (Hold)@"

DragonFangDesc:
	desc "Powers up dragon-"
	next "type moves. (Hold)@"

LeftoversDesc:
	desc "Restores HP during"
	next "battle. (Hold)@"

LeppaBerryDesc:
	desc "Restores 10 PP of"
	next "a move. (Hold)@"

DragonScaleDesc:
	desc "A rare dragon-type"
	next "item.@"

BerserkGeneDesc:
	desc "Boosts Attack but"
	next "causes confusion.@"

SacredAshDesc:
	desc "Fully revives all"
	next "fainted #mon.@"

HeavyBallDesc:
	desc "A Ball for catch-"
	next "ing heavy #mon.@"

LevelBallDesc:
	desc "A Ball for lower-"
	next "level #mon.@"

LureBallDesc:
	desc "A Ball for #mon"
	next "hooked by a Rod.@"

FastBallDesc:
	desc "A Ball for catch-"
	next "ing fast #mon.@"

LightBallDesc:
	desc "An odd, electrical"
	next "orb. (Hold)@"

FriendBallDesc:
	desc "A Ball that makes"
	next "#mon friendly.@"

MoonBallDesc:
	desc "A Ball for Moon"
	next "Stone evolvers.@"

LoveBallDesc:
	desc "For catching the"
	next "opposite gender.@"

NormalBoxDesc:
	desc "Open it and see"
	next "what's inside.@"

GorgeousBoxDesc:
	desc "Open it and see"
	next "what's inside.@"

SunStoneDesc:
	desc "Evolves certain"
	next "kinds of #mon.@"

PolkadotBowDesc:
	desc "Powers up Fairy-"
	next "type moves. (Hold)@"

UpGradeDesc:
	desc "A mysterious box"
	next "made by Silph Co.@"

OranBerryDesc:
	desc "A self-restore"
	next "item. (10HP, Hold)@"

SitrusBerryDesc:
	desc "Restores 1/4 of"
	next "max HP. (Hold)@"

SquirtBottleDesc:
	desc "A bottle used for"
	next "watering plants.@"

ParkBallDesc:
	desc "The Bug-Catching"
	next "Contest Ball.@"

RainbowWingDesc:
	desc "A mystical feather"
	next "of rainbow colors.@"

QuestionMarkDesc:
	desc "?@"

MirrorScaleDesc:
	desc "A scale that shows"
	next "colors reversed.@"

MintDesc:
	desc "Changes a #mon's"
	next "nature.@"

AbilityCapsuleDesc:
	desc "Swaps a #mon's"
	next "two Abilities.@"

AbilityPatchDesc:
	desc "Gives a #mon its"
	next "hidden Ability.@"

FlameOrbDesc:
	desc "Burns the holder"
	next "in battle. (Hold)@"

ToxicOrbDesc:
	desc "Badly poisons the"
	next "holder. (Hold)@"

EvioliteDesc:
	desc "Ups Def/Sp.Def of"
	next "unevolved. (Hold)@"

WideLensDesc:
	desc "Slightly raises"
	next "accuracy. (Hold)@"

BlackSludgeDesc:
	desc "Heals Poison types"
	next "but hurts others.@"

LifeOrbDesc:
	desc "Ups power, but"
	next "costs HP. (Hold)@"

FocusSashDesc:
	desc "Survives a KO hit"
	next "at full HP. (Hold)@"

RockyHelmetDesc:
	desc "Hurts foes that"
	next "touch it. (Hold)@"

ExpertBeltDesc:
	desc "Ups super-effec-"
	next "tive moves. (Hold)@"

MuscleBandDesc:
	desc "Ups physical"
	next "moves. (Hold)@"

WiseGlassesDesc:
	desc "Ups special"
	next "moves. (Hold)@"

ShellBellDesc:
	desc "Restores HP from"
	next "damage. (Hold)@"

BigRootDesc:
	desc "Boosts HP from"
	next "draining. (Hold)@"

BindingBandDesc:
	desc "Ups the damage of"
	next "binding. (Hold)@"

MachoBraceDesc:
	desc "Doubles EV gains"
	next "but halves Speed.@"

ExpCandySDesc:
	desc "A candy that gives"
	next "800 Exp. Points.@"

ExpCandyMDesc:
	desc "A candy that gives"
	next "3000 Exp. Points.@"

ExpCandyLDesc:
	desc "A candy that gives"
	next "10000 Exp. Points.@"

ExpCandyXLDesc:
	desc "A candy that gives"
	next "30000 Exp. Points.@"

PowerWeightDesc:
	desc "Raises HP EVs"
	next "but halves Speed.@"

PowerBracerDesc:
	desc "Raises Attack EVs"
	next "but halves Speed.@"

PowerBeltDesc:
	desc "Raises Defense EVs"
	next "but halves Speed.@"

PowerAnkletDesc:
	desc "Raises Speed EVs"
	next "but halves Speed.@"

PowerLensDesc:
	desc "Raises Sp. Atk EVs"
	next "but halves Speed.@"

PowerBandDesc:
	desc "Raises Sp. Def EVs"
	next "but halves Speed.@"

ChoiceBandDesc:
	desc "Ups Attack, but"
	next "locks in one move.@"

ChoiceSpecsDesc:
	desc "Ups Sp. Atk, but"
	next "locks in one move.@"

ChoiceScarfDesc:
	desc "Ups Speed, but"
	next "locks in one move.@"

AssaultVestDesc:
	desc "Ups Sp. Def. Bars"
	next "status moves.@"

WeaknessPolicyDesc:
	desc "Ups attacks a lot"
	next "if hit on weakness@"

AirBalloonDesc:
	desc "Ground moves miss"
	next "until it's hit.@"

LightClayDesc:
	desc "Extends Reflect &"
	next "Light Screen.@"

WhiteHerbDesc:
	desc "Restores lowered"
	next "stats once.@"

MentalHerbDesc:
	desc "Cures Taunt, love,"
	next "Encore, Disable.@"

PowerHerbDesc:
	desc "Skips a charge"
	next "turn once.@"

MetronomeItemDesc:
	desc "Ups a move used"
	next "again and again.@"

LoadedDiceDesc:
	desc "Multi-hit moves"
	next "hit 4 or 5 times.@"

AbsorbBulbDesc:
	desc "Ups Sp. Atk when"
	next "hit by Water once.@"

CellBatteryDesc:
	desc "Ups Attack when"
	next "hit by Electric.@"

SnowballDesc:
	desc "Ups Attack when"
	next "hit by Ice once.@"

LuminousMossDesc:
	desc "Ups Sp. Def when"
	next "hit by Water once.@"

SafetyGogglesDesc:
	desc "Blocks weather and"
	next "powder moves.@"

ZoomLensDesc:
	desc "Ups accuracy when"
	next "moving after foe.@"

HeavyBootsDesc:
	desc "Entry hazards"
	next "don't affect it.@"

BrickPieceDesc:
	desc "A rare chunk of"
	next "tile.@"

BirdWhistleDesc:
	desc "A whistle to"
	next "call Delibird.@"

LanternDesc:
	desc "A lantern to"
	next "use Flash. @"

HatchetDesc:
	desc "A hatchet to"
	next "Cut with. @"

PickaxeDesc:
	desc "A tool to"
	next "Smash Rocks.@"

FlippersDesc:
	desc "Lets you"
	next "Swim.@"

ShinyCharmDesc:
	desc "Raises the odds of"
	next "finding shinies.@"

ElmParcelDesc:
	desc "For Prof.Elm in"
	next "New Bark Town.@"

OakParcelDesc:
	desc "For Prof.Oak in"
	next "Pallet Town.@"

BirchParcelDesc:
	desc "For Prof.Birch in"
	next "Littleroot Town.@"

VsSeekerDesc:
	desc "Calls trainers in"
	next "view to a rematch.@"

FieldGuideDesc:
	desc "Lists the #mon"
	next "that live nearby.@"

KantoiteXDesc:
	desc "Empowers certain"
	next "Kanto #mon.@"

KantoiteYDesc:
	desc "Empowers certain"
	next "Kanto #mon.@"

JohtoiteXDesc:
	desc "Empowers certain"
	next "Johto #mon.@"

HoenniteXDesc:
	desc "Empowers certain"
	next "Hoenn #mon.@"

LiechiBerryDesc:
	desc "Ups Attack at low"
	next "HP. (Hold)@"

GanlonBerryDesc:
	desc "Ups Defense at low"
	next "HP. (Hold)@"

SalacBerryDesc:
	desc "Ups Speed at low"
	next "HP. (Hold)@"

PetayaBerryDesc:
	desc "Ups Sp. Atk at low"
	next "HP. (Hold)@"

ApicotBerryDesc:
	desc "Ups Sp. Def at low"
	next "HP. (Hold)@"

MarvelScaleDesc:
	desc "A very shiny"
	next "scale (Rare).@"

HelixFossilDesc:
	desc "A fossilized"
	next "Helix (Rare).@"

DomeFossilDesc:
	desc "A fossilized"
	next "Dome (Rare).@"

OldAmberDesc:
	desc "A fossilized"
	next "Resin (Rare).@"

RootFossilDesc:
	desc "A fossilized"
	next "Root (Rare).@"

ClawFossilDesc:
	desc "A fossilized"
	next "Claw (Rare).@"

UrsaFossilDesc:
	desc "A fossilized"
	next "Jawbone (Rare).@"

FinFossilDesc:
	desc "A fossilized"
	next "Fin (Rare).@"

FangFossilDesc:
	desc "A fossilized"
	next "Fang (Rare).@"

	end_compress_descriptions
