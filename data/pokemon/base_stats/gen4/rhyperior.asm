	db 0 ; species ID placeholder
	;BST: 535
	db 115, 140, 130,  40,  55,  55
	evs  0,   2,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db DRAGON, ROCK ; type
	db 30 ; catch rate
	db 241 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/rhyperior/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_MONSTER, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm DYNAMICPUNCH, HEADBUTT, CURSE, ROLLOUT, ROCK_SMASH, SUNNY_DAY, BLIZZARD, HYPER_BEAM, ICY_WIND, IRON_TAIL, THUNDER, DIG, MUD_SLAP, SANDSTORM, FIRE_BLAST, THUNDERPUNCH, FIRE_PUNCH, FIRE_FANG, ICE_FANG, THUNDER_FANG, BUBBLEBEAM, BRICK_BREAK, POISON_JAB, SHADOW_CLAW, SURF, STRENGTH, FLAMETHROWER, THUNDERBOLT, ICE_BEAM, SAFEGUARD, STEALTH_ROCK
	; end
