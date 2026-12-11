	db 0 ; species ID placeholder
	;BST: 318
	db  45,  49,  65,  45,  49,  65
	evs  0,   0,   0,   0,   0,   1
	;   hp  atk  def  spd  sat  sdf

	db GRASS, WATER ; type
	db 45 ; catch rate
	db 64 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/chikorita2/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ROCK_SMASH, GRASS_KNOT, HYPER_BEAM, ICY_WIND, IRON_TAIL, EARTHQUAKE, MUD_SLAP, ANCIENTPOWER, REFLECT, CUT, SURF, STRENGTH, FLASH, WHIRLPOOL, AQUA_TAIL, AQUA_RING, HEAL_BELL, GRASSY_TERRAIN
	; end
