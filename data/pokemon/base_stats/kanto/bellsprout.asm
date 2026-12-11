	db 0 ; species ID placeholder
	;BST: 300
	db  50,  75,  35,  40,  70,  30
	evs  0,   1,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, POISON ; type
	db 255 ; catch rate
	db 84 ; base exp
	dw NO_ITEM, SILVER_LEAF ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/bellsprout/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_PLANT, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm CURSE, GRASS_KNOT, HYPER_BEAM, GIGA_DRAIN, SLUDGE_BOMB, POISON_FANG, MAGICAL_LEAF, SLUDGE_WAVE, CUT, FLASH, HEAL_BELL, GRASSY_TERRAIN, TOXIC_SPIKES
	; end
