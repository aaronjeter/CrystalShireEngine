	db 0 ; species ID placeholder
	;BST: 550
	db 100,  83,  113,  68,  73,  113
	evs  2,   0,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db POISON, POISON ; type
	db 75 ; catch rate
	db 168 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/swalotx/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_INDETERMINATE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm ROCK_SMASH, SUNNY_DAY, HYPER_BEAM, RAIN_DANCE, GIGA_DRAIN, SOLARBEAM, SHADOW_BALL, ICE_PUNCH, SLUDGE_BOMB, FIRE_PUNCH, BRICK_BREAK, STRENGTH, ICE_BEAM, TOXIC_SPIKES
	; end
