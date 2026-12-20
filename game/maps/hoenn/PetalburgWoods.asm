	object_const_def
	const MAPPETALBURGWOODS_LYLE
	const MAPPETALBURGWOODS_JAMES
	const PETALBURGWOODS_IVY
	const PETALBURGWOODS_HEADBUTT_GUY

PetalburgWoods_MapScripts:
	def_scene_scripts

	def_callbacks	
	callback MAPCALLBACK_SPRITES, PetalburgWoodsMonSpritesCallback

PetalburgWoodsMonSpritesCallback:
	setmonsprite SPRITE_MON_1, VENUS
	endcallback

PetalburgWoodsLyleScript:
	trainer BUG_CATCHER, PETALBURGWOODS_LYLE, EVENT_BEAT_PETALBURGWOODS_LYLE, PetalburgWoodsLyleSeenText, PetalburgWoodsLyleBeatenText, 0, .AfterScript

.AfterScript:
	trainerafter PetalburgWoodsLyleBattleText

PetalburgWoodsLyleSeenText:
	text "I caught a whole"
	line "bunch of #mon!"
	done

PetalburgWoodsLyleBeatenText:
	text "It wasn't enough."	
	done

PetalburgWoodsLyleBattleText:
	text "Lots of #mon"
	line "won't cut it."
	done


PetalburgWoodsJamesScript:
	trainer BUG_CATCHER, PETALBURGWOODS_JAMES, EVENT_BEAT_PETALBURGWOODS_JAMES, PetalburgWoodsJamesSeenText, PetalburgWoodsJamesBeatenText, 0, .AfterScript

.AfterScript:
	trainerafter PetalburgWoodsJamesBattleText

PetalburgWoodsJamesSeenText:
	text "I caught a bunch"
	line "of #mon."

	para "Now I'm out"
	line "of balls."
	done

PetalburgWoodsJamesBeatenText:
	text "Oh well."
	done

PetalburgWoodsJamesBattleText:
	text "At least my bug"
	line "#mon make me"
	cont "popular."
	done

PetalburgWoodsHeadbuttGuyScript:
; Hoenn's TM Headbutt (shares EVENT_GOT_TM02_HEADBUTT with Ilex Forest and Viridian City).
	faceplayer
	opentext
	checkevent EVENT_GOT_TM02_HEADBUTT
	iftrue .GotHeadbutt
	writetext PetalburgWoodsHeadbuttIntroText
	promptbutton
	verbosegiveitem TM_HEADBUTT
	iffalse .NoRoom
	setevent EVENT_GOT_TM02_HEADBUTT
.GotHeadbutt:
	writetext PetalburgWoodsHeadbuttOutroText
	waitbutton
.NoRoom:
	closetext
	end

PetalburgWoodsHeadbuttIntroText:
	text "Come on, tree!"
	line "Drop something!"

	para "Oh, hi! I'm using"
	line "Headbutt on the"
	cont "trees."

	para "If you're lucky,"
	line "a #mon falls"
	cont "out. Try it!"
	done

PetalburgWoodsHeadbuttOutroText:
	text "Nothing fell out?"
	line "Hit it again!"

	para "The forest around"
	line "Fortree City is"
	cont "full of #mon."
	done

Djinn_IvyScript:
	recruit VENUS, 0, SOFT_SAND, EVENT_GOT_IVY, PETALBURGWOODS_IVY, RECRUIT_ASK | RECRUIT_PORTRAIT, 0, Djinn_Ivy, Djinn_IvyName, Djinn_IvyOTName

Djinn_IvyAnswers:
	choices 0, "Yes", "No"

Djinn_IvyLeave:
	text "Maybe next time,"
	line "then."
	done

Djinn_IvyName:
	db "Ivy@"

Djinn_IvyOTName:
	db "Felix@" 

Djinn_IvyAsk:
	text "Hey there kid,"
	line "you look like"
	cont "you're going"
	cont "places."

	para "Mind if I tag"
	line "along? I can pull"
	cont "my weight!"

	para "Invite Ivy to"
	line "join your party?"
	done

PetalburgWoods_MapEvents:
	db 0, 0 ; filler

	def_warp_events	
	warp_event 10,  0, ROUTE_104, 1
	warp_event 11,  0, ROUTE_104, 2
	warp_event 16, 39, ROUTE_104, 3
	warp_event 17, 39, ROUTE_104, 4
	warp_event 34, 39, ROUTE_104, 5
	warp_event 35, 39, ROUTE_104, 6

	def_coord_events

	def_bg_events	

	def_object_events
	object_event  09, 24, SPRITE_BUG_CATCHER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 3, PetalburgWoodsLyleScript, -1
	object_event  10, 15, SPRITE_BUG_CATCHER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_TRAINER, 3, PetalburgWoodsJamesScript, -1
	object_event  39, 04, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Djinn_IvyScript, EVENT_GOT_IVY
	object_event  15, 35, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, PetalburgWoodsHeadbuttGuyScript, -1
	