	db 0 ; species ID placeholder
	;BST: 550
	db  80, 145,  105,  75,  40,  105
	evs  0,   2,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db BUG, FIGHTING ; type
	db 45 ; catch rate
	db 200 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/heracrossx/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_BUG, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm DYNAMICPUNCH, HEADBUTT, CURSE, ROCK_SMASH, SUNNY_DAY, EARTHQUAKE, DRAIN_PUNCH, THIEF, ROCK_TOMB, BULK_UP, AERIAL_ACE, BRICK_BREAK, CUT, STRENGTH, ELECTRO_WEB, STICKY_WEB
	; end
