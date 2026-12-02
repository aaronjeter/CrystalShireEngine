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
	db   "The best Ball. It"
	next "never misses.@"

UltraBallDesc:
	db   "A Ball with a high"
	next "rate of success.@"

BrightpowderDesc:
	db   "Lowers the foe's"
	next "accuracy. (Hold)@"

GreatBallDesc:
	db   "A Ball with a de-"
	next "cent success rate.@"

PokeBallDesc:
	db   "An item for catch-"
	next "ing #mon.@"

BicycleDesc:
	db   "A collapsible bike"
	next "for fast movement.@"

MoonStoneDesc:
	db   "Evolves certain"
	next "kinds of #mon.@"

AntidoteDesc:
	db   "Cures poisoned"
	next "#mon.@"

BurnHealDesc:
	db   "Heals burned"
	next "#mon.@"

IceHealDesc:
	db   "Defrosts frozen"
	next "#mon.@"

AwakeningDesc:
	db   "Awakens sleeping"
	next "#mon.@"

ParlyzHealDesc:
	db   "Heals paralyzed"
	next "#mon.@"

FullRestoreDesc:
	db   "Fully restores HP"
	next "& status.@"

MaxPotionDesc:
	db   "Fully restores"
	next "#mon HP.@"

HyperPotionDesc:
	db   "Restores #mon"
	next "HP by 120.@"

SuperPotionDesc:
	db   "Restores #mon"
	next "HP by 60.@"

PotionDesc:
	db   "Restores #mon"
	next "HP by 20.@"

EscapeRopeDesc:
	db   "Use for escaping"
	next "from caves, etc.@"

RepelDesc:
	db   "Repels weak #-"
	next "mon for 100 steps.@"

MaxElixerDesc:
	db   "Fully restores the"
	next "PP of one #mon.@"

FireStoneDesc:
	db   "Evolves certain"
	next "kinds of #mon.@"

ThunderStoneDesc:
	db   "Evolves certain"
	next "kinds of #mon.@"

WaterStoneDesc:
	db   "Evolves certain"
	next "kinds of #mon.@"

HPUpDesc:
	db   "Raises the Hp of"
	next "one #mon.@"

ProteinDesc:
	db   "Raises Attack of"
	next "one #mon.@"

IronDesc:
	db   "Raises Defense of"
	next "one #mon.@"

CarbosDesc:
	db   "Raises Speed of"
	next "one #mon.@"

LuckyPunchDesc:
	db   "Ups critical hit"
	next "ratio of Chansey.@"

CalciumDesc:
	db   "Raises Spcl.Atk"
	next "of one #mon.@"

RareCandyDesc:
	db   "Raises level of a"
	next "#mon by one.@"

XAccuracyDesc:
	db   "Raises accuracy."
	next "(1 BTL)@"

LeafStoneDesc:
	db   "Evolves certain"
	next "kinds of #mon.@"

MetalPowderDesc:
	db   "Raises Defense of"
	next "Ditto. (Hold)@"

NuggetDesc:
	db   "Made of pure gold."
	next "Sell high.@"

PokeDollDesc:
	db   "Use to escape from"
	next "a wild #mon.@"

FullHealDesc:
	db   "Eliminates all"
	next "status problems.@"

ReviveDesc:
	db   "Restores a fainted"
	next "#mon to 1/2 HP.@"

MaxReviveDesc:
	db   "Fully restores a"
	next "fainted #mon.@"

GuardSpecDesc:
	db   "Prevents stats"
	next "reduction. (1 Btl)@"

SuperRepelDesc:
	db   "Repels weak #-"
	next "mon for 200 steps.@"

MaxRepelDesc:
	db   "Repels weak #-"
	next "mon for 250 steps.@"

DireHitDesc:
	db   "Ups critical hit"
	next "ratio. (1 Btl)@"

FreshWaterDesc:
	db   "Restores #mon"
	next "HP by 50.@"

SodaPopDesc:
	db   "Restores #mon"
	next "HP by 60.@"

LemonadeDesc:
	db   "Restores #mon"
	next "HP by 80.@"

XAttackDesc:
	db   "Raises Attack."
	next "(1 BTL)@"

XDefendDesc:
	db   "Raises Defense."
	next "(1 Btl)@"

XSpeedDesc:
	db   "Raises Speed."
	next "(1 Btl)@"

XSpecialDesc:
	db   "Raises Special"
	next "Attack. (1 Btl)@"

CoinCaseDesc:
	db   "Holds up to 9,999"
	next "game coins.@"

ItemfinderDesc:
	db   "Checks for unseen"
	next "items in the area.@"

ExpShareDesc:
	db   "Shares battle Exp."
	next "Points. (Hold)@"

OldRodDesc:
	db   "Use by water to"
	next "fish for #mon.@"

GoodRodDesc:
	db   "A good Rod for"
	next "catching #mon.@"

SilverLeafDesc:
	db   "A strange, silver-"
	next "colored leaf.@"

SuperRodDesc:
	db   "The best Rod for"
	next "catching #mon.@"

PPUpDesc:
	db   "Raises max PP of"
	next "a selected move.@"

EtherDesc:
	db   "Restores PP of one"
	next "move by 10.@"

MaxEtherDesc:
	db   "Fully restores PP"
	next "of one move.@"

ElixerDesc:
	db   "Restores PP of all"
	next "moves by 10.@"

RedScaleDesc:
	db   "A scale from the"
	next "red Gyarados.@"

SecretPotionDesc:
	db   "Fully heals any"
	next "#mon.@"

SSTicketDesc:
	db   "A ticket for the"
	next "S.S.Aqua.@"

MysteryEggDesc:
	db   "An Egg obtained"
	next "from Mr.#mon.@"

ClearBellDesc:
	db   "Makes a gentle"
	next "ringing.@"

SilverWingDesc:
	db   "A strange, silver-"
	next "colored feather.@"

MoomooMilkDesc:
	db   "Restores #mon"
	next "HP by 100.@"

QuickClawDesc:
	db   "Raises 1st strike"
	next "ratio. (Hold)@"

PechaBerryDesc:
	db   "A self-cure for"
	next "poison. (Hold)@"

GoldLeafDesc:
	db   "A strange, gold-"
	next "colored leaf.@"

SoftSandDesc:
	db   "Powers up ground-"
	next "type moves. (Hold)@"

SharpBeakDesc:
	db   "Powers up flying-"
	next "type moves. (Hold)@"

CheriBerryDesc:
	db   "A self-cure for"
	next "paralysis. (Hold)@"

AspearBerryDesc:
	db   "A self-cure for"
	next "frostbite. (Hold)@"

RawstBerryDesc:
	db   "A self-heal for a"
	next "burn. (Hold)@"

PoisonBarbDesc:
	db   "Powers up poison-"
	next "type moves. (Hold)@"

KingsRockDesc:
	db   "May make the foe"
	next "flinch. (Hold)@"

PersimBerryDesc:
	db   "A self-cure for"
	next "confusion. (Hold)@"

ChestoBerryDesc:
	db   "A self-awakening"
	next "for sleep. (Hold)@"

RedApricornDesc:
	db   "A red Apricorn.@"

TinyMushroomDesc:
	db   "An ordinary mush-"
	next "room. Sell low.@"

BigMushroomDesc:
	db   "A rare mushroom."
	next "Sell high.@"

SilverPowderDesc:
	db   "Powers up bug-type"
	next "moves. (Hold)@"

BluApricornDesc:
	db   "A blue Apricorn.@"

AmuletCoinDesc:
	db   "Doubles monetary"
	next "earnings. (Hold)@"

YlwApricornDesc:
	db   "A yellow Apricorn.@"

GrnApricornDesc:
	db   "A green Apricorn.@"

CleanseTagDesc:
	db   "Helps repel wild"
	next "#mon. (Hold)@"

MysticWaterDesc:
	db   "Powers up water-"
	next "type moves. (Hold)@"

TwistedSpoonDesc:
	db   "Powers up psychic-"
	next "type moves. (Hold)@"

WhtApricornDesc:
	db   "A white Apricorn.@"

BlackbeltDesc:
	db   "Boosts fighting-"
	next "type moves. (Hold)@"

BlkApricornDesc:
	db   "A black Apricorn."
	next "@"

PnkApricornDesc:
	db   "A pink Apricorn."
	next "@"

BlackGlassesDesc:
	db   "Powers up dark-"
	next "type moves. (Hold)@"

SlowpokeTailDesc:
	db   "Very tasty. Sell"
	next "high.@"

PinkBowDesc:
	db   "Powers up normal-"
	next "type moves. (Hold)@"

StickDesc:
	db   "An ordinary stick."
	next "Sell low.@"

SmokeBallDesc:
	db   "Escape from wild"
	next "#mon. (Hold)@"

NeverMeltIceDesc:
	db   "Powers up ice-type"
	next "moves. (Hold)@"

MagnetDesc:
	db   "Boosts electric-"
	next "type moves. (Hold)@"

LumBerryDesc:
	db   "Cures all status"
	next "problems. (Hold)@"

PearlDesc:
	db   "A beautiful pearl."
	next "Sell low.@"

BigPearlDesc:
	db   "A big, beautiful"
	next "pearl. Sell high.@"

EverStoneDesc:
	db   "Stops evolution."
	next "(Hold)@"

SpellTagDesc:
	db   "Powers up ghost-"
	next "type moves. (Hold)@"

RageCandyBarDesc:
	db   "Restores #mon"
	next "HP by 20.@"

GSBallDesc:
	db   "The mysterious"
	next "Ball.@"

BlueCardDesc:
	db   "Card to save"
	next "points.@"

MiracleSeedDesc:
	db   "Powers up grass-"
	next "type moves. (Hold)@"

ThickClubDesc:
	db   "A bone of some"
	next "sort. Sell low.@"

FocusBandDesc:
	db   "May prevent faint-"
	next "ing. (Hold)@"

EnergyPowderDesc:
	db   "Restores #mon"
	next "HP by 90. Bitter.@"

EnergyRootDesc:
	db   "Restores #mon"
	next "HP by 200. Bitter.@"

HealPowderDesc:
	db   "Cures all status"
	next "problems. Bitter.@"

RevivalHerbDesc:
	db   "Revives fainted"
	next "#mon. Bitter.@"

HardStoneDesc:
	db   "Powers up rock-"
	next "type moves. (Hold)@"

LuckyEggDesc:
	db   "Earns extra EXP."
	next "points. (Hold)@"

CardKeyDesc:
	db   "Opens shutters in"
	next "the Radio Tower.@"

MachinePartDesc:
	db   "A machine part for"
	next "the Power Plant.@"

EggTicketDesc:
	db   "May use at Golden-"
	next "rod trade corner.@"

LostItemDesc:
	db   "The # Doll lost"
	next "by the Copycat.@"

StardustDesc:
	db   "Pretty, red sand."
	next "Sell high.@"

StarPieceDesc:
	db   "A hunk of red gem."
	next "Sell very high.@"

BasementKeyDesc:
	db   "Opens doors.@"

PassDesc:
	db   "A ticket for the"
	next "Magnet Train.@"

ZincDesc:
	db   "Raises Spcl.Def"
	next "of one #mon.@"

CharcoalDesc:
	db   "Powers up fire-"
	next "type moves. (Hold)@"

BerryJuiceDesc:
	db   "Restores #mon"
	next "HP by 20.@"

ScopeLensDesc:
	db   "Raises critical"
	next "hit ratio. (Hold)@"

DawnStoneDesc:
	db   "Evolves certain"
	next "kinds of #mon.@"

IceStoneDesc:
	db   "Evolves certain"
	next "kinds of #mon.@"

MetalCoatDesc:
	db   "Powers up steel-"
	next "type moves. (Hold)@"

DragonFangDesc:
	db   "Powers up dragon-"
	next "type moves. (Hold)@"

LeftoversDesc:
	db   "Restores HP during"
	next "battle. (Hold)@"

LeppaBerryDesc:
	db   "Restores 10 PP of"
	next "a move. (Hold)@"

DragonScaleDesc:
	db   "A rare dragon-type"
	next "item.@"

BerserkGeneDesc:
	db   "Boosts Attack but"
	next "causes confusion.@"

SacredAshDesc:
	db   "Fully revives all"
	next "fainted #mon.@"

HeavyBallDesc:
	db   "A Ball for catch-"
	next "ing heavy #mon.@"

FlowerMailDesc:
	db   "Flower-print Mail."
	next "(Hold)@"

LevelBallDesc:
	db   "A Ball for lower-"
	next "level #mon.@"

LureBallDesc:
	db   "A Ball for #mon"
	next "hooked by a Rod.@"

FastBallDesc:
	db   "A Ball for catch-"
	next "ing fast #mon.@"

LightBallDesc:
	db   "An odd, electrical"
	next "orb. (Hold)@"

FriendBallDesc:
	db   "A Ball that makes"
	next "#mon friendly.@"

MoonBallDesc:
	db   "A Ball for Moon"
	next "Stone evolvers.@"

LoveBallDesc:
	db   "For catching the"
	next "opposite gender.@"

NormalBoxDesc:
	db   "Open it and see"
	next "what's inside.@"

GorgeousBoxDesc:
	db   "Open it and see"
	next "what's inside.@"

SunStoneDesc:
	db   "Evolves certain"
	next "kinds of #mon.@"

PolkadotBowDesc:
	db   "Powers up Fairy-"
	next "type moves. (Hold)@"

UpGradeDesc:
	db   "A mysterious box"
	next "made by Silph Co.@"

OranBerryDesc:
	db   "A self-restore"
	next "item. (10HP, Hold)@"

SitrusBerryDesc:
	db   "Restores 1/4 of"
	next "max HP. (Hold)@"

SquirtBottleDesc:
	db   "A bottle used for"
	next "watering plants.@"

ParkBallDesc:
	db   "The Bug-Catching"
	next "Contest Ball.@"

RainbowWingDesc:
	db   "A mystical feather"
	next "of rainbow colors.@"

QuestionMarkDesc:
	db   "?@"

MirrorScaleDesc:
	db   "A scale that shows"
	next "colors reversed.@"

MintDesc:
	db   "Changes a #mon's"
	next "nature.@"

AbilityCapsuleDesc:
	db   "Swaps a #mon's"
	next "two Abilities.@"

AbilityPatchDesc:
	db   "Gives a #mon its"
	next "hidden Ability.@"

FlameOrbDesc:
	db   "Burns the holder"
	next "in battle. (Hold)@"

ToxicOrbDesc:
	db   "Badly poisons the"
	next "holder. (Hold)@"

EvioliteDesc:
	db   "Ups Def/Sp.Def of"
	next "unevolved. (Hold)@"

WideLensDesc:
	db   "Slightly raises"
	next "accuracy. (Hold)@"

BlackSludgeDesc:
	db   "Heals Poison types"
	next "but hurts others.@"

LifeOrbDesc:
	db   "Ups power, but"
	next "costs HP. (Hold)@"

FocusSashDesc:
	db   "Survives a KO hit"
	next "at full HP. (Hold)@"

RockyHelmetDesc:
	db   "Hurts foes that"
	next "touch it. (Hold)@"

ExpertBeltDesc:
	db   "Ups super-effec-"
	next "tive moves. (Hold)@"

MuscleBandDesc:
	db   "Ups physical"
	next "moves. (Hold)@"

WiseGlassesDesc:
	db   "Ups special"
	next "moves. (Hold)@"

ShellBellDesc:
	db   "Restores HP from"
	next "damage. (Hold)@"

BigRootDesc:
	db   "Boosts HP from"
	next "draining. (Hold)@"

BindingBandDesc:
	db   "Ups the damage of"
	next "binding. (Hold)@"

MachoBraceDesc:
	db   "Doubles EV gains"
	next "but halves Speed.@"

ExpCandySDesc:
	db   "A candy that gives"
	next "800 Exp. Points.@"

ExpCandyMDesc:
	db   "A candy that gives"
	next "3000 Exp. Points.@"

ExpCandyLDesc:
	db   "A candy that gives"
	next "10000 Exp. Points.@"

ExpCandyXLDesc:
	db   "A candy that gives"
	next "30000 Exp. Points.@"

PowerWeightDesc:
	db   "Raises HP EVs"
	next "but halves Speed.@"

PowerBracerDesc:
	db   "Raises Attack EVs"
	next "but halves Speed.@"

PowerBeltDesc:
	db   "Raises Defense EVs"
	next "but halves Speed.@"

PowerAnkletDesc:
	db   "Raises Speed EVs"
	next "but halves Speed.@"

PowerLensDesc:
	db   "Raises Sp. Atk EVs"
	next "but halves Speed.@"

PowerBandDesc:
	db   "Raises Sp. Def EVs"
	next "but halves Speed.@"

ChoiceBandDesc:
	db   "Ups Attack, but"
	next "locks in one move.@"

ChoiceSpecsDesc:
	db   "Ups Sp. Atk, but"
	next "locks in one move.@"

ChoiceScarfDesc:
	db   "Ups Speed, but"
	next "locks in one move.@"

AssaultVestDesc:
	db   "Ups Sp. Def. Bars"
	next "status moves.@"

WeaknessPolicyDesc:
	db   "Ups attacks a lot"
	next "if hit on weakness@"

AirBalloonDesc:
	db   "Ground moves miss"
	next "until it's hit.@"

LightClayDesc:
	db   "Extends Reflect &"
	next "Light Screen.@"

WhiteHerbDesc:
	db   "Restores lowered"
	next "stats once.@"

MentalHerbDesc:
	db   "Cures Taunt, love,"
	next "Encore, Disable.@"

PowerHerbDesc:
	db   "Skips a charge"
	next "turn once.@"

MetronomeItemDesc:
	db   "Ups a move used"
	next "again and again.@"

LoadedDiceDesc:
	db   "Multi-hit moves"
	next "hit 4 or 5 times.@"

AbsorbBulbDesc:
	db   "Ups Sp. Atk when"
	next "hit by Water once.@"

CellBatteryDesc:
	db   "Ups Attack when"
	next "hit by Electric.@"

SnowballDesc:
	db   "Ups Attack when"
	next "hit by Ice once.@"

LuminousMossDesc:
	db   "Ups Sp. Def when"
	next "hit by Water once.@"

SafetyGogglesDesc:
	db   "Blocks weather and"
	next "powder moves.@"

ZoomLensDesc:
	db   "Ups accuracy when"
	next "moving after foe.@"

BrickPieceDesc:
	db   "A rare chunk of"
	next "tile.@"

SurfMailDesc:
	db   "Lapras-print Mail."
	next "(Hold)@"

LiteBlueMailDesc:
	db   "Dratini-print"
	next "Mail. (Hold)@"

PortraitMailDesc:
	db   "Mail featuring the"
	next "holder's likeness.@"

LovelyMailDesc:
	db   "Heart-print Mail."
	next "(Hold)@"

EonMailDesc:
	db   "Eevee-print Mail."
	next "(Hold)@"

MorphMailDesc:
	db   "Ditto-print Mail."
	next "(Hold)@"

BlueSkyMailDesc:
	db   "Sky-print Mail."
	next "(Hold)@"

MusicMailDesc:
	db   "Natu-print Mail."
	next "(Hold)@"

MirageMailDesc:
	db   "Mew-print Mail."
	next "(Hold)@"

BirdWhistleDesc:
	db   "A whistle to"
	next "call Delibird.@"

LanternDesc:
	db   "A lantern to"
	next "use Flash. @"

HatchetDesc:
	db   "A hatchet to"
	next "Cut with. @"

PickaxeDesc:
	db   "A tool to"
	next "Smash Rocks.@"

FlippersDesc:
	db   "Lets you"
	next "Swim.@"

ShinyCharmDesc:
	db   "Raises the odds of"
	next "finding shinies.@"

ElmParcelDesc:
	db   "For Prof.Elm in"
	next "New Bark Town.@"

OakParcelDesc:
	db   "For Prof.Oak in"
	next "Pallet Town.@"

BirchParcelDesc:
	db   "For Prof.Birch in"
	next "Littleroot Town.@"

VsSeekerDesc:
	db   "Calls trainers in"
	next "view to a rematch.@"

KantoiteXDesc:
	db   "Empowers certain"
	next "Kanto #mon.@"

KantoiteYDesc:
	db   "Empowers certain"
	next "Kanto #mon.@"

JohtoiteXDesc:
	db   "Empowers certain"
	next "Johto #mon.@"

HoenniteXDesc:
	db   "Empowers certain"
	next "Hoenn #mon.@"

LiechiBerryDesc:
	db   "Ups Attack at low"
	next "HP. (Hold)@"

GanlonBerryDesc:
	db   "Ups Defense at low"
	next "HP. (Hold)@"

SalacBerryDesc:
	db   "Ups Speed at low"
	next "HP. (Hold)@"

PetayaBerryDesc:
	db   "Ups Sp. Atk at low"
	next "HP. (Hold)@"

ApicotBerryDesc:
	db   "Ups Sp. Def at low"
	next "HP. (Hold)@"

MarvelScaleDesc:
	db   "A very shiny"
	next "scale (Rare).@"

HelixFossilDesc:
	db   "A fossilized"
	next "Helix (Rare).@"

DomeFossilDesc:
	db   "A fossilized"
	next "Dome (Rare).@"

OldAmberDesc:
	db   "A fossilized"
	next "Resin (Rare).@"

RootFossilDesc:
	db   "A fossilized"
	next "Root (Rare).@"

ClawFossilDesc:
	db   "A fossilized"
	next "Claw (Rare).@"

UrsaFossilDesc:
	db   "A fossilized"
	next "Jawbone (Rare).@"

FinFossilDesc:
	db   "A fossilized"
	next "Fin (Rare).@"

FangFossilDesc:
	db   "A fossilized"
	next "Fang (Rare).@"