	db 0 ; species ID placeholder
	;BST: 525
	db  65,  65,  60, 110, 130,  95
	evs  0,   0,   0,   0,   2,   0
	;   hp  atk  def  spd  sat  sdf

	db PSYCHIC_TYPE, PSYCHIC_TYPE ; type
	db 45 ; catch rate
	db 197 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 35 ; step cycles to hatch
	INCBIN "gfx/pokemon/espeon/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ZAP_CANNON, SUNNY_DAY, GRASS_KNOT, HYPER_BEAM, RAIN_DANCE, IRON_TAIL, MUD_SLAP, DREAM_EATER, CALM_MIND, MAGICAL_LEAF, CUT, FLASH, SAFEGUARD, ENCORE, PSYCHIC_TERRAIN
	; end
