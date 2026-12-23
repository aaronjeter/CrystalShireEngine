	object_const_def
	const OAKSLAB_OAK
	const OAKSLAB_SCIENTIST1
	const OAKSLAB_SCIENTIST2
	const OAKSLAB_SCIENTIST3
	const OAKSLAB_POKE_BALL1
	const OAKSLAB_POKE_BALL2
	const OAKSLAB_POKE_BALL3

OaksLab_MapScripts:
	def_scene_scripts

	def_callbacks

Oak:
	faceplayer
	opendialog OAK
	farscall FieldGuideLateScript
	farscall OakTravelScript
	iftrue .TravelDone

	checkevent EVENT_START_KANTO
	iftrue .OakKantoScript

	checkevent EVENT_OPENED_MT_SILVER
	iftrue .CheckPokedex
	checkevent EVENT_TALKED_TO_OAK_IN_KANTO
	iftrue .CheckBadges
	writetext OakWelcomeKantoText
	promptbutton	
	setevent EVENT_TALKED_TO_OAK_IN_KANTO
.CheckBadges:
	readvar VAR_BADGES
	ifgreater 15, .OpenMtSilver
	ifequal NUM_JOHTO_BADGES, .Complain
	sjump .AhGood

.TravelDone:
	closedialog
	end

.CheckPokedex:
	writetext OakLabDexCheckText
	waitbutton
	special ProfOaksPCBoot
	writetext OakLabGoodbyeText
	waitbutton
	closedialog
	end

.OpenMtSilver:
	writetext OakOpenMtSilverText
	promptbutton
	setevent EVENT_OPENED_MT_SILVER
	sjump .CheckPokedex

.Complain:
	writetext OakNoKantoBadgesText
	promptbutton
	sjump .CheckPokedex

.AhGood:
	writetext OakYesKantoBadgesText
	promptbutton
	sjump .CheckPokedex

.OakKantoScript:
	checkevent EVENT_GOT_A_POKEMON
	iffalse .OakPickStarter

	checkevent EVENT_FOUND_ROUTE22_GREEN
	iffalse .OakFindGreen

	checkflag ENGINE_POKEDEX
	iffalse .OakGivePokedex

	checkevent EVENT_OPENED_MT_SILVER
	iftrue .CheckPokedexKanto
	
	readvar VAR_BADGES
	ifgreater 15, .OpenMtSilverKanto
	ifequal 0, .ComplainKanto
	sjump .AhGoodKanto

	;failsafe
	writetext OakLabGoodbyeText
	waitbutton
	sjump .done


.OakPickStarter
	writetext OakText_PickAPokemon
	waitbutton
	sjump .done

.OakFindGreen
	writetext OakDirectionsText
	waitbutton
	sjump .done

.OakGivePokedex
	writetext OakGivePokedexText
	promptbutton
	setflag ENGINE_POKEDEX
	farscall FieldGuideNewScript
	sjump .done

.ComplainKanto:
	writetext OakNoKantoBadgesText
	promptbutton
	sjump .CheckPokedexKanto

.AhGoodKanto:
	writetext OakYesKantoBadgesText
	promptbutton
	sjump .CheckPokedexKanto

.OpenMtSilverKanto:
	writetext OakOpenMtSilverText
	promptbutton
	setevent EVENT_OPENED_MT_SILVER

.CheckPokedexKanto:
	writetext OakLabDexCheckText
	waitbutton
	special ProfOaksPCBoot
	writetext OakLabGoodbyeText
	waitbutton
	sjump .done

.done
	closedialog
	end


OakText_PickAPokemon:
	text "Ah, <PLAY_G>!"

	para "I could really"
	line "use your help"
	cont "with something."

	para "I can't find my"
	line "assistant, Green."

	para "Can you take a"
	line "#mon from the"
	cont "table and go"
	cont "find her?"

	para "I expect she's"
	line "over on Route 22"
	cont "West of Viridian"
	cont "City."
	done


OakDirectionsText:
	text "Alright, now head"
	line "North and find"
	cont "Green for me."

	para "I'm pretty sure"
	line "she's up by"
	cont "Viridian City."

	para "It's straight"
	line "North from here."
	done

OakGivePokedexText:
	text "Oak: Welcome"
	line "back <PLAY_G>!"

	para "Thanks for finding"
	line "Green for me."

	para "I've got something"
	line "for you."

	para "This is a #dex."
	line "It'a a type of"
	cont "encyclopedia."

	para "It records data"
	line "on #mon you"
	cont "encounter."

	para "You should take"
	line "it with you when"
	cont "you leave town."

	para "There's a whole"
	line "world out there,"
	cont "<PLAY_G>..."

	para "If I were you,"
	line "I would try to"
	cont "collect the Gym"
	cont "badges of Kanto."

	para "Catch as many"
	line "#mon as you"
	cont "can and fill that"
	cont "#dex!"
	done

OaksAssistant1Script:
	jumptextfaceplayer OaksAssistant1Text

OaksAssistant2Script:
	jumptextfaceplayer OaksAssistant2Text

OaksAssistant3Script:
	jumptextfaceplayer OaksAssistant3Text

OaksLabBookshelf:
	jumpstd DifficultBookshelfScript

OaksLabPoster1:
	jumptext OaksLabPoster1Text

OaksLabPoster2:
	jumptext OaksLabPoster2Text

OaksLabTrashcan:
	jumptext OaksLabTrashcanText

OaksLabPC:
	jumptext OaksLabPCText

OakWelcomeKantoText:
	text "Oak: Ah, <PLAY_G>!"
	line "It's good of you"

	para "to come all this"
	line "way to Kanto."

	para "What do you think"
	line "of the trainers"

	para "out here?"
	line "Pretty tough, huh?"
	done

OakLabDexCheckText:
	text "How is your #-"
	line "dex coming?"

	para "Let's see…"
	done

OakLabGoodbyeText:
	text "If you're in the"
	line "area, I hope you"
	cont "come visit again."
	done

OakOpenMtSilverText:
	text "Oak: Wow! That's"
	line "excellent!"

	para "You collected the"
	line "Badges of Gyms in"
	cont "Kanto. Well done!"

	para "I was right in my"
	line "assessment of you."

	para "Tell you what,"
	line "<PLAY_G>. I'll make"

	para "arrangements so"
	line "that you can go to"
	cont "Mt.Silver."

	para "Mt.Silver is a big"
	line "mountain that is"

	para "home to many wild"
	line "#mon."

	para "It's too dangerous"
	line "for your average"

	para "trainer, so it's"
	line "off limits. But"

	para "we can make an"
	line "exception in your"
	cont "case, <PLAY_G>."

	para "Go up to Indigo"
	line "Plateau. You can"

	para "reach Mt.Silver"
	line "from there."
	done

OakNoKantoBadgesText:
	text "Oak: Hmm? You're"
	line "not collecting"
	cont "Badges?"

	para "I recommend that"
	line "you challenge"
	cont "them."
	done

OakYesKantoBadgesText:
	text "Oak: Ah, you're"
	line "collecting"
	cont "Gym Badges."

	para "I imagine that"
	line "it's hard, but the"

	para "experience is sure"
	line "to help you."

	para "Come see me when"
	line "you get them all."

	para "I'll have a gift"
	line "for you."

	para "Keep trying hard,"
	line "<PLAY_G>!"
	done

OaksAssistant1Text:
	text "The Prof's #mon"
	line "Talk radio program"

	para "isn't aired here"
	line "in Kanto."

	para "It's a shame--I'd"
	line "like to hear it."
	done

OaksAssistant2Text:
	text "Thanks to your"
	line "work on the #-"
	cont "dex, the Prof's"

	para "research is coming"
	line "along great."
	done

OaksAssistant3Text:
	text "Don't tell anyone,"
	line "but Prof.Oak'S"

	para "#mon Talk isn't"
	line "a live broadcast."
	done

OaksLabPoster1Text:
	text "Press Start to"
	line "open the Menu."
	done

OaksLabPoster2Text:
	text "The Save option is"
	line "on the Menu."

	para "Use it in a timely"
	line "manner."
	done

OaksLabTrashcanText:
	text "There's nothing in"
	line "here…"
	done

OaksLabPCText:
	text "There's an e-mail"
	line "message on the PC."

	para "…"

	para "Prof.Oak, how is"
	line "your research"
	cont "coming along?"

	para "I'm still plugging"
	line "away."

	para "Elm in New Bark"
	line "Town 8-)"
	done


OakLeftPokeBallScript:
OakMiddlePokeBallScript:
OakRightPokeBallScript:
	checkevent EVENT_GOT_A_POKEMON
	iftrue LookAtOakPokeBallScript
	scall OaksLabChooseStarterScript
	iffalse .Done
	sjump OakDirectionsScript

.Done:
	end

OaksLabChooseStarterScript:
; The starter pick. wScriptVar = TRUE if the player took one; the dialog is then left open
; for OakDirectionsScript.
	turnobject OAKSLAB_OAK, DOWN
	reanchormap
	farscall StarterPickScript
	iffalse .DidntChoose
	trainerpic OAK
	writetext OakChoseStarterText
	promptbutton
	setval TRUE
	end

.DidntChoose:
	opendialog OAK
	writetext OakDidntChooseStarterText
	waitbutton
	closedialog
	setval FALSE
	end

OakDirectionsScript:
; the dialog is open
	writetext OakDirectionsText
	waitbutton
	verbosegiveitem BIRD_WHISTLE
	waitbutton
	verbosegiveitem POKE_BALL, 5
	closedialog
	setevent EVENT_GOT_A_POKEMON
	setevent EVENT_RIVAL_CHERRYGROVE_CITY
	setmapscene ELMS_LAB, SCENE_ELMSLAB_NOOP
	setmapscene NEW_BARK_TOWN, SCENE_NEWBARKTOWN_NOOP
	end



LookAtOakPokeBallScript:
	opentext
	writetext OakPokeBallText
	waitbutton
	closetext
	end

OakDidntChooseStarterText:
	text "Oak: Think it"
	line "over carefully."

	para "Your partner is"
	line "important."
	done

OakChoseStarterText:
	text "Oak: I think"
	line "that's a great"
	cont "#mon too!"
	done

OakPokeBallText:
	text "It contains a"
	line "#mon caught by"
	cont "Prof.Oak."
	done

OaksLab_WelcomeScript:
	checkevent EVENT_GOT_A_POKEMON
	iftrue .done
	showemote EMOTE_SHOCK, OAKSLAB_OAK, 15
	applymovement PLAYER, OaksLab_StepUpMovement
	opendialog OAK
	writetext OakText_PickAPokemon
	waitbutton
	closedialog
.done
	end

OaksLab_StepUpMovement:
	step UP
	step UP
	step_end

OaksLab_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  4, 11, PALLET_TOWN, 3
	warp_event  5, 11, PALLET_TOWN, 3

	def_coord_events
	coord_event  04,  06, -1, OaksLab_WelcomeScript
	coord_event  05,  06, -1, OaksLab_WelcomeScript

	def_bg_events
	bg_event  6,  1, BGEVENT_READ, OaksLabBookshelf
	bg_event  7,  1, BGEVENT_READ, OaksLabBookshelf
	bg_event  8,  1, BGEVENT_READ, OaksLabBookshelf
	bg_event  9,  1, BGEVENT_READ, OaksLabBookshelf
	bg_event  0,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  1,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  2,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  3,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  6,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  7,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  8,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  9,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  4,  0, BGEVENT_READ, OaksLabPoster1
	bg_event  5,  0, BGEVENT_READ, OaksLabPoster2
	bg_event  9,  3, BGEVENT_READ, OaksLabTrashcan
	bg_event  0,  1, BGEVENT_READ, OaksLabPC

	def_object_events
	object_event  4,  2, SPRITE_OAK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Oak, -1
	object_event  1,  8, SPRITE_SCIENTIST, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 1, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, OaksAssistant1Script, -1
	object_event  8,  9, SPRITE_SCIENTIST, SPRITEMOVEDATA_WALK_UP_DOWN, 0, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, OaksAssistant2Script, -1
	object_event  1,  4, SPRITE_SCIENTIST, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, OaksAssistant3Script, -1
	object_event 06, 03, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, OakLeftPokeBallScript, EVENT_GOT_CYNDAQUIL_FROM_ELM
	object_event 07, 03, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, OakMiddlePokeBallScript, EVENT_GOT_TOTODILE_FROM_ELM
	object_event 08, 03, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, OakRightPokeBallScript, EVENT_GOT_CHIKORITA_FROM_ELM
	