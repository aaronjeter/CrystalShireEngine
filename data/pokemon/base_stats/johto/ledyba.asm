	db 0 ; species ID placeholder
	;BST: 300
	db  40,  55,  30,  55,  40,  80
	evs  0,   0,   0,   0,   0,   1
	;   hp  atk  def  spd  sat  sdf

	db BUG, FIGHTING ; type
	db 255 ; catch rate
	db 54 ; base exp
	dw ORAN_BERRY, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/ledyba/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_FAST ; growth rate
	dn EGG_BUG, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ROLLOUT, ROCK_SMASH, SUNNY_DAY, HYPER_BEAM, GIGA_DRAIN, SOLARBEAM, DIG, ICE_PUNCH, SWIFT, THUNDERPUNCH, THIEF, ROCK_TOMB, AERIAL_ACE, BRICK_BREAK, STRENGTH, FLASH, ELECTRO_WEB, STICKY_WEB
	; end
