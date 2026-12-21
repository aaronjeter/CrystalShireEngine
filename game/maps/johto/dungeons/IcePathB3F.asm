	object_const_def
	const ICEPATHB3F_POKE_BALL
	const ICEPATHB3F_ROCK
	const ICEPATHB3F_HIKER
	const ICEPATHB3F_DELIBIRD

IcePathB3F_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_SPRITES, IcePathB3FMonSpritesCallback

IcePathB3FMonSpritesCallback:
	setmonsprite SPRITE_MON_1, DELIBIRD
	endcallback

IcePathB3FDelibird:
	faceplayer
	opentext
	writetext IcePathB3FDelibirdText
	cry DELIBIRD
	pause 15
	callstd RaidReadyScript
	iffalse .NotYet
	closetext
	loadwildmon DELIBIRD, 12
	loadboss BOSS_RAID_DELIBIRD
	startbattle
	reloadmapafterbattle
	setevent EVENT_FOUGHT_DELIBIRD
	disappear ICEPATHB3F_DELIBIRD
	opentext
	writetext IcePathB3FPresentsText
	promptbutton
	verbosegiveitem RARE_CANDY
	verbosegiveitem PP_UP
	verbosegiveitem STAR_PIECE
.NotYet
	closetext
	end

IcePathB3FDelibirdText:
	text "Delibird is guard-"
	line "ing a huge pile of"
	cont "presents!"
	prompt

IcePathB3FPresentsText:
	text "Some of the pre-"
	line "sents were left"
	cont "behind!"
	done

IcePathB3FNevermeltice:
	itemball NEVERMELTICE

IcePathB3FRock:
	jumpstd SmashRockScript

IcePathHikerScript:
	faceplayer
	opentext
	writetext IcePathHikerOfferText
	waitbutton
	monpaletteservice .Offerings
	ifequal MONPALSERVICE_DONE, .Done
	ifequal MONPALSERVICE_CANT_PAY, .NoLeaf
	writetext IcePathHikerCancelledText
	sjump .Done
.NoLeaf
	writetext IcePathHikerNoLeafText
.Done
	waitbutton
	closetext
	end

.Offerings:
	monpal_item SILVER_LEAF, HP_TYPE_ICE, MONPAL_ALIGN, IcePathHikerAlignedText
	monpal_item GOLD_LEAF, HP_TYPE_ICE, MONPAL_TYPE_COLORS, IcePathHikerBlessingText
	monpal_end

IcePathHikerOfferText:
	text "Brr! I've hiked"
	line "this cave so long,"
	cont "the cold is part"
	cont "of me now."

	para "I can share it"
	line "with your #mon"
	cont "for a leaf."

	para "A Silver Leaf"
	line "tunes its Hidden"
	cont "Power to Ice."

	para "A Gold Leaf turns"
	line "it frosty too!"
	done

IcePathHikerAlignedText:
	text_ram wStringBuffer1
	text " has"
	line "aligned"
	cont "with Ice!"
	done

IcePathHikerBlessingText:
	text_ram wStringBuffer1
	text " has"
	line "received the"
	cont "Frost Blessing!"
	done

IcePathHikerNoLeafText:
	text "No leaf? Then"
	line "keep warm out"
	cont "there!"
	done

IcePathHikerCancelledText:
	text "Suit yourself."
	line "Stay warm!"
	done

IcePathB3F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  3,  5, ICE_PATH_B2F_MAHOGANY_SIDE, 2
	warp_event 15,  5, ICE_PATH_B2F_BLACKTHORN_SIDE, 2

	def_coord_events

	def_bg_events

	def_object_events
	object_event  5,  7, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, IcePathB3FNevermeltice, EVENT_ICE_PATH_B3F_NEVERMELTICE
	object_event  6,  6, SPRITE_ROCK, SPRITEMOVEDATA_SMASHABLE_ROCK, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, IcePathB3FRock, -1
	object_event 10,  3, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, IcePathHikerScript, -1
	object_event 13,  9, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, IcePathB3FDelibird, EVENT_FOUGHT_DELIBIRD
