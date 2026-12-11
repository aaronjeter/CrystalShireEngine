	db 0 ; species ID placeholder
	;BST: 500
	db  90, 120, 120,  50,  60,  60
	evs  0,   1,   1,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db GROUND, GROUND ; type
	db 60 ; catch rate
	db 189 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/donphan/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ROAR, ROCK_SMASH, SUNNY_DAY, HYPER_BEAM, DIG, MUD_SLAP, FIRE_FANG, ICE_FANG, THUNDER_FANG, ROCK_TOMB, BRICK_BREAK, ANCIENTPOWER, POISON_JAB, CUT, STRENGTH, STEALTH_ROCK
	; end
