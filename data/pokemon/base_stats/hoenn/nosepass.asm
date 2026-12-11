	db 0 ; species ID placeholder
	;BST: 450
	db  75,  45, 135,  30,  75,  90
	evs  0,   0,   1,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db ROCK, ROCK ; type
	db 255 ; catch rate
	db 108 ; base exp
	dw MAGNET, HARD_STONE ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/nosepass/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_MINERAL, EGG_MINERAL ; egg groups

	; tm/hm learnset
	tmhm ROCK_SMASH, SUNNY_DAY, THUNDER, EARTHQUAKE, SHOCK_WAVE, ANCIENTPOWER, LIGHT_SCREEN, REFLECT, STRENGTH, ELECTRO_WEB, THUNDER_WAVE, STEALTH_ROCK
	; end
