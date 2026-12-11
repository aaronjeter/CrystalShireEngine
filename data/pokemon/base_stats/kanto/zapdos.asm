	db 0 ; species ID placeholder
	;BST: 580
	db  90,  90,  85, 100, 125,  90
	evs  0,   0,   0,   0,   3,   0
	;   hp  atk  def  spd  sat  sdf

	db ELECTRIC, FLYING ; type
	db 7 ; catch rate
	db 216 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 80 ; step cycles to hatch
	INCBIN "gfx/pokemon/zapdos/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm CURSE, ROAR, ZAP_CANNON, ROCK_SMASH, SUNNY_DAY, HYPER_BEAM, RAIN_DANCE, MUD_SLAP, SANDSTORM, SWIFT, STEEL_WING, FLY, FLASH, AERIAL_ACE, ANCIENTPOWER, ELECTRO_WEB, THUNDER_WAVE, ELECTRIC_TERRAIN, DEFOG
	; end
