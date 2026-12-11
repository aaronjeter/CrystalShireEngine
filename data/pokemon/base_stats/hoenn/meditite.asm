	db 0 ; species ID placeholder
	;BST: 300
	db  30,  60,  55,  60,  40,  55
	evs  0,   0,   0,   1,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db FIGHTING, PSYCHIC_TYPE ; type
	db 180 ; catch rate
	db 91 ; base exp
	dw NO_ITEM, FOCUS_BAND ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/meditite/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_HUMANSHAPE, EGG_HUMANSHAPE ; egg groups

	; tm/hm learnset
	tmhm ROCK_SMASH, SUNNY_DAY, HYPER_BEAM, RAIN_DANCE, SHADOW_BALL, CALM_MIND, BRICK_BREAK, LIGHT_SCREEN, REFLECT, ROCK_SLIDE, STRENGTH, FLASH, SAFEGUARD, ENCORE, PSYCHIC_TERRAIN
	; end
