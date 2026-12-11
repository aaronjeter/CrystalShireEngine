	db 0 ; species ID placeholder
	;BST: 580
	db  80, 95, 103,  80, 122, 100
	evs  0,   0,   0,   0,   2,   1
	;   hp  atk  def  spd  sat  sdf

	db GRASS, POISON ; type
	db 45 ; catch rate
	db 225 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/venusaurx/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_MONSTER, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ROAR, SUNNY_DAY, GRASS_KNOT, HYPER_BEAM, EARTHQUAKE, MUD_SLAP, SLUDGE_BOMB, MAGICAL_LEAF, ANCIENTPOWER, POISON_JAB, CUT, FLASH, KNOCK_OFF, HEAL_BELL, GRASSY_TERRAIN, TOXIC_SPIKES
	; end
