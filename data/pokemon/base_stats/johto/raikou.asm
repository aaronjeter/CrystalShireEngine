	db 0 ; species ID placeholder
	;BST: 580
	db  90,  85,  75, 115, 115, 100
	evs  0,   0,   0,   2,   1,   0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, ELECTRIC ; type
	db 7 ; catch rate
	db 216 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 80 ; step cycles to hatch
	INCBIN "gfx/pokemon/raikou/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ROCK_SMASH, SUNNY_DAY, HYPER_BEAM, RAIN_DANCE, IRON_TAIL, DIG, SHADOW_BALL, MUD_SLAP, SANDSTORM, SWIFT, LIGHT_SCREEN, CUT, STRENGTH, FLASH, ELECTRO_WEB, THUNDER_WAVE, ELECTRIC_TERRAIN
	; end
