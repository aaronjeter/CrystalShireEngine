	db 0 ; species ID placeholder
	;BST: 198
	db  28,  25,  25,  40,  45,  35
	evs  0,   0,   0,   0,   1,   0
	;   hp  atk  def  spd  sat  sdf

	db PSYCHIC_TYPE, FAIRY ; type
	db 235 ; catch rate
	db 70 ; base exp
	dw ORAN_BERRY, SITRUS_BERRY ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/ralts/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_HUMANSHAPE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, GRASS_KNOT, HYPER_BEAM, RAIN_DANCE, TAUNT, SHADOW_BALL, THIEF, SHOCK_WAVE, WILLOWISP, FLASH, THUNDERBOLT, HEAL_BELL, SAFEGUARD, ENCORE, PSYCHIC_TERRAIN
	; end
