	db 0 ; species ID placeholder
	;BST: 525
	db  40,  10, 230,  05,  10, 230
	evs  0,   0,   1,   0,   0,   1
	;   hp  atk  def  spd  sat  sdf

	db BUG, ROCK ; type
	db 190 ; catch rate
	db 80 ; base exp
	dw ORAN_BERRY, ORAN_BERRY ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/shuckle/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_BUG, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, ROCK_SMASH, SUNNY_DAY, EARTHQUAKE, DIG, MUD_SLAP, SLUDGE_BOMB, SANDSTORM, STRENGTH, FLASH, ROCK_TOMB, ANCIENTPOWER, ELECTRO_WEB, STEALTH_ROCK
	; end
