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
	const BOON_HP_CHARM    ; training charms: +TRAINING_CHARM_EVS EVs in their stat per
	const BOON_ATK_CHARM   ; Pokémon knocked out, as a Power item adds its 8 (in the stats'
	const BOON_DEF_CHARM   ; order of the EV yield: HP, Attack, Defense, Speed, Sp. Atk,
	const BOON_SPD_CHARM   ; Sp. Def)
	const BOON_SAT_CHARM
	const BOON_SDF_CHARM
	const BOON_MACHO_CHARM ; EVs gained x2, as a held Macho Brace (not stacking with it)
	const BOON_SMOKE_CHARM ; always run from wild battles, as a held Smoke Ball
	const BOON_EVER_CHARM  ; no evolution by level, happiness or stats, as a held Everstone
	const BOON_POISON_CURE ; the status cures: after each battle, the party's status is
	const BOON_BURN_CURE   ; cured (BoonStatusCures)
	const BOON_FREEZE_CURE
	const BOON_PARLYZ_CURE
	const BOON_SLEEP_CURE
	const BOON_MIRACLE_CURE ; every status
	const BOON_HEALER_CHARM ; every HEALER_CHARM_STEPS steps, the party heals 1/16 of max HP
	const BOON_GREEN_THUMB  ; fruit trees give two
	const BOON_ALPHA_CHARM  ; random alphas twice as often (1 in ALPHA_SPAWN_ODDS / 2)
	const BOON_OVAL_CHARM   ; the Day-Care's egg chance x2
	const BOON_SOOTHE_CHARM ; happiness gains x2
	const BOON_KEEN_EYE     ; wild Pokemon KEEN_EYE_LEVELS+ levels under the lead: half skipped
	const BOON_COMPOUND_CHARM ; the chance of a wild Pokemon holding no item x1/2
	const BOON_PEDIGREE     ; the map's wild build quality one tier higher
	const BOON_SILENT_STEP  ; spawns notice the player SILENT_STEP_RANGE tiles closer
DEF NUM_BOONS EQU const_value

DEF BOON_BYTES EQU 4 ; wBoonsOwned (a bit per boon) and the wBoonSlots block are this many bytes
	assert NUM_BOONS <= BOON_BYTES * 8

DEF NUM_TRAINING_CHARMS EQU BOON_SDF_CHARM - BOON_HP_CHARM + 1
	assert NUM_TRAINING_CHARMS == NUM_STATS
DEF TRAINING_CHARM_EVS EQU 4

DEF HEALER_CHARM_STEPS EQU 64 ; a power of 2
DEF KEEN_EYE_LEVELS EQU 5
DEF SILENT_STEP_RANGE EQU 2 ; a notice range never goes below 1

DEF MAX_BOON_SLOTS EQU 3 ; 1, +1 with 8 badges, +1 with 16 (any region's)
DEF BOON_SLOT2_BADGES EQU 8
DEF BOON_SLOT3_BADGES EQU 16
