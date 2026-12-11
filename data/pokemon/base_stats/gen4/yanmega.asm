	db 0 ; species ID placeholder
	;BST: 515
	db  86,  76,  86,  95,  116,  56
	evs  0,   0,   0,   1,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db BUG, DRAGON ; type
	db 30 ; catch rate
	db 180 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/yanmega/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_BUG, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, SUNNY_DAY, HYPER_BEAM, GIGA_DRAIN, SOLARBEAM, SHADOW_BALL, SWIFT, THIEF, AERIAL_ACE, FLASH, SAFEGUARD, ELECTRO_WEB, DEFOG, STICKY_WEB
	; end
