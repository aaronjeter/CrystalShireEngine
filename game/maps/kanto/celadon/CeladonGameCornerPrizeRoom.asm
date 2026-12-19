	object_const_def
	const CELADONGAMECORNERPRIZEROOM_GENTLEMAN
	const CELADONGAMECORNERPRIZEROOM_PHARMACIST

CeladonGameCornerPrizeRoom_MapScripts:
	def_scene_scripts

	def_callbacks

CeladonGameCornerPrizeRoomGentlemanScript:
	jumptextfaceplayer CeladonGameCornerPrizeRoomGentlemanText

CeladonGameCornerPrizeRoomPharmacistScript:
	jumptextfaceplayer CeladonGameCornerPrizeRoomPharmacistText

CeladonGameCornerPrizeRoomTMVendor:
	faceplayer
	opentext
	scall CeladonPrizeRoom_IntroScript
	iffalse CeladonPrizeRoom_NoCoinCase
	itemshop .Stock
	sjump CeladonPrizeRoom_Quit

.Stock:
	itemshop_header MONSHOP_COINS
	itemshop_item RARE_CANDY, 500
	itemshop_item PP_UP, 500
	itemshop_item TM_THIEF, 500
	itemshop_item TM_SUBSTITUTE, 500
	itemshop_item TM_GIGA_DRAIN, 1500
	itemshop_item TM_HYPER_BEAM, 1500
	monshop_end

CeladonGameCornerPrizeRoomPokemonVendor:
	faceplayer
	opentext
	scall CeladonPrizeRoom_IntroScript
	iffalse CeladonPrizeRoom_NoCoinCase
	monshop .Stock
	sjump CeladonPrizeRoom_Quit

.Stock:
	monshop_header MONSHOP_COINS
	monshop_mon MAREEP, 0, 500
	monshop_mon PHANPY, 0, 500
	monshop_mon ARON, 0, 500
	monshop_mon TYROGUE, 0, 500
	monshop_mon EEVEE, 0, 1000
	monshop_mon PORYGON, 0, 1000
	monshop_end

CeladonGameCornerPrizeRoomPokemonVendor2:
	faceplayer
	opentext
	scall CeladonPrizeRoom_IntroScript
	iffalse CeladonPrizeRoom_NoCoinCase
	monshop .Stock
	sjump CeladonPrizeRoom_Quit

.Stock:
	monshop_header MONSHOP_COINS
	monshop_mon GLIGAR, 0, 1500
	monshop_mon SKARMORY, 0, 1500
	monshop_mon AIPOM, 0, 1500
	monshop_mon SCYTHER, 0, 2000
	monshop_mon HERACROSS, 0, 2000
	monshop_mon DRATINI, 0, 3000
	monshop_end

CeladonPrizeRoom_IntroScript:
; wScriptVar = FALSE without a Coin Case
	writetext CeladonPrizeRoom_PrizeVendorIntroText
	waitbutton
	checkitem COIN_CASE
	end

CeladonPrizeRoom_Quit:
	writetext CeladonPrizeRoom_ComeAgainText
	waitbutton
	closetext
	end

CeladonPrizeRoom_NoCoinCase:
	writetext CeladonPrizeRoom_NoCoinCaseText
	waitbutton
	closetext
	end

CeladonGameCornerPrizeRoomGentlemanText:
	text "I wanted Porygon,"
	line "but I was short by"
	cont "100 coins…"
	done

CeladonGameCornerPrizeRoomPharmacistText:
	text "Whew…"

	para "I've got to stay"
	line "calm and cool…"

	para "I can't lose my"
	line "cool, or I'll lose"
	cont "all my money…"
	done

CeladonPrizeRoom_PrizeVendorIntroText:
	text "Welcome!"

	para "We exchange your"
	line "coins for fabulous"
	cont "prizes!"
	done

CeladonPrizeRoom_ComeAgainText:
	text "Oh. Please come"
	line "back with coins!"
	done

CeladonPrizeRoom_NoCoinCaseText:
	text "Oh? You don't have"
	line "a Coin Case."
	done

CeladonGameCornerPrizeRoom_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  2,  5, CELADON_CITY, 7
	warp_event  3,  5, CELADON_CITY, 7

	def_coord_events

	def_bg_events
	bg_event  2,  1, BGEVENT_READ, CeladonGameCornerPrizeRoomTMVendor
	bg_event  4,  1, BGEVENT_READ, CeladonGameCornerPrizeRoomPokemonVendor
	bg_event  0,  1, BGEVENT_READ, CeladonGameCornerPrizeRoomPokemonVendor2

	def_object_events
	object_event  0,  4, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonGameCornerPrizeRoomGentlemanScript, -1
	object_event  4,  4, SPRITE_PHARMACIST, SPRITEMOVEDATA_WALK_UP_DOWN, 0, 1, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, CeladonGameCornerPrizeRoomPharmacistScript, -1
