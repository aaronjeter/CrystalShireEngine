	db 0 ; species ID placeholder
	;bst 535
	db  85, 125, 100,  65,  70,  90
	evs  0,   2,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db ROCK, BUG ; type
	db 45 ; catch rate
	db 199 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 30 ; step cycles to hatch
	INCBIN "gfx/pokemon/armaldo/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_WATER_3, EGG_WATER_3 ; egg groups

	; tm/hm learnset
	tmhm ROCK_SMASH, SUNNY_DAY, HYPER_BEAM, IRON_TAIL, EARTHQUAKE, DIG, AERIAL_ACE, BRICK_BREAK, CUT, STRENGTH, ELECTRO_WEB, STEALTH_ROCK, STICKY_WEB
	; end
