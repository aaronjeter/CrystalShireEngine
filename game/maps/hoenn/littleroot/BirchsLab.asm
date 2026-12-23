	object_const_def
	const BIRCHSLAB_BIRCH
	const BIRCHSLAB_POKE_BALL1
	const BIRCHSLAB_POKE_BALL2
	const BIRCHSLAB_POKE_BALL3

BirchsLab_MapScripts:
	def_scene_scripts

	def_callbacks	

BirchsLab_WelcomeScript:
	checkevent EVENT_GOT_A_POKEMON
	iftrue .done
	showemote EMOTE_SHOCK, BIRCHSLAB_BIRCH, 15
	applymovement PLAYER, BirchsLab_StepUpMovement
	opendialog BIRCH
	writetext BirchText_PickAPokemon
	waitbutton
	closedialog
.done
	end

BirchText_PickAPokemon:
	text "Hey <PLAY_G>!"

	para "I could really"
	line "use your help"
	cont "with something."

	para "I can't find my"
	line "assistant, Wally."

	para "Can you take a"
	line "#mon from the"
	cont "table and go"
	cont "find him?"
	done

BirchsLab_StepUpMovement:
	step UP
	step_end

ProfBirchScript:
	faceplayer
	opendialog BIRCH
	farscall FieldGuideLateScript
	farscall BirchTravelScript
	iftrue .done

	checkevent EVENT_START_HOENN
	iffalse .BirchNotHoenn

	checkevent EVENT_GOT_A_POKEMON
	iffalse .BirchPickStarter

	checkevent EVENT_FOUND_ROUTE103_WALLY
	iffalse .BirchFindWally

	checkflag ENGINE_POKEDEX
	iffalse .BirchGivePokedex

.BirchNotHoenn	
	writetext BirchNormalText
	waitbutton
	sjump .done

.BirchPickStarter
	writetext BirchText_PickAPokemon
	sjump .done

.BirchFindWally
	writetext BirchDirectionsText
	sjump .done

.BirchGivePokedex
	writetext BirchGivePokedexText
	promptbutton
	setflag ENGINE_POKEDEX
	farscall FieldGuideNewScript

.done
	closedialog
	end

BirchNormalText:
	text "Hey <PLAY_G>."

	para "I hope you're"
	line "enjoying Hoenn!"
	done


BirchLeftPokeBallScript:
BirchMiddlePokeBallScript:
BirchRightPokeBallScript:
	checkevent EVENT_GOT_A_POKEMON
	iftrue LookAtBirchPokeBallScript
	scall BirchsLabChooseStarterScript
	iffalse .Done
	sjump BirchDirectionsScript

.Done:
	end

BirchsLabChooseStarterScript:
; The starter pick. wScriptVar = TRUE if the player took one; the dialog is then left open
; for BirchDirectionsScript.
	turnobject BIRCHSLAB_BIRCH, DOWN
	reanchormap
	farscall StarterPickScript
	iffalse .DidntChoose
	trainerpic BIRCH
	writetext BirchChoseStarterText
	promptbutton
	setval TRUE
	end

.DidntChoose:
	opendialog BIRCH
	writetext BirchDidntChooseStarterText
	waitbutton
	closedialog
	setval FALSE
	end

BirchDirectionsScript:
; the dialog is open
	writetext BirchDirectionsText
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



LookAtBirchPokeBallScript:
	opentext
	writetext BirchPokeBallText
	waitbutton
	closetext
	end

BirchDidntChooseStarterText:
	text "Birch: Think it"
	line "over carefully."

	para "Your partner is"
	line "important."
	done

BirchChoseStarterText:
	text "Birch: I think"
	line "that's a great"
	cont "#mon too!"
	done

BirchPokeBallText:
	text "It contains a"
	line "#mon caught by"
	cont "Prof.Birch."
	done

BirchDirectionsText:
	text "Alright, now head"
	line "North and find"
	cont "Wally for me."

	para "I'm pretty sure"
	line "he's up by"
	cont "Oldale Town."

	para "It's straight"
	line "North from here."
	done

BirchGivePokedexText:
	text "Birch: Welcome"
	line "back <PLAY_G>!"

	para "Thanks for finding"
	line "Wally for me."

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
	cont "badges of Hoenn."
	done

BirchsLab_MapEvents:
	db 0, 0 ; filler

	def_warp_events	

	warp_event 04, 07, LITTLEROOT_TOWN, 1
	warp_event 05, 07, LITTLEROOT_TOWN, 1

	def_coord_events
	coord_event  04,  04, -1, BirchsLab_WelcomeScript
	coord_event  05,  04, -1, BirchsLab_WelcomeScript

	def_bg_events	

	def_object_events
	object_event 05, 02, SPRITE_BIRCH, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ProfBirchScript, -1
	object_event 08, 01, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, BirchLeftPokeBallScript, EVENT_GOT_CYNDAQUIL_FROM_ELM
	object_event 09, 01, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, BirchMiddlePokeBallScript, EVENT_GOT_TOTODILE_FROM_ELM
	object_event 10, 01, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, BirchRightPokeBallScript, EVENT_GOT_CHIKORITA_FROM_ELM
	