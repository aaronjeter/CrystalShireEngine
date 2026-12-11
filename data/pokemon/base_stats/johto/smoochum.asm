	db 0 ; species ID placeholder
	;BST: 305
	db  45,  30,  15,  65,  85,  65
	evs  0,   0,   0,   0,   1,   0
	;   hp  atk  def  spd  sat  sdf

	db ICE, PSYCHIC_TYPE ; type
	db 45 ; catch rate
	db 87 ; base exp
	dw RAWST_BERRY, RAWST_BERRY ; items
	db GENDER_F100 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/smoochum/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm DYNAMICPUNCH, HEADBUTT, CURSE, HYPER_BEAM, ICY_WIND, RAIN_DANCE, SHADOW_BALL, MUD_SLAP, THIEF, SNOWSCAPE, BUBBLEBEAM, LIGHT_SCREEN, REFLECT, SAFEGUARD, ENCORE, PSYCHIC_TERRAIN
	; end
