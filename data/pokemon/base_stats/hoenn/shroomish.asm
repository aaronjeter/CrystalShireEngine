	db 0 ; species ID placeholder
	;BST: 295
	db  60,  40,  60,  35,  40,  60
	evs  1,   0,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, GRASS ; type
	db 255 ; catch rate
	db 65 ; base exp
	dw ORAN_BERRY, MIRACLE_SEED ; items
	db GENDER_F50 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/shroomish/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_FAIRY, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm ROCK_SMASH, SUNNY_DAY, HYPER_BEAM, GIGA_DRAIN, SOLARBEAM, IRON_TAIL, SLUDGE_BOMB, THUNDERPUNCH, ROCK_TOMB, MAGICAL_LEAF, ROCK_SLIDE, POISON_JAB, CUT, STRENGTH, FLASH, HEAL_BELL, GRASSY_TERRAIN
	; end
