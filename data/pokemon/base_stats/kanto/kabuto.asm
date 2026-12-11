	db 0 ; species ID placeholder
	;BST: 400
	db  45,  80,  90,  65,  60,  60
	evs  0,   0,   1,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db ROCK, WATER ; type
	db 45 ; catch rate
	db 119 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 30 ; step cycles to hatch
	INCBIN "gfx/pokemon/kabuto/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_WATER_1, EGG_WATER_3 ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ROLLOUT, ROCK_SMASH, BLIZZARD, HYPER_BEAM, ICY_WIND, RAIN_DANCE, GIGA_DRAIN, DIG, SANDSTORM, THIEF, FURY_CUTTER, SNOWSCAPE, BUBBLEBEAM, BRICK_BREAK, CUT, SURF, WHIRLPOOL, ICE_BEAM, AQUA_TAIL, AQUA_RING, STEALTH_ROCK
	; end
