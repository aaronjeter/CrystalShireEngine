	db 0 ; species ID placeholder
	;BST: 335
	db  50,  85,  40,  35,  85,  40
	evs  0,   0,   0,   0,   1,   0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, GRASS ; type
	db 190 ; catch rate
	db 97 ; base exp
	dw NO_ITEM, SUN_STONE ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/cacnea/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_PLANT, EGG_HUMANSHAPE ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, GRASS_KNOT, HYPER_BEAM, TAUNT, DRAIN_PUNCH, THIEF, MAGICAL_LEAF, BRICK_BREAK, POISON_JAB, CUT, STRENGTH, FLASH, HEAL_BELL, GRASSY_TERRAIN, TOXIC_SPIKES
	; end
