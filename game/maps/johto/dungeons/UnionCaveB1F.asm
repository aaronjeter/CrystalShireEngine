	object_const_def
	const UNIONCAVEB1F_POKEFAN_M1
	const UNIONCAVEB1F_POKEFAN_M2
	const UNIONCAVEB1F_SUPER_NERD1
	const UNIONCAVEB1F_SUPER_NERD2
	const UNIONCAVEB1F_POKE_BALL1
	const UNIONCAVEB1F_BOULDER
	const UNIONCAVEB1F_POKE_BALL2
	const UNIONCAVEB1F_FIZZ
	const UNIONCAVEB1F_POKE_BALL3

UnionCaveB1F_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_SPRITES, UnionCaveB1FMonSpritesCallback

UnionCaveB1FMonSpritesCallback:
	setmonsprite SPRITE_MON_1, MERCURY
	endcallback

TrainerPokemaniacAndrew:
	trainer POKEMANIAC, ANDREW, EVENT_BEAT_POKEMANIAC_ANDREW, PokemaniacAndrewSeenText, PokemaniacAndrewBeatenText, 0, .Script

.Script:
	trainerafter PokemaniacAndrewAfterBattleText

TrainerPokemaniacCalvin:
	trainer POKEMANIAC, CALVIN, EVENT_BEAT_POKEMANIAC_CALVIN, PokemaniacCalvinSeenText, PokemaniacCalvinBeatenText, 0, .Script

.Script:
	trainerafter PokemaniacCalvinAfterBattleText

TrainerHikerPhillip:
	trainer HIKERS, PHILANDLEO, EVENT_BEAT_HIKERS_PHIL_LEO, HikersPhilLeoSeenText, HikersPhilLeoBeatenText, 0, .Script

.Script:
	trainerafter HikersPhilLeoAfterBattleText

TrainerHikerLeonard:
	trainer HIKERS, PHILANDLEO, EVENT_BEAT_HIKERS_PHIL_LEO, HikersPhilLeoSeenText, HikersPhilLeoBeatenText, 0, .Script

.Script:
	trainerafter HikersPhilLeoAfterBattleText

UnionCaveB1FTMSwift:
	itemball TM_SWIFT

UnionCaveB1FExpCandyM:
	itemball EXP_CANDY_M

UnionCaveB1FMirrorScale:
	itemball MIRROR_SCALE

UnionCaveB1FBoulder:
	jumpstd StrengthBoulderScript

PokemaniacAndrewSeenText:
	text "Who's there?"

	para "Leave me and my"
	line "#mon alone!"
	done

PokemaniacAndrewBeatenText:
	text "Go…"
	line "Go away!"
	done

PokemaniacAndrewAfterBattleText:
	text "Just me and my"
	line "#mon. I'm de-"
	cont "lirious with joy."
	done

PokemaniacCalvinSeenText:
	text "I came all the way"
	line "here to conduct my"
	cont "#mon research."

	para "Let me demonstrate"
	line "my findings in a"
	cont "real battle!"
	done

PokemaniacCalvinBeatenText:
	text "You demonstrated"
	line "on me!"
	done

PokemaniacCalvinAfterBattleText:
	text "I should compile"
	line "and announce my"
	cont "study findings."

	para "I might even be-"
	line "come famous like"
	cont "Prof.Elm."
	done

Djinn_FizzScript:
	recruit MERCURY, 0, MYSTIC_WATER, EVENT_GOT_FIZZ, UNIONCAVEB1F_FIZZ, RECRUIT_ASK | RECRUIT_PORTRAIT, 0, Djinn_Fizz, Djinn_FizzName, Djinn_FizzOTName

Djinn_FizzAnswers:
	choices 0, "Yes", "No"

Djinn_FizzLeave:
	text "Maybe next time,"
	line "then."
	done

Djinn_FizzName:
	db "Fizz@"

Djinn_FizzOTName:
	db "Mia@" 

Djinn_FizzAsk:
	text "Oh, hi, I'm Fizz."
	line "I think I'm a long"
	cont "way from home."

	para "Invite Fizz to"
	line "join your party?"
	done

HikersPhilLeoSeenText:
	text "Phil: It's dark"
	line "down here, kid."

	para "Leo: But our"
	line "rocks still shine!"
	done

HikersPhilLeoBeatenText:
	text "Leo: We crumbled…"
	done

HikersPhilLeoAfterBattleText:
	text "Phil: Rumor says a"
	line "#mon sings deep"
	cont "in this cave."

	para "Leo: On Fridays,"
	line "or so they say."
	done

UnionCaveB1F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  3,  3, RUINS_OF_ALPH_OUTSIDE, 7
	warp_event  3, 11, RUINS_OF_ALPH_OUTSIDE, 8
	warp_event  7, 19, UNION_CAVE_1F, 1
	warp_event  3, 33, UNION_CAVE_1F, 2
	warp_event 17, 31, UNION_CAVE_B2F, 1

	def_coord_events

	def_bg_events

	def_object_events
	object_event 17,  7, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_TRAINER, 1, TrainerHikerPhillip, -1
	object_event 17,  6, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_TRAINER, 1, TrainerHikerLeonard, -1
	object_event  5, 32, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerPokemaniacAndrew, -1
	object_event 17, 30, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerPokemaniacCalvin, -1
	object_event  2, 16, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, UnionCaveB1FTMSwift, EVENT_UNION_CAVE_B1F_TM_SWIFT
	object_event  7, 10, SPRITE_BOULDER, SPRITEMOVEDATA_STRENGTH_BOULDER, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, UnionCaveB1FBoulder, -1
	object_event 17, 23, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, UnionCaveB1FExpCandyM, EVENT_UNION_CAVE_B1F_X_DEFEND
	object_event 11, 20, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Djinn_FizzScript, EVENT_GOT_FIZZ
	object_event  5, 18, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, UnionCaveB1FMirrorScale, EVENT_UNION_CAVE_B1F_MIRROR_SCALE
