	db 0 ; species ID placeholder
	;BST: 680
	db 106,  90, 130, 110,  90, 154
	evs  0,   0,   0,   0,   0,   3
	;   hp  atk  def  spd  sat  sdf

	db PSYCHIC_TYPE, FLYING ; type
	db 7 ; catch rate
	db 220 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_UNKNOWN ; gender ratio
	db 120 ; step cycles to hatch
	INCBIN "gfx/pokemon/lugia/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_SLOW ; growth rate
	dn EGG_NONE, EGG_NONE ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, ROAR, ZAP_CANNON, ROCK_SMASH, SUNNY_DAY, BLIZZARD, HYPER_BEAM, ICY_WIND, GIGA_DRAIN, IRON_TAIL, DRAGONBREATH, THUNDER, EARTHQUAKE, SHADOW_BALL, MUD_SLAP, SANDSTORM, SWIFT, DREAM_EATER, ZEN_HEADBUTT, STEEL_WING, AERIAL_ACE, SCALD, LIGHT_SCREEN, REFLECT, EARTHPOWER, FLY, SURF, STRENGTH, WHIRLPOOL, WATERFALL, THUNDERBOLT, ICE_BEAM, SAFEGUARD, ENCORE, DEFOG, PSYCHIC_TERRAIN
	; end
