	db 0 ; species ID placeholder
	;BST: 450
	db  70,  50, 100,  75,  85,  70
	evs  0,   0,   2,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db WATER, FLYING ; type
	db 45 ; catch rate
	db 164 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/pelipper/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_WATER_1, EGG_FLYING ; egg groups

	; tm/hm learnset
	tmhm HYPER_BEAM, ICY_WIND, THIEF, STEEL_WING, SHOCK_WAVE, AERIAL_ACE, FLY, SURF, AQUA_TAIL, AQUA_RING, DEFOG
	; end
