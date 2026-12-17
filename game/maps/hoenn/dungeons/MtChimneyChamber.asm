	object_const_def
	const MTCHIMNEYCHAMBER_GROUDON

MtChimneyChamber_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_SPRITES, MtChimneyChamberMonSpritesCallback

MtChimneyChamberMonSpritesCallback:
	setmonsprite SPRITE_MON_1, GROUDON
	endcallback

GroudonScript:
	cry GROUDON
	opentext
	callstd RaidReadyScript
	iffalse .not_yet
	closetext
	loadwildmon GROUDON, 11
	loadboss BOSS_RAID_GROUDON
	startbattle
	reloadmapafterbattle
	setevent EVENT_GOT_GROUDON
	disappear MTCHIMNEYCHAMBER_GROUDON
	end

.not_yet
	closetext
	end

GroudonShrineScript:
	opentext
	writetext GroudonShrineEmptyText
	waitbutton
	monpaletteservice .Offerings
	ifequal MONPALSERVICE_DONE, .Done
	writetext GroudonShrineNoOfferingText
.Done
	waitbutton
	closetext
	end

.Offerings:
	monpal_item SILVER_LEAF, HP_TYPE_GROUND, MONPAL_ALIGN, GroudonShrineAlignedText
	monpal_item GOLD_LEAF, HP_TYPE_GROUND, MONPAL_TYPE_COLORS, GroudonShrineTypeBlessingText
	monpal_item MARVEL_SCALE, HP_TYPE_GROUND, MONPAL_SHINY, GroudonShrineGroudonBlessingText
	monpal_end

GroudonShrineEmptyText:
	text "The shrine is"
	line "empty..."

	para "You sense that it"
	line "awaits an"
	cont "offering..."
	done

GroudonShrineAlignedText:
	text_ram wStringBuffer1
	text " has"
	line "aligned"
	cont "with Ground!"
	done

GroudonShrineTypeBlessingText:
	text_ram wStringBuffer1
	text " has"
	line "received the"
	cont "Earthen Blessing!"
	done

GroudonShrineGroudonBlessingText:
	text_ram wStringBuffer1
	text " has"
	line "received a"
	cont "Blessing from"
	cont "Groudon!"
	done

GroudonShrineNoOfferingText:
	text "You choose not"
	line "to make an"
	cont "offering."
	done

MtChimneyChamber_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  9, 15, MT_CHIMNEY_DEPTHS, 2

	def_coord_events

	def_bg_events
	bg_event 13,  6, BGEVENT_UP, GroudonShrineScript

	def_object_events
	object_event  9,  7, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GroudonScript, EVENT_GOT_GROUDON
