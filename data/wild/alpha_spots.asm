MACRO alpha_spot
; map, x, y, species, level, chance[, flag, rule[, gone flag]]
;  species: a species, or ALPHA_RANDOM (from the map's spawn table)
;  level: a level, or 0 (the map's spawn level + 2, not past the level cap)
;  chance: 1-100 percent, rolled each time the player arrives on the map
;  flag, rule: it only has its chance if the event flag is set (ALPHA_IF_SET)
;   or not set (ALPHA_IF_CLEAR)
;  gone flag: set when it's beaten or caught, and it never comes back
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
	db -1 ; end
