TreeMons:
; entries correspond to TREEMON_SET_* constants
	table_width 2
	dw TreeMonSet_City
	dw TreeMonSet_Canyon
	dw TreeMonSet_Town
	dw TreeMonSet_Route
	dw TreeMonSet_Kanto
	dw TreeMonSet_Lake
	dw TreeMonSet_Forest
	dw TreeMonSet_Rock
	dw TreeMonSet_RockCave
	dw TreeMonSet_RockKanto
	dw TreeMonSet_RockHoenn
	dw TreeMonSet_Snow
	dw TreeMonSet_Hoenn
	dw TreeMonSet_Safari
	dw TreeMonSet_Mountain
	dw TreeMonSet_KantoTown
	dw TreeMonSet_KantoRoute
	dw TreeMonSet_Jungle
	assert_table_length NUM_TREEMON_SETS
	dw TreeMonSet_City ; unused

; One table each: every headbutt tree on a map has the same Pokemon.
; Structure:
;	db  %, level above the wild level, species

TreeMonSet_City:
TreeMonSet_Canyon:
	dbbw 50, 2, SPEAROW
	dbbw 35, 2, AIPOM
	dbbw 15, 2, HERACROSS
	db -1

TreeMonSet_Town:
	dbbw 40, 2, SPEAROW
	dbbw 25, 2, AIPOM
	dbbw 20, 2, EKANS
	dbbw 15, 2, HERACROSS
	db -1

TreeMonSet_Route:
	dbbw 35, 2, HOOTHOOT
	dbbw 20, 2, EXEGGCUTE
	dbbw 15, 2, SPINARAK
	dbbw 15, 2, LEDYBA
	dbbw 15, 2, PINECO
	db -1

TreeMonSet_Kanto:
	dbbw 45, 2, HOOTHOOT
	dbbw 25, 2, EXEGGCUTE
	dbbw 15, 2, EKANS
	dbbw 15, 2, PINECO
	db -1

TreeMonSet_Lake:
	dbbw 40, 2, HOOTHOOT
	dbbw 25, 2, EXEGGCUTE
	dbbw 20, 2, VENONAT
	dbbw 15, 2, PINECO
	db -1

TreeMonSet_Forest:
	dbbw 25, 2, HOOTHOOT
	dbbw 15, 2, PINECO
	dbbw 15, 2, CATERPIE
	dbbw 15, 2, WEEDLE
	dbbw 10, 2, NOCTOWL
	dbbw  5, 2, METAPOD
	dbbw  5, 2, KAKUNA
	dbbw  5, 2, BUTTERFREE
	dbbw  5, 2, BEEDRILL
	db -1

TreeMonSet_Rock:
	dbbw 90, 3, KRABBY
	dbbw 10, 3, SHUCKLE
	db -1

; Rock Smash sets added by the wild audit (Nov 3, 2026)
TreeMonSet_RockCave:
	dbbw 60, 3, GEODUDE
	dbbw 30, 3, DUNSPARCE
	dbbw 10, 3, SHUCKLE
	db -1

TreeMonSet_RockKanto:
	dbbw 60, 3, GEODUDE
	dbbw 30, 3, ONIX
	dbbw 10, 3, SHUCKLE
	db -1

TreeMonSet_RockHoenn:
	dbbw 50, 3, GEODUDE
	dbbw 30, 3, NOSEPASS
	dbbw 10, 3, ARON
	dbbw 10, 3, SHUCKLE
	db -1

TreeMonSet_Snow:
	dbbw 35, 2, PINECO
	dbbw 25, 2, DELIBIRD
	dbbw 15, 2, SNEASEL
	dbbw 10, 2, NOCTOWL
	dbbw 10, 2, FORRETRESS
	dbbw  5, 2, SKARMORY
	db -1

TreeMonSet_Hoenn:
	dbbw 30, 2, TAILLOW
	dbbw 25, 2, WURMPLE
	dbbw 20, 2, SEEDOT
	dbbw 20, 2, SHROOMISH
	dbbw  5, 2, TREECKO
	db -1

TreeMonSet_Safari:
	dbbw 35, 2, EXEGGCUTE
	dbbw 25, 2, VENONAT
	dbbw 20, 2, AIPOM
	dbbw 10, 2, PINSIR
	dbbw 10, 2, HERACROSS
	db -1

TreeMonSet_Mountain:
	dbbw 45, 2, SPEAROW
	dbbw 35, 2, NATU
	dbbw 20, 2, MURKROW
	db -1

TreeMonSet_KantoTown:
	dbbw 45, 2, SPEAROW
	dbbw 25, 2, EXEGGCUTE
	dbbw 20, 2, AIPOM
	dbbw 10, 2, PINECO
	db -1

TreeMonSet_KantoRoute:
	dbbw 35, 2, HOOTHOOT
	dbbw 25, 2, EXEGGCUTE
	dbbw 15, 2, EKANS
	dbbw 15, 2, PINECO
	dbbw 10, 2, HERACROSS
	db -1

TreeMonSet_Jungle:
	dbbw 30, 2, SEEDOT
	dbbw 20, 2, NUZLEAF
	dbbw 20, 2, AIPOM
	dbbw 15, 2, KECLEON
	dbbw 10, 2, HERACROSS
	dbbw  5, 2, TROPIUS
	db -1
