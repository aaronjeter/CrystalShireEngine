MoveEffectPriorities:
; Higher goes first; normal is BASE_PRIORITY (1). As the modern games: Helping Hand (+5),
; Protect/Detect/Endure (+4), Fake Out and Wide Guard (+3), Follow Me and Rage Powder (+2),
; the priority hits (+1), Roar, Whirlwind, Counter, Mirror Coat (-1 here: they go last).
; Quick Guard goes with Wide Guard (+3), Trick Room with the last ones.
	db EFFECT_HELPING_HAND, 6
	db EFFECT_PROTECT,      5
	db EFFECT_ENDURE,       5
	db EFFECT_FAKE_OUT,     4
	db EFFECT_WIDE_GUARD,   4
	db EFFECT_QUICK_GUARD,  4
	db EFFECT_FOLLOW_ME,    3
	db EFFECT_FEINT,        3
	db EFFECT_PRIORITY_HIT, 2
	db EFFECT_SUCKER_PUNCH, 2
	db EFFECT_FORCE_SWITCH, 0
	db EFFECT_COUNTER,      0
	db EFFECT_MIRROR_COAT,  0
	db EFFECT_TRICK_ROOM,   0
	db -1
