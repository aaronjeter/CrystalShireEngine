	object_const_def
	const SAFARIHOUSEEAST_ELI
	const SAFARIHOUSEEAST_RANDAL
	const SAFARIHOUSEEAST_ESPEON
	const SAFARIHOUSEEAST_UMBREON
	const SAFARIHOUSEEAST_NURSE

SafariHouseEast_MapScripts:
	def_scene_scripts

	def_callbacks	
	callback MAPCALLBACK_SPRITES, SafariHouseEastMonSpritesCallback

SafariHouseEastMonSpritesCallback:
	setmonsprite SPRITE_MON_1, ESPEON
	setmonsprite SPRITE_MON_2, UMBREON
	endcallback

SafariEliScript:
	trainer RANGERM, SAFARI_ELI, EVENT_BEAT_SAFARI_ELI, SafariEliSeenText, SafariEliBeatenText, 0, .Script

.Script:
	opentrainerdialog
	writetext SafariEliAfterBattleText
	waitbutton
	closedialog
	end

SafariEliSeenText:
	text "Rockets!"

	para "Everyone get"
	line "back!"
	done

SafariEliBeatenText:
	text "Huh, how about"
	line "that."
	done

SafariEliAfterBattleText:
	text "Sorry about that."

	para "I thought you"
	line "were with the"
	cont "Rockets."
	done


SafariRandalScript:
	trainer RANGERM, SAFARI_RANDAL, EVENT_BEAT_SAFARI_RANDAL, SafariRandalSeenText, SafariRandalBeatenText, 0, .Script

.Script:
	opentrainerdialog
	writetext SafariRandalAfterBattleText
	waitbutton
	closedialog
	end

SafariRandalSeenText:
	text "You won't get"
	line "my #mon!"
	done

SafariRandalBeatenText:
	text "Oh, you're"
	line "just a kid."
	done

SafariRandalAfterBattleText:
	text "My apologies."
	done

SafariEastHouseEspeon:
	cry ESPEON
	end

SafariEastHouseUmbreon:
	cry UMBREON
	end

SafariHouseEastNurseScript:
	faceplayer
	opentext
	writetext SafariHouseEastNurseText
	waitbutton
	closetext
	special FadeOutToBlack
	pause 12
	special HealParty
	special FadeInFromBlack
	end

SafariHouseEastNurseText:
	text "You look"
	line "exhausted."

	para "Let me heal up"
	line "your party."
	done

SafariHouseEast_MapEvents:
	db 0, 0 ; filler

	def_warp_events	
	warp_event  04, 07, SAFARI_ZONE_EAST, 5
	warp_event  05, 07, SAFARI_ZONE_EAST, 5

	def_coord_events

	def_bg_events	

	def_object_events
	object_event  02, 06, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_TRAINER, 3, SafariEliScript, -1
	object_event  07, 04, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_TRAINER, 3, SafariRandalScript, -1
	object_event  00, 04, SPRITE_MON_1, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SafariEastHouseEspeon, -1
	object_event  07, 01, SPRITE_MON_2, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SafariEastHouseUmbreon, -1
	object_event  03, 01, SPRITE_NURSE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, SafariHouseEastNurseScript, -1
