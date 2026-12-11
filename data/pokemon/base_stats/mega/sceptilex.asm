	db 0 ; species ID placeholder
	;bst 580
	db  70,  95,  65, 140, 125,  85
	evs  0,   0,   0,   3,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, DRAGON ; type
	db 45 ; catch rate
	db 208 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/sceptilex/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm ROAR, ROCK_SMASH, GRASS_KNOT, HYPER_BEAM, IRON_TAIL, EARTHQUAKE, DIG, THUNDERPUNCH, AERIAL_ACE, MAGICAL_LEAF, BRICK_BREAK, ANCIENTPOWER, ROCK_SLIDE, CUT, STRENGTH, FLASH, HEAL_BELL, SAFEGUARD, GRASSY_TERRAIN
	; end
