	db 0 ; species ID placeholder
	;BST: 525
	db  50,  95, 180,  70,  85,  45
	evs  0,   0,   2,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db WATER, ICE ; type
	db 60 ; catch rate
	db 203 ; base exp
	dw PEARL, BIG_PEARL ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/cloyster/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_WATER_3, EGG_WATER_3 ; egg groups

	; tm/hm learnset
	tmhm CURSE, HYPER_BEAM, ICY_WIND, RAIN_DANCE, SWIFT, SNOWSCAPE, ICE_FANG, BUBBLEBEAM, LIGHT_SCREEN, REFLECT, SURF, WHIRLPOOL, AQUA_TAIL, AQUA_RING
	; end
