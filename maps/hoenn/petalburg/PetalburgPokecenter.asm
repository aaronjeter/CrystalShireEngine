	object_const_def
	const PETALBURGPOKECENTER_NURSE
	const PETALBURGPOKECENTER_CHANSEY
	const PETALBURGPOKECENTER_TEACHER
	const PETALBURGPOKECENTER_PIKACHU
	const PETALBURGPOKECENTER_COOLTRAINER
	const PETALBURGPOKECENTER_SCIENTIST

PetalburgPokecenter_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_SPRITES, PetalburgPokecenterMonSpritesCallback

PetalburgPokecenterMonSpritesCallback:
	setmonsprite SPRITE_MON_1, CHANSEY
	setmonsprite SPRITE_MON_2, PIKACHU
	endcallback

PetalburgPokecenterNurseScript:
	jumpstd PokecenterNurseScript

PetalburgPokecenterChanseyScript:
	cry CHANSEY
	end

PetalburgPokecenterPikachuScript:
	cry PIKACHU
	end

PetalburgPokecenterTeacherScript:
	checkevent EVENT_START_HOENN
	iftrue .FromHoenn
	jumptextfaceplayer PetalburgPokecenterTeacherText

.FromHoenn:
	jumptextfaceplayer PetalburgPokecenterTeacherHoennText

PetalburgPokecenterTeacherHoennText:
	text "Hi <PLAY_G>!"

	para "Littleroot's right"
	line "next door. Say hi"
	cont "to your mom!"
	done

PetalburgPokecenterTeacherText:
	text "Hi <PLAY_G>!"

	para "You're a long"
	line "way from home!"
	done


PetalburgPokecenterCooltrainerScript:
	jumptextfaceplayer PetalburgPokecenterCooltrainerText

PetalburgPokecenterCooltrainerText:
	text "I think I"
	line "pushed my #mon"
	cont "too hard."

	para "The Gym leader"
	line "in this town is"
	cont "really tough!"
	done

PetalburgPokecenterScientistScript:
	getstring STRING_BUFFER_3, .profname
	farsjump PokedexAideScript

.profname
	db "Birch@"

PetalburgPokecenter_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  5,  7, PETALBURG_CITY, 2
	warp_event  6,  7, PETALBURG_CITY, 2

	def_coord_events

	def_bg_events

	def_object_events
	object_event 05, 01, SPRITE_NURSE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, PetalburgPokecenterNurseScript, -1
	object_event  6,  1, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PetalburgPokecenterChanseyScript, -1
	object_event 01, 05, SPRITE_TEACHER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, PetalburgPokecenterTeacherScript, -1
	object_event 08, 06, SPRITE_MON_2, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PetalburgPokecenterPikachuScript, -1
	object_event 09, 03, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, PetalburgPokecenterCooltrainerScript, -1
	
	object_event 12, 05, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, PetalburgPokecenterScientistScript, -1
