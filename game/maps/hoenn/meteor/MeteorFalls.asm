	object_const_def
	const METEORFALLS_MOON_STONE
	const METEORFALLS_SUN_STONE
	const METEORFALLS_AURORA
	const METEORFALLS_SILVER_LEAF
	const METEORFALLS_GOLD_LEAF

MeteorFalls_MapScripts:
	def_scene_scripts

	def_callbacks	
	callback MAPCALLBACK_SPRITES, MeteorFallsMonSpritesCallback

MeteorFallsMonSpritesCallback:
	setmonsprite SPRITE_MON_4, MARS
	endcallback

MeteorFallsMoonStone:
	itemball MOON_STONE

MeteorFallsSunStone:
	itemball SUN_STONE

MeteorFallsSilverLeaf:
	itemball SILVER_LEAF

MeteorFallsGoldLeaf:
	itemball GOLD_LEAF

Djinn_AuroraScript:
	recruit MARS, 0, BRIGHTPOWDER, EVENT_GOT_AURORA, METEORFALLS_AURORA, RECRUIT_ASK | RECRUIT_PORTRAIT, 0, Djinn_Aurora, Djinn_AuroraName, Djinn_AuroraOTName

Djinn_AuroraAnswers:
	choices 0, "Yes", "No"

Djinn_AuroraLeave:
	text "Maybe next time,"
	line "then."
	done

Djinn_AuroraName:
	db "Aurora@"

Djinn_AuroraOTName:
	db "Jenna@" 

Djinn_AuroraAsk:
	text "Beautiful place,"
	line "isn't this!"

	para "And so much trea-"
	line "sure to find!"

	para "Invite Aurora to"
	line "join your party?"
	done

MeteorFallsWildRock:
	jumpstd SmashRockScript

MeteorFalls_MapEvents:
	db 0, 0 ; filler

	def_warp_events	
	warp_event 29, 25, ROUTE_114, 1
	warp_event 09, 41, ROUTE_115, 1
	warp_event 27, 29, METEOR_TUNNEL_CENTER, 1
	warp_event 13, 05, METEOR_PEAK, 1
	warp_event 05, 03, METEOR_PEAK, 2

	def_coord_events

	def_bg_events	

	def_object_events
	object_event 03, 11, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, MeteorFallsMoonStone, EVENT_METEOR_FALLS_MOON_STONE
	object_event 29, 04, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, MeteorFallsSunStone, EVENT_METEOR_FALLS_SUN_STONE
	object_event 06, 05, SPRITE_MON_4, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Djinn_AuroraScript, EVENT_GOT_AURORA
	object_event 06, 36, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, MeteorFallsSilverLeaf, EVENT_METEOR_FALLS_SILVER_LEAF
	object_event 21, 08, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, MeteorFallsGoldLeaf, EVENT_METEOR_FALLS_GOLD_LEAF
	object_event 11,  6, SPRITE_ROCK, SPRITEMOVEDATA_SMASHABLE_ROCK, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MeteorFallsWildRock, -1
	object_event  3, 18, SPRITE_ROCK, SPRITEMOVEDATA_SMASHABLE_ROCK, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MeteorFallsWildRock, -1
