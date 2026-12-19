; Each item's picture (see data/items/picture_files.asm) and the two colours that replace
; the picture's light and dark gray. Entries correspond to item ids (see
; constants/item_constants.asm); TMs and HMs use ITEMPIC_TM_HM in their move type's colours
; (ItemPictureTypeColors).

ItemPictures:
	indirect_table ITEM_PICTURE_ENTRY_LENGTH, 1
	indirect_entries NUM_ITEM_POCKET, ItemPictures1
	indirect_entries FIRST_MEDICINE_ITEM - 1 ; sparse table
	indirect_entries (FIRST_MEDICINE_ITEM - 1) + NUM_MEDICINE_POCKET, ItemPicturesMedicine
	indirect_entries FIRST_BERRY_ITEM - 1 ; sparse table
	indirect_entries (FIRST_BERRY_ITEM - 1) + NUM_BERRY_POCKET, ItemPicturesBerries
	indirect_entries FIRST_HELD_ITEM - 1 ; sparse table
	indirect_entries (FIRST_HELD_ITEM - 1) + NUM_HELD_POCKET, ItemPicturesHeldItems
	indirect_entries FIRST_TRAINING_ITEM - 1 ; sparse table
	indirect_entries (FIRST_TRAINING_ITEM - 1) + NUM_TRAINING_POCKET, ItemPicturesTraining
	indirect_entries FIRST_TREASURE_ITEM - 1 ; sparse table
	indirect_entries (FIRST_TREASURE_ITEM - 1) + NUM_TREASURE_POCKET, ItemPicturesTreasures
	indirect_entries FIRST_KEY_ITEM - 1 ; sparse table
	indirect_entries (FIRST_KEY_ITEM - 1) + NUM_KEY_ITEM_POCKET, ItemPicturesKeyItems
	indirect_entries FIRST_BALL_ITEM - 1 ; sparse table
	indirect_entries (FIRST_BALL_ITEM - 1) + NUM_BALL_ITEM_POCKET, ItemPicturesBalls
	indirect_table_end

ItemPictures1:
	item_picture OLD_SEA_MAP,  14, 22, 31,  12, 24, 10 ; TOWN_MAP
	item_picture MOON_STONE,   21, 24, 22,  13, 16, 14 ; MOON_STONE
	item_picture ESCAPE_ROPE,  27, 24, 14,  18, 15, 05 ; ESCAPE_ROPE
	item_picture REPEL,        10, 22, 10,  23, 06, 02 ; REPEL
	item_picture FIRE_STONE,   27, 25, 02,  30, 18, 06 ; FIRE_STONE
	item_picture THUNDERSTONE, 26, 29, 15,  09, 18, 09 ; THUNDERSTONE
	item_picture WATER_STONE,  18, 22, 27,  12, 10, 25 ; WATER_STONE
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; X_ACCURACY
	item_picture LEAF_STONE,   15, 20, 15,  11, 13, 07 ; LEAF_STONE
	item_picture POKE_DOLL,    30, 22, 26,  26, 18, 22 ; POKE_DOLL
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; GUARD_SPEC
	item_picture REPEL,        18, 18, 21,  17, 10, 10 ; SUPER_REPEL
	item_picture REPEL,        23, 21, 13,  17, 14, 10 ; MAX_REPEL
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; DIRE_HIT
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; X_ATTACK
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; X_DEFEND
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; X_SPEED
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; X_SPECIAL
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; POKE_FLUTE
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; EXP_SHARE
	item_picture SHINY_STONE,  17, 28, 27,  06, 19, 21 ; DAWN_STONE
	item_picture ICE_STONE,    18, 27, 28,  07, 19, 22 ; ICE_STONE
	item_picture OVAL_STONE,   12, 20, 31,  31, 16, 08 ; KANTOITE_X
	item_picture OVAL_STONE,   31, 24, 08,  28, 10, 10 ; KANTOITE_Y
	item_picture OVAL_STONE,   14, 26, 14,  31, 22, 06 ; JOHTOITE_X
	item_picture OVAL_STONE,   10, 24, 26,  28, 10, 16 ; HOENNITE_X
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; NORMAL_BOX
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; GORGEOUS_BOX
	item_picture SUN_STONE,    30, 16, 09,  24, 12, 05 ; SUN_STONE
	item_picture DRAGON_SCALE, 27, 29, 31,  15, 18, 23 ; MIRROR_SCALE
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; ITEM_BE
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; ITEM_DC
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; ITEM_C3
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; ITEM_FA
.IndirectEnd::

ItemPicturesMedicine:
	item_picture ANTIDOTE,     31, 29, 12,  31, 22, 05 ; ANTIDOTE
	item_picture ANTIDOTE,     17, 30, 17,  13, 26, 13 ; BURN_HEAL
	item_picture ANTIDOTE,     31, 23, 22,  30, 17, 17 ; ICE_HEAL
	item_picture ANTIDOTE,     16, 29, 31,  11, 24, 26 ; AWAKENING
	item_picture ANTIDOTE,     31, 31, 18,  27, 27, 11 ; PARLYZ_HEAL
	item_picture MAX_POTION,   22, 22, 16,  15, 24, 04 ; FULL_RESTORE
	item_picture MAX_POTION,   22, 22, 24,  08, 19, 28 ; MAX_POTION
	item_picture POTION,       24, 27, 29,  31, 12, 21 ; HYPER_POTION
	item_picture POTION,       28, 23, 13,  24, 12, 11 ; SUPER_POTION
	item_picture POTION,       20, 25, 23,  16, 12, 21 ; POTION
	item_picture ETHER,        26, 26, 11,  14, 24, 24 ; MAX_ELIXER
	item_picture FULL_HEAL,    27, 29, 00,  21, 23, 00 ; FULL_HEAL
	item_picture REVIVE,       28, 28, 15,  20, 20, 07 ; REVIVE
	item_picture MAX_REVIVE,   28, 28, 15,  20, 20, 07 ; MAX_REVIVE
	item_picture FRESH_WATER,  18, 20, 27,  08, 16, 06 ; FRESH_WATER
	item_picture SODA_POP,     13, 23, 28,  07, 16, 22 ; SODA_POP
	item_picture LEMONADE,     31, 24, 19,  24, 24, 16 ; LEMONADE
	item_picture ETHER,        20, 24, 24,  19, 13, 20 ; ETHER
	item_picture ETHER,        25, 25, 27,  16, 24, 14 ; MAX_ETHER
	item_picture ETHER,        25, 25, 16,  24, 16, 14 ; ELIXER
	item_picture MOOMOO_MILK,  28, 28, 22,  22, 13, 22 ; MOOMOO_MILK
	item_picture RAGECANDYBAR, 13, 19, 08,  20, 08, 06 ; RAGECANDYBAR
	item_picture POWDER,       27, 27, 19,  24, 14, 14 ; ENERGYPOWDER
	item_picture ENERGY_ROOT,  28, 25, 16,  25, 19, 10 ; ENERGY_ROOT
	item_picture POWDER,       11, 21, 11,  29, 29, 12 ; HEAL_POWDER
	item_picture REVIVAL_HERB, 22, 28, 14,  14, 20, 10 ; REVIVAL_HERB
	item_picture BERRY_JUICE,  21, 23, 12,  11, 13, 02 ; BERRY_JUICE
	item_picture SAND,         19, 19, 19,  21, 21, 05 ; SACRED_ASH
.IndirectEnd::

ItemPicturesBerries:
	item_picture PECHA_BERRY,  31, 24, 19,  29, 18, 14 ; PECHA_BERRY
	item_picture CHERI_BERRY,  29, 12, 10,  15, 23, 09 ; CHERI_BERRY
	item_picture ASPEAR_BERRY, 30, 28, 10,  25, 22, 09 ; ASPEAR_BERRY
	item_picture RAWST_BERRY,  18, 26, 26,  16, 18, 21 ; RAWST_BERRY
	item_picture PERSIM_BERRY, 31, 25, 19,  28, 19, 14 ; PERSIM_BERRY
	item_picture CHESTO_BERRY, 18, 14, 28,  21, 21, 13 ; CHESTO_BERRY
	item_picture APRICORN,     31, 08, 06,  21, 12, 05 ; RED_APRICORN
	item_picture APRICORN,     06, 15, 30,  21, 12, 05 ; BLU_APRICORN
	item_picture APRICORN,     30, 26, 06,  21, 12, 05 ; YLW_APRICORN
	item_picture APRICORN,     07, 24, 12,  21, 12, 05 ; GRN_APRICORN
	item_picture APRICORN,     23, 25, 27,  21, 12, 05 ; WHT_APRICORN
	item_picture APRICORN,     09, 09, 09,  21, 12, 05 ; BLK_APRICORN
	item_picture APRICORN,     31, 18, 23,  21, 12, 05 ; PNK_APRICORN
	item_picture LUM_BERRY,    18, 27, 09,  10, 20, 09 ; LUM_BERRY
	item_picture LEPPA_BERRY,  31, 18, 06,  25, 09, 06 ; LEPPA_BERRY
	item_picture LIECHI_BERRY, 31, 21, 09,  26, 14, 06 ; LIECHI_BERRY
	item_picture GANLON_BERRY, 19, 18, 25,  14, 13, 20 ; GANLON_BERRY
	item_picture SALAC_BERRY,  15, 23, 14,  09, 17, 09 ; SALAC_BERRY
	item_picture ORAN_BERRY,   10, 20, 30,  13, 13, 23 ; ORAN_BERRY
	item_picture SITRUS_BERRY, 31, 29, 13,  28, 22, 08 ; SITRUS_BERRY
	item_picture PETAYA_BERRY, 30, 20, 15,  20, 17, 12 ; PETAYA_BERRY
	item_picture APICOT_BERRY, 13, 16, 23,  10, 13, 20 ; APICOT_BERRY
.IndirectEnd::

ItemPicturesHeldItems:
	item_picture SAND,         21, 28, 21,  09, 14, 09 ; BRIGHTPOWDER
	item_picture DRAGON_SCALE, 31, 22, 27,  12, 20, 30 ; MARVEL_SCALE
	item_picture LUCKY_PUNCH,  27, 14, 07,  17, 17, 17 ; LUCKY_PUNCH
	item_picture SAND,         25, 18, 26,  19, 19, 19 ; METAL_POWDER
	item_picture QUICK_CLAW,   27, 24, 13,  25, 19, 10 ; QUICK_CLAW
	item_picture SAND,         25, 21, 14,  19, 12, 19 ; SOFT_SAND
	item_picture SHARP_BEAK,   30, 27, 11,  17, 12, 04 ; SHARP_BEAK
	item_picture POISON_BARB,  26, 26, 26,  24, 18, 24 ; POISON_BARB
	item_picture KINGS_ROCK,   28, 26, 11,  20, 18, 04 ; KINGS_ROCK
	item_picture POWDER,       24, 24, 24,  13, 23, 13 ; SILVERPOWDER
	item_picture AMULET_COIN,  31, 30, 06,  30, 22, 06 ; AMULET_COIN
	item_picture CLEANSE_TAG,  23, 10, 10,  18, 18, 18 ; CLEANSE_TAG
	item_picture MYSTIC_WATER, 19, 27, 31,  11, 11, 26 ; MYSTIC_WATER
	item_picture TWISTEDSPOON, 19, 21, 21,  13, 16, 16 ; TWISTEDSPOON
	item_picture BLACK_BELT,   12, 11, 12,  09, 08, 09 ; BLACKBELT_I
	item_picture BLACKGLASSES, 12, 11, 12,  09, 08, 09 ; BLACKGLASSES
	item_picture SCARF,        31, 22, 26,  28, 11, 18 ; PINK_BOW
	item_picture LEEK,         22, 22, 17,  15, 23, 01 ; STICK
	item_picture SMOKE_BALL,   24, 18, 26,  18, 12, 20 ; SMOKE_BALL
	item_picture NEVERMELTICE, 20, 26, 28,  14, 20, 24 ; NEVERMELTICE
	item_picture MAGNET,       18, 20, 18,  27, 07, 07 ; MAGNET
	item_picture EVERSTONE,    22, 25, 26,  13, 17, 19 ; EVERSTONE
	item_picture SPELL_TAG,    18, 18, 18,  31, 16, 16 ; SPELL_TAG
	item_picture MIRACLE_SEED, 29, 29, 11,  24, 24, 06 ; MIRACLE_SEED
	item_picture BONE,         26, 26, 21,  19, 19, 16 ; THICK_CLUB
	item_picture FOCUS_BAND,   23, 10, 10,  28, 21, 06 ; FOCUS_BAND
	item_picture HARD_STONE,   22, 21, 21,  10, 09, 09 ; HARD_STONE
	item_picture LUCKY_EGG,    27, 29, 30,  20, 21, 22 ; LUCKY_EGG
	item_picture CHARCOAL,     17, 17, 17,  08, 08, 08 ; CHARCOAL
	item_picture SCOPE_LENS,   18, 20, 22,  29, 24, 09 ; SCOPE_LENS
	item_picture METAL_COAT,   22, 24, 24,  13, 16, 16 ; METAL_COAT
	item_picture DRAGON_FANG,  23, 20, 19,  16, 13, 12 ; DRAGON_FANG
	item_picture LEFTOVERS,    28, 10, 10,  15, 18, 04 ; LEFTOVERS
	item_picture DRAGON_SCALE, 19, 27, 31,  13, 21, 25 ; DRAGON_SCALE
	item_picture BERSERK_GENE, 31, 22, 16,  17, 14, 18 ; BERSERK_GENE
	item_picture LIGHT_BALL,   28, 27, 05,  20, 20, 02 ; LIGHT_BALL
	item_picture SCARF,        31, 27, 28,  27, 06, 08 ; POLKADOT_BOW
	item_picture UPGRADE,      20, 26, 20,  31, 27, 00 ; UP_GRADE
	item_picture FLAME_ORB,    31, 17, 12,  31, 07, 07 ; FLAME_ORB
	item_picture TOXIC_ORB,    24, 12, 29,  14, 05, 27 ; TOXIC_ORB
	item_picture EVIOLITE,     26, 18, 29,  22, 15, 28 ; EVIOLITE
	item_picture WIDE_LENS,    27, 14, 06,  03, 25, 31 ; WIDE_LENS
	item_picture BLACK_SLUDGE, 17, 17, 21,  14, 14, 17 ; BLACK_SLUDGE
	item_picture LIFE_ORB,     28, 08, 28,  24, 06, 25 ; LIFE_ORB
	item_picture FOCUS_SASH,   31, 28, 10,  23, 06, 06 ; FOCUS_SASH
	item_picture ROCKY_HELMET, 31, 25, 00,  19, 19, 19 ; ROCKY_HELMET
	item_picture EXPERT_BELT,  12, 11, 12,  09, 08, 09 ; EXPERT_BELT
	item_picture MUSCLE_BAND,  26, 23, 03,  26, 04, 04 ; MUSCLE_BAND
	item_picture WISE_GLASSES, 12, 11, 12,  09, 08, 09 ; WISE_GLASSES
	item_picture SHELL_BELL,   19, 25, 24,  15, 17, 17 ; SHELL_BELL
	item_picture BIG_ROOT,     22, 16, 07,  17, 11, 02 ; BIG_ROOT
	item_picture BINDING_BAND, 26, 20, 10,  19, 12, 04 ; BINDING_BAND
	item_picture MACHO_BRACE,  25, 25, 08,  09, 16, 10 ; MACHO_BRACE
	item_picture POWER_WEIGHT, 12, 29, 15,  08, 25, 10 ; POWER_WEIGHT
	item_picture POWER_WEIGHT, 30, 14, 14,  23, 10, 10 ; POWER_BRACER
	item_picture POWER_WEIGHT, 29, 22, 12,  22, 14, 07 ; POWER_BELT
	item_picture POWER_WEIGHT, 12, 26, 29,  04, 18, 24 ; POWER_ANKLET
	item_picture POWER_LENS,   31, 12, 31,  24, 08, 26 ; POWER_LENS
	item_picture POWER_WEIGHT, 29, 28, 12,  24, 20, 03 ; POWER_BAND
	item_picture CHOICE_BAND,  22, 22, 24,  27, 11, 11 ; CHOICE_BAND
	item_picture CHOICE_SPECS, 31, 31, 11,  30, 03, 03 ; CHOICE_SPECS
	item_picture SCARF,        19, 27, 31,  10, 21, 30 ; CHOICE_SCARF
	item_picture ASSAULT_VEST, 26, 10, 10,  18, 06, 07 ; ASSAULT_VEST
	item_picture POLICY,       21, 25, 27,  29, 18, 18 ; WEAKNESS_POLICY
	item_picture AIR_BALLOON,  31, 16, 16,  30, 09, 09 ; AIR_BALLOON
	item_picture LIGHT_CLAY,   23, 28, 15,  17, 23, 10 ; LIGHT_CLAY
	item_picture HERB,         28, 26, 28,  18, 15, 18 ; WHITE_HERB
	item_picture HERB,         18, 28, 28,  07, 18, 18 ; MENTAL_HERB
	item_picture HERB,         29, 07, 07,  22, 06, 06 ; POWER_HERB
	item_picture METRONOME_I,  15, 23, 28,  08, 13, 09 ; METRONOME_ITEM
	item_picture LOADED_DICE,  14, 26, 02,  08, 13, 01 ; LOADED_DICE
	item_picture ABSORB_BULB,  19, 28, 14,  08, 17, 26 ; ABSORB_BULB
	item_picture CELL_BATTERY, 31, 27, 08,  14, 15, 18 ; CELL_BATTERY
	item_picture SNOWBALL,     25, 29, 31,  14, 21, 28 ; SNOWBALL
	item_picture LUMINOUSMOSS, 17, 30, 21,  05, 19, 14 ; LUMINOUS_MOSS
	item_picture SAFE_GOGGLES, 10, 16, 10,  22, 07, 08 ; SAFETY_GOGGLES
	item_picture ZOOM_LENS,    26, 09, 09,  24, 23, 07 ; ZOOM_LENS
	item_picture HEAVY_BOOTS,  25, 18, 10,  13, 08, 05 ; HEAVY_BOOTS
.IndirectEnd::

ItemPicturesTraining:
	item_picture VITAMIN,      13, 20, 29,  18, 11, 07 ; HP_UP
	item_picture VITAMIN,      30, 20, 00,  18, 11, 07 ; PROTEIN
	item_picture VITAMIN,      06, 20, 00,  18, 11, 07 ; IRON
	item_picture VITAMIN,      05, 20, 30,  18, 11, 07 ; CARBOS
	item_picture VITAMIN,      30, 08, 00,  18, 11, 07 ; CALCIUM
	item_picture RARE_CANDY,   15, 18, 29,  10, 12, 24 ; RARE_CANDY
	item_picture VITAMIN,      23, 11, 23,  18, 11, 07 ; PP_UP
	item_picture VITAMIN,      16, 27, 00,  18, 11, 07 ; ZINC
	item_picture ABILITY_CAP,  13, 21, 29,  21, 13, 31 ; ABILITY_CAPSULE
	item_picture ABILITYPATCH, 17, 28, 31,  08, 20, 22 ; ABILITY_PATCH
	item_picture EXP_CANDY_S,  18, 29, 31,  03, 21, 24 ; EXP_CANDY_S
	item_picture EXP_CANDY_S,  31, 26, 12,  27, 15, 03 ; EXP_CANDY_M
	item_picture EXP_CANDY_L,  18, 29, 31,  03, 21, 24 ; EXP_CANDY_L
	item_picture EXP_CANDY_L,  31, 26, 12,  27, 15, 03 ; EXP_CANDY_XL
	item_picture MINT_LEAF,    13, 25, 12,  09, 19, 08 ; MINT
.IndirectEnd::

ItemPicturesTreasures:
	item_picture NUGGET,       31, 25, 09,  19, 14, 02 ; NUGGET
	item_picture HELIX_FOSSIL, 20, 15, 00,  15, 10, 00 ; HELIX_FOSSIL
	item_picture DOME_FOSSIL,  20, 15, 00,  15, 10, 00 ; DOME_FOSSIL
	item_picture LEAF,         19, 24, 22,  12, 16, 15 ; SILVER_LEAF
	item_picture LEAF,         31, 25, 08,  27, 18, 01 ; GOLD_LEAF
	item_picture BIG_MUSHROOM, 31, 14, 11,  26, 07, 04 ; TINYMUSHROOM
	item_picture BIG_MUSHROOM, 31, 24, 16,  27, 15, 06 ; BIG_MUSHROOM
	item_picture OLD_AMBER,    30, 22, 00,  22, 14, 00 ; OLD_AMBER
	item_picture DOME_FOSSIL,  16, 20, 08,  10, 13, 03 ; ROOT_FOSSIL
	item_picture SLOWPOKETAIL, 31, 23, 24,  28, 14, 16 ; SLOWPOKETAIL
	item_picture PEARL,        19, 25, 24,  15, 17, 17 ; PEARL
	item_picture BIG_PEARL,    19, 25, 24,  15, 17, 17 ; BIG_PEARL
	item_picture HELIX_FOSSIL, 24, 13, 08,  15, 07, 03 ; CLAW_FOSSIL
	item_picture SAND,         27, 14, 14,  12, 19, 26 ; STARDUST
	item_picture STAR_PIECE,   30, 20, 20,  27, 14, 14 ; STAR_PIECE
	item_picture DOME_FOSSIL,  22, 18, 14,  13, 09, 06 ; URSA_FOSSIL
	item_picture HELIX_FOSSIL, 12, 18, 24,  05, 10, 16 ; FIN_FOSSIL
	item_picture DOME_FOSSIL,  24, 22, 20,  13, 12, 12 ; FANG_FOSSIL
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; BRICK_PIECE
.IndirectEnd::

ItemPicturesKeyItems:
	item_picture BICYCLE,      22, 12, 12,  12, 12, 12 ; BICYCLE
	item_picture COIN_CASE,    24, 21, 07,  21, 07, 07 ; COIN_CASE
	item_picture ITEMFINDER,   08, 17, 25,  26, 12, 12 ; ITEMFINDER
	item_picture OLD_ROD,      24, 19, 08,  19, 13, 01 ; OLD_ROD
	item_picture GOOD_ROD,     22, 25, 08,  25, 11, 07 ; GOOD_ROD
	item_picture SUPER_ROD,    18, 16, 16,  10, 10, 17 ; SUPER_ROD
	item_picture RED_SCALE,    31, 18, 18,  29, 07, 07 ; RED_SCALE
	item_picture SECRETPOTION, 23, 13, 04,  28, 27, 02 ; SECRETPOTION
	item_picture S_S_TICKET,   12, 22, 29,  06, 13, 17 ; S_S_TICKET
	item_picture MYSTERY_EGG,  29, 26, 18,  08, 19, 11 ; MYSTERY_EGG
	item_picture CLEAR_BELL,   06, 22, 24,  04, 15, 17 ; CLEAR_BELL
	item_picture SILVER_WING,  21, 24, 30,  16, 19, 24 ; SILVER_WING
	item_picture GS_BALL,      28, 19, 05,  15, 14, 16 ; GS_BALL
	item_picture CARD_KEY,     15, 22, 31,  07, 13, 31 ; BLUE_CARD
	item_picture CARD_KEY,     31, 14, 00,  04, 15, 29 ; CARD_KEY
	item_picture MACHINE_PART, 19, 19, 21,  13, 13, 16 ; MACHINE_PART
	item_picture NO_ITEM,      24, 24, 24,  16, 16, 16 ; EGG_TICKET
	item_picture LOST_ITEM,    31, 20, 25,  28, 15, 23 ; LOST_ITEM
	item_picture BASEMENT_KEY, 20, 21, 23,  11, 12, 16 ; BASEMENT_KEY
	item_picture S_S_TICKET,   13, 23, 00,  26, 13, 12 ; PASS
	item_picture SQUIRTBOTTLE, 10, 15, 31,  22, 18, 08 ; SQUIRTBOTTLE
	item_picture SILVER_WING,  29, 09, 08,  17, 24, 13 ; RAINBOW_WING
	item_picture BIRD_WHISTLE, 21, 10, 09,  16, 06, 05 ; BIRD_WHISTLE
	item_picture LANTERN,      27, 17, 08,  16, 05, 04 ; LANTERN
	item_picture HATCHET,      17, 12, 09,  11, 11, 12 ; HATCHET
	item_picture PICKAXE,      17, 13, 09,  11, 11, 12 ; PICKAXE
	item_picture FLIPPERS,     18, 23, 27,  07, 10, 15 ; FLIPPERS
	item_picture SHINY_CHARM,  07, 26, 31,  10, 15, 29 ; SHINY_CHARM
	item_picture WING_CASE,    24, 19, 12,  15, 10, 05 ; ELM_PARCEL
	item_picture WING_CASE,    27, 24, 16,  12, 18, 10 ; OAK_PARCEL
	item_picture WING_CASE,    23, 26, 28,  10, 16, 22 ; BIRCH_PARCEL
	item_picture POKEGEAR,     31, 26, 07,  20, 21, 23 ; VS_SEEKER
	item_picture FIELD_GUIDE,  12, 23, 10,  04, 13, 06 ; FIELD_GUIDE
.IndirectEnd::

ItemPicturesBalls:
	item_picture MASTER_BALL,  12, 08, 18,  28, 02, 16 ; MASTER_BALL
	item_picture ULTRA_BALL,   31, 26, 07,  07, 07, 08 ; ULTRA_BALL
	item_picture GREAT_BALL,   00, 17, 25,  30, 10, 06 ; GREAT_BALL
	item_picture POKE_BALL,    31, 31, 31,  30, 10, 06 ; POKE_BALL
	item_picture HEAVY_BALL,   07, 07, 08,  00, 15, 21 ; HEAVY_BALL
	item_picture LEVEL_BALL,   31, 27, 04,  30, 10, 06 ; LEVEL_BALL
	item_picture LURE_BALL,    00, 19, 21,  30, 10, 06 ; LURE_BALL
	item_picture FAST_BALL,    31, 25, 08,  31, 15, 00 ; FAST_BALL
	item_picture FRIEND_BALL,  07, 20, 00,  30, 10, 06 ; FRIEND_BALL
	item_picture MOON_BALL,    30, 24, 08,  00, 21, 23 ; MOON_BALL
	item_picture LOVE_BALL,    31, 25, 26,  31, 16, 19 ; LOVE_BALL
	item_picture PARK_BALL,    00, 10, 10,  14, 20, 05 ; PARK_BALL
.IndirectEnd::

ItemPictureTypeColors:
; the TM/HM disc's two colours for each type (the types in order, without the unused gap)
	table_width PAL_COLOR_SIZE * 2
	RGB 28, 28, 29
	RGB 24, 24, 23 ; NORMAL
	RGB 30, 24, 18
	RGB 31, 13, 00 ; FIGHTING
	RGB 21, 29, 31
	RGB 24, 24, 23 ; FLYING
	RGB 31, 25, 20
	RGB 24, 11, 26 ; POISON
	RGB 31, 31, 18
	RGB 28, 24, 08 ; GROUND
	RGB 30, 27, 20
	RGB 27, 21, 08 ; ROCK
	RGB 17, 26, 24
	RGB 10, 20, 17 ; BIRD
	RGB 27, 30, 24
	RGB 17, 29, 13 ; BUG
	RGB 29, 25, 30
	RGB 24, 11, 26 ; GHOST
	RGB 26, 26, 25
	RGB 05, 19, 19 ; STEEL
	RGB 31, 27, 18
	RGB 31, 20, 03 ; FIRE
	RGB 21, 26, 30
	RGB 00, 20, 29 ; WATER
	RGB 22, 30, 26
	RGB 00, 29, 20 ; GRASS
	RGB 31, 28, 14
	RGB 31, 24, 00 ; ELECTRIC
	RGB 31, 26, 24
	RGB 31, 20, 18 ; PSYCHIC
	RGB 22, 30, 31
	RGB 11, 26, 29 ; ICE
	RGB 17, 24, 31
	RGB 31, 21, 14 ; DRAGON
	RGB 22, 26, 25
	RGB 05, 19, 19 ; DARK
	RGB 29, 23, 30
	RGB 31, 17, 26 ; FAIRY
	RGB 17, 26, 24
	RGB 10, 20, 17 ; UNKNOWN
	assert_table_length NUM_ITEM_PICTURE_TYPES
