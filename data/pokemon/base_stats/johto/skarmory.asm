	db 0 ; species ID placeholder
	;BST: 465
	db  65,  80, 140,  70,  40,  70
	evs  0,   0,   2,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db STEEL, FLYING ; type
	db 25 ; catch rate
	db 168 ; base exp
	dw NO_ITEM, METAL_COAT ; items
	db GENDER_F50 ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/skarmory/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_FLYING, EGG_FLYING ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, TAUNT, MUD_SLAP, SANDSTORM, SWIFT, THIEF, ROCK_TOMB, AERIAL_ACE, ANCIENTPOWER, CUT, FLY, STEALTH_ROCK, DEFOG
	; end
