	db 0 ; species ID placeholder
	;BST: 460
	db  90,  95,  85,  70,  55,  65
	evs  0,   2,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db ROCK, PSYCHIC_TYPE ; type
	db 45 ; catch rate
	db 150 ; base exp
	dw SUN_STONE, SUN_STONE ; items
	db GENDER_UNKNOWN ; gender ratio
	db 25 ; step cycles to hatch
	INCBIN "gfx/pokemon/solrock/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_FAST ; growth rate
	dn EGG_MINERAL, EGG_MINERAL ; egg groups

	; tm/hm learnset
	tmhm ROLLOUT, HYPER_BEAM, SOLARBEAM, EARTHQUAKE, PSYCHIC_M, SHADOW_BALL, SANDSTORM, FIRE_BLAST, ANCIENTPOWER, FLASH, FLAMETHROWER, SAFEGUARD, ENCORE, PSYCHIC_TERRAIN, STEALTH_ROCK
	; end
