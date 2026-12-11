	db 0 ; species ID placeholder
	;BST: 530
	db  78, 107,  75,  70, 100, 100
	evs  0,   3,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, GHOST ; type
	db 45 ; catch rate
	db 239 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/decidueye/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, SUNNY_DAY, GRASS_KNOT, SOLARBEAM, IRON_TAIL, MUD_SLAP, STEEL_WING, MAGICAL_LEAF, ANCIENTPOWER, CUT, FLASH, HEAL_BELL, GRASSY_TERRAIN, DEFOG
	; end
