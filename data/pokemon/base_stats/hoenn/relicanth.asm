	db 0 ; species ID placeholder

	db 100,  90, 130,  55,  45,  65
	evs  1,   0,   1,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db WATER, ROCK ; type
	db 25 ; catch rate
	db 198 ; base exp
	dw ROOT_FOSSIL, CLAW_FOSSIL ; items
	db GENDER_F12_5 ; gender ratio
	db 40 ; step cycles to hatch
	INCBIN "gfx/pokemon/relicanth/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_WATER_1, EGG_WATER_2 ; egg groups

	; tm/hm learnset
	tmhm ROCK_SMASH, BLIZZARD, HYPER_BEAM, SANDSTORM, ZEN_HEADBUTT, SNOWSCAPE, BUBBLEBEAM, SURF, ICE_BEAM, AQUA_TAIL, AQUA_RING, STEALTH_ROCK
	; end
