	db 0 ; species ID placeholder
	;BST: 520
	db  80,  80,  80, 100,  100,  80
	evs  0,   0,   0,   2,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, STEEL ; type
	db 60 ; catch rate
	db 150 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/electrode2/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_MINERAL, EGG_MINERAL ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, HYPER_BEAM, RAIN_DANCE, THUNDER, SWIFT, FLASH, SHOCK_WAVE, ELECTRO_WEB, THUNDER_WAVE, ELECTRIC_TERRAIN
	; end
