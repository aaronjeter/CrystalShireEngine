; Boons: items the player owns for good and equips in a few slots (engine/menus/boons.asm).
; BoonNames, BoonDescriptions, BoonConflicts and BoonPictures follow this order.
	const_def
	const BOON_AMULET_COIN ; prize money x2, as a held Amulet Coin
	const BOON_LURE        ; wild encounters x2
	const BOON_CLEANSE     ; wild encounters x1/2, as a held Cleanse Tag
	const BOON_INCUBATOR   ; Eggs hatch in half the steps
	const BOON_SHINY_CHARM ; as the Shiny Charm key item, and stacks with it
	const BOON_EXP_CHARM   ; battle Exp. x1.25 (a held Lucky Egg's x1.5 takes its place)
	const BOON_CATCH_CHARM ; catch rate x1.25
	const BOON_PICKUP      ; the follower picks up items twice as often
DEF NUM_BOONS EQU const_value

DEF BOON_BYTES EQU 4 ; wBoonsOwned (a bit per boon) and the wBoonSlots block are this many bytes
	assert NUM_BOONS <= BOON_BYTES * 8

DEF MAX_BOON_SLOTS EQU 3 ; 1, +1 with all Johto badges, +1 with 16 badges
DEF BOON_SLOT3_BADGES EQU 16
