	db 0 ; species ID placeholder
	;BST: 515
	db  80,  70,  65, 100,  80, 120
	evs  0,   0,   0,   0,   0,   2
	;   hp  atk  def  spd  sat  sdf

	db ROCK, POISON ; type
	db 60 ; catch rate
	db 205 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/tentacruel2/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_WATER_3, EGG_WATER_3 ; egg groups

	; tm/hm learnset
	tmhm CURSE, BLIZZARD, HYPER_BEAM, ICY_WIND, RAIN_DANCE, TAUNT, SLUDGE_BOMB, BUBBLEBEAM, POISON_JAB, CUT, SURF, WHIRLPOOL, ICE_BEAM, STEALTH_ROCK, TOXIC_SPIKES
	; end
