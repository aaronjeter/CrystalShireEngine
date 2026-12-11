	db 0 ; species ID placeholder
	;BST: 525
	db  65,  110,  130, 95, 60,  65
	evs  0,   0,   2,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, GRASS ; type
	db 45 ; catch rate
	db 184 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F12_5 ; gender ratio
	db 35 ; step cycles to hatch
	INCBIN "gfx/pokemon/leafeon/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, SUNNY_DAY, RAIN_DANCE, IRON_TAIL, SHADOW_BALL, MUD_SLAP, SWIFT, CALM_MIND, MAGICAL_LEAF, HEAL_BELL, GRASSY_TERRAIN
	; end
