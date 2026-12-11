	db 0 ; species ID placeholder
	;BST: 525
	db  85,  40,  80, 120, 120,  80
	evs  0,   0,   0,   1,   1,   0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, FLYING ; type
	db 24 ; catch rate
	db 225 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/jupiter/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm CURSE, ROAR, ZAP_CANNON, HYPER_BEAM, MUD_SLAP, SWIFT, REFLECT, FLY, FLASH, ELECTRO_WEB, THUNDER_WAVE, ELECTRIC_TERRAIN, DEFOG
	; end
