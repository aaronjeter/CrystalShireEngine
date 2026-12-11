	db 0 ; species ID placeholder
	;BST: 320
	db  68,  55,  55,  45,  49,  65
	evs  1,   0,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, FLYING ; type
	db 45 ; catch rate
	db 64 ; base exp
	dw SILVER_LEAF, GOLD_LEAF ; items
	db GENDER_F12_5 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/rowlet/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, SUNNY_DAY, GRASS_KNOT, SOLARBEAM, IRON_TAIL, MUD_SLAP, STEEL_WING, MAGICAL_LEAF, ANCIENTPOWER, CUT, FLASH, HEAL_BELL, GRASSY_TERRAIN, DEFOG
	; end
