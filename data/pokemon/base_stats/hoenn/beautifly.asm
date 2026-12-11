	db 0 ; species ID placeholder
	;BST: 450
	db  75,  75,  60,  85,  95,  60
	evs  0,   0,   0,   0,   3,   0
	;   hp  atk  def  spd  sat  sdf

	db BUG, FLYING ; type
	db 45 ; catch rate
	db 161 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/beautifly/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_BUG, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, GRASS_KNOT, HYPER_BEAM, SHADOW_BALL, THIEF, AERIAL_ACE, CALM_MIND, MAGICAL_LEAF, FLASH, ELECTRO_WEB, DEFOG, STICKY_WEB
	; end
