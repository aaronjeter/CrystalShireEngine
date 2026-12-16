	object_const_def
	const MTMOON_MIGUEL
	const MTMOON_GRUNT1
	const MTMOON_GRUNT2
	const MTMOON_GRUNT3
	const MTMOON_GRUNT4
	const MTMOON_QUARTZ
	const MTMOON_FOSSIL_HELIX
	const MTMOON_FOSSIL_DOME
	const MTMOON_MOONSTONE1
	const MTMOON_MOONSTONE2

MtMoonB2F_MapScripts:
	def_scene_scripts

	def_callbacks	
	callback MAPCALLBACK_SPRITES, MtMoonB2FMonSpritesCallback

MtMoonB2FMonSpritesCallback:
	setmonsprite SPRITE_MON_2, VENUS
	endcallback

TrainerMoonMiguel:
	trainer SUPER_NERD, MOON_MIGUEL, EVENT_BEAT_MOON_MIGUEL, TrainerMoonMiguelSeenText, TrainerMoonMiguelBeatenText, 0, .Script

.Script:
	scall MtMoonLevelcap ; runs right after the battle too
	trainerafter TrainerMoonMiguelAfterBattleText

TrainerMoonMiguelSeenText:
	text "Hey, all these"
	line "Fossils are MINE!"
	done

TrainerMoonMiguelBeatenText:
	text "Ugh, what a waste!"
	done

TrainerMoonMiguelAfterBattleText:
	text "I found some"
	line "Fossils here"
	cont "a while back."

	para "So I hired some"
	line "Rockets to secure"
	cont "the site..."

	para "What a waste of"
	line "cash..."
	done

MtMoonLevelcap:
	jumpstd UpdateWorldLevelsScript
	end


TrainerMoonGrunt1:
	trainer GRUNTM, MOON_GRUNT1, EVENT_BEAT_MOON_GRUNT1, TrainerMoonGrunt1SeenText, TrainerMoonGrunt1BeatenText, 0, .Script

.Script:
	trainerafter TrainerMoonGrunt1AfterBattleText

TrainerMoonGrunt1SeenText:
	text "What's a little"
	line "kid doing here?"
	done

TrainerMoonGrunt1BeatenText:
	text "Dang you!"
	done

TrainerMoonGrunt1AfterBattleText:
	text "That nerd thinks"
	line "he hired us. Ha!"

	para "Petra wants these"
	line "Fossils for her-"
	cont "self."
	done


TrainerMoonGrunt2:
	trainer GRUNTM, MOON_GRUNT2, EVENT_BEAT_MOON_GRUNT2, TrainerMoonGrunt2SeenText, TrainerMoonGrunt2BeatenText, 0, .Script

.Script:
	trainerafter TrainerMoonGrunt2AfterBattleText

TrainerMoonGrunt2SeenText:
	text "Give me all"
	line "your cash!"
	done

TrainerMoonGrunt2BeatenText:
	text "You brat!"
	done

TrainerMoonGrunt2AfterBattleText:
	text "Petra said to grab"
	line "every Fossil in"
	cont "this cave."

	para "You'd better hand"
	line "yours over!"
	done


TrainerMoonGrunt3:
	trainer GRUNTS, GRUNTS_MTMOON, EVENT_BEAT_GRUNTS_MT_MOON, GruntsMtMoonSeenText, GruntsMtMoonBeatenText, 0, .Script

.Script:
	trainerafter GruntsMtMoonAfterBattleText


TrainerMoonGrunt4:
	trainer GRUNTS, GRUNTS_MTMOON, EVENT_BEAT_GRUNTS_MT_MOON, GruntsMtMoonSeenText, GruntsMtMoonBeatenText, 0, .Script

.Script:
	trainerafter GruntsMtMoonAfterBattleText


Djinn_QuartzScript:
	recruit VENUS, 0, SOFT_SAND, EVENT_GOT_QUARTZ, MTMOON_QUARTZ, RECRUIT_ASK | RECRUIT_PORTRAIT, 0, Djinn_Quartz, Djinn_QuartzName, Djinn_QuartzOTName

Djinn_QuartzAnswers:
	choices 0, "Yes", "No"

Djinn_QuartzLeave:
	text "Maybe next time,"
	line "then."
	done

Djinn_QuartzName:
	db "Quartz@"

Djinn_QuartzOTName:
	db "Isaac@" 

Djinn_QuartzAsk:
	text "Ugh, I just want a"
	line "Moon Stone..."

	para "How many of these"
	line "things do I need"
	cont "to smash for one?"

	para "Invite Quartz to"
	line "join your party?"
	done

MtMoonHelixFossil:
	itemball HELIX_FOSSIL

MtMoonDomeFossil:
	itemball DOME_FOSSIL

MtMoonMoonstone1:
	itemball MOON_STONE

MtMoonB2FHiddenMetronome:
	hiddenitem METRONOME_ITEM, EVENT_MOUNT_MOON_MOONSTONE2


GruntsMtMoonSeenText:
	text "Out of our way!"
	done

GruntsMtMoonBeatenText:
	text "Dang it!"
	done

GruntsMtMoonAfterBattleText:
	text "We're looking for"
	line "Fossils here."

	para "Hand over any"
	line "you find!"
	done

MtMoonB2FWildRock:
	jumpstd SmashRockScript

MtMoonB2F_MapEvents:
	db 0, 0 ; filler

	def_warp_events	
	warp_event  25, 15, MT_MOON_B1F, 2
	warp_event  23, 27, MT_MOON_B1F, 4
	warp_event  06, 11, MT_MOON_B1F, 5

	def_coord_events

	def_bg_events	
	bg_event 32, 13, BGEVENT_ITEM, MtMoonB2FHiddenMetronome


	def_object_events
	object_event  15, 10, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_TRAINER, 5, TrainerMoonMiguel, -1
	object_event  31, 12, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 5, TrainerMoonGrunt1, -1
	object_event  27, 27, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 4, TrainerMoonGrunt2, -1
	object_event 16, 17, SPRITE_ROCKET_GIRL, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 5, TrainerMoonGrunt3, -1
	object_event 16, 18, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 5, TrainerMoonGrunt4, -1
	object_event  28, 08, SPRITE_MON_2, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Djinn_QuartzScript, EVENT_GOT_QUARTZ
	object_event  33, 10, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, MtMoonDomeFossil, EVENT_GOT_FOSSIL_DOME_MTMOON
	object_event  20, 08, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, MtMoonHelixFossil, EVENT_GOT_FOSSIL_HELIX_MTMOON
	object_event  21, 20, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, MtMoonMoonstone1, EVENT_MOUNT_MOON_MOONSTONE1
	object_event  5,  8, SPRITE_ROCK, SPRITEMOVEDATA_SMASHABLE_ROCK, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MtMoonB2FWildRock, -1
	object_event 18,  6, SPRITE_ROCK, SPRITEMOVEDATA_SMASHABLE_ROCK, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MtMoonB2FWildRock, -1
