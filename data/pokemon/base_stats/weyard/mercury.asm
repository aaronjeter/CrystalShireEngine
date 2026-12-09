	db 0 ; species ID placeholder
	;BST: 525
	db  85,  40,  80,  80, 120, 120
	evs  0,   0,   0,   1,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db WATER, ICE ; type
	db 24 ; catch rate
	db 225 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/mercury/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm HYPER_BEAM, ICY_WIND, SNOWSCAPE, LIGHT_SCREEN, REFLECT, SURF, WATERFALL, AQUA_TAIL, AQUA_RING
	; end
