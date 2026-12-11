	db 0 ; species ID placeholder
	;BST: 468
	db  110,  78,  73,  60, 76,  71	
	evs  3,   0,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db WATER, GROUND ; type
	db 75 ; catch rate
	db 164 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/whiscash/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_WATER_3, EGG_WATER_3 ; egg groups

	; tm/hm learnset
	tmhm CURSE, ROCK_SMASH, BLIZZARD, ICY_WIND, DIG, SANDSTORM, THIEF, SCALD, BUBBLEBEAM, ROCK_SLIDE, SURF, STRENGTH, WHIRLPOOL, ICE_BEAM, AQUA_TAIL, AQUA_RING, STEALTH_ROCK
	; end
