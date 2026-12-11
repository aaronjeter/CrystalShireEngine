	db 0 ; species ID placeholder
	;BST: 450
	db  80,  70, 140,  50,  90,  120
	evs  0,   0,   2,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db FIRE, ROCK ; type
	db 75 ; catch rate
	db 154 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/magcargox/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_INDETERMINATE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm CURSE, ROLLOUT, ROCK_SMASH, HYPER_BEAM, EARTHQUAKE, MUD_SLAP, ROCK_TOMB, LIGHT_SCREEN, REFLECT, STRENGTH, STEALTH_ROCK
	; end
