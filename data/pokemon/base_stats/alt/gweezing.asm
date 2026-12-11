	db 0 ; species ID placeholder
	;BST: 490
	db  65,  90, 120,  60,  85,  70
	evs  0,   0,   2,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db POISON, FAIRY ; type
	db 60 ; catch rate
	db 173 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/gweezing/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_FAST ; growth rate
	dn EGG_INDETERMINATE, EGG_INDETERMINATE ; egg groups

	; tm/hm learnset
	tmhm CURSE, ROLLOUT, ZAP_CANNON, DARK_PULSE, SUNNY_DAY, HYPER_BEAM, TAUNT, THUNDER, SHADOW_BALL, SLUDGE_BOMB, FIRE_BLAST, THIEF, FLAMETHROWER, THUNDERBOLT, HEAL_BELL, SAFEGUARD, ENCORE, TOXIC_SPIKES
	; end
