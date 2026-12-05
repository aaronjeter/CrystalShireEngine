	object_const_def
	const ROUTE38ECRUTEAKGATE_OFFICER

Route38EcruteakGate_MapScripts:
	def_scene_scripts

	def_callbacks

Route38EcruteakGateOfficerScript:
	getstring STRING_BUFFER_3, Route38EcruteakGateNewBarkString
	getstring STRING_BUFFER_4, Route38EcruteakGateElmString
	checkevent EVENT_START_KANTO
	iffalse .NotFromKanto
	getstring STRING_BUFFER_3, Route38EcruteakGatePalletString
	getstring STRING_BUFFER_4, Route38EcruteakGateOakString
.NotFromKanto
	checkevent EVENT_START_HOENN
	iffalse .NotFromHoenn
	getstring STRING_BUFFER_3, Route38EcruteakGateLittlerootString
	getstring STRING_BUFFER_4, Route38EcruteakGateBirchString
.NotFromHoenn
	jumptextfaceplayer Route38EcruteakGateOfficerText

Route38EcruteakGateNewBarkString:
	db "New Bark Town@"
Route38EcruteakGateElmString:
	db "Elm@"
Route38EcruteakGatePalletString:
	db "Pallet Town@"
Route38EcruteakGateOakString:
	db "Oak@"
Route38EcruteakGateLittlerootString:
	db "Littleroot Town@"
Route38EcruteakGateBirchString:
	db "Birch@"

Route38EcruteakGateOfficerText:
	text "Where did you say"
	line "you're from?"

	para "@"
	text_ram wStringBuffer3
	text "?"

	para "Prof.@"
	text_ram wStringBuffer4
	text " lives"
	line "over there, right?"

	para "You've come a long"
	line "way to get here."
	done

Route38EcruteakGate_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  0,  4, ROUTE_38, 1
	warp_event  0,  5, ROUTE_38, 2
	warp_event  9,  4, ECRUTEAK_CITY, 14
	warp_event  9,  5, ECRUTEAK_CITY, 15

	def_coord_events

	def_bg_events

	def_object_events
	object_event  5,  2, SPRITE_OFFICER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, Route38EcruteakGateOfficerScript, -1
