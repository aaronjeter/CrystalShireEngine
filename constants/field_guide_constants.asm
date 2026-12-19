; The Field Guide (engine/pokedex/field_guide.asm)

; the ways to meet a wild Pokemon, in the order of the screen's tabs (wGuideCounts indexes)
	const_def
	const GUIDE_LAND
	const GUIDE_SURF
	const GUIDE_FISH
	const GUIDE_TREE ; Headbutt
	const GUIDE_ROCK ; Rock Smash
DEF NUM_GUIDE_METHODS EQU const_value

DEF GUIDE_CELLS       EQU 15 ; the most species of one method
DEF MAX_GUIDE_ENTRIES EQU 48

; wGuideEntries
rsreset
DEF GUIDE_ENTRY_SPECIES rw ; its index
DEF GUIDE_ENTRY_GROUPS  rb ; bit set: met in the morning, by day, at night; or with the Old, Good, Super Rod
DEF GUIDE_ENTRY_CHANCE  rb ; percent, the highest of its groups
DEF GUIDE_ENTRY_SUM     rb ; used as the list is made
DEF GUIDE_ENTRY_LENGTH EQU _RS
DEF GUIDE_ALL_GROUPS   EQU %111
