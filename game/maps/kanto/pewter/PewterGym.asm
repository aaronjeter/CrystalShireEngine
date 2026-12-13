	object_const_def
	const PEWTERGYM_BROCK
	const PEWTERGYM_YOUNGSTER
	const PEWTERGYM_GYM_GUIDE

PewterGym_MapScripts:
	def_scene_scripts

	def_callbacks

PewterGymBrockScript:
	faceplayer
	opendialog BROCK
	checkflag ENGINE_BOULDERBADGE
	iftrue .FightDone
	getstring STRING_BUFFER_4, PewterGymHomeJohtoString
	checkevent EVENT_START_KANTO
	iffalse .NotFromKanto
	getstring STRING_BUFFER_4, PewterGymHomeKantoString
.NotFromKanto
	checkevent EVENT_START_HOENN
	iffalse .NotFromHoenn
	getstring STRING_BUFFER_4, PewterGymHomeHoennString
.NotFromHoenn
	writetext BrockIntroText
	promptbutton
	closedialog
	scall BrockFight
	opendialog BROCK
	scall BrockGiveBadge
	scall BrockGiveTm
	writetext BrockFightDoneText
	promptbutton
	closedialog
	end

.FightDone:	
	scall BrockGiveTm
	scall BrockRematch
	end

BrockGiveTm:
	checkitem TM_ANCIENTPOWER
	iftrue .Done
	writetext BrockExplainTMText
	promptbutton
	verbosegiveitem TM_ANCIENTPOWER
.Done	
	end

BrockGiveBadge:	
	setevent EVENT_BEAT_BROCK
	setevent EVENT_BEAT_CAMPER_JERRY
	setevent EVENT_BEAT_COUPLE_LIAM_MIA
	writetext ReceivedBoulderBadgeText
	promptbutton
	playsound SFX_GET_BADGE
	waitsfx
	setflag ENGINE_BOULDERBADGE
	scall PewterGymLevelcap
	writetext BrockBoulderBadgeText
	promptbutton
	end

BrockRematch:
	writetext BrockRematchText
	yesorno
	iffalse .FightDoneText
	closedialog
	scall BrockFight
	opendialog BROCK
.FightDoneText:	
	writetext BrockFightDoneText
	promptbutton
.EndRematch:
	closedialog
	end

BrockFight:
	readvar VAR_BADGES
	ifgreater 13, .Hard
	ifgreater 3, .Medium
	sjump .Easy

.Hard
	winlosstext BrockWinLossText, 0
	loadtrainer BROCK, BROCK3
	sjump .Fight

.Medium
	winlosstext BrockWinLossText, 0
	loadtrainer BROCK, BROCK2
	sjump .Fight

.Easy
	winlosstext BrockWinLossText, 0
	loadtrainer BROCK, BROCK1
	sjump .Fight

.Fight	
	startbattle
	reloadmapafterbattle
	end

PewterGymLevelcap:
	jumpstd UpdateWorldLevelsScript
	end

TrainerCamperJerry:
	trainer CAMPER, JERRY, EVENT_BEAT_CAMPER_JERRY, CamperJerrySeenText, CamperJerryBeatenText, 0, .Script

.Script:
	trainerafter CamperJerryAfterBattleText

TrainerCamperLiam:
	trainer COUPLE, LIAMANDMIA, EVENT_BEAT_COUPLE_LIAM_MIA, CoupleLiamMiaSeenText, CoupleLiamMiaBeatenText, 0, .Script

.Script:
	trainerafter CoupleLiamMiaAfterBattleText

TrainerPicnickerAmara:
	trainer COUPLE, LIAMANDMIA, EVENT_BEAT_COUPLE_LIAM_MIA, CoupleLiamMiaSeenText, CoupleLiamMiaBeatenText, 0, .Script

.Script:
	trainerafter CoupleLiamMiaAfterBattleText


PewterGymGuideScript:
	faceplayer
	opentext
	checkevent EVENT_BEAT_BROCK
	iftrue .PewterGymGuideWinScript
	writetext PewterGymGuideText
	waitbutton
	closetext
	end

.PewterGymGuideWinScript:
	writetext PewterGymGuideWinText
	waitbutton
	closetext
	end

PewterGymStatue:
	checkflag ENGINE_BOULDERBADGE
	iftrue .Beaten
	jumpstd GymStatue1Script
.Beaten:
	gettrainername STRING_BUFFER_4, BROCK, BROCK1
	jumpstd GymStatue2Script

PewterGymHomeJohtoString:
	db "Johto@"
PewterGymHomeKantoString:
	db "Pallet Town@"
PewterGymHomeHoennString:
	db "Hoenn@"

BrockIntroText:
	text "Brock: Wow, it's"
	line "not often that we"

	para "get a challenger"
	line "from @"
	text_ram wStringBuffer4
	text "."

	para "I'm Brock, the"
	line "Pewter Gym Leader."

	para "I'm an expert on"
	line "rock-type #mon."

	para "My #mon are im-"
	line "pervious to most"

	para "physical attacks."
	line "You'll have a hard"

	para "time inflicting"
	line "any damage."

	para "Come on!"
	done

BrockWinLossText:
	text "Brock: Your #-"
	line "mon's powerful at-"
	cont "tacks overcame my"
	cont "rock-hard defense…"

	para "You're stronger"
	line "than I expected…"

	para "Go ahead--take"
	line "this Badge."
	done

ReceivedBoulderBadgeText:
	text "<PLAYER> received"
	line "Boulderbadge."
	done

BrockBoulderBadgeText:
	text "Brock: <PLAY_G>,"
	line "thanks. I enjoyed"

	para "battling you, even"
	line "though I am a bit"
	cont "upset."

	para "That Boulderbadge"
	line "will make your"

	para "#mon even more"
	line "powerful."
	done

BrockRematchText:
	text "Rematch?"
	done

BrockRematchWinLossText:
	text "Well Done!"
	done

BrockFightDoneText:
	text "Brock: The world"
	line "is huge. There are"

	para "still many strong"
	line "trainers like you."

	para "Just wait and see."
	line "I'm going to be-"
	cont "come a lot strong-"
	cont "er too."
	done

BrockExplainTMText:
	text "Brock: You should"
	line "take this, as a"
	cont "gift from me."

	para "This TM contains"
	line "Ancient Power,"
	cont "a favorite of "
	cont "mine."
	done

CamperJerrySeenText:
	text "The trainers of"
	line "this Gym use rock-"
	cont "type #mon."

	para "The rock-type has"
	line "high Defense."

	para "Battles could end"
	line "up going a long"

	para "time. Are you"
	line "ready for this?"
	done

CamperJerryBeatenText:
	text "I have to win"
	line "these battles…"
	done

CamperJerryAfterBattleText:
	text "Hey, you! Brock"
	line "is tough. "

	para "He'll punish you"
	line "if you don't take"
	cont "him seriously."
	done


PewterGymGuideText:
	text "Yo! Champ in"
	line "making! You're"

	para "really rocking."
	line "Are you battling"

	para "the Gym Leaders of"
	line "Kanto?"

	para "They're strong and"
	line "dedicated people,"

	para "just like Johto's"
	line "Gym Leaders."
	done

PewterGymGuideWinText:
	text "Yo! Champ in"
	line "making! That Gym"

	para "didn't give you"
	line "much trouble."

	para "The way you took"
	line "charge was really"

	para "inspiring. I mean"
	line "that seriously."
	done

CoupleLiamMiaSeenText:
	text "Liam: Oh, a"
	line "challenger!"

	para "Mia: You won't"
	line "make it to Brock!"
	done

CoupleLiamMiaBeatenText:
	text "Mia: Wow. I"
	line "thought we had it."
	done

CoupleLiamMiaAfterBattleText:
	text "Liam: Brock is way"
	line "better than us."

	para "Mia: Good luck!"
	done

PewterGym_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  4, 13, PEWTER_CITY, 2
	warp_event  5, 13, PEWTER_CITY, 2

	def_coord_events

	def_bg_events
	bg_event  2, 11, BGEVENT_READ, PewterGymStatue
	bg_event  7, 11, BGEVENT_READ, PewterGymStatue

	def_object_events
	object_event  5,  1, SPRITE_BROCK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, PewterGymBrockScript, -1
	object_event  2,  5, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_TRAINER, 3, TrainerCamperJerry, -1
	object_event  8,  7, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 3, TrainerCamperLiam, -1
	object_event  8,  8, SPRITE_LASS, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_GRAY, OBJECTTYPE_TRAINER, 0, TrainerPicnickerAmara, -1	
	object_event  6, 11, SPRITE_GYM_GUIDE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 1, PewterGymGuideScript, -1
