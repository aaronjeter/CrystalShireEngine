BuenasPasswordTable:
	table_width 2
	dw .JohtoStarters
	dw .Beverages
	dw .HealingItems
	dw .Balls
	dw .Pokemon1
	dw .Pokemon2
	dw .JohtoTowns
	dw .Types
	dw .Moves
	dw .ExpCandies
	dw .RadioStations
	assert_table_length NUM_PASSWORD_CATEGORIES

                ; string type, points, option 1, option 2, option 3
.JohtoStarters: db BUENA_MON,    10
                dw CYNDAQUIL, TOTODILE, CHIKORITA
.Beverages:     db BUENA_ITEM,   12
                dw FRESH_WATER, SODA_POP, LEMONADE
.HealingItems:  db BUENA_ITEM,   12
                dw POTION, ANTIDOTE, PARLYZ_HEAL
.Balls:         db BUENA_ITEM,   12
                dw POKE_BALL, GREAT_BALL, ULTRA_BALL
.Pokemon1:      db BUENA_MON,    10
                dw PIKACHU, RATTATA, GEODUDE
.Pokemon2:      db BUENA_MON,    10
                dw HOOTHOOT, SPINARAK, DROWZEE
.JohtoTowns:    db BUENA_STRING, 16, "New Bark Town@", "Cherrygrove City@", "Azalea Town@"
.Types:         db BUENA_STRING,  6, "Flying@", "Bug@", "Grass@"
.Moves:         db BUENA_MOVE,   12
                dw TACKLE, GROWL, MUD_SLAP
.ExpCandies:    db BUENA_ITEM,   12
                dw EXP_CANDY_S, EXP_CANDY_M, EXP_CANDY_L
.RadioStations: db BUENA_STRING, 13, "#mon Talk@", "#mon Music@", "Lucky Channel@"
