	db 0 ; species ID placeholder
	;BST: 450
	db  75,  47,  75,  85,  83,  85
	evs  0,   0,   0,   1,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db BUG, BUG ; type
	db 150 ; catch rate
	db 146 ; base exp
	dw NO_ITEM, SILVERPOWDER ; items
	db GENDER_F100 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/illumise/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_BUG, EGG_HUMANSHAPE ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, RAIN_DANCE, GIGA_DRAIN, SOLARBEAM, THUNDERBOLT, THUNDER, SHADOW_BALL, THIEF, FLASH, ICE_PUNCH, SHOCK_WAVE, MAGICAL_LEAF, BRICK_BREAK, ELECTRO_WEB, DEFOG, STICKY_WEB
	; end
