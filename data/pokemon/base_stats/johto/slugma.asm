	db 0 ; species ID placeholder
	;BST: 320
	db  60,  40,  60,  20,  80,  60
	evs  0,   0,   0,   0,   1,   0
	;   hp  atk  def  spd  sat  sdf

	db FIRE, FIRE ; type
	db 190 ; catch rate
	db 78 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/slugma/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_INDETERMINATE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm CURSE, ROLLOUT, ROCK_SMASH, HYPER_BEAM, EARTHQUAKE, MUD_SLAP, ROCK_TOMB, LIGHT_SCREEN, REFLECT, STRENGTH, STEALTH_ROCK
	; end
