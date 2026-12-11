	db 0 ; species ID placeholder
	;BST: 410
	db  50,  85,  55,  90,  65,  65
	evs  0,   0,   0,   1,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db PSYCHIC_TYPE, FAIRY ; type
	db 190 ; catch rate
	db 152 ; base exp
	dw CHESTO_BERRY, GOLD_LEAF ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/gponyta/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, BODY_SLAM, HYPER_BEAM, IRON_TAIL, PSYCHIC_M, CALM_MIND, HEAL_BELL, SAFEGUARD, ENCORE, MISTY_TERRAIN, PSYCHIC_TERRAIN
	; end
