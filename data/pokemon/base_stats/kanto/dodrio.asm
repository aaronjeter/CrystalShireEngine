	db 0 ; species ID placeholder
	;BST: 470
	db  60, 110,  70, 110,  60,  60
	evs  0,   2,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db NORMAL, FLYING ; type
	db 45 ; catch rate
	db 158 ; base exp
	dw NO_ITEM, SHARP_BEAK ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/dodrio/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_FLYING, EGG_FLYING ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, BODY_SLAM, HYPER_BEAM, MUD_SLAP, SWIFT, THIEF, STEEL_WING, AERIAL_ACE, CUT, FLY, HEAL_BELL, SAFEGUARD, ENCORE, DEFOG
	; end
