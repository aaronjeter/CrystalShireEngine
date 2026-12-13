MACRO alpha_spot
; map, x, y, species, level, chance[, flag, rule[, gone flag]]
;  species: a species, or ALPHA_RANDOM (from the map's spawn table)
;  level: a level, or 0 (like a random alpha: ALPHA_CAP_GAP under the level
;   cap, or the map's spawn level + ALPHA_LEVEL_BONUS if higher), or ALPHA_PLUS + n
;   (the level cap, or the map's spawn level + n if higher)
;  chance: 1-100 percent, rolled each time the player arrives on the map
;  flag, rule: it only has its chance if the event flag is set (ALPHA_IF_SET)
;   or not set (ALPHA_IF_CLEAR)
;  gone flag: set when it's beaten or caught, and it doesn't come back until
;   the region's League clears it (ResetJohtoAlphaSpots etc.)
; The spot must be walkable land (not a warp, a pit or water). It's skipped
; for the visit if the player arrives on it or next to it, or an object
; stands on it.
	map_id \1
	db \2 + 4, \3 + 4
	dw \4
	db \5, \6
	assert 1 <= (\6) && (\6) <= 100, "alpha_spot chance is 1-100"
	IF _NARG >= 8
		dw \7
		db \8
	ELSE
		dw ALPHA_NO_FLAG
		db ALPHA_IF_SET
	ENDC
	IF _NARG >= 9
		dw \9
	ELSE
		dw ALPHA_NO_FLAG
	ENDC
ENDM

AlphaSpots:
; Alphas at a set place on a map (up to MAX_ALPHA_SPOTS per map). Each one is
; placed as the player arrives, if its flag allows it and its chance comes up.
; It's an ordinary alpha spawn there (Aggressive and Bold, so it may chase
; the player), but it's never recycled for being far away.
; Examples:
;	alpha_spot SILVER_CAVE_ROOM_3, 10, 6, TYRANITAR, 60, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_BEAT_SILVER_CAVE_ALPHA
;	alpha_spot ROUTE_36, 12, 8, ALPHA_RANDOM, 0, 25, EVENT_BEAT_ELITE_FOUR, ALPHA_IF_SET
;	alpha_spot ROUTE_29, 30, 10, ALPHA_RANDOM, 0, 100
; Johto
	alpha_spot ROUTE_32, 8, 10, MAREEP, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_ROUTE_32
	alpha_spot ILEX_FOREST, 25, 22, FARFETCH_D, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_ILEX_FOREST
	alpha_spot ROUTE_37, 14, 4, SUDOWOODO, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_ROUTE_37
	alpha_spot BURNED_TOWER_B1F, 5, 2, HOUNDOUR, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_BURNED_TOWER_B1F
	alpha_spot MOUNT_MORTAR_1F_OUTSIDE, 30, 9, MACHOKE, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_MOUNT_MORTAR_1F_OUTSIDE
	alpha_spot ROUTE_44, 24, 6, LICKITUNG, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_ROUTE_44
	alpha_spot ROUTE_45, 16, 65, DONPHAN, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_ROUTE_45
	alpha_spot SILVER_CAVE_ITEM_ROOMS, 5, 12, TYRANITAR, ALPHA_PLUS + 5, 100 ; (returns on every visit)
; Kanto
	alpha_spot VIRIDIAN_FOREST, 21, 21, PIKACHU, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_VIRIDIAN_FOREST
	alpha_spot MT_MOON_1F, 16, 5, CLEFAIRY, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_MT_MOON_1F
	alpha_spot ROCK_TUNNEL_B1F, 4, 18, KANGASKHAN, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_ROCK_TUNNEL_B1F
	alpha_spot ROUTE_10, 15, 4, ELECTABUZZ, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_ROUTE_10
	alpha_spot ROUTE_17, 8, 52, DODRIO, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_ROUTE_17
	alpha_spot DIGLETTS_CAVE, 4, 11, DUGTRIO, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_DIGLETTS_CAVE
	alpha_spot CINNABAR_VOLCANO, 6, 9, MAGMAR, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_CINNABAR_VOLCANO
	alpha_spot CERULEAN_CAVE_1F, 4, 6, STARMIE, ALPHA_PLUS + 5, 100 ; (returns on every visit)
; Hoenn
	alpha_spot ROUTE_102, 7, 19, RALTS, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_ROUTE_102
	alpha_spot PETALBURG_WOODS, 18, 25, SHROOMISH, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_PETALBURG_WOODS
	alpha_spot GRANITE_CAVE_B3F, 5, 15, MAWILE, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_GRANITE_CAVE_B3F
	alpha_spot ROUTE_113, 37, 8, SKARMORY, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_ROUTE_113
	alpha_spot LAVARIDGE_DESERT, 28, 12, VIBRAVA, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_LAVARIDGE_DESERT
	alpha_spot ROUTE_120, 8, 44, ABSOL, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_ROUTE_120
	alpha_spot MT_PYRE, 32, 28, CHIMECHO, ALPHA_PLUS + 5, 100, ALPHA_NO_FLAG, ALPHA_IF_SET, EVENT_ALPHA_MT_PYRE
	alpha_spot CAVE_OF_ORIGIN_DEPTHS, 8, 18, LUNATONE, ALPHA_PLUS + 5, 100 ; (returns on every visit)
	db -1 ; end
