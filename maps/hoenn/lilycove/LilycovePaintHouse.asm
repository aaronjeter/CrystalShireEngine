	object_const_def
	const LILYCOVEPAINTHOUSE_CLEA

LilycovePaintHouse_MapScripts:
	def_scene_scripts

	def_callbacks	

LilycovePaintHouse_Clea:
	faceplayer
	opentext
	farsjump PaintressScript

LilycovePaintHouse_MapEvents:
	db 0, 0 ; filler

	def_warp_events	
	warp_event  2, 7, LILYCOVE_CITY, 3
	warp_event  3, 7, LILYCOVE_CITY, 3

	def_coord_events

	def_bg_events	

	def_object_events
	object_event  02,  04, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, LilycovePaintHouse_Clea, -1
	