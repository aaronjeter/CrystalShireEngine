	db 0 ; species ID placeholder
	;BST: 278
	db  38,  35,  35,  50,  65,  55
	evs  0,   0,   0,   0,   2,   0
	;   hp  atk  def  spd  sat  sdf

	db PSYCHIC_TYPE, FAIRY ; type
	db 120 ; catch rate
	db 140 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/kirlia/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_HUMANSHAPE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, GRASS_KNOT, HYPER_BEAM, RAIN_DANCE, TAUNT, SHADOW_BALL, THIEF, SHOCK_WAVE, WILLOWISP, FLASH, THUNDERBOLT, HEAL_BELL, SAFEGUARD, ENCORE, PSYCHIC_TERRAIN
	; end
