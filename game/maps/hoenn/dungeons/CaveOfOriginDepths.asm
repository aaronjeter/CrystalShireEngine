	object_const_def
	const CAVEOFORIGINDEPTHS_KYOGRE

CaveOfOriginDepths_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_SPRITES, CaveOfOriginDepthsMonSpritesCallback

CaveOfOriginDepthsMonSpritesCallback:
	setmonsprite SPRITE_MON_1, KYOGRE
	endcallback

KyogreScript:
	cry KYOGRE
	opentext
	callstd RaidReadyScript
	iffalse .not_yet
	closetext
	loadwildmon KYOGRE, 11
	loadboss BOSS_RAID_KYOGRE
	startbattle
	reloadmapafterbattle
	setevent EVENT_GOT_KYOGRE
	disappear CAVEOFORIGINDEPTHS_KYOGRE
	end

.not_yet
	closetext
	end

KyogreShrineScript:
	opentext
	writetext KyogreShrineEmptyText
	waitbutton
	monpaletteservice .Offerings
	ifequal MONPALSERVICE_DONE, .Done
	writetext KyogreShrineNoOfferingText
.Done
	waitbutton
	closetext
	end

.Offerings:
	monpal_item SILVER_LEAF, HP_TYPE_WATER, MONPAL_ALIGN, KyogreShrineAlignedText
	monpal_item GOLD_LEAF, HP_TYPE_WATER, MONPAL_TYPE_COLORS, KyogreShrineTypeBlessingText
	monpal_item MARVEL_SCALE, HP_TYPE_WATER, MONPAL_SHINY, KyogreShrineKyogreBlessingText
	monpal_end

KyogreShrineEmptyText:
	text "The shrine is"
	line "empty..."

	para "You sense that it"
	line "awaits an"
	cont "offering..."
	done

KyogreShrineAlignedText:
	text_ram wStringBuffer1
	text " has"
	line "aligned"
	cont "with Water!"
	done

KyogreShrineTypeBlessingText:
	text_ram wStringBuffer1
	text " has"
	line "received the"
	cont "Tidal Blessing!"
	done

KyogreShrineKyogreBlessingText:
	text_ram wStringBuffer1
	text " has"
	line "received a"
	cont "Blessing from"
	cont "Kyogre!"
	done

KyogreShrineNoOfferingText:
	text "You choose not"
	line "to make an"
	cont "offering."
	done

CaveOfOriginDepths_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 13, 19, CAVE_OF_ORIGIN, 2

	def_coord_events

	def_bg_events
	bg_event 15, 16, BGEVENT_UP, KyogreShrineScript

	def_object_events
	object_event 13,  8, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, KyogreScript, EVENT_GOT_KYOGRE
