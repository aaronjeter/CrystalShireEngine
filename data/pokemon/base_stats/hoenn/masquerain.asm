	db 0 ; species ID placeholder
	;BST: 454
	db  70,  60,  62,  80,  100,  82
	evs  0,   0,   0,   0,   1,   1
	;   hp  atk  def  spd  sat  sdf

	db BUG, WATER ; type
	db 75 ; catch rate
	db 128 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/masquerain/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_WATER_1, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, BLIZZARD, HYPER_BEAM, SOLARBEAM, SHADOW_BALL, THIEF, AERIAL_ACE, CALM_MIND, SCALD, SURF, FLASH, WATERFALL, ICE_BEAM, AQUA_TAIL, AQUA_RING, ELECTRO_WEB, DEFOG
	; end
