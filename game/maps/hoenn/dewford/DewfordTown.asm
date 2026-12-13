	object_const_def
	const DEWFORDTOWN_GYM_GUARD
	const DEWFORDTOWN_FISHING_GURU
	const DEWFORDTOWN_WALLY
	const DEWFORDTOWN_FISHER1
	const DEWFORDTOWN_FISHER2
	const DEWFORDTOWN_TWIN
	const DEWFORDTOWN_HIKER

DewfordTown_MapScripts:
	def_scene_scripts

	def_callbacks	
	callback MAPCALLBACK_NEWMAP, DewfordTownFlypointCallback

DewfordTownFlypointCallback:
	setflag ENGINE_FLYPOINT_DEWFORD
	endcallback

Dewford_Wally:
	faceplayer
	checkevent EVENT_START_HOENN
	iffalse .notHoenn
	opendialog WALLY
	writetext DewfordWallyIntroText
	waitbutton
	closedialog

	winlosstext DewfordWallyLossText, DewfordWallyWinText
	loadtrainer WALLY, WALLY2
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	reloadmap
	iftrue .WallyWon
	opendialog WALLY
	writetext DewfordWallyAfterBattleText
	waitbutton
	sjump .WallyExit

.WallyWon
	special HealParty
	opendialog WALLY
	writetext DewfordWallyAfterBattleText
	waitbutton
	sjump .WallyExit

.notHoenn
	opendialog WALLY
	writetext DewfordWallyNotHoennText
	waitbutton

.WallyExit
	closedialog
	setevent EVENT_FOUND_DEWFORD_WALLY
	; earlier encounters with this rival can no longer happen
	setevent EVENT_FOUND_ROUTE103_WALLY
	; if the player is on Wally's right, go around them
	readvar VAR_FACING
	ifequal LEFT, .WalkAroundPlayer
	applymovement DEWFORDTOWN_WALLY, DewfordWally_WalkAwayMovement
	sjump .WalkedAway

.WalkAroundPlayer
	applymovement DEWFORDTOWN_WALLY, DewfordWally_WalkAroundMovement
.WalkedAway
	disappear DEWFORDTOWN_WALLY
	end

; Wally heads to the pier north of town to go fishing
DewfordWally_WalkAwayMovement:
	step RIGHT
	step RIGHT
	step RIGHT
	step RIGHT
	step UP
	step UP
	step UP
	step UP
	step UP
	step_end

DewfordWally_WalkAroundMovement:
	step DOWN
	step RIGHT
	step RIGHT
	step RIGHT
	step RIGHT
	step UP
	step UP
	step UP
	step UP
	step UP
	step UP
	step_end

DewfordWallyAfterBattleText:
	text "That was exciting!"
	line "Well, I think I'm"
	cont "going to go"
	cont "fishing."

	para "One of the fishers"
	line "here was giving"
	cont "away Rods."

	para "I wonder what"
	line "#mon I could"
	cont "catch..."
	done

DewfordWallyLossText:
	text "Oh, wow..."
	line "You're getting"
	cont "pretty good."
	done

DewfordWallyWinText:
	text "Oh, um..."
	line "I didn't think"
	cont "I could win."
	done

DewfordWallyIntroText:
	text "Wally: Oh, hi"
	line "<PLAY_G>!"

	para "I'm really glad"
	line "to see you!"

	para "I was hoping to"
	line "challenge Dewford"
	cont "Gym, but the"
	cont "leader is missing."

	para "I've heard he"
	line "likes to train"
	cont "in this cave."

	para "It's kinda spooky"
	line "in there though..."

	para "How about a"
	line "#mon battle"
	cont "instead?"
	done

DewfordWallyNotHoennText:
	text "Oh, um...hi?"

	para "I think the Gym"
	line "leader is down"
	cont "here somewhere."

	para "I'm not sure I'm"
	line "brave enough to"
	cont "go in..."

	para "I guess I'll just"
	line "leave for now..."
	done

DewfordGymGuardScript:
	faceplayer
	opentext
	writetext DewfordGymGuardText
	waitbutton
	closetext
	end

DewfordTownFishingGuruScript:
	faceplayer
	opentext
	checkevent EVENT_GOT_OLD_ROD
	iftrue .GotOldRod
	writetext DewfordTownFishingGuruText_Question
	yesorno
	iffalse .Refused
	writetext DewfordTownFishingGuruText_Yes
	promptbutton
	verbosegiveitem OLD_ROD
	writetext DewfordTownFishingGuruText_GiveOldRod
	waitbutton
	closetext
	setevent EVENT_GOT_OLD_ROD
	end

.Refused:
	writetext DewfordTownFishingGuruText_No
	waitbutton
	closetext
	end

.GotOldRod:
	writetext DewfordTownFishingGuruText_After
	waitbutton
	closetext
	end

DewfordTownFishingGuruText_Question:
	text "This is a great"
	line "fishing spot."

	para "You saw people"
	line "fishing? How"
	cont "about you?"

	para "Would you like one"
	line "of my Rods?"
	done

DewfordTownFishingGuruText_Yes:
	text "Heh, that's good"
	line "to hear."

	para "Now you're an"
	line "angler too!"
	done

DewfordTownFishingGuruText_GiveOldRod:
	text "Fishing is great!"

	para "If there's water,"
	line "be it the sea or a"

	para "stream, try out"
	line "your Rod."
	done

DewfordTownFishingGuruText_No:
	text "Oh. That's rather"
	line "disappointing."
	done

DewfordTownFishingGuruText_After:
	text "Yo, kid. How are"
	line "they biting?"
	done

DewfordTownSign:
	jumptext DewfordTownSignText

DewfordTownSignText:
	text "Dewford Town"

	para "A tiny island"
	line "in the blue sea."
	done

DewfordGymSign:
	jumptext DewfordGymSignText

DewfordGymSignText:
	text "Dewford Town"
	line "#mon Gym"
	cont "Leader: Brawly"

	para "A big wave"
	line "in Fighting."
	done

DewfordGymGuardText:
	text "Hey kid,"
	line "Gym's closed."

	para "Brawly, the"
	line "Gym Leader"

	para "is off training"
	line "in the Granite"

	para "Caves north"
	line "of town."

	para "You could go"
	line "find him, I"
	cont "guess..."
	done

DewfordTownPierFisherScript:
	jumptextfaceplayer DewfordTownPierFisherText

DewfordTownPierFisherText:
	text "The fishing here"
	line "is the best in"
	cont "all of Hoenn!"

	para "Well, that's what"
	line "everyone in"
	cont "Dewford says."
	done

DewfordTownBeachFisherScript:
	jumptextfaceplayer DewfordTownBeachFisherText

DewfordTownBeachFisherText:
	text "Mr. Briney's boat"
	line "comes and goes"
	cont "from that house."

	para "He sails the old"
	line "sea routes."
	done

DewfordTownTwinScript:
	jumptextfaceplayer DewfordTownTwinText

DewfordTownTwinText:
	text "I'm looking for"
	line "pretty shells on"
	cont "the beach!"
	done

DewfordTownHikerScript:
	jumptextfaceplayer DewfordTownHikerText

DewfordTownHikerText:
	text "Granite Cave is"
	line "at the north end"
	cont "of the island."

	para "It gets real dark"
	line "deep inside."
	cont "Watch your step!"
	done

DewfordTownFruitTree1:
	fruittree FRUITTREE_DEWFORD_1

DewfordTownFruitTree2:
	fruittree FRUITTREE_DEWFORD_2

DewfordTown_MapEvents:
	db 0, 0 ; filler

	def_warp_events	
	warp_event  14, 33, DEWFORD_GYM, 1
	warp_event  07, 31, DEWFORD_POKECENTER, 2
	warp_event  05, 13, GRANITE_CAVE_B1F, 1
	warp_event  17, 23, DEWFORD_BRINEY_HOUSE, 2
	warp_event  9, 25, DEWFORD_HALL, 1
	warp_event 23, 31, DEWFORD_MART, 1

	def_coord_events

	def_bg_events	
	bg_event  7, 27, BGEVENT_READ, DewfordTownSign
	bg_event 15, 33, BGEVENT_READ, DewfordGymSign

	def_object_events
	object_event  14, 34, SPRITE_SAILOR, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, DewfordGymGuardScript, EVENT_GOT_PICKAXE
	object_event  10, 09, SPRITE_FISHING_GURU, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, DewfordTownFishingGuruScript, -1
	object_event  05, 14, SPRITE_BUGSY, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, Dewford_Wally, EVENT_FOUND_DEWFORD_WALLY
	object_event 11, 15, SPRITE_FISHER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, DewfordTownPierFisherScript, -1
	object_event 19, 24, SPRITE_FISHER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, DewfordTownBeachFisherScript, -1
	object_event 22, 27, SPRITE_TWIN, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, DewfordTownTwinScript, -1
	object_event  9, 17, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, DewfordTownHikerScript, -1
	object_event 19, 35, SPRITE_FRUIT_TREE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, DewfordTownFruitTree1, -1
	object_event  6, 35, SPRITE_FRUIT_TREE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, DewfordTownFruitTree2, -1
