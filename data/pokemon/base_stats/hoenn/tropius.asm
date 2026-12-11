	db 0 ; species ID placeholder

	db  99,  68,  83,  51,  72,  87
	evs  2,   0,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, FLYING ; type
	db 200 ; catch rate
	db 169 ; base exp
	dw GOLD_LEAF, LEFTOVERS ; items
	db GENDER_F50 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/tropius/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_MONSTER, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm ROAR, ROCK_SMASH, GRASS_KNOT, HYPER_BEAM, EARTHQUAKE, STEEL_WING, CALM_MIND, DRAGON_CLAW, BRICK_BREAK, ANCIENTPOWER, CUT, FLY, STRENGTH, FLASH, HEAL_BELL, GRASSY_TERRAIN, DEFOG
	; end
