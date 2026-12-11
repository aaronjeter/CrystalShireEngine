	db 0 ; species ID placeholder

	db  80, 135, 130,  70,  95,  90
	evs  0,   0,   3,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db STEEL, PSYCHIC_TYPE ; type
	db 3 ; catch rate
	db 210 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 40 ; step cycles to hatch
	INCBIN "gfx/pokemon/metagross/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_MINERAL, EGG_MINERAL ; egg groups

	; tm/hm learnset
	tmhm ROCK_SMASH, SUNNY_DAY, RAIN_DANCE, EARTHQUAKE, SHADOW_BALL, SANDSTORM, ROCK_TOMB, AERIAL_ACE, BRICK_BREAK, LIGHT_SCREEN, ROCK_SLIDE, CUT, STRENGTH, FLASH, SAFEGUARD, ENCORE, STEALTH_ROCK, PSYCHIC_TERRAIN
	; end
