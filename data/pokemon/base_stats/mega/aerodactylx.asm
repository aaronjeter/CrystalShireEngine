	db 0 ; species ID placeholder
	;BST: 550
	db  80, 120,  70, 140,  60,  80
	evs  0,   0,   0,   2,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db ROCK, FLYING ; type
	db 45 ; catch rate
	db 250 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 35 ; step cycles to hatch
	INCBIN "gfx/pokemon/aerodactylx/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_FLYING, EGG_FLYING ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ROAR, ROCK_SMASH, HYPER_BEAM, IRON_TAIL, DRAGONBREATH, EARTHQUAKE, SANDSTORM, FIRE_BLAST, SWIFT, STEEL_WING, FIRE_FANG, ICE_FANG, THUNDER_FANG, AERIAL_ACE, FLY, FLAMETHROWER, STEALTH_ROCK, DEFOG
	; end
