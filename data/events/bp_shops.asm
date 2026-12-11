; BP shops (engine/events/bp_shop.asm), indexed by BPSHOP_* (constants/facility_constants.asm).
; Each vendor sells one tier; later facilities have several vendors.

MACRO bp_item
; item, price in BP
	dw \1
	db \2
ENDM

BPShops:
	table_width 2
	dw BPShopTier1
	dw BPShopTier2
	dw BPShopTier3
	dw BPShopTier4
	dw BPShopCosmetic
	assert_table_length NUM_BPSHOPS

BPShopTier1: ; cheap
	bp_item EXP_CANDY_L, 1
	bp_item PP_UP, 1
	bp_item ABILITY_CAPSULE, 1
	bp_item MINT, 1
	bp_item POWER_HERB, 2
	bp_item METRONOME_ITEM, 2
	bp_item LOADED_DICE, 2
	bp_item ABSORB_BULB, 2
	bp_item CELL_BATTERY, 2
	bp_item SNOWBALL, 2
	bp_item LUMINOUS_MOSS, 2
	bp_item SAFETY_GOGGLES, 2
	bp_item ZOOM_LENS, 2
	dw -1

BPShopTier2: ; utility
	bp_item WIDE_LENS, 4
	bp_item BIG_ROOT, 4
	bp_item BINDING_BAND, 4
	bp_item HEAVY_BOOTS, 4
	bp_item BERRY_JUICE, 1
	bp_item EXP_CANDY_XL, 2
	bp_item MACHO_BRACE, 1
	bp_item POWER_WEIGHT, 1
	bp_item POWER_BRACER, 1
	bp_item POWER_BELT, 1
	bp_item POWER_ANKLET, 1
	bp_item POWER_LENS, 1
	bp_item POWER_BAND, 1
	bp_item ABILITY_PATCH, 2
	dw -1

BPShopTier3: ; solid held items
	bp_item AIR_BALLOON, 5
	bp_item WHITE_HERB, 5
	bp_item MENTAL_HERB, 5
	bp_item FOCUS_SASH, 8
	bp_item SHELL_BELL, 8
	bp_item FLAME_ORB, 8
	bp_item TOXIC_ORB, 8
	bp_item BLACK_SLUDGE, 5
	bp_item MUSCLE_BAND, 6
	bp_item WISE_GLASSES, 6
	bp_item LIGHT_CLAY, 8
	bp_item ROCKY_HELMET, 10
	bp_item EXPERT_BELT, 10
	bp_item WEAKNESS_POLICY, 10
	dw -1

BPShopTier4: ; premium
	bp_item EVIOLITE, 16
	bp_item LIFE_ORB, 16
	bp_item LEFTOVERS, 12
	bp_item ASSAULT_VEST, 20
	bp_item CHOICE_BAND, 24
	bp_item CHOICE_SPECS, 24
	bp_item CHOICE_SCARF, 24
	dw -1

BPShopCosmetic:
	bp_item GOLD_LEAF, 2
	bp_item MARVEL_SCALE, 10
	bp_item MIRROR_SCALE, 1
	dw -1
