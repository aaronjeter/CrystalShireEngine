StarterPickScript::
; farscall: the player picks one of their origin's six starters on the pick-one screen and
; receives it at level 5 with an Oran Berry.
; wScriptVar = TRUE if a starter was received (the text box is left open), FALSE if the
; player backed out.
	checkevent EVENT_ORIGIN_JOHTO
	iftrue .Johto
	checkevent EVENT_ORIGIN_HOENN
	iftrue .Hoenn
	checkevent EVENT_ORIGIN_ALOLA
	iftrue .Alola
	checkevent EVENT_ORIGIN_REDDIT
	iftrue .Reddit
	checkevent EVENT_ORIGIN_BETA
	iftrue .Beta
	pickone .KantoStarters
	sjump .Picked

.Johto:
	pickone .JohtoStarters
	sjump .Picked

.Hoenn:
	pickone .HoennStarters
	sjump .Picked

.Alola:
	pickone .AlolaStarters
	sjump .Picked

.Reddit:
	pickone .RedditStarters
	sjump .Picked

.Beta:
	pickone .BetaStarters
.Picked:
	iffalse .Cancelled
	getmonname STRING_BUFFER_3, USE_SCRIPT_VAR
	opentext
	writetext .ReceivedText
	cry 0
	playsound SFX_CAUGHT_MON
	waitsfx
	promptbutton
	givepoke 0, 5, ORAN_BERRY
	setval TRUE
	end

.Cancelled:
	setval FALSE
	end

.KantoStarters:
	pick_header PICK_MONS, PICK_RETURN_ID
	pick_mon CHARMANDER, 5
	pick_mon SQUIRTLE, 5
	pick_mon BULBASAUR, 5
	pick_mon PIKACHU, 5
	pick_mon EEVEE, 5
	pick_mon DELIBIRD, 5
	pick_end

.JohtoStarters:
	pick_header PICK_MONS, PICK_RETURN_ID
	pick_mon CYNDAQUIL, 5
	pick_mon TOTODILE, 5
	pick_mon CHIKORITA, 5
	pick_mon TOGEPI, 5
	pick_mon MAREEP, 5
	pick_mon DELIBIRD, 5
	pick_end

.HoennStarters:
	pick_header PICK_MONS, PICK_RETURN_ID
	pick_mon TORCHIC, 5
	pick_mon MUDKIP, 5
	pick_mon TREECKO, 5
	pick_mon RALTS, 5
	pick_mon ARON, 5
	pick_mon DELIBIRD, 5
	pick_end

.AlolaStarters:
	pick_header PICK_MONS, PICK_RETURN_ID
	pick_mon LITTEN, 5
	pick_mon POPPLIO, 5
	pick_mon ROWLET, 5
	pick_mon AVULPIX, 5
	pick_mon AGRIMER, 5
	pick_mon DELIBIRD, 5
	pick_end

.RedditStarters:
	pick_header PICK_MONS, PICK_RETURN_ID
	pick_mon CYNDAQUIL2, 5
	pick_mon TOTODILE2, 5
	pick_mon CHIKORITA2, 5
	pick_mon VULPIX2, 5
	pick_mon ABRA2, 5
	pick_mon DELIBIRD, 5
	pick_end

.BetaStarters:
	pick_header PICK_MONS, PICK_RETURN_ID
	pick_mon HONOBEA, 5
	pick_mon KURUSU, 5
	pick_mon KOTORA, 5
	pick_mon SUNBOU, 5
	pick_mon VULPIX2, 5
	pick_mon DELIBIRD, 5
	pick_end

.ReceivedText:
	text "<PLAYER> received"
	line "@"
	text_ram wStringBuffer3
	text "!"
	done
