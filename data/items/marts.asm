MACRO mart_list
; mart_list Label: a mart's items (dw ITEM lines), up to end_mart_list. The list
; starts with its number of items, counted from the lines.
\1:
	db (\1.End - \1 - 1) / 2 ; # items
	REDEF _mart_list EQUS "\1"
ENDM

MACRO end_mart_list
.End:
	assert ({_mart_list}.End - {_mart_list} - 1) / 2 <= MAX_MART_ITEMS, \
		"{_mart_list} has more than {d:MAX_MART_ITEMS} items"
ENDM

Marts:
; entries correspond to MART_* constants (see constants/mart_constants.asm)
	table_width 2
	dw MartCherrygrove
	dw MartViolet
	dw MartAzalea
	dw MartCianwood
	dw MartGoldenrod2F1
	dw MartGoldenrod2F2
	dw MartGoldenrod3F
	dw MartGoldenrod4F
	dw MartGoldenrod5F1
	dw MartGoldenrod5F2
	dw MartGoldenrod5F3
	dw MartGoldenrod5F4
	dw MartOlivine
	dw MartEcruteak
	dw MartMahogany1
	dw MartMahogany2
	dw MartBlackthorn
	dw MartViridian
	dw MartPewter
	dw MartCerulean
	dw MartLavender
	dw MartVermilion
	dw MartCeladon2F1
	dw MartCeladon2F2
	dw MartCeladon3F
	dw MartCeladon4F
	dw MartCeladon4FStones
	dw MartCeladon5F1
	dw MartCeladon5F2
	dw MartFuchsia
	dw MartSaffron
	dw MartMtMoon
	dw MartIndigoPlateau
	dw MartUnderground
	dw MartMegaMart
	dw Lilycove2FPokeballs
	dw Lilycove2FGear
	dw Lilycove3FTms
	dw Lilycove4FStones
	dw Lilycove5FMedicine
	dw Lilycove5FDrugs
	dw MartOldale
	dw MartPetalburg
	dw MartRustboro
	dw MartVerdanturf
	dw MartSlateport
	dw MartMauville
	dw MartFallarbor
	dw MartLavaridge
	dw MartFortree
	dw MartMossdeep
	dw MartSootopolis
	dw MartBattleResort
	dw MartSlateportMarket
	dw MartRoute104FlowerHouse
	dw wBadgeMartList ; MART_STANDARD: built by BuildBadgeMart
	assert_table_length NUM_MARTS

	mart_list MartCherrygrove
	dw MYSTIC_WATER
	dw POKE_DOLL
	end_mart_list

	mart_list MartViolet
	dw SHARP_BEAK
	dw ZOOM_LENS
	dw EVERSTONE
	end_mart_list

	mart_list MartAzalea
	dw CHARCOAL
	dw SILVERPOWDER
	dw SMOKE_BALL
	end_mart_list

	mart_list MartCianwood
	dw POTION
	dw SUPER_POTION
	dw HYPER_POTION
	dw FULL_HEAL
	dw REVIVE
	dw MAX_REVIVE
	dw ETHER
	dw MAX_ETHER
	dw ELIXER
	dw BLACKBELT_I
	end_mart_list

	mart_list MartGoldenrod2F1
	dw POTION
	dw SUPER_POTION
	dw ANTIDOTE
	dw PARLYZ_HEAL
	dw AWAKENING
	dw BURN_HEAL
	dw ICE_HEAL
	end_mart_list

	mart_list MartGoldenrod2F2
	dw POKE_BALL
	dw GREAT_BALL
	dw ESCAPE_ROPE
	dw REPEL
	dw REVIVE
	dw FULL_HEAL
	dw POKE_DOLL
	end_mart_list

	mart_list MartGoldenrod3F
	dw FIRE_STONE
	dw THUNDERSTONE
	dw WATER_STONE
	dw LEAF_STONE
	dw MOON_STONE
	dw SUN_STONE
	dw DAWN_STONE
	dw ICE_STONE
	end_mart_list

	mart_list MartGoldenrod4F
	dw PROTEIN
	dw IRON
	dw CARBOS
	dw CALCIUM
	dw HP_UP
	dw ZINC
	dw MACHO_BRACE
	dw POWER_WEIGHT
	dw POWER_BRACER
	dw POWER_BELT
	dw POWER_ANKLET
	dw POWER_LENS
	dw POWER_BAND
	end_mart_list

	mart_list MartGoldenrod5F1
	dw TM_THUNDERPUNCH
	dw TM_FIRE_PUNCH
	dw TM_ICE_PUNCH
	end_mart_list

	mart_list MartGoldenrod5F2
	dw TM_THUNDERPUNCH
	dw TM_FIRE_PUNCH
	dw TM_ICE_PUNCH
	dw TM_HEADBUTT
	end_mart_list

	mart_list MartGoldenrod5F3
	dw TM_THUNDERPUNCH
	dw TM_FIRE_PUNCH
	dw TM_ICE_PUNCH
	dw TM_ROCK_SMASH
	end_mart_list

	mart_list MartGoldenrod5F4
	dw TM_THUNDERPUNCH
	dw TM_FIRE_PUNCH
	dw TM_ICE_PUNCH
	dw TM_HEADBUTT
	dw TM_ROCK_SMASH
	end_mart_list

	mart_list MartOlivine
	dw METAL_COAT
	dw MYSTIC_WATER
	dw ETHER
	end_mart_list

	mart_list MartEcruteak
	dw SPELL_TAG
	dw CLEANSE_TAG
	dw ETHER
	dw EVERSTONE
	end_mart_list

	mart_list MartMahogany1
	dw TINYMUSHROOM
	dw SLOWPOKETAIL
	dw POKE_BALL
	dw POTION
	end_mart_list

	mart_list MartMahogany2
	dw RAGECANDYBAR
	dw NEVERMELTICE
	dw BIG_MUSHROOM
	end_mart_list

	mart_list MartBlackthorn
	dw DRAGON_FANG
	dw MAX_ETHER
	dw DRAGON_SCALE
	dw POWER_HERB
	end_mart_list

	mart_list MartViridian
	dw PINK_BOW
	dw POKE_DOLL
	end_mart_list

	mart_list MartPewter
	dw HARD_STONE
	dw SAFETY_GOGGLES
	dw MOON_STONE
	end_mart_list

	mart_list MartCerulean
	dw MYSTIC_WATER
	dw ABSORB_BULB
	dw LUMINOUS_MOSS
	end_mart_list

	mart_list MartLavender
	dw CLEANSE_TAG
	dw SPELL_TAG
	dw POKE_DOLL
	dw ETHER
	end_mart_list

	mart_list MartVermilion
	dw MAGNET
	dw TM_THIEF
	dw ETHER
	dw MAX_ETHER
	end_mart_list

	mart_list MartCeladon2F1
	dw POTION
	dw SUPER_POTION
	dw HYPER_POTION
	dw MAX_POTION
	dw REVIVE
	dw SUPER_REPEL
	dw MAX_REPEL
	end_mart_list

	mart_list MartCeladon2F2
	dw POKE_BALL
	dw GREAT_BALL
	dw ULTRA_BALL
	dw ESCAPE_ROPE
	dw FULL_HEAL
	dw ANTIDOTE
	dw BURN_HEAL
	dw ICE_HEAL
	dw AWAKENING
	dw PARLYZ_HEAL
	end_mart_list

	mart_list MartCeladon3F
	dw TM_LIGHT_SCREEN
	dw TM_REFLECT
	dw TM_HIDDEN_POWER
	dw TM_SUNNY_DAY
	dw TM_PROTECT
	dw TM_RAIN_DANCE
	dw TM_SANDSTORM
	dw TM_ELECTRIC_TERRAIN
	dw TM_GRASSY_TERRAIN
	dw TM_MISTY_TERRAIN
	dw TM_PSYCHIC_TERRAIN
	end_mart_list

	mart_list MartCeladon4F
	dw POKE_DOLL
	dw POWER_HERB
	dw METRONOME_ITEM
	dw LOADED_DICE
	dw ABSORB_BULB
	dw CELL_BATTERY
	dw SNOWBALL
	dw LUMINOUS_MOSS
	dw SAFETY_GOGGLES
	dw ZOOM_LENS
	end_mart_list

	mart_list MartCeladon4FStones
	dw FIRE_STONE
	dw THUNDERSTONE
	dw WATER_STONE
	dw LEAF_STONE
	dw MOON_STONE
	dw SUN_STONE
	dw DAWN_STONE
	dw ICE_STONE
	end_mart_list

	mart_list MartCeladon5F1
	dw HP_UP
	dw PROTEIN
	dw IRON
	dw CARBOS
	dw CALCIUM
	dw ZINC
	end_mart_list

	mart_list MartCeladon5F2
	dw MACHO_BRACE
	dw POWER_WEIGHT
	dw POWER_BRACER
	dw POWER_BELT
	dw POWER_ANKLET
	dw POWER_LENS
	dw POWER_BAND
	end_mart_list

	mart_list MartFuchsia
	dw POISON_BARB
	dw SMOKE_BALL
	dw BLACK_SLUDGE
	dw TM_TOXIC_SPIKES
	end_mart_list

	mart_list MartSaffron
	dw TWISTEDSPOON
	dw ELIXER
	dw METRONOME_ITEM
	dw ZOOM_LENS
	end_mart_list

	mart_list MartMtMoon
	dw POKE_DOLL
	dw FRESH_WATER
	dw SODA_POP
	dw LEMONADE
	dw REPEL
	end_mart_list

	mart_list MartIndigoPlateau
	dw MAX_REVIVE
	dw ELIXER
	dw MAX_ETHER
	end_mart_list

	mart_list MartUnderground
	dw ENERGYPOWDER
	dw ENERGY_ROOT
	dw HEAL_POWDER
	dw REVIVAL_HERB
	end_mart_list

	mart_list MartMegaMart
	dw KANTOITE_X
	dw KANTOITE_Y
	dw JOHTOITE_X
	dw HOENNITE_X
	end_mart_list

	mart_list Lilycove2FPokeballs
	dw POKE_BALL
	dw GREAT_BALL
	dw ULTRA_BALL
	dw LURE_BALL
	dw HEAVY_BALL
	dw FAST_BALL
	dw FRIEND_BALL
	dw MOON_BALL
	end_mart_list

	mart_list Lilycove2FGear
	dw ESCAPE_ROPE
	dw REPEL
	dw SUPER_REPEL
	dw POWER_HERB
	dw SAFETY_GOGGLES
	dw ZOOM_LENS
	dw METRONOME_ITEM
	dw MAX_REPEL	
	dw POKE_DOLL
	end_mart_list

	mart_list Lilycove3FTms
	dw TM_LIGHT_SCREEN
	dw TM_REFLECT
	dw TM_ROCK_SMASH
	dw TM_HIDDEN_POWER
	dw TM_STEEL_WING
	dw TM_BRICK_BREAK
	dw TM_DIG
	dw TM_SANDSTORM
	dw TM_SNOWSCAPE
	dw TM_ELECTRIC_TERRAIN
	dw TM_GRASSY_TERRAIN
	dw TM_MISTY_TERRAIN
	dw TM_PSYCHIC_TERRAIN
	end_mart_list

	mart_list Lilycove4FStones
	dw FIRE_STONE
	dw THUNDERSTONE
	dw WATER_STONE
	dw LEAF_STONE
	dw MOON_STONE
	dw SUN_STONE
	dw DAWN_STONE
	dw ICE_STONE
	dw ABSORB_BULB
	dw CELL_BATTERY
	dw SNOWBALL
	dw LUMINOUS_MOSS
	dw LOADED_DICE
	end_mart_list

	mart_list Lilycove5FMedicine
	dw HYPER_POTION
	dw MAX_POTION
	dw FULL_HEAL
	dw REVIVE
	dw ETHER
	dw MAX_ETHER
	dw FULL_RESTORE
	end_mart_list

	mart_list Lilycove5FDrugs
	dw PROTEIN
	dw IRON
	dw CARBOS
	dw CALCIUM
	dw HP_UP
	dw ZINC
	dw MACHO_BRACE
	dw POWER_WEIGHT
	dw POWER_BRACER
	dw POWER_BELT
	dw POWER_ANKLET
	dw POWER_LENS
	dw POWER_BAND
	end_mart_list

	mart_list DefaultMart
	dw POKE_BALL
	dw POTION
	end_mart_list

	mart_list MartOldale
	dw MIRACLE_SEED
	dw POKE_DOLL
	end_mart_list

	mart_list MartPetalburg
	dw PINK_BOW
	dw LOADED_DICE
	dw METRONOME_ITEM
	end_mart_list

	mart_list MartRustboro
	dw HARD_STONE
	dw EVERSTONE
	dw SAFETY_GOGGLES
	end_mart_list

	mart_list MartVerdanturf
	dw POLKADOT_BOW
	dw POKE_DOLL
	end_mart_list

	mart_list MartSlateport
	dw MYSTIC_WATER
	dw ETHER
	end_mart_list

	mart_list MartMauville
	dw MAGNET
	dw CELL_BATTERY
	dw THUNDERSTONE
	end_mart_list

	mart_list MartFallarbor
	dw SOFT_SAND
	dw BLACKGLASSES
	dw MAX_ETHER
	end_mart_list

	mart_list MartLavaridge
	dw CHARCOAL
	dw ENERGYPOWDER
	dw ENERGY_ROOT
	dw HEAL_POWDER
	dw REVIVAL_HERB
	end_mart_list

	mart_list MartFortree
	dw SHARP_BEAK
	dw POWER_HERB
	dw ZOOM_LENS
	end_mart_list

	mart_list MartMossdeep
	dw TWISTEDSPOON
	dw MAX_ETHER
	dw METRONOME_ITEM
	end_mart_list

	mart_list MartSootopolis
	dw MYSTIC_WATER
	dw MAX_ETHER
	dw ELIXER
	end_mart_list

	mart_list MartBattleResort
	dw MAX_REVIVE
	dw ELIXER
	dw MAX_ETHER
	end_mart_list

	mart_list MartSlateportMarket
	dw ORAN_BERRY
	dw CHERI_BERRY
	dw CHESTO_BERRY
	dw PECHA_BERRY
	dw RAWST_BERRY
	dw ASPEAR_BERRY
	dw PERSIM_BERRY
	end_mart_list

	mart_list MartRoute104FlowerHouse
	dw ORAN_BERRY
	dw PECHA_BERRY
	dw CHERI_BERRY
	dw CHESTO_BERRY
	dw RAWST_BERRY
	dw ASPEAR_BERRY
	dw PERSIM_BERRY
	end_mart_list
