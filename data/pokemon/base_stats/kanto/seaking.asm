	db 0 ; species ID placeholder
	;BST: 450
	db  80,  92,  65,  68,  65,  80
	evs  0,   2,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db WATER, FLYING ; type
	db 60 ; catch rate
	db 170 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/seaking/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_WATER_2, EGG_WATER_2 ; egg groups

	; tm/hm learnset
	tmhm CURSE, BLIZZARD, HYPER_BEAM, ICY_WIND, SWIFT, AERIAL_ACE, BUBBLEBEAM, SURF, ICE_BEAM, AQUA_TAIL, AQUA_RING, DEFOG
	; end
