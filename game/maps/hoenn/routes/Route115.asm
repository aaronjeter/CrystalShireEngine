	object_const_def
	const ROUTE115_FRUIT_TREE1
	const ROUTE115_FRUIT_TREE2
	const ROUTE115_FRUIT_TREE3
	const ROUTE115_FRUIT_TREE4
	const ROUTE115_FLOOR_BLACKBELT
	const ROUTE115_SHADES_GUY
	const ROUTE115_TM_POISON_FANG
	const ROUTE115_KITE

Route115_MapScripts:
	def_scene_scripts

	def_callbacks	
	callback MAPCALLBACK_SPRITES, Route115MonSpritesCallback

Route115MonSpritesCallback:
	setmonsprite SPRITE_MON_1, JUPITER
	endcallback

Route115FruitTree1:
	fruittree FRUITTREE_ROUTE_115_1

Route115FruitTree2:
	fruittree FRUITTREE_ROUTE_115_2

Route115FruitTree3:
	fruittree FRUITTREE_ROUTE_115_3

Route115FruitTree4:
	fruittree FRUITTREE_ROUTE_115_4

Route115BlackBeltItem:
	itemball BLACKBELT_I

Route115PoisonFangItem:
	itemball TM_POISON_FANG


Route115ShadesScript:
	faceplayer
	opentext
	checkevent EVENT_GOT_HOENN_BLACKGLASSES
	iftrue Route115_AfterShades

	writetext Route115GiveShadesText
	waitbutton 
	verbosegiveitem BLACKGLASSES
	iffalse .NoRoom
	setevent EVENT_GOT_HOENN_BLACKGLASSES
.NoRoom:
	waitbutton
	closetext
	end

Route115_AfterShades:
	writetext Route115AlreadyGivenShadesText
	waitbutton
	closetext
	end

Route115GiveShadesText:
	text "Yo, welcome to"
	line "my secret spot!"

	para "Here, have some"
	line "cool shades like"
	cont "mine!"

	para "And maybe keep"
	line "our spot to"
	cont "yourself?"
	done

Route115AlreadyGivenShadesText:
	text "Yo! How's life"
	line "in the shade?" 
	done

Djinn_KiteScript:
	recruit JUPITER, 0, MAGNET, EVENT_GOT_KITE, ROUTE115_KITE, RECRUIT_ASK | RECRUIT_PORTRAIT, 0, Djinn_Kite, Djinn_KiteName, Djinn_KiteOTName

Djinn_KiteAnswers:
	choices 0, "Yes", "No"

Djinn_KiteLeave:
	text "Maybe next time,"
	line "then."
	done

Djinn_KiteName:
	db "Kite@"

Djinn_KiteOTName:
	db "Ivan@" 

Djinn_KiteAsk:
	text "Aloha! Those falls"
	line "were gorgeous!"

	para "I'm really excited"
	line "to see more of"
	cont "this world."

	para "Invite Kite to"
	line "join your party?"
	done

Route115_MapEvents:
	db 0, 0 ; filler

	def_warp_events	
	warp_event  29, 25, METEOR_FALLS, 2

	def_coord_events

	def_bg_events	

	def_object_events
	object_event 08, 06, SPRITE_FRUIT_TREE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Route115FruitTree1, -1
	object_event 18, 06, SPRITE_FRUIT_TREE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Route115FruitTree2, -1
	object_event 30, 50, SPRITE_FRUIT_TREE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Route115FruitTree3, -1
	object_event 31, 50, SPRITE_FRUIT_TREE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Route115FruitTree4, -1
	object_event 07, 18, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route115BlackBeltItem, EVENT_GOT_HOENN_BLACKBELT_I
	object_event 14, 04, SPRITE_PHARMACIST, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, Route115ShadesScript, -1
	object_event 20, 58, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route115PoisonFangItem, EVENT_ROUTE_115_TM_POISON_FANG
	object_event 13, 30, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Djinn_KiteScript, EVENT_GOT_KITE
