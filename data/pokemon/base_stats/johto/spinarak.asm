	db 0 ; species ID placeholder
	;BST: 300
	db  60,  70,  50,  30,  40,  50
	evs  0,   1,   0,   0,   0,   0
	;   hp  atk  def  spd  sat  sdf

	db BUG, POISON ; type
	db 255 ; catch rate
	db 54 ; base exp
	dw NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 15 ; step cycles to hatch
	INCBIN "gfx/pokemon/spinarak/front.dimensions"
	dw NULL ; unused (beta front pic)
	db GROWTH_FAST ; growth rate
	dn EGG_BUG, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, HYPER_BEAM, GIGA_DRAIN, SOLARBEAM, DIG, SLUDGE_BOMB, THIEF, FURY_CUTTER, FLASH, ELECTRO_WEB, TOXIC_SPIKES
	; end
