	db 0 ; species ID placeholder
	;BST: 510
	db  75,  95, 125,  95,  45,  75
	evs  0,   0,   2,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db GROUND, FLYING ; type
	db 60 ; catch rate
	db 108 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/gliscor/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_BUG, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ROCK_SMASH, SUNNY_DAY, TAUNT, IRON_TAIL, DIG, SLUDGE_BOMB, SWIFT, THIEF, FIRE_FANG, ICE_FANG, THUNDER_FANG, ROCK_TOMB, AERIAL_ACE, BRICK_BREAK, ROCK_SLIDE, CUT, STRENGTH, STEALTH_ROCK, TOXIC_SPIKES, DEFOG
	; end
