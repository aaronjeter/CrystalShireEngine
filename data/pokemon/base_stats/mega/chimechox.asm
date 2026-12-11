	db 0 ; species ID placeholder
	;bst: 580
	db 105,  50, 100,  75,  120, 100
	evs  0,   0,   0,   0,   1,   1
	;   hp  atk  def  spd  sat  sdf

	db PSYCHIC_TYPE, STEEL ; type
	db 45 ; catch rate
	db 147 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/chimechox/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_FAST ; growth rate
	dn EGG_INDETERMINATE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, GRASS_KNOT, RAIN_DANCE, TAUNT, SHOCK_WAVE, FLASH, SAFEGUARD, ENCORE, PSYCHIC_TERRAIN
	; end
