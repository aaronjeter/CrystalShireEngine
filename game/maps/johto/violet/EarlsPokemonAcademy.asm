	object_const_def
	const EARLSPOKEMONACADEMY_EARL
	const EARLSPOKEMONACADEMY_YOUNGSTER1
	const EARLSPOKEMONACADEMY_GAMEBOY_KID1
	const EARLSPOKEMONACADEMY_GAMEBOY_KID2
	const EARLSPOKEMONACADEMY_YOUNGSTER2
	const EARLSPOKEMONACADEMY_POKEDEX
	const EARLSPOKEMONACADEMY_TEACHER
	const EARLSPOKEMONACADEMY_OPPONENT

EarlsPokemonAcademy_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_OBJECTS, EarlsPokemonAcademyOpponentCallback

EarlsPokemonAcademyOpponentCallback:
	variablesprite SPRITE_BATTLE_TOWER_OPPONENT, SPRITE_YOUNGSTER
	endcallback

EarlsPokemonAcademyTeacherScript:
; Johto's introductory challenge facility (FACILITY_INTRO_JOHTO): doubles,
; any 4 Pokémon, 3 trainers in a row
	faceplayer
	opentext
	checkevent EVENT_FACILITY_INTRO_JOHTO
	iftrue .AlreadyCleared
	writetext AcademyTeacherIntroText
	sjump .Ask

.AlreadyCleared:
	writetext AcademyTeacherWelcomeBackText
.Ask:
	yesorno
	iffalse .Declined
	checkevent EVENT_FACILITY_INTRO_JOHTO
	iftrue .PrizeRoomOK
	facility_prize_room 0, EXP_CANDY_M, 3, 0
	iffalse .PackFull
.PrizeRoomOK:
	setval FACILITY_INTRO_JOHTO
	special FacilitySetup
	ifless FACILITY_TEAM_SIZE, .NotEnough
	writetext AcademyTeacherChooseText
	waitbutton
	special FacilityChooseTeam
	iffalse .Declined
	writetext AcademyTeacherGoText
	waitbutton
	closetext
	applymovement PLAYER, AcademyEnterFloorMovement
	facility_battles EARLSPOKEMONACADEMY_OPPONENT, AcademyOpponentBeatenText, AcademyOpponentWonText, AcademyTeacherNextText, .Won, .Lost

.Won:
	applymovement PLAYER, AcademyLeaveFloorMovement
	opentext
	writetext AcademyTeacherWonText
	waitbutton
	checkevent EVENT_FACILITY_INTRO_JOHTO
	iftrue .Done
	setevent EVENT_FACILITY_INTRO_JOHTO
	writetext AcademyTeacherPrizeText
	promptbutton
	setval 1
	special GiveBattlePoints
	writetext AcademyTeacherGotBPText
	playsound SFX_ITEM
	waitsfx
	promptbutton
	verbosegiveitem EXP_CANDY_M, 3
	verbosegiveitem ABILITY_CAPSULE, 3
	writetext AcademyTeacherAfterPrizeText
	waitbutton
	sjump .Done

.Lost:
	applymovement PLAYER, AcademyLeaveFloorMovement
	opentext
	writetext AcademyTeacherLostText
	waitbutton
.Done:
	closetext
	end

.PackFull:
	writetext AcademyTeacherPackFullText
	waitbutton
	closetext
	end

.NotEnough:
	writetext AcademyTeacherNotEnoughText
	waitbutton
.Declined:
	writetext AcademyTeacherDeclinedText
	waitbutton
	closetext
	end

AcademyOpponentScript:
	jumptextfaceplayer AcademyOpponentWaitingText

AcademyOpponentWaitingText:
	text "I'm waiting for a"
	line "challenger!"

	para "Talk to the"
	line "teacher if you"
	cont "want to battle."
	done

AcademyEnterFloorMovement:
	step DOWN
	step RIGHT
	turn_head RIGHT
	step_end

AcademyLeaveFloorMovement:
	step LEFT
	step UP
	turn_head LEFT
	step_end

AcademyTeacherIntroText:
	text "Welcome to the"
	line "practice floor!"

	para "Here you can learn"
	line "how a challenge"
	cont "works."

	para "Enter 4 #mon"
	line "and battle 3 of"
	cont "our students in a"
	cont "row, in double"
	cont "battles."

	para "Every #mon"
	line "fights at the same"
	cont "level."

	para "Will you try it?"
	done

AcademyTeacherWelcomeBackText:
	text "Back for more"
	line "practice? Will you"
	cont "try it again?"
	done

AcademyTeacherChooseText:
	text "Pick your 4"
	line "#mon in the"
	cont "order they should"
	cont "go."

	para "The first two lead"
	line "off together."
	done

AcademyTeacherGoText:
	text "No Pack items in"
	line "battle, and no"
	cont "Exp."

	para "I'll heal your"
	line "team after each"
	cont "win."

	para "Win or lose, they"
	line "go back to how"
	cont "they were."

	para "Step onto the"
	line "floor, please!"
	done

AcademyTeacherNextText:
	text "Healed and ready!"
	line "Next student, up!"
	done

AcademyOpponentBeatenText:
	text "Wow, you're good!"
	done

AcademyOpponentWonText:
	text "I studied hard"
	line "for this!"
	done

AcademyTeacherWonText:
	text "Excellent! You"
	line "beat all three!"
	done

AcademyTeacherPrizeText:
	text "Please take these"
	line "for your first"
	cont "win."
	done

AcademyTeacherGotBPText:
	text "<PLAYER>"
	line "received 1 BP!"
	done

AcademyTeacherAfterPrizeText:
	text "Exp. Candies give"
	line "Exp. Points to a"
	cont "#mon."

	para "Ability Capsules"
	line "change a #mon's"
	cont "ability."

	para "Spend BP at the"
	line "Challenge Halls!"

	para "Now you know how a"
	line "challenge works."

	para "There are more of"
	line "them across Johto!"
	done

AcademyTeacherLostText:
	text "Good effort! Your"
	line "team is back as it"
	cont "was. Try again any"
	cont "time."
	done

AcademyTeacherPackFullText:
	text "Your Pack is too"
	line "full for the"
	cont "prize."

	para "Please make some"
	line "room, then come"
	cont "back!"
	done

AcademyTeacherNotEnoughText:
	text "You'll need at"
	line "least 4 #mon"
	cont "that aren't Eggs."
	done

AcademyTeacherDeclinedText:
	text "Come back when"
	line "you're ready!"
	done

AcademyEarl:
	applymovement EARLSPOKEMONACADEMY_EARL, AcademyEarlSpinMovement
	faceplayer
	opentext
	writetext AcademyEarlIntroText
	yesorno
	iffalse .Part1
	writetext AcademyEarlTeachHowToWinText
	yesorno
	iffalse .Done
.Part1:
	writetext AcademyEarlTeachMoreText
	yesorno
	iffalse .Done
	writetext AcademyEarlTeachHowToRaiseWellText
	waitbutton
	closetext
	end

.Done:
	writetext AcademyEarlNoMoreToTeachText
	waitbutton
	closetext
	end

EarlsPokemonAcademyYoungster1Script:
	jumptextfaceplayer EarlsPokemonAcademyYoungster1Text

EarlsPokemonAcademyGameboyKid1Script:
	faceplayer
	opentext
	writetext EarlsPokemonAcademyGameboyKid1Text
	waitbutton
	closetext
	turnobject EARLSPOKEMONACADEMY_GAMEBOY_KID1, DOWN
	end

EarlsPokemonAcademyGameboyKid2Script:
	faceplayer
	opentext
	writetext EarlsPokemonAcademyGameboyKid2Text
	waitbutton
	closetext
	turnobject EARLSPOKEMONACADEMY_GAMEBOY_KID2, DOWN
	end

EarlsPokemonAcademyYoungster2Script:
	jumptextfaceplayer EarlsPokemonAcademyYoungster2Text

AcademyBlackboard:
	opentext
	writetext AcademyBlackboardText
.Loop:
	loadmenu .BlackboardMenuHeader
	_2dmenu
	closewindow
	ifequal 1, .Poison
	ifequal 2, .Paralysis
	ifequal 3, .Sleep
	ifequal 4, .Burn
	ifequal 5, .Freeze
	closetext
	end

.Poison:
	writetext AcademyPoisonText
	waitbutton
	sjump .Loop

.Paralysis:
	writetext AcademyParalysisText
	waitbutton
	sjump .Loop

.Sleep:
	writetext AcademySleepText
	waitbutton
	sjump .Loop

.Burn:
	writetext AcademyBurnText
	waitbutton
	sjump .Loop

.Freeze:
	writetext AcademyFreezeText
	waitbutton
	sjump .Loop

.BlackboardMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, 11, 8
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR ; flags
	dn 3, 2 ; rows, columns
	db 5 ; spacing
	dba .Text
	dbw BANK(@), NULL

.Text:
	db "Psn@"
	db "Par@"
	db "Slp@"
	db "Brn@"
	db "Frz@"
	db "Quit@"

AcademyNotebook:
	opentext
	writetext AcademyNotebookText
	yesorno
	iffalse .Done
	writetext AcademyNotebookText1
	yesorno
	iffalse .Done
	writetext AcademyNotebookText2
	yesorno
	iffalse .Done
	writetext AcademyNotebookText3
	waitbutton
.Done:
	closetext
	end

AcademyBookshelf:
	jumpstd DifficultBookshelfScript

AcademyEarlSpinMovement:
	turn_head DOWN
	turn_head LEFT
	turn_head UP
	turn_head RIGHT
	turn_head DOWN
	turn_head LEFT
	turn_head UP
	turn_head RIGHT
	turn_head DOWN
	turn_head LEFT
	turn_head UP
	turn_head RIGHT
	turn_head DOWN
	step_end

AcademyEarlIntroText:
	text "Earl, I am!"

	para "Wonderful are"
	line "#mon, yes!"

	para "Teach you I will"
	line "to be a better"
	cont "trainer!"

	para "What you want to"
	line "know? Want to be"
	cont "a winner is you?"
	done

AcademyEarlTeachHowToWinText:
	text "Good! Teach you,"
	line "I will!"

	para "In battle, #mon"
	line "top on list jump"
	cont "out first!"

	para "Change order in"
	line "list, make battle"
	cont "easy, maybe!"

	para "More from me you"
	line "want to hear?"
	done

AcademyEarlTeachMoreText:
	text "So, want to know"
	line "how to raise"
	cont "#mon well?"
	done

AcademyEarlTeachHowToRaiseWellText:
	text "Fine! Teach you,"
	line "I will!"

	para "If #mon come"
	line "out in battle even"

	para "briefly, some Exp."
	line "Points it gets."

	para "At top of list put"
	line "weak #mon."

	para "Switch in battle"
	line "quick!"

	para "This way, weak"
	line "#mon strong"
	cont "become!"
	done

AcademyEarlNoMoreToTeachText:
	text "Oh! Smart student"
	line "you are! Nothing"
	cont "more do I teach!"

	para "Good to #mon"
	line "you must be!"
	done

EarlsPokemonAcademyYoungster1Text:
	text "I'm taking notes"
	line "of the teacher's"
	cont "lecture."

	para "I'd better copy"
	line "the stuff on the"
	cont "blackboard too."
	done

EarlsPokemonAcademyGameboyKid1Text:
	text "I traded my best"
	line "#mon to the"
	cont "guy beside me."
	done

EarlsPokemonAcademyGameboyKid2Text:
	text "Huh? The #mon I"
	line "just got is hold-"
	cont "ing something!"
	done

EarlsPokemonAcademyYoungster2Text:
	text "A #mon holding"
	line "a Berry will heal"
	cont "itself in battle."

	para "Many other items"
	line "can be held by"
	cont "#mon…"

	para "It sure is tough"
	line "taking notes…"
	done

AcademyBlackboardText:
	text "The blackboard"
	line "describes #mon"

	para "status changes in"
	line "battle."
	done

AcademyPoisonText:
	text "If poisoned, a"
	line "#mon steadily"
	cont "loses HP."

	para "Poison lingers"
	line "after the battle,"

	para "and HP is lost as"
	line "you walk."

	para "To cure it, use an"
	line "Antidote."
	done

AcademyParalysisText:
	text "Paralysis reduces"
	line "speed and may"
	cont "prevent movement."

	para "It remains after"
	line "battle, so use"
	cont "a Parlyz Heal."
	done

AcademySleepText:
	text "If asleep, your"
	line "#mon can't make"
	cont "a move."

	para "A sleeping #mon"
	line "doesn't wake up"
	cont "after battle."

	para "Wake it up with"
	line "an Awakening."
	done

AcademyBurnText:
	text "A burn steadily"
	line "consumes HP."

	para "It also reduces"
	line "attack power."

	para "A burn lingers"
	line "after battle."

	para "Use a Burn Heal as"
	line "the cure."
	done

AcademyFreezeText:
	text "Frostbite steadily"
	line "consumes HP."

	para "It also reduces"
	line "special attack"
	cont "power."

	para "Frostbite lingers"
	line "after battle."

	para "Use an Ice Heal as"
	line "the cure."
	done

AcademyNotebookText:
	text "It's this kid's"
	line "notebook…"

	para "Catch #mon"
	line "using # Balls."

	para "Up to six can be"
	line "in your party."

	para "Keep reading?"
	done

AcademyNotebookText1:
	text "Before throwing a"
	line "# Ball, weaken"
	cont "the target first."

	para "A poisoned or"
	line "burned #mon is"
	cont "easier to catch."

	para "Keep reading?"
	done

AcademyNotebookText2:
	text "Some moves may"
	line "cause confusion."

	para "Confusion may make"
	line "a #mon attack"
	cont "itself."

	para "Leaving battle"
	line "clears up any"
	cont "confusion."

	para "Keep reading?"
	done

AcademyNotebookText3:
	text "People who catch"
	line "and use #mon"

	para "in battle are"
	line "#mon trainers."

	para "They are expected"
	line "to visit #mon"

	para "Gyms and defeat"
	line "other trainers."

	para "The next page"
	line "is… Blank!"

	para "Boy: E-he-he…"

	para "I haven't written"
	line "anymore…"
	done

EarlsPokemonAcademy_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  3, 15, VIOLET_CITY, 3
	warp_event  4, 15, VIOLET_CITY, 3

	def_coord_events

	def_bg_events
	bg_event  0,  1, BGEVENT_READ, AcademyBookshelf
	bg_event  1,  1, BGEVENT_READ, AcademyBookshelf
	bg_event  3,  0, BGEVENT_READ, AcademyBlackboard
	bg_event  4,  0, BGEVENT_READ, AcademyBlackboard

	def_object_events
	object_event  4,  2, SPRITE_FISHER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, AcademyEarl, EVENT_EARLS_ACADEMY_EARL
	object_event  2,  5, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, EarlsPokemonAcademyYoungster1Script, -1
	object_event  3, 11, SPRITE_GAMEBOY_KID, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, EarlsPokemonAcademyGameboyKid1Script, -1
	object_event  4, 11, SPRITE_GAMEBOY_KID, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, EarlsPokemonAcademyGameboyKid2Script, -1
	object_event  4,  7, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, EarlsPokemonAcademyYoungster2Script, -1
	object_event  2,  4, SPRITE_POKEDEX, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, AcademyNotebook, -1
	object_event  0, 12, SPRITE_TEACHER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, EarlsPokemonAcademyTeacherScript, -1
	object_event  5, 13, SPRITE_BATTLE_TOWER_OPPONENT, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, AcademyOpponentScript, -1
