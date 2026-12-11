	db 0 ; species ID placeholder
	;BST: 450
	db  75,  50,  50,  105,  95,  75
	evs  0,   0,   0,   1,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, ELECTRIC ; type
	db 200 ; catch rate
	db 120 ; base exp
	dw NO_ITEM, MAGNET ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/plusle/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_FAIRY, EGG_FAIRY ; egg groups

	; tm/hm learnset
	tmhm RAIN_DANCE, IRON_TAIL, SWIFT, SHOCK_WAVE, BUBBLEBEAM, FLASH, ELECTRO_WEB, THUNDER_WAVE, ELECTRIC_TERRAIN
	; end
