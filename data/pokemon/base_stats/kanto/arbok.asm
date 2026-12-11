	db 0 ; species ID placeholder
	;BST: 450
	db  60,  95,  69,  82,  65,  79
	evs  0,   2,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db POISON, DARK ; type
	db 90 ; catch rate
	db 147 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/arbok/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_GROUND, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm HEADBUTT, CURSE, SUNNY_DAY, HYPER_BEAM, GIGA_DRAIN, TAUNT, EARTHQUAKE, DIG, SLUDGE_BOMB, THIEF, FIRE_FANG, STRENGTH, SNARL, TOXIC_SPIKES
	; end
