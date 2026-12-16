	object_const_def
	const ROUTE12_FISHER1
	const ROUTE12_FISHER2
	const ROUTE12_FISHER3
	const ROUTE12_FISHER4
	const ROUTE12_POKE_BALL1
	const ROUTE12_POKE_BALL2
	const ROUTE12_CINDER
	const ROUTE12_SWIMMER1
	const ROUTE12_SWIMMER2

Route12_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_SPRITES, Route12MonSpritesCallback

Route12MonSpritesCallback:
	setmonsprite SPRITE_MON_1, MARS
	endcallback

TrainerFisherKyle:
	trainer FISHER, KYLE, EVENT_BEAT_FISHER_KYLE, FisherKyleSeenText, FisherKyleBeatenText, 0, .Script

.Script:
	trainerafter FisherKyleAfterBattleText

TrainerFisherMartin:
	trainer FISHER, MARTIN, EVENT_BEAT_FISHER_MARTIN, FisherMartinSeenText, FisherMartinBeatenText, 0, .Script

.Script:
	trainerafter FisherMartinAfterBattleText

TrainerFisherStephen:
	trainer FISHER, STEPHEN, EVENT_BEAT_FISHER_STEPHEN, FisherStephenSeenText, FisherStephenBeatenText, 0, .Script

.Script:
	trainerafter FisherStephenAfterBattleText

TrainerFisherBarney:
	trainer FISHER, BARNEY, EVENT_BEAT_FISHER_BARNEY, FisherBarneySeenText, FisherBarneyBeatenText, 0, .Script

.Script:
	trainerafter FisherBarneyAfterBattleText

Route12Sign:
	jumptext Route12SignText

FishingSpotSign:
	jumptext FishingSpotSignText

Route12Calcium:
	itemball CALCIUM

Route12Nugget:
	itemball NUGGET

Route12HiddenPowerWeight:
	hiddenitem POWER_WEIGHT, EVENT_ROUTE_12_HIDDEN_ELIXER

FisherMartinSeenText:
	text "Patience is the"
	line "key to both fish-"
	cont "ing and #mon."
	done

FisherMartinBeatenText:
	text "Gwaaah!"
	done

FisherMartinAfterBattleText:
	text "I'm too impatient"
	line "for fishing…"
	done

FisherStephenSeenText:
	text "I feel so content,"
	line "fishing while lis-"
	cont "tening to some"
	cont "tunes on my radio."
	done

FisherStephenBeatenText:
	text "My stupid radio"
	line "distracted me!"
	done

FisherStephenAfterBattleText:
	text "Have you checked"
	line "out Kanto's radio"

	para "programs? We get a"
	line "good variety here."
	done

FisherBarneySeenText:
	text "What's most impor-"
	line "tant in our every-"
	cont "day lives?"
	done

FisherBarneyBeatenText:
	text "The answer is"
	line "coming up next!"
	done

FisherBarneyAfterBattleText:
	text "I think electric-"
	line "ity is the most"

	para "important thing in"
	line "our daily lives."

	para "If it weren't,"
	line "people wouldn't"

	para "have made such a"
	line "fuss when the"

	para "Power Plant went"
	line "out of commission."
	done

FisherKyleSeenText:
	text "Do you remember?"
	done

FisherKyleBeatenText:
	text "You do remember?"
	done

FisherKyleAfterBattleText:
	text "The tug you feel"
	line "on the rod when"

	para "you hook a #-"
	line "mon…"

	para "That's the best"
	line "feeling ever for"
	cont "an angler like me."
	done

Route12SignText:
	text "Route 12"

	para "North to Lavender"
	line "Town"
	done

FishingSpotSignText:
	text "Fishing Spot"
	done

Djinn_CinderScript:
	recruit MARS, 0, LUCKY_EGG, EVENT_GOT_CINDER, ROUTE12_CINDER, RECRUIT_ASK | RECRUIT_PORTRAIT, 0, Djinn_CinderScript, Djinn_CinderScriptName, Djinn_CinderScriptOTName

Djinn_CinderScriptAnswers:
	choices 0, "Yes", "No"

Djinn_CinderScriptLeave:
	text "Maybe next time,"
	line "then."
	done

Djinn_CinderScriptName:
	db "Cinder@"

Djinn_CinderScriptOTName:
	db "Jenna@" 

Djinn_CinderScriptAsk:
	text "You know what this"
	line "place needs?"

	para "The same thing"
	line "every place needs."

	para "To be more on"
	line "fire! Let's burn"
	cont "the world down!"

	para "Invite Cinder to"
	line "join your party?"
	done

TrainerSwimmersKip:
	trainer SWIMMERS, KIPANDNIA, EVENT_BEAT_SWIMMERS_KIP_NIA, SwimmersKipNiaSeenText, SwimmersKipNiaBeatenText, 0, .Script

.Script:
	trainerafter SwimmersKipNiaAfterBattleText

TrainerSwimmersNia:
	trainer SWIMMERS, KIPANDNIA, EVENT_BEAT_SWIMMERS_KIP_NIA, SwimmersKipNiaSeenText, SwimmersKipNiaBeatenText, 0, .Script

.Script:
	trainerafter SwimmersKipNiaAfterBattleText

SwimmersKipNiaSeenText:
	text "Kip: Too many"
	line "fishers here!"

	para "Nia: Let's battle"
	line "instead!"
	done

SwimmersKipNiaBeatenText:
	text "Nia: Glub…"
	done

SwimmersKipNiaAfterBattleText:
	text "Kip: Fishers love"
	line "these waters!"
	done

Route12FruitTree:
	fruittree FRUITTREE_ROUTE_12

Route12_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 11, 33, ROUTE_12_SUPER_ROD_HOUSE, 1

	def_coord_events

	def_bg_events
	bg_event 11, 27, BGEVENT_READ, Route12Sign
	bg_event 13,  9, BGEVENT_READ, FishingSpotSign
	bg_event 14, 13, BGEVENT_ITEM, Route12HiddenPowerWeight

	def_object_events
	object_event  5, 13, SPRITE_FISHER, SPRITEMOVEDATA_SPINRANDOM_FAST, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_TRAINER, 1, TrainerFisherMartin, -1
	object_event 14, 23, SPRITE_FISHER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_TRAINER, 1, TrainerFisherStephen, -1
	object_event 10, 38, SPRITE_FISHER, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_TRAINER, 5, TrainerFisherBarney, -1
	object_event  6,  7, SPRITE_FISHER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_TRAINER, 3, TrainerFisherKyle, -1
	object_event  5, 43, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route12Calcium, EVENT_ROUTE_12_CALCIUM
	object_event  5, 51, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route12Nugget, EVENT_ROUTE_12_NUGGET
	object_event 04, 53, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Djinn_CinderScript, EVENT_GOT_CINDER
	object_event 16, 18, SPRITE_SWIMMER_GUY, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerSwimmersKip, -1
	object_event 16, 19, SPRITE_SWIMMER_GIRL, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerSwimmersNia, -1
	object_event  9, 32, SPRITE_FRUIT_TREE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Route12FruitTree, -1
