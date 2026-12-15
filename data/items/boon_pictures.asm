; Each boon's picture (data/items/picture_files.asm) and the two colours that replace the
; picture's light and dark gray, as in data/items/pictures.asm. Entries correspond to BOON_*
; constants. Lure, Incubator, Exp. Charm, Catch Charm, Pickup and the training charms use
; stand-in pictures (the training charms: the Shiny Charm in their stat's Power item colours).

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
	assert_table_length NUM_BOONS
