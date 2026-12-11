	db 0 ; species ID placeholder
	;BST: 550
	db  65, 140, 110,  95,  60,  80
	evs  0,   2,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db BUG, FLYING ; type
	db 45 ; catch rate
	db 250 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/pinsirx/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_BUG, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ROCK_SMASH, SUNNY_DAY, HYPER_BEAM, EARTHQUAKE, THIEF, ROCK_TOMB, BRICK_BREAK, ROCK_SLIDE, CUT, STRENGTH, ELECTRO_WEB, STICKY_WEB, DEFOG
	; end
