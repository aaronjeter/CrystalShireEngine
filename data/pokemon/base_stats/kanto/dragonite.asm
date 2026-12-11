	db 0 ; species ID placeholder
	;BST: 600
	db  91, 134,  95,  80, 100, 100
	evs  0,   3,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db DRAGON, FLYING ; type
	db 45 ; catch rate
	db 218 ; base exp
	dw MARVEL_SCALE, DRAGON_SCALE ; items
	db GENDER_F50 ; gender ratio
	db 40 ; step cycles to hatch
	INCBIN "gfx/pokemon/dragonite/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_WATER_1, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm DYNAMICPUNCH, HEADBUTT, CURSE, ROAR, ZAP_CANNON, ROCK_SMASH, BODY_SLAM, BLIZZARD, ICY_WIND, RAIN_DANCE, IRON_TAIL, THUNDER, EARTHQUAKE, MUD_SLAP, ICE_PUNCH, SANDSTORM, FIRE_BLAST, SWIFT, THUNDERPUNCH, STEEL_WING, FIRE_PUNCH, SHOCK_WAVE, AERIAL_ACE, BUBBLEBEAM, BRICK_BREAK, ROCK_SLIDE, FLY, SURF, STRENGTH, WHIRLPOOL, WATERFALL, FLAMETHROWER, THUNDERBOLT, ICE_BEAM, SAFEGUARD, DEFOG
	; end
