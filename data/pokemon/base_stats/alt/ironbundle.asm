	db 0 ; species ID placeholder
	;BST: 570
	db  56,  80,  114,  136,  124,  60
	evs  0,   0,   0,   3,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db ICE, WATER ; type
	db 45 ; catch rate
	db 250 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/ironbundle/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ICY_WIND, RAIN_DANCE, TAUNT, MUD_SLAP, SWIFT, THIEF, SNOWSCAPE, AERIAL_ACE, SCALD, BUBBLEBEAM, CUT, FLY, AQUA_TAIL, AQUA_RING
	; end
