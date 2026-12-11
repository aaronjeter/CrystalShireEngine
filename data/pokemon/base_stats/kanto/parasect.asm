	db 0 ; species ID placeholder
	;BST: 450
	db  100,  95,  80,  35,  60,  80
	evs  0,   2,   1,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db GHOST, GRASS ; type
	db 75 ; catch rate
	db 128 ; base exp
	dw TINYMUSHROOM, BIG_MUSHROOM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/parasect/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_BUG, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm ROCK_SMASH, SUNNY_DAY, HYPER_BEAM, SOLARBEAM, DIG, SLUDGE_BOMB, THIEF, FURY_CUTTER, POISON_JAB, CUT, FLASH, HEAL_BELL, GRASSY_TERRAIN
	; end
