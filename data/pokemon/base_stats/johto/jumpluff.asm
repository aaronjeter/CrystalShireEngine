	db 0 ; species ID placeholder
	;BST: 460
	db  75,  55,  70, 110,  55,  95
	evs  0,   0,   0,   3,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db GRASS, FLYING ; type
	db 45 ; catch rate
	db 176 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/jumpluff/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_FAIRY, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, GRASS_KNOT, HYPER_BEAM, AERIAL_ACE, MAGICAL_LEAF, FLY, FLASH, HEAL_BELL, GRASSY_TERRAIN, DEFOG
	; end
