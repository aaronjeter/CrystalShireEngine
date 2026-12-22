	object_const_def
	const MOUNTMORTARSUMMIT_CHARIZARD
	const MOUNTMORTARSUMMIT_TYRANITAR
	const MOUNTMORTARSUMMIT_ENTEI

MountMortarSummit_MapScripts:
	def_scene_scripts

	def_callbacks	
	callback MAPCALLBACK_SPRITES, MountMortarSummitMonSpritesCallback
	callback MAPCALLBACK_OBJECTS, MountMortarSummitEnteiCallback

MountMortarSummitMonSpritesCallback:
	setmonsprite SPRITE_MON_3, CHARIZARD
	setmonsprite SPRITE_MON_4, TYRANITAR
	setmonsprite SPRITE_MON_1, ENTEI
	endcallback

MountMortarSummitEnteiCallback:
	checkevent EVENT_RELEASED_THE_BEASTS
	iftrue .Done
	disappear MOUNTMORTARSUMMIT_ENTEI
.Done:
	endcallback

MountMortarSummit_Entei:
	cry ENTEI
	opentext
	writetext MountMortarSummitEnteiText
	closetext
	loadwildmon ENTEI, 15
	loadboss BOSS_ENTEI
	startbattle
	reloadmapafterbattle
	setevent EVENT_GOT_ENTEI
	disappear MOUNTMORTARSUMMIT_ENTEI
	end

MountMortarSummitEnteiText:
	text "Entei roars, and"
	line "the air grows"
	cont "hot!"

	para "It accepts your"
	line "challenge!"
	done

MountMortarSummit_Charizard:
	cry CHARIZARD
	loadwildmon CHARIZARD, 10
	startbattle
	reloadmapafterbattle
	disappear MOUNTMORTARSUMMIT_CHARIZARD
	end

MountMortarSummit_Tyranitar:
	cry TYRANITAR
	loadwildmon TYRANITAR, 13
	startbattle
	reloadmapafterbattle
	disappear MOUNTMORTARSUMMIT_TYRANITAR
	end

MountMortarSummit_MapEvents:
	db 0, 0 ; filler

	def_warp_events	
	warp_event 30,  33, MOUNT_MORTAR_2F_INSIDE, 3

	def_coord_events

	def_bg_events	

	def_object_events
	object_event  3,  4, SPRITE_MON_3, SPRITEMOVEDATA_WILDSPAWN, 2, 2, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MountMortarSummit_Charizard, -1
	object_event 21, 15, SPRITE_MON_4, SPRITEMOVEDATA_WILDSPAWN, 2, 2, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MountMortarSummit_Tyranitar, -1
	object_event 20,  0, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MountMortarSummit_Entei, EVENT_GOT_ENTEI
