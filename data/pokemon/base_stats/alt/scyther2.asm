	db 0 ; species ID placeholder
	;BST: 550
	db  70, 120,  95, 100,  70,  95
	evs  0,   1,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db BUG, NORMAL ; type
	db 45 ; catch rate
	db 187 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/scyther2/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_BUG, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ROCK_SMASH, SUNNY_DAY, HYPER_BEAM, SWIFT, THIEF, STEEL_WING, BRICK_BREAK, CUT, HEAL_BELL, SAFEGUARD, ELECTRO_WEB, ENCORE, STICKY_WEB
	; end
