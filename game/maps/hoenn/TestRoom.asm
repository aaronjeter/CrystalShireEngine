	object_const_def
	const TESTROOM_MEW
	const TESTROOM_IRONBUNDLE
	const TESTROOM_ARTICUNO
	const TESTROOM_LUGIA
	const TESTROOM_LATIOS
	const TESTROOM_CANDY
	const TESTROOM_GUY
	const TESTROOM_TEAM
	const TESTROOM_DJINN
	const TESTROOM_SPHEAL
	const TESTROOM_ABILITY_ITEMS
	const TESTROOM_FACILITY
	const TESTROOM_BOONS
	const TESTROOM_RECRUIT_PICHU
	const TESTROOM_RECRUIT_GROWLITHE
	const TESTROOM_RECRUIT_DRATINI
	const TESTROOM_RECRUIT_MACHOP
	const TESTROOM_RECRUIT_BULBASAUR

TestRoom_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_SPRITES, TestroomMonSpritesCallback

TestroomMonSpritesCallback:
	setmonsprite SPRITE_MON_1, SPHEAL
	setmonsprite SPRITE_MON_2, PICHU
	setmonsprite SPRITE_MON_3, GROWLITHE
	setmonsprite SPRITE_MON_4, DRATINI
	setmonsprite SPRITE_MON_5, MACHOP
	setmonsprite SPRITE_MON_6, BULBASAUR
	endcallback

; Recruits (the recruit macro), one per need. Their flags are temporary: they come
; back when the room is entered again.
Testroom_RecruitPichu:
	recruit PICHU, 10, NO_ITEM, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_4, TESTROOM_RECRUIT_PICHU, RECRUIT_ITEM, ORAN_BERRY, TestroomPichu

TestroomPichuHint:
	text "Pichu looks"
	line "hungry…"
	done

TestroomPichuAsk:
	text "Pichu is sniffing"
	line "at your bag."
	done

TestroomPichuAnswers:
	choices 0, "Give Oran Berry", "Leave it"

TestroomPichuLeave:
	text "Pichu looks"
	line "disappointed."
	done

Testroom_RecruitGrowlithe:
	recruit GROWLITHE, 0, NO_ITEM, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_5, TESTROOM_RECRUIT_GROWLITHE, RECRUIT_TYPE, FIRE, TestroomGrowlithe

TestroomGrowlitheHint:
	text "Growlithe growls."
	line "It only trusts"
	cont "fiery #mon."
	done

TestroomGrowlitheAsk:
	text "Growlithe wags at"
	line "your Fire #mon."
	done

TestroomGrowlitheAnswers:
	choices 0, "Invite it", "Leave it"

TestroomGrowlitheLeave:
	text "Growlithe sits"
	line "back down."
	done

Testroom_RecruitDratini:
	recruit DRATINI, 0, NO_ITEM, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_6, TESTROOM_RECRUIT_DRATINI, RECRUIT_LINE, DRATINI, TestroomDratini

TestroomDratiniHint:
	text "Dratini is shy."
	line "It's looking for"
	cont "its own kind."
	done

TestroomDratiniAsk:
	text "Dratini perks up"
	line "at a relative!"
	done

TestroomDratiniAnswers:
	choices 0, "Invite it", "Leave it"

TestroomDratiniLeave:
	text "Dratini curls up"
	line "again."
	done

Testroom_RecruitMachop:
	recruit MACHOP, 0, NO_ITEM, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_7, TESTROOM_RECRUIT_MACHOP, RECRUIT_BATTLE, 0, TestroomMachop

TestroomMachopHint:
	done

TestroomMachopAsk:
	text "Machop wants to"
	line "test its strength!"
	done

TestroomMachopAnswers:
	choices 0, "Battle it", "Not now"

TestroomMachopLeave:
	text "Machop keeps"
	line "training alone."
	done

TestroomMachopWon:
	text "Machop wants to"
	line "come with you!"
	done

Testroom_RecruitBulbasaur:
	recruit BULBASAUR, 5, ORAN_BERRY, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_8, TESTROOM_RECRUIT_BULBASAUR, RECRUIT_ASK | RECRUIT_PORTRAIT, 0, TestroomBulbasaur, TestroomBulbasaurName, TestroomBulbasaurOT

TestroomBulbasaurAsk:
	text "Hi! I'm Bulby."
	line "Can I come along?"
	done

TestroomBulbasaurAnswers:
	choices 0, "Sure!", "Maybe later"

TestroomBulbasaurLeave:
	text "Oh, OK…"
	done

; RECRUIT_BADGES and RECRUIT_EVENT. Hidden (no object slots left in the room): their
; object is LAST_TALKED, the object the player last talked to.
Testroom_RecruitEevee:
	recruit EEVEE, 0, NO_ITEM, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1, LAST_TALKED, RECRUIT_BADGES, 2, TestroomEevee

TestroomEeveeHint:
	text "Eevee is watching"
	line "your badge case."
	done

TestroomEeveeAsk:
	text "Eevee looks at your"
	line "badges, impressed."
	para "Take it along?"
	done

TestroomEeveeAnswers:
	choices 0, "Take it", "Leave it"

TestroomEeveeLeave:
	text "Eevee sits down."
	done

Testroom_RecruitAbra:
	recruit ABRA, 0, NO_ITEM, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2, LAST_TALKED, RECRUIT_EVENT | RECRUIT_PORTRAIT, EVENT_BEAT_FALKNER, TestroomAbra

TestroomAbraHint:
	text "I sense no wings"
	line "of victory yet."
	done

TestroomAbraAsk:
	text "You beat Falkner."
	line "I will follow you."
	done

TestroomAbraAnswers:
	choices 0, "Come along", "Not now"

TestroomAbraLeave:
	text "Then I will wait."
	done

TestroomBulbasaurName:
	db "Bulby@"

TestroomBulbasaurOT:
	db "Felix@"

Testroom_Ironbubdle:
	cry IRONBUNDLE
	opentext
	givepoke IRONBUNDLE, 5
	closetext
	disappear TESTROOM_IRONBUNDLE
	end

Testroom_Djiin:
	cry MEW
	opentext
	writetext TestroomDjinnText
	yesorno
	iffalse .Done
	givepoke MERCURY, 5
	givepoke VENUS, 5
	givepoke MARS, 5
	givepoke JUPITER, 5
	.Done
	closetext	
	end

Testroom_Spheal:
	opentext
	givepoke SPHEAL, 5
	closetext	
	end

Testroom_Myth:
	cry MEW
	opentext
	writetext TestroomMythicalText
	yesorno
	iffalse .Done
	givepoke MEW, 5
	givepoke CELEBI, 5
	givepoke JIRACHI, 5
	.Done
	closetext	
	end

Testroom_Gen1Legends:
	cry ARTICUNO
	opentext
	writetext TestroomGen1LegendsText
	yesorno
	iffalse .Done
	givepoke ARTICUNO, 5
	givepoke ZAPDOS, 5
	givepoke MOLTRES, 5
	givepoke MEWTWO, 5
	.Done
	closetext	
	end

Testroom_Gen2Legends:
	cry LUGIA
	opentext
	writetext TestroomGen2LegendsText
	yesorno
	iffalse .Done
	givepoke SUICUNE, 5
	givepoke RAIKOU, 5
	givepoke ENTEI, 5
	givepoke HO_OH, 5
	givepoke LUGIA, 5
	.Done
	closetext	
	end

Testroom_Gen3Legends:
	cry LUGIA
	opentext
	writetext TestroomGen3LegendsText
	yesorno
	iffalse .Done
	givepoke LATIAS, 5
	givepoke LATIOS, 5
	givepoke KYOGRE, 5
	givepoke GROUDON, 5
	givepoke RAYQUAZA, 5
	.Done
	closetext	
	end

Testroom_Candy:
	cry JIRACHI
	opentext
	writetext TestroomRareCandyText
	yesorno
	iffalse .Done
	verbosegiveitem RARE_CANDY, 99
	disappear TESTROOM_CANDY
	.Done
	closetext	
	end

Testroom_AbilityItems:
	cry JIRACHI
	opentext
	writetext TestroomAbilityItemsText
	yesorno
	iffalse .Done
	verbosegiveitem ABILITY_CAPSULE, 99
	verbosegiveitem ABILITY_PATCH, 99
	disappear TESTROOM_ABILITY_ITEMS
	.Done
	closetext
	end

Testroom_Guy:
	faceplayer
	opentext
	writetext WelcomeToTheTestroomText
	waitbutton
	closetext
	end

Testroom_Pick:
; PICK_RETURN_ID: wScriptVar = the species or item picked (0: cancelled)
	pickone .Mons3
	scall .MonResult
	pickone .Mons6
	scall .MonResult
	pickone .Items3
	scall .ItemResult
	pickone .Items6
	scall .ItemResult
	end

.MonResult:
	iffalse .Cancelled
	getmonname STRING_BUFFER_3, USE_SCRIPT_VAR
	sjump .Result

.ItemResult:
	iffalse .Cancelled
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
.Result:
	opentext
	writetext TestroomPickResultText
	waitbutton
	closetext
	end

.Cancelled:
	opentext
	writetext TestroomPickCancelledText
	waitbutton
	closetext
	end

.Mons3:
	pick_header PICK_MONS, PICK_NO_CANCEL | PICK_RETURN_ID
	pick_mon CHARMANDER, 5
	pick_mon CYNDAQUIL, 5
	pick_mon TORCHIC, 5
	pick_end

.Mons6:
	pick_header PICK_MONS, PICK_RETURN_ID
	pick_mon BULBASAUR, 10
	pick_mon SQUIRTLE, 10
	pick_mon PIKACHU, 15
	pick_mon EEVEE, 20
	pick_mon DRATINI, 25
	pick_mon LARVITAR, 30
	pick_end

.Items3:
	pick_header PICK_ITEMS, PICK_RETURN_ID
	pick_item LEFTOVERS
	pick_item AMULET_COIN
	pick_item RARE_CANDY
	pick_end

.Items6:
	pick_header PICK_ITEMS, PICK_RETURN_ID
	pick_item POTION
	pick_item POKE_BALL
	pick_item FIRE_STONE
	pick_item LUCKY_EGG
	pick_item SHINY_CHARM
	pick_item NUGGET
	pick_end

TestroomPickResultText:
	text "Picked"
	line "@"
	text_ram wStringBuffer3
	text "."
	done

TestroomPickCancelledText:
	text "Cancelled."
	done

Testroom_MonShop:
; Pokemon shops (monshop) for each currency; each visit adds some to spend
	faceplayer
	opentext
	writetext TestroomMonShopText
	dialogchoice .Shops
	ifequal 1, .Money
	ifequal 2, .Coins
	ifequal 3, .BP
	closetext
	end

.Money:
	givemoney YOUR_MONEY, 20000
	monshop .MoneyStock
	sjump .Done

.Coins:
	givecoins 2000
	monshop .CoinStock
	sjump .Done

.BP:
	setval 50
	special GiveBattlePoints
	monshop .BPStock
.Done:
	writetext TestroomMonShopByeText
	waitbutton
	closetext
	end

.Shops:
	choices 0, "Money", "Coins", "BP", "Never mind."

.MoneyStock:
	monshop_header MONSHOP_MONEY
	monshop_mon PIKACHU, 0, 3000
	monshop_mon EEVEE, 15, 8000, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	monshop_mon DRATINI, 0, 12000
	monshop_mon LAPRAS, 25, 25000
	monshop_end

.CoinStock:
	monshop_header MONSHOP_COINS
	monshop_mon ABRA, 0, 180
	monshop_mon CLEFAIRY, 0, 500
	monshop_mon NIDORINA, 0, 1200
	monshop_mon DRATINI, 0, 2800
	monshop_mon SCYTHER, 0, 5500
	monshop_mon PORYGON, 0, 9999
	monshop_end

.BPStock:
	monshop_header MONSHOP_BP
	monshop_mon LARVITAR, 0, 40
	monshop_mon BAGON, 0, 40
	monshop_mon BELDUM, 0, 40, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_3
	monshop_end

TestroomMonShopText:
	text "#mon for sale!"
	line "Which shop?"
	done

TestroomMonShopByeText:
	text "Come again!"
	done

Testroom_Chat:
; dialogue choices and a standing value (STANDING_TESTROOM)
	faceplayer
	opentext
	getstanding STANDING_TESTROOM
	getnum STRING_BUFFER_3
	writetext TestroomChatAskText
	dialogchoice .Answers
	ifequal 1, .Love
	ifequal 2, .Fine
	ifequal 3, .NotGreat
	writetext TestroomChatByeText
	sjump .Done

.Love:
	addstanding STANDING_TESTROOM, 10
	writetext TestroomChatLoveText
	sjump .Friends

.Fine:
	addstanding STANDING_TESTROOM, 1
	writetext TestroomChatFineText
	sjump .Friends

.NotGreat:
	writetext TestroomChatReallyText
	dialogchoice .Really
	ifequal 2, .Fine
	addstanding STANDING_TESTROOM, -10
	writetext TestroomChatSadText
.Friends:
	waitbutton
	checkstanding STANDING_TESTROOM, 30
	iffalse .Done
	writetext TestroomChatFriendsText
.Done:
	waitbutton
	closetext
	end

.Answers:
	choices 0, "Love it!", "It's fine.", "Not great.", "Never mind."

.Really:
	choices CHOICE_NO_CANCEL, "Yes.", "No, it's OK."

TestroomChatAskText:
	text "(Standing: @"
	text_ram wStringBuffer3
	text ")"

	para "How do you like"
	line "the test room?"
	done

TestroomChatLoveText:
	text "Me too!"
	done

TestroomChatFineText:
	text "Fine is good."
	done

TestroomChatReallyText:
	text "Really?"
	done

TestroomChatSadText:
	text "Oh… OK."
	done

TestroomChatByeText:
	text "Take your time."
	done

TestroomChatFriendsText:
	text "We're friends"
	line "now, right?"
	done

Testroom_Boons:
	opentext
	writetext TestroomBoonsText
	yesorno
	iffalse .Done
	special GiveAllBoons
	writetext TestroomBoonsGotText
	waitbutton
.Done
	closetext
	end

TestroomBoonsText:
	text "Take every boon?"
	done

TestroomBoonsGotText:
	text "<PLAYER> got every"
	line "boon!"
	done

TestroomRareCandyText:
	text "Do you want"
	line "the Rare Candy"
	cont "cheat?"
	done

TestroomAbilityItemsText:
	text "Do you want"
	line "the Ability item"
	cont "cheat?"
	done

TestroomMythicalText:
	text "Do you want"
	line "the Mythical"
	cont "#mon cheat?"
	done

TestroomDjinnText:
	text "Do you want"
	line "the Djinn"
	cont "#mon cheat?"
	done

TestroomGen1LegendsText:
	text "Do you want"
	line "the Gen 1 Legends"
	cont "#mon cheat?"
	done

TestroomGen2LegendsText:
	text "Do you want"
	line "the Gen 2 Legends"
	cont "#mon cheat?"
	done

TestroomGen3LegendsText:
	text "Do you want"
	line "the Gen 3 Legends"
	cont "#mon cheat?"
	done


WelcomeToTheTestroomText:
	text "Hi, welcome to"
	line "the Test Room!"

	para "I keep stuff"
	line "here to test"
	cont "the game with."

	para "Using it is"
	line "technically"
	cont "a cheat."

	para "But I won't"
	line "tell on you."

	para "Have fun!"
	done

TestroomGetPokemonText:
	text "Would you like"
	line "a random party?"
	done

TestroomGenerateTeamScript:
	opentext
	writetext TestroomGetPokemonText
	promptbutton
	yesorno
	iffalse .Done
	setval TESTROOM_STARTERS
	scall TestroomGiveRandomMon
	; setval TESTROOM_BABIES
	; scall TestroomGiveRandomMon
	setval TESTROOM_KANTO
	scall TestroomGiveRandomMon
	setval TESTROOM_JOHTO
	scall TestroomGiveRandomMon
	setval TESTROOM_HOENN
	scall TestroomGiveRandomMon
	setval TESTROOM_SINGLE_STAGE
	scall TestroomGiveRandomMon
	setval TESTROOM_ALT_FORMS
	scall TestroomGiveRandomMon
.Done:
	closetext
	end

TestroomGiveRandomMon:
	special TestroomOfferMons
	givepoke 0, TESTROOM_LEVEL ; the species in wScriptVar
	end

Testroom_Triples:
; a triple battle (a TRIPLES party)
	opentext
	writetext TestroomTriplesText
	yesorno
	iffalse .done
	closetext
	winlosstext TestroomTriplesWinText, 0
	loadtrainer LASS, TESTROOM_TRIPLES
	startbattle
	reloadmapafterbattle
	end

.done
	closetext
	end

Testroom_Raid:
; a raid: the first three of the party against one boss
	opentext
	writetext TestroomRaidText
	yesorno
	iffalse .ho_oh
	closetext
	loadwildmon MEWTWO, 5
	loadboss BOSS_RAID_MEWTWO
	startbattle
	reloadmapafterbattle
	end

.ho_oh
	writetext TestroomRaidHoOhText
	yesorno
	iffalse .done
	closetext
	loadwildmon HO_OH, 5
	loadboss BOSS_RAID_HO_OH
	startbattle
	reloadmapafterbattle
	end

.done
	closetext
	end

Testroom_Facility:
; the challenge facility prototype (FACILITY_TEST): 3 Cup battles in a row
	faceplayer
	opentext
	writetext TestroomFacilityIntroText
	yesorno
	iffalse .done
	setval FACILITY_TEST
	special FacilitySetup
	ifless FACILITY_TEAM_SIZE, .not_enough
	special FacilityChooseTeam
	iffalse .done
	writetext TestroomFacilityBeginText
	waitbutton
	closetext
	special FacilityStartRun
.round
	special FacilityLoadTrainer
	winlosstext TestroomFacilityWinText, TestroomFacilityLossText
	startbattle
	reloadmap
	iftrue .lost
	special FacilityNextRound
	iftrue .round
	special FacilityEndRun
	special FacilitySetCleared
	opentext
	writetext TestroomFacilityClearedText
	waitbutton
	closetext
	end

.lost
	special FacilityEndRun
	opentext
	writetext TestroomFacilityLostText
	waitbutton
.done
	closetext
	end

.not_enough
	writetext TestroomFacilityNotEnoughText
	waitbutton
	closetext
	end

TestroomTriplesText:
	text "Three against"
	line "three. Ready?"
	done

TestroomRaidText:
	text "Your first three"
	line "against Mewtwo."
	cont "Ready?"
	done

TestroomRaidHoOhText:
	text "Against Ho-Oh,"
	line "then? It calls"
	cont "for help."
	done

TestroomTriplesWinText:
	text "All three down!"
	done

TestroomFacilityIntroText:
	text "Facility test:"
	line "3 battles at the"
	cont "level cap. Ready?"
	done

TestroomFacilityBeginText:
	text "Let the challenge"
	line "begin!"
	done

TestroomFacilityWinText:
	text "Well fought!"
	done

TestroomFacilityLossText:
	text "That's the end"
	line "of your run!"
	done

TestroomFacilityClearedText:
	text "You won all three"
	line "battles!"
	done

TestroomFacilityLostText:
	text "Your #mon are"
	line "back as they were."
	done

TestroomFacilityNotEnoughText:
	text "You need 4 #mon"
	line "that can enter."
	done

TestRoom_MapEvents:
	db 0, 0 ; filler

	def_warp_events	
	warp_event  19, 18, PLAYERS_HOUSE_2F, 2

	def_coord_events

	def_bg_events	
	bg_event 14, 16, BGEVENT_READ, Testroom_Triples ; (no object slot is left: the empty tile left of the gift balls)

	bg_event 12, 16, BGEVENT_READ, Testroom_Raid

	def_object_events
	object_event 00, 01, SPRITE_MEW, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, Testroom_Myth, -1
	object_event 19, 01, SPRITE_DELIBIRD, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, Testroom_Ironbubdle, -1
	object_event 00, 03, SPRITE_ARTICUNO, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, Testroom_Gen1Legends, -1
	object_event 02, 03, SPRITE_LUGIA, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, Testroom_Gen2Legends, -1
	object_event 04, 03, SPRITE_LATIOS, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, Testroom_Gen3Legends, -1
	object_event 19, 16, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_Candy, -1
	object_event 19, 17, SPRITE_CHRIS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_TEAL, OBJECTTYPE_SCRIPT, 0, Testroom_Guy, -1
	object_event 16, 18, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, PAL_NPC_TEAL, OBJECTTYPE_SCRIPT, 0, TestroomGenerateTeamScript, -1
	object_event 19, 05, SPRITE_VENUS, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, Testroom_Djiin, -1
	object_event 19, 09, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_Spheal, -1
	object_event 17, 16, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_AbilityItems, -1
	object_event 15, 18, SPRITE_RECEPTIONIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, Testroom_Facility, -1
	object_event 18, 16, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, Testroom_Boons, -1
	object_event  2,  9, SPRITE_MON_2, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitPichu, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_4
	object_event  4,  9, SPRITE_MON_3, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitGrowlithe, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_5
	object_event  6,  9, SPRITE_MON_4, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitDratini, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_6
	object_event  8,  9, SPRITE_MON_5, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitMachop, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_7
	object_event 10,  9, SPRITE_MON_6, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitBulbasaur, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_8
	; the badge and event recruits (Testroom_RecruitEevee, Testroom_RecruitAbra), hidden: the room has
	; no object slots left; test_recruit.py runs their scripts directly
	; object_event 12,  9, SPRITE_MON_7, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitEevee, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	; object_event 14,  9, SPRITE_MON_8, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitAbra, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	; the Pokemon shop test (Testroom_MonShop), hidden; test_mon_shop.py runs its script directly
	; object_event 14, 16, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, Testroom_MonShop, -1
	; the dialogue choice test (Testroom_Chat), hidden; test_dialog_choice.py runs its script directly
	; object_event 14, 16, SPRITE_LASS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, Testroom_Chat, -1
	; the pick-one screen test (Testroom_Pick), hidden; test_pick_one.py runs its script directly
	; object_event 14, 16, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, Testroom_Pick, -1
