	db 0 ; species ID placeholder
	;BST: 205
	db  20,  40,  15,  60,  35,  35
	evs  0,   0,   0,   1,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, ELECTRIC ; type
	db 190 ; catch rate
	db 42 ; base exp
	dw NO_ITEM, ORAN_BERRY ; items
	db GENDER_F50 ; gender ratio
	db 10 ; step cycles to hatch
	INCBIN "gfx/pokemon/pichu/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm DYNAMICPUNCH, HEADBUTT, CURSE, ROLLOUT, ZAP_CANNON, HYPER_BEAM, IRON_TAIL, DIG, MUD_SLAP, SWIFT, THUNDERPUNCH, THIEF, SHOCK_WAVE, CALM_MIND, BRICK_BREAK, REFLECT, STRENGTH, FLASH, ELECTRO_WEB, THUNDER_WAVE, ELECTRIC_TERRAIN
	; end
