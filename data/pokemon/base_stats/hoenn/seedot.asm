	db 0 ; species ID placeholder
	;BST: 220
	db  40,  40,  50,  30,  30,  30
	evs  0,   0,   1,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, GRASS ; type
	db 255 ; catch rate
	db 74 ; base exp
	dw ORAN_BERRY, LEAF_STONE ; items
	db GENDER_F50 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/seedot/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_GROUND, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm ROCK_SMASH, DARK_PULSE, GRASS_KNOT, HYPER_BEAM, GIGA_DRAIN, TAUNT, DIG, SHADOW_BALL, THIEF, AERIAL_ACE, MAGICAL_LEAF, BRICK_BREAK, CUT, STRENGTH, FLASH, HEAL_BELL, GRASSY_TERRAIN, DEFOG
	; end
