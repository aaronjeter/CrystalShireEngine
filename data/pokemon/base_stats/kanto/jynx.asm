	db 0 ; species ID placeholder
	;BST: 455
	db  65,  50,  35,  95, 115,  95
	evs  0,   0,   0,   0,   2,   0
	;   hp  atk  def  spd  sat  sdf

	db ICE, PSYCHIC_TYPE ; type
	db 45 ; catch rate
	db 137 ; base exp
	dw RAWST_BERRY, RAWST_BERRY ; items
	db GENDER_F100 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/jynx/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_HUMANSHAPE, EGG_HUMANSHAPE ; egg groups

	; tm/hm learnset
	tmhm DYNAMICPUNCH, HEADBUTT, CURSE, HYPER_BEAM, ICY_WIND, RAIN_DANCE, SHADOW_BALL, MUD_SLAP, THIEF, SNOWSCAPE, BUBBLEBEAM, LIGHT_SCREEN, REFLECT, SAFEGUARD, ENCORE, PSYCHIC_TERRAIN
	; end
