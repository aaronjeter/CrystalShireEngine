	db 0 ; species ID placeholder

	db  35,  64,  85,  32,  74,  55
	evs  0,   0,   1,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db WATER, WATER ; type
	db 250 ; catch rate
	db 142 ; base exp
	dw DRAGON_FANG, DRAGON_SCALE ; items
	db GENDER_F50 ; gender ratio
	db 20 ; step cycles to hatch
	INCBIN "gfx/pokemon/clamperl/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_FAST ; growth rate
	dn EGG_WATER_1, EGG_WATER_1 ; egg groups

	; tm/hm learnset
	tmhm BLIZZARD, HYPER_BEAM, ICY_WIND, IRON_TAIL, PSYCHIC_M, SNOWSCAPE, ROCK_TOMB, SCALD, BUBBLEBEAM, SURF, ICE_BEAM, AQUA_TAIL, AQUA_RING
	; end
