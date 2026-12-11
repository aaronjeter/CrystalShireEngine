	db 0 ; species ID placeholder
	;BST: 450
	db  95,  55,  100,  35,  65,  100
	evs  0,   0,   1,   0,   0,   1
	;   hp  atk  def  spd  sat  sdf

	db WATER, ROCK ; type
	db 60 ; catch rate
	db 113 ; base exp
	dw NO_ITEM, MYSTIC_WATER ; items
	db GENDER_F75 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/corsola/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_FAST ; growth rate
	dn EGG_WATER_1, EGG_WATER_3 ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ROCK_SMASH, SUNNY_DAY, RAIN_DANCE, EARTHQUAKE, PSYCHIC_M, MUD_SLAP, SANDSTORM, ROCK_TOMB, CALM_MIND, LIGHT_SCREEN, REFLECT, ROCK_SLIDE, SURF, STRENGTH, WHIRLPOOL, ICE_BEAM, AQUA_TAIL, AQUA_RING, STEALTH_ROCK
	; end
