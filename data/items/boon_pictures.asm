; Each boon's picture (data/items/picture_files.asm) and the two colours that replace the
; picture's light and dark gray, as in data/items/pictures.asm. Entries correspond to BOON_*
; constants. The boons without a matching item use stand-in pictures (the training charms:
; the Shiny Charm in their stat's Power item colours; the status cures: their cure berry).

BoonPictures:
	table_width ITEM_PICTURE_ENTRY_LENGTH
	item_picture AMULET_COIN,  31, 30, 06,  30, 22, 06 ; BOON_AMULET_COIN
	item_picture LURE_BALL,    00, 19, 21,  30, 10, 06 ; BOON_LURE
	item_picture CLEANSE_TAG,  23, 10, 10,  18, 18, 18 ; BOON_CLEANSE
	item_picture MYSTERY_EGG,  29, 26, 18,  08, 19, 11 ; BOON_INCUBATOR
	item_picture SHINY_CHARM,  07, 26, 31,  10, 15, 29 ; BOON_SHINY_CHARM
	item_picture LUCKY_EGG,    27, 29, 30,  20, 21, 22 ; BOON_EXP_CHARM
	item_picture POKE_BALL,    31, 31, 31,  30, 10, 06 ; BOON_CATCH_CHARM
	item_picture ITEMFINDER,   08, 17, 25,  26, 12, 12 ; BOON_PICKUP
	item_picture SHINY_CHARM,  12, 29, 15,  08, 25, 10 ; BOON_HP_CHARM
	item_picture SHINY_CHARM,  30, 14, 14,  23, 10, 10 ; BOON_ATK_CHARM
	item_picture SHINY_CHARM,  29, 22, 12,  22, 14, 07 ; BOON_DEF_CHARM
	item_picture SHINY_CHARM,  12, 26, 29,  04, 18, 24 ; BOON_SPD_CHARM
	item_picture SHINY_CHARM,  31, 12, 31,  24, 08, 26 ; BOON_SAT_CHARM
	item_picture SHINY_CHARM,  29, 28, 12,  24, 20, 03 ; BOON_SDF_CHARM
	item_picture MACHO_BRACE,  25, 25, 08,  09, 16, 10 ; BOON_MACHO_CHARM
	item_picture SMOKE_BALL,   24, 18, 26,  18, 12, 20 ; BOON_SMOKE_CHARM
	item_picture EVERSTONE,    22, 25, 26,  13, 17, 19 ; BOON_EVER_CHARM
	item_picture PECHA_BERRY,  31, 24, 19,  29, 18, 14 ; BOON_POISON_CURE
	item_picture RAWST_BERRY,  18, 26, 26,  16, 18, 21 ; BOON_BURN_CURE
	item_picture ASPEAR_BERRY, 30, 28, 10,  25, 22, 09 ; BOON_FREEZE_CURE
	item_picture CHERI_BERRY,  29, 12, 10,  15, 23, 09 ; BOON_PARLYZ_CURE
	item_picture CHESTO_BERRY, 18, 14, 28,  21, 21, 13 ; BOON_SLEEP_CURE
	item_picture LUM_BERRY,    18, 27, 09,  10, 20, 09 ; BOON_MIRACLE_CURE
	item_picture POTION,       20, 25, 23,  16, 12, 21 ; BOON_HEALER_CHARM
	item_picture MIRACLE_SEED, 29, 29, 11,  24, 24, 06 ; BOON_GREEN_THUMB
	item_picture SHINY_CHARM,  31, 22, 10,  24, 10, 06 ; BOON_ALPHA_CHARM
	item_picture OVAL_STONE,   30, 29, 24,  24, 22, 18 ; BOON_OVAL_CHARM
	item_picture CLEAR_BELL,   06, 22, 24,  04, 15, 17 ; BOON_SOOTHE_CHARM
	item_picture WIDE_LENS,    27, 14, 06,  03, 25, 31 ; BOON_KEEN_EYE
	item_picture ZOOM_LENS,    26, 09, 09,  24, 23, 07 ; BOON_COMPOUND_CHARM
	item_picture STAR_PIECE,   30, 20, 20,  27, 14, 14 ; BOON_PEDIGREE
	item_picture HEAVY_BOOTS,  25, 18, 10,  13, 08, 05 ; BOON_SILENT_STEP
	assert_table_length NUM_BOONS
