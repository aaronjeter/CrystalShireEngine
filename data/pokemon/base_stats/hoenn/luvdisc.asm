	db 0 ; species ID placeholder
	;BST 450
	db  73,  60,  65,  127,  60,  65
	evs  0,   0,   0,   1,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db WATER, WATER ; type
	db 225 ; catch rate
	db 110 ; base exp
	dw NO_ITEM, MIRROR_SCALE ; items
	db GENDER_F75 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/luvdisc/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_WATER_2, EGG_WATER_2 ; egg groups

	; tm/hm learnset
	tmhm BLIZZARD, ICY_WIND, SNOWSCAPE, SCALD, BUBBLEBEAM, WATERFALL, ICE_BEAM, AQUA_TAIL, AQUA_RING
	; end
