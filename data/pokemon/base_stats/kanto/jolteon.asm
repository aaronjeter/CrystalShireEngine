	db 0 ; species ID placeholder
	;BST: 525
	db  65,  65,  60, 130, 110,  95
	evs  0,   0,   0,   2,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, ELECTRIC ; type
	db 45 ; catch rate
	db 197 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 35 ; step cycles to hatch
	INCBIN "gfx/pokemon/jolteon/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ROAR, SUNNY_DAY, HYPER_BEAM, IRON_TAIL, SHADOW_BALL, MUD_SLAP, SWIFT, FLASH, THUNDER_FANG, SHOCK_WAVE, CALM_MIND, ELECTRO_WEB, THUNDER_WAVE, ELECTRIC_TERRAIN
	; end
