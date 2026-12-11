	db 0 ; species ID placeholder
	;BST: 420
	db  78,  75,  75,  52,  70,  70
	evs  2,   0,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, FLYING ; type
	db 45 ; catch rate
	db 147 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/dartrix/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, SUNNY_DAY, GRASS_KNOT, SOLARBEAM, IRON_TAIL, MUD_SLAP, STEEL_WING, MAGICAL_LEAF, ANCIENTPOWER, CUT, FLASH, HEAL_BELL, GRASSY_TERRAIN, DEFOG
	; end
