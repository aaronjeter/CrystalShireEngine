	db 0 ; species ID placeholder

	db 100, 100,  90,  90, 150, 140
	evs  0,   0,   0,   0,   3,   0
	;   hp  atk  def  spd  sat  sdf

	db WATER, WATER ; type
	db 3 ; catch rate
	db 218 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 120 ; step cycles to hatch
	INCBIN "gfx/pokemon/kyogre/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm ROAR, ROCK_SMASH, HYPER_BEAM, ICY_WIND, EARTHQUAKE, SNOWSCAPE, ROCK_TOMB, SHOCK_WAVE, BUBBLEBEAM, BRICK_BREAK, SURF, STRENGTH, WATERFALL, THUNDERBOLT, AQUA_TAIL, AQUA_RING
	; end
