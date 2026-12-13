	object_const_def
	const CERULEANCAVE1F_MIRROR_SCALE

CeruleanCave1F_MapScripts:
	def_scene_scripts

	def_callbacks

CeruleanCave1FMirrorScale:
	itemball MIRROR_SCALE

CeruleanCave1F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 15, 19, CERULEAN_CITY, 8
	warp_event 23,  3, CERULEAN_CAVE_B1F, 1

	def_coord_events

	def_bg_events

	def_object_events
	object_event  7,  7, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, CeruleanCave1FMirrorScale, EVENT_CERULEAN_CAVE_1F_MIRROR_SCALE
