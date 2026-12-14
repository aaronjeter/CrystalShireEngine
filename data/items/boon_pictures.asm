; Each boon's picture (data/items/picture_files.asm) and the two colours that replace the
; picture's light and dark gray, as in data/items/pictures.asm. Entries correspond to BOON_*
; constants. Lure, Incubator, Exp. Charm, Catch Charm and Pickup use stand-in pictures.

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
	assert_table_length NUM_BOONS
