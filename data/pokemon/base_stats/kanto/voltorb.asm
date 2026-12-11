	db 0 ; species ID placeholder
	;BST: 330
	db  40,  30,  50, 100,  55,  55
	evs  0,   0,   0,   1,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, NORMAL ; type
	db 190 ; catch rate
	db 103 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/voltorb/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_MINERAL, EGG_MINERAL ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ZAP_CANNON, HYPER_BEAM, RAIN_DANCE, TAUNT, SWIFT, SHOCK_WAVE, FLASH, HEAL_BELL, SAFEGUARD, ELECTRO_WEB, THUNDER_WAVE, ENCORE, ELECTRIC_TERRAIN
	; end
