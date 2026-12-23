	object_const_def
	const MTMOONPOKECENTER_NURSE
	const MTMOONPOKECENTER_FISHER
	const MTMOONPOKECENTER_LASS
	const MTMOONPOKECENTER_JIGGLYPUFF
	const MTMOONPOKECENTER_HIKER

MtMoonPokecenter_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_SPRITES, MtMoonPokecenterMonSpritesCallback

MtMoonPokecenterMonSpritesCallback:
	setmonsprite SPRITE_MON_1, JIGGLYPUFF
	endcallback

MtMoonPokecenterNurseScript:
	jumpstd PokecenterNurseScript

MtMoonFisherScript:
	faceplayer
	opentext
	checkevent EVENT_BOUGHT_MT_MOON_FEEBAS
	iftrue MtMoonFisher_AfterBuying

.SellFeebas:
	opentext
	writetext MtMoonFisherBuyAFishText
	special PlaceMoneyTopRight
	yesorno
	iffalse .Refused
	checkmoney YOUR_MONEY, 1000
	ifequal HAVE_LESS, .NotEnoughMoney
	givepoke FEEBAS, 5
	ifequal 2, .NoRoom
	setevent EVENT_BOUGHT_MT_MOON_FEEBAS
	waitsfx
	playsound SFX_TRANSACTION
	takemoney YOUR_MONEY, 1000
	special PlaceMoneyTopRight
	writetext MtMoonFisher_AfterBuyingText
	waitbutton
	closetext
	end

.NotEnoughMoney:
	writetext MtMoonFisher_NotEnoughMoneyText
	waitbutton
	closetext
	end

.NoRoom:
	writetext MtMoonFisher_NoRoomText
	waitbutton
	closetext
	end

.Refused:
	writetext MtMoonFisher_RefusedText
	waitbutton
	closetext
	end

MtMoonFisher_AfterBuying:
	writetext MtMoonFisher_AfterBuyingText
	waitbutton
	closetext
	end

MtMoonFisherBuyAFishText:
	text "Hey kid, wanna"
	line "buy a rare #-"
	cont "mon?"

	para "Only a thousand"
	line "#bucks!"
	done

MtMoonFisher_AfterBuyingText:
	text "No takebacks,"
	line "sucker!" 
	done

MtMoonFisher_NoRoomText:
	text "You've got no room"
	line "for it right now!"
	done

MtMoonFisher_NotEnoughMoneyText:
	text "You don't have"
	line "enough money."
	done

MtMoonFisher_RefusedText:
	text "Oh, fine then."
	done

MtMoonLassScript:
	jumptextfaceplayer MtMoonLassText

MtMoonJigglypuffScript:
	opentext
	writetext MtMoonJigglypuffText
	cry JIGGLYPUFF
	waitbutton
	closetext
	end

MtMoonLassText:
	text "I caught most of"
	line "my #mon in"
	cont "Mt Moon."

	para "Jigglypuff here"
	line "is my best friend"
	cont "now!"
	done

MtMoonJigglypuffText:
	text "Jiig-uhh-lee-puff!"
	done

MtMoonPokecenterHikerScript:
; Kanto's Rock Smash source (shares EVENT_GOT_TM08_ROCK_SMASH with Route 36's guy).
	faceplayer
	opentext
	checkevent EVENT_GOT_TM08_ROCK_SMASH
	iftrue .GotRockSmash
	writetext MtMoonHikerOfferText
	promptbutton
	verbosegiveitem TM_ROCK_SMASH
	iffalse .NoRoom
	setevent EVENT_GOT_TM08_ROCK_SMASH
.GotRockSmash:
	writetext MtMoonHikerAfterText
	waitbutton
.NoRoom:
	closetext
	end

MtMoonHikerOfferText:
	text "Mt. Moon's full of"
	line "cracked rocks."

	para "Smash one and you"
	line "might find a"
	cont "#mon inside!"

	para "Here, take this."
	line "I've got plenty."
	done

MtMoonHikerAfterText:
	text "That's Rock Smash."

	para "Keep it in your"
	line "Pack and you can"

	para "break cracked"
	line "rocks anywhere."
	done

MtMoonPokecenter_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  3,  7, ROUTE_3, 2
	warp_event  4,  7, ROUTE_3, 2

	def_coord_events

	def_bg_events

	def_object_events
	object_event  3,  1, SPRITE_NURSE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MtMoonPokecenterNurseScript, -1
	object_event  2,  5, SPRITE_FISHER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, MtMoonFisherScript, -1
	object_event  7,  7, SPRITE_LASS, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MtMoonLassScript, -1
	object_event  8,  7, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MtMoonJigglypuffScript, -1
	object_event  7,  4, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, MtMoonPokecenterHikerScript, -1
