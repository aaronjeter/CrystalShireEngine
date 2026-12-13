	object_const_def

BattleResort_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_NEWMAP, BattleResortFlypointCallback
	callback MAPCALLBACK_OBJECTS, BattleResortVisitorsCallback

BattleResortFlypointCallback:
	setflag ENGINE_FLYPOINT_BATTLE_RESORT
	endcallback

MACRO resort_visitor
; resort_visitor HIDE_FLAG, CONDITION_FLAG[, CONDITION_FLAG_2]: hidden unless
; the condition flags are set
	setevent \1
	checkevent \2
	iffalse .no_\@
	if _NARG > 2
		checkevent \3
		iffalse .no_\@
	endc
	clearevent \1
.no_\@
ENDM

BattleResortVisitorsCallback:
; who's visiting depends on the player's progress
	resort_visitor EVENT_BATTLE_RESORT_BLUE, EVENT_BEAT_BLUE
	resort_visitor EVENT_BATTLE_RESORT_DAISY, EVENT_BEAT_BLUE
	resort_visitor EVENT_BATTLE_RESORT_RED, EVENT_RED_IN_MT_SILVER
	resort_visitor EVENT_BATTLE_RESORT_LANCE, EVENT_BEAT_JOHTO_LEAGUE
	resort_visitor EVENT_BATTLE_RESORT_WILL, EVENT_BEAT_JOHTO_LEAGUE
	resort_visitor EVENT_BATTLE_RESORT_SILVER, EVENT_BEAT_RIVAL_SILVER_PASS
	resort_visitor EVENT_BATTLE_RESORT_GREEN, EVENT_BEAT_ELITE_4_GREEN, EVENT_FOUND_SILPH_GREEN
	resort_visitor EVENT_BATTLE_RESORT_WALLY, EVENT_FOUND_VICTORY_ROAD_WALLY
	resort_visitor EVENT_BATTLE_RESORT_MISTY, EVENT_BEAT_MISTY
	resort_visitor EVENT_BATTLE_RESORT_BROCK, EVENT_BEAT_BROCK
	resort_visitor EVENT_BATTLE_RESORT_FALKNER, EVENT_BEAT_FALKNER
	resort_visitor EVENT_BATTLE_RESORT_REPORTER, EVENT_WORLD_CUP_CHAMPION
	setevent EVENT_BATTLE_RESORT_TOWER_FAN
	callasm .GotTower7Prize
	iffalse .done
	clearevent EVENT_BATTLE_RESORT_TOWER_FAN
.done
	endcallback

.GotTower7Prize:
; wScriptVar = TRUE once the first 7-win Battle Tower prize was given
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTowerState)
	ldh [rSVBK], a
	ld a, [wTowerState]
	ld b, a
	pop af
	ldh [rSVBK], a
	xor a
	bit TOWER_PRIZE7_F, b
	jr z, .got
	inc a ; TRUE
.got
	ld [wScriptVar], a
	ret

BattleTowerSign:
	jumptext BattleTowerSignText

BattleTowerSignText:
	text "Battle Tower"

	para "Open to trainers"
	line "who have cleared"
	cont "a region's hardest"
	cont "Challenge Hall."
	done

AshGauntletSign:
	jumptext AshGauntletSignText

AshGauntletSignText:
	text "Ashen Gauntlet"

	para "Burn away your"
	line "weakness."
	done


TreetopTrialSign:
	jumptext TreetopTrialSignText

TreetopTrialSignText:
	text "Treetop Trial"

	para "Learn to Thrive."
	line "Learn to Survive."
	done

BattleResortAceScript:
	jumptextfaceplayer BattleResortAceText

BattleResortAceText:
	text "Hey, are you"
	line "qualified yet?"

	para "Only the top"
	line "sixteen trainers"
	cont "get to fight"
	cont "for the Cup."
	done

BattleResortDaisyScript:
	jumptextfaceplayer BattleResortDaisyText

BattleResortDaisyText:
	text "Oh, hi. Come to"
	line "watch the Cup?"

	para "Ah, to compete!"
	line "My little brother"
	cont "might have some-"
	cont "thing to say."
	done

BattleResortBlueScript:
	jumptextfaceplayer BattleResortBlueText

BattleResortBlueText:
	text "Yo, <PLAY_G>!"
	line "I figured you"
	cont "would be here."

	para "You may have"
	line "won my Badge,"

	para "but I'm gonna"
	line "take you down"
	cont "if we meet in"
	cont "the Cup!"
	done

BattleResortGuideScript:
	jumptextfaceplayer BattleResortGuideText

BattleResortGuideText:
	text "Yo, Champ in the"
	line "making!"

	para "This is the real"
	line "deal, the Big"
	cont "Leagues!"

	para "The World Cup"
	line "Tournament is"
	cont "dead ahead, if"
	cont "you're ready."
	done

BattleResortRedScript:
	jumptextfaceplayer BattleResortRedText

BattleResortRedText:
	text "..."
	done

BattleResortLanceScript:
	jumptextfaceplayer BattleResortLanceText

BattleResortLanceText:
	text "<PLAY_G>! I came"
	line "to watch the"
	cont "World Cup."

	para "Every region"
	line "sends its best"
	cont "trainers here."

	para "Make Johto proud!"
	done

BattleResortWillScript:
	jumptextfaceplayer BattleResortWillText

BattleResortWillText:
	text "Bonjour! I'm here"
	line "to scout the"
	cont "competition."

	para "There is always"
	line "something to learn"
	cont "from the strong."
	done

BattleResortSilverScript:
	jumptextfaceplayer BattleResortSilverText

BattleResortSilverText:
	text "<……> What?"

	para "I'm here to get"
	line "stronger. Same as"
	cont "you, I bet."
	done

BattleResortGreenScript:
	jumptextfaceplayer BattleResortGreenText

BattleResortGreenText:
	text "Hey there! This"
	line "place is full of"
	cont "rich trainers..."

	para "I mean, strong"
	line "ones! Ehehe."
	done

BattleResortWallyScript:
	jumptextfaceplayer BattleResortWallyText

BattleResortWallyText:
	text "<PLAY_G>! I came"
	line "to see how strong"
	cont "everyone is."

	para "Someday I'll"
	line "battle here too!"
	done

BattleResortMistyScript:
	jumptextfaceplayer BattleResortMistyText

BattleResortMistyText:
	text "Ah, the sea"
	line "breeze!"

	para "I came for the"
	line "beach, not the"
	cont "battles."

	para "Well... maybe one"
	line "battle."
	done

BattleResortBrockScript:
	jumptextfaceplayer BattleResortBrockText

BattleResortBrockText:
	text "Trainers come here"
	line "from everywhere."

	para "Rock-solid teams,"
	line "every one of them!"
	done

BattleResortFalknerScript:
	jumptextfaceplayer BattleResortFalknerText

BattleResortFalknerText:
	text "Even the strongest"
	line "bird must test its"
	cont "wings in the wind."

	para "That's why I came."
	done

BattleResortReporterScript:
	jumptextfaceplayer BattleResortReporterText

BattleResortReporterText:
	text "You're the World"
	line "Cup Champion!"

	para "Could I get a"
	line "quote for the"
	cont "paper?"

	para "...On second"
	line "thought, your"
	cont "battles say it"
	cont "all!"
	done

BattleResortTowerFanScript:
	jumptextfaceplayer BattleResortTowerFanText

BattleResortTowerFanText:
	text "You won seven in"
	line "a row at the"
	cont "Battle Tower!"

	para "I've been cheering"
	line "for you!"
	done

FancyRocksSign:
	jumptext FancyRocksSignText

FancyRocksSignText:
	text "Fancy Rocks!"

	para "They'll Rock"
	line "Your World!"
	done

BattleResort_MapEvents:
	db 0, 0 ; filler

	def_warp_events	
	warp_event   19, 37, BATTLE_RESORT_POKECENTER, 2
	warp_event   29, 37, BATTLE_RESORT_MART, 2
	warp_event   44, 28, TREETOP_TRIAL, 1
	warp_event   45, 28, TREETOP_TRIAL, 2
	warp_event   10, 28, ASHEN_GAUNTLET, 1
	warp_event   11, 28, ASHEN_GAUNTLET, 2
	warp_event   24, 13, WORLD_CUP_LOBBY, 1
	warp_event   24, 51, BATTLE_RESORT_HARBOR, 1
	warp_event   25, 51, BATTLE_RESORT_HARBOR, 2
	warp_event   09, 13, FANCY_ROCKS, 2
	warp_event   42, 15, BATTLE_RESORT_TOWER, 1
	warp_event   25, 13, WORLD_CUP_LOBBY, 2
	warp_event   43, 15, BATTLE_RESORT_TOWER, 2


	def_coord_events

	def_bg_events	
	bg_event 15, 29, BGEVENT_READ, AshGauntletSign
	bg_event  41, 29, BGEVENT_READ, TreetopTrialSign
	bg_event 12, 14, BGEVENT_READ, FancyRocksSign
	bg_event 41, 17, BGEVENT_READ, BattleTowerSign

	def_object_events
	object_event 23, 22, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, BattleResortAceScript, -1
	object_event 40, 53, SPRITE_DAISY, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, BattleResortDaisyScript, EVENT_BATTLE_RESORT_DAISY
	object_event 47, 53, SPRITE_BLUE, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, BattleResortBlueScript, EVENT_BATTLE_RESORT_BLUE
	object_event 54,  5, SPRITE_RED, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, BattleResortRedScript, EVENT_BATTLE_RESORT_RED
	object_event 27, 46, SPRITE_GYM_GUIDE, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, BattleResortGuideScript, -1
	object_event 22, 16, SPRITE_LANCE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GRAY, OBJECTTYPE_SCRIPT, 0, BattleResortLanceScript, EVENT_BATTLE_RESORT_LANCE
	object_event 27, 16, SPRITE_WILL, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, BattleResortWillScript, EVENT_BATTLE_RESORT_WILL
	object_event 33, 11, SPRITE_RIVAL, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, BattleResortSilverScript, EVENT_BATTLE_RESORT_SILVER
	object_event  9, 51, SPRITE_GREEN, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_ORANGE, OBJECTTYPE_SCRIPT, 0, BattleResortGreenScript, EVENT_BATTLE_RESORT_GREEN
	object_event 20, 46, SPRITE_BUGSY, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, BattleResortWallyScript, EVENT_BATTLE_RESORT_WALLY
	object_event 12, 46, SPRITE_MISTY, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, BattleResortMistyScript, EVENT_BATTLE_RESORT_MISTY
	object_event  7, 46, SPRITE_BROCK, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, BattleResortBrockScript, EVENT_BATTLE_RESORT_BROCK
	object_event 48, 42, SPRITE_FALKNER, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, BattleResortFalknerScript, EVENT_BATTLE_RESORT_FALKNER
	object_event 16, 14, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, BattleResortReporterScript, EVENT_BATTLE_RESORT_REPORTER
	object_event 39, 17, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, BattleResortTowerFanScript, EVENT_BATTLE_RESORT_TOWER_FAN
