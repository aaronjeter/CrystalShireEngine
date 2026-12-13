	object_const_def
	const LILYCOVECITY_MOSSDEEPGUY
	const LILYCOVECITY_ESPEON
	const LILYCOVECITY_WINGULL1
	const LILYCOVECITY_WINGULL2
	const LILYCOVECITY_WINGULL3
	const LILYCOVECITY_TWIN1
	const LILYCOVECITY_TWIN2
	const LILYCOVECITY_SAILOR
	const LILYCOVECITY_BEAUTY
	const LILYCOVECITY_WALLY
	const LILYCOVECITY_ARTIST

LilycoveCity_MapScripts:
	def_scene_scripts

	def_callbacks	
	callback MAPCALLBACK_NEWMAP, LilycoveCityFlypointCallback
	callback MAPCALLBACK_SPRITES, LilycoveCityMonSpritesCallback

LilycoveCityMonSpritesCallback:
	setmonsprite SPRITE_MON_1, ESPEON
	setmonsprite SPRITE_MON_2, WINGULL
	endcallback

LilycoveCityFlypointCallback:
	setflag ENGINE_FLYPOINT_LILYCOVE	
	endcallback

LilycoveWallyStairsLeftScript:
	checkevent EVENT_FOUND_LILYCOVE_WALLY
	iftrue .done
	showemote EMOTE_SHOCK, LILYCOVECITY_WALLY, 15
	applymovement LILYCOVECITY_WALLY, LilycoveWally_ApproachLeftMovement
	turnobject PLAYER, DOWN
	sjump Lilycove_Wally

.done
	end

LilycoveWallyStairsRightScript:
	checkevent EVENT_FOUND_LILYCOVE_WALLY
	iftrue .done
	showemote EMOTE_SHOCK, LILYCOVECITY_WALLY, 15
	applymovement LILYCOVECITY_WALLY, LilycoveWally_ApproachRightMovement
	turnobject PLAYER, DOWN
	sjump Lilycove_Wally

.done
	end

LilycoveWally_ApproachLeftMovement:
	step LEFT
	step UP
	step UP
	step_end

LilycoveWally_ApproachRightMovement:
	step UP
	step UP
	step_end

Lilycove_Wally:
	faceplayer
	opendialog WALLY
	writetext LilycoveWallyIntroText
	waitbutton
	closedialog
	winlosstext LilycoveWallyLossText, LilycoveWallyWinText
	loadtrainer WALLY, WALLY5
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	reloadmap
	iftrue .WallyWon
	special HealParty
	opendialog WALLY
	writetext LilycoveWallyAfterBattleText
	sjump .WallyExit

.WallyWon
	special HealParty
	opendialog WALLY
	writetext LilycoveWallyWonText

.WallyExit
	promptbutton
	writetext LilycoveWallyMossdeepText
	waitbutton
	closedialog
	setevent EVENT_FOUND_LILYCOVE_WALLY
	; earlier encounters with this rival can no longer happen
	setevent EVENT_FOUND_ROUTE103_WALLY
	setevent EVENT_FOUND_DEWFORD_WALLY
	setevent EVENT_FOUND_MAUVILLE_WALLY
	setevent EVENT_FOUND_NEW_MAUVILLE_WALLY
	; Wally calls out Altaria and flies off to Mossdeep
	cry ALTARIA
	waitsfx
	playsound SFX_FLY
	applymovement LILYCOVECITY_WALLY, LilycoveWally_FlyAwayMovement
	disappear LILYCOVECITY_WALLY
	waitsfx
	end

LilycoveWally_FlyAwayMovement:
	teleport_from
	step_end

LilycoveWallyAfterBattleText:
	text "Wow, every time."
	line "I think you have"
	cont "my number,"
	cont "<PLAY_G>."
	done

LilycoveWallyWonText:
	text "Whew, I thought"
	line "you had me there."

	para "I've been learning"
	line "a lot lately, and"
	cont "my #mon too!"
	done

LilycoveWallyMossdeepText:
	text "Mossdeep is just"
	line "across the water."

	para "Surf east from"
	line "this beach and"
	cont "you'll see it."

	para "...You're really"
	line "good at this"
	cont "<PLAY_G>."

	para "Good enough to"
	line "take on the Elite"
	cont "Four even, maybe."

	para "Once you have all"
	line "eight badges from"
	cont "Hoenn, you should"
	cont "face them!"

	para "Well, it's a dream"
	line "at least. Good"
	cont "luck!"
	done

LilycoveWallyLossText:
	text "Woah, you're"
	line "amazing!"
	done

LilycoveWallyWinText:
	text "Ha, Gotcha!"
	done

LilycoveWallyIntroText:
	text "Oh, hi <PLAY_G>!"
	line "I'm glad to see"
	cont "you!"

	para "Are you heading"
	line "out to sea too?"

	para "I'm on my way to"
	line "Mossdeep City!"

	para "But first..."
	line "how about a"
	cont "rematch?"
	done

LilycoveMossdeepGuyScript:
	faceplayer
	opentext	
	writetext LilycoveMossdeepGuyText
	promptbutton
	closetext
	end

LilycoveMossdeepGuyText:
	text "You can see"
	line "Mossdeep City"
	cont "from here."

	para "It really doesn't"
	line "look far..."

	para "Take the steps"
	line "down to the beach"

	para "and Surf east."
	line "You'll be there"
	cont "in no time!"
	done


Lilycove_Espeon:
	cry ESPEON
	end

Lilycove_Wingull:
	cry WINGULL
	end

LilycoveSign:
	jumptext LilycoveSignText

LilycoveSignText:
	text "Lilycove City"

	para "Where land ends"
	line "and sea begins."
	done

LilycoveChallengeHallSign:
	jumptext LilycoveChallengeHallSignText

LilycoveCleaHouseSign:
	jumptext LilycoveCleaHouseSignText

LilycoveChallengeHallSignText:
	text "Lilycove"
	line "Challenge Hall"

	para "Three double"
	line "battles in a row."
	cont "Earn BP!"
	done

LilycoveCleaHouseSignText:
	text "Clea's Paintshop"
	done

LilycoveDeptStoreSign:
	jumptext LilycoveDeptStoreSignText

LilycoveDeptStoreSignText:
	text "Lilycove City"
	line "Department Store"
	done

LilycoveHarborSign:
	jumptext LilycoveHarborSignText

LilycoveHarborSignText:
	text "Lilycove Voyages"
	done

LilycoveTwinScript:
; one-time gift: Spell Tag
	faceplayer
	opentext
	checkevent EVENT_GOT_HOENN_SPELL_TAG
	iftrue .Gave
	writetext LilycoveTwinGiftText
	promptbutton
	verbosegiveitem SPELL_TAG
	iffalse .NoRoom
	setevent EVENT_GOT_HOENN_SPELL_TAG
	writetext LilycoveTwinGiftAfterText
	waitbutton
.NoRoom:
	closetext
	end

.Gave:
	writetext LilycoveTwinText
	waitbutton
	closetext
	end

LilycoveTwinGiftText:
	text "Hi! I found this"
	line "on Mt. Pyre!"

	para "It's way too"
	line "spooky. You can"
	cont "have it!"
	done

LilycoveTwinGiftAfterText:
	text "A Spell Tag makes"
	line "Ghost-type moves"
	cont "stronger."

	para "But it still"
	line "gives me chills!"
	done


LilycoveTwinText:
	text "Hi!"
	done

LilycoveSailorScript:
	jumptextfaceplayer LilycoveSailorText

LilycoveSailorText:
	text "Lilycove is the"
	line "end of the road"
	cont "for Hoenn."

	para "Literally! From"
	line "here you Fly"
	cont "or catch a Boat."
	done

LilycoveBeautyScript:
	jumptextfaceplayer LilycoveBeautyText

LilycoveBeautyText:
	text "Hi, welcome to"
	line "Lilycove!"

	para "You should check"
	line "out the Sea view."
	done

LilycoveCityArtistScript:
	jumptextfaceplayer LilycoveCityArtistText

LilycoveCityArtistText:
	text "I paint the sea"
	line "every morning."

	para "One day my work"
	line "will hang in the"
	cont "museum!"
	done

LilycoveCity_MapEvents:
	db 0, 0 ; filler

	def_warp_events	
	warp_event 23, 15, LILYCOVE_POKECENTER, 2
	warp_event 53, 17, LILYCOVE_TRADE_HOUSE, 2
	warp_event 55, 05, LILYCOVE_PAINT_HOUSE, 2
	warp_event 13, 33, LILYCOVE_HARBOR, 2
	warp_event 39, 05, LILYCOVE_DEPT_STORE_1F, 1
	warp_event 40, 05, LILYCOVE_DEPT_STORE_1F, 2
	warp_event 21, 25, LILYCOVE_CHALLENGE_HALL, 1
	warp_event 21,  5, LILYCOVE_MUSEUM, 1

	def_coord_events
	coord_event 44, 28, -1, LilycoveWallyStairsLeftScript
	coord_event 45, 28, -1, LilycoveWallyStairsRightScript

	def_bg_events	
	bg_event  29, 15, BGEVENT_READ, LilycoveSign
	bg_event  53, 07, BGEVENT_READ, LilycoveCleaHouseSign
	bg_event 42,  5, BGEVENT_READ, LilycoveDeptStoreSign
	bg_event  11, 33, BGEVENT_READ, LilycoveHarborSign
	bg_event 19, 25, BGEVENT_READ, LilycoveChallengeHallSign

	def_object_events
	object_event  46,  33, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, LilycoveMossdeepGuyScript, -1
	object_event  46,  34, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Lilycove_Espeon, -1
	object_event 59,  7, SPRITE_MON_2, SPRITEMOVEDATA_WILDSPAWN, 2, 2, -1, -1, 0, OBJECTTYPE_SCRIPT, OW_PINNED | OW_SKITTISH, Lilycove_Wingull, -1
	object_event  50,  31, SPRITE_MON_2, SPRITEMOVEDATA_WILDSPAWN, 2, 2, -1, -1, 0, OBJECTTYPE_SCRIPT, OW_PINNED | OW_SKITTISH, Lilycove_Wingull, -1
	object_event  22,  32, SPRITE_MON_2, SPRITEMOVEDATA_WILDSPAWN, 2, 2, -1, -1, 0, OBJECTTYPE_SCRIPT, OW_PINNED | OW_SKITTISH, Lilycove_Wingull, -1
	object_event  39,  22, SPRITE_TWIN, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, LilycoveTwinScript, -1
	object_event  42,  23, SPRITE_TWIN, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_ORANGE, OBJECTTYPE_SCRIPT, 0, LilycoveTwinScript, -1
	object_event  31,  29, SPRITE_SAILOR, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, LilycoveSailorScript, -1
	object_event  07,  18, SPRITE_BEAUTY, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, LilycoveBeautyScript, -1
	object_event  45,  31, SPRITE_BUGSY, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, Lilycove_Wally, EVENT_FOUND_LILYCOVE_WALLY
	object_event 23,  6, SPRITE_LASS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, LilycoveCityArtistScript, -1
