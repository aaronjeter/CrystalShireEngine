	db 0 ; species ID placeholder
	;BST: 300
	db  50,  35,  55,  70,  35,  55
	evs  0,   0,   0,   0,   0,   1
	;   hp  atk  def  spd  sat  sdf

	db GRASS, FLYING ; type
	db 255 ; catch rate
	db 74 ; base exp
	dw NO_ITEM, SILVER_LEAF ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/hoppip/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_FAIRY, EGG_PLANT ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, GRASS_KNOT, HYPER_BEAM, AERIAL_ACE, MAGICAL_LEAF, FLY, FLASH, HEAL_BELL, GRASSY_TERRAIN, DEFOG
	; end
