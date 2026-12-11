	db 0 ; species ID placeholder
	;BST: 458
	db  73, 100,  60,  65, 100,  60
	evs  0,   1,   0,   0,   1,   0
	;   hp  atk  def  spd  sat  sdf

	db POISON, POISON ; type
	db 90 ; catch rate
	db 165 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/seviper/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_GROUND, EGG_DRAGON ; egg groups

	; tm/hm learnset
	tmhm SUNNY_DAY, RAIN_DANCE, GIGA_DRAIN, EARTHQUAKE, DIG, FLAMETHROWER, THIEF, STRENGTH, ROCK_SMASH, BRICK_BREAK, TOXIC_SPIKES
	; end
