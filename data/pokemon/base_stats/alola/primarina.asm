	db 0 ; species ID placeholder
	;bst 530
	db  80,  74,  74,  60, 126, 116
	evs  0,   0,   0,   0,   3,   0
	;   hp  atk  def  spd  sat  sdf

	db WATER, FAIRY ; type
	db 45 ; catch rate
	db 239 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/primarina/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_WATER_1, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm HYPER_BEAM, PSYCHIC_M, SNOWSCAPE, SCALD, LIGHT_SCREEN, SURF, WATERFALL, AQUA_TAIL, AQUA_RING, HEAL_BELL, SAFEGUARD, ENCORE
	; end
