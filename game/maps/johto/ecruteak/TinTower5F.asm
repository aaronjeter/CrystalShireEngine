	object_const_def
	const TINTOWER5F_POKE_BALL
	const TINTOWER5F_ZEPHYR

TinTower5F_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_SPRITES, TinTower5FMonSpritesCallback

TinTower5FMonSpritesCallback:
	setmonsprite SPRITE_MON_1, JUPITER
	endcallback

TinTower5FRareCandy:
	itemball RARE_CANDY

TinTower5FHiddenFullRestore:
	hiddenitem FULL_RESTORE, EVENT_TIN_TOWER_5F_HIDDEN_FULL_RESTORE

TinTower5FHiddenCarbos:
	hiddenitem CARBOS, EVENT_TIN_TOWER_5F_HIDDEN_CARBOS

Djinn_ZephyrScript:
	recruit JUPITER, 0, SCOPE_LENS, EVENT_GOT_ZEPHYR, TINTOWER5F_ZEPHYR, RECRUIT_ASK | RECRUIT_PORTRAIT, 0, Djinn_Zephyr, Djinn_ZephyrName, Djinn_ZephyrOTName

Djinn_ZephyrAnswers:
	choices 0, "Yes", "No"

Djinn_ZephyrLeave:
	text "Maybe next time,"
	line "then."
	done

Djinn_ZephyrName:
	db "Zephyr@"

Djinn_ZephyrOTName:
	db "Sheba@" 

Djinn_ZephyrAsk:
	text "Aloha! I love"
	line "these old towers!"

	para "Want to go to"
	line "the top?"

	para "Invite Zephyr to"
	line "join your party?"
	done

TinTower5F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 11, 15, TIN_TOWER_6F, 2
	warp_event  2,  4, TIN_TOWER_4F, 1
	warp_event  2, 14, TIN_TOWER_4F, 3
	warp_event 17, 15, TIN_TOWER_4F, 4

	def_coord_events

	def_bg_events
	bg_event 16, 14, BGEVENT_ITEM, TinTower5FHiddenFullRestore
	bg_event  3, 15, BGEVENT_ITEM, TinTower5FHiddenCarbos

	def_object_events
	object_event  9,  9, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, TinTower5FRareCandy, EVENT_TIN_TOWER_5F_RARE_CANDY
	object_event 17, 00, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Djinn_ZephyrScript, EVENT_GOT_ZEPHYR
