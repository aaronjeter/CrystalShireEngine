	object_const_def
	const TESTROOM_GUY
	const TESTROOM_ITEMS
	const TESTROOM_POKEMON
	const TESTROOM_PARTY
	const TESTROOM_RAID
	const TESTROOM_TRIPLE_BATTLE
	const TESTROOM_FACILITY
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
	setmonsprite SPRITE_MON_1, PICHU
	setmonsprite SPRITE_MON_2, GROWLITHE
	setmonsprite SPRITE_MON_3, DRATINI
	setmonsprite SPRITE_MON_4, MACHOP
	setmonsprite SPRITE_MON_5, BULBASAUR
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

; RECRUIT_BADGES and RECRUIT_EVENT. Hidden: their object is LAST_TALKED, the object the
; player last talked to.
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

MACRO testroom_gift
; gives the species at TESTROOM_NO_STARTER_LEVEL before the player has a starter
; (EVENT_GOT_A_POKEMON), else at a level scaled to the level cap (0)
	checkevent EVENT_GOT_A_POKEMON
	iftrue .scaled\@
	givepoke \1, TESTROOM_NO_STARTER_LEVEL
	sjump .given\@
.scaled\@
	givepoke \1, 0
.given\@
ENDM

Testroom_Pokemon:
; gives groups of legendary Pokemon (testroom_gift), and marks the
; whole Pokedex as seen or caught, or clears it
	faceplayer
	opentext
	writetext TestroomPokemonText
	dialogchoice .Services
	ifequal 1, .Rare
	ifequal 2, .Pokedex
	closetext
	end

.Rare:
	writetext TestroomRareText
	dialogchoice .Groups
	ifequal 1, .Legends
	ifequal 2, .Mythicals
	ifequal 3, .Djinn
	closetext
	end

.Pokedex:
	writetext TestroomPokedexText
	dialogchoice .DexChoices
	ifequal 1, .DexSeen
	ifequal 2, .DexCaught
	ifequal 3, .DexClear
.DexCancel:
	closetext
	end

.DexSeen:
	scall .DexSure
	ifnotequal 1, .DexCancel
	setval 1
	sjump .DexSet

.DexCaught:
	scall .DexSure
	ifnotequal 1, .DexCancel
	setval 2
	sjump .DexSet

.DexClear:
	scall .DexSure
	ifnotequal 1, .DexCancel
	setval 3
.DexSet:
	callasm TestroomSetPokedex
	playsound SFX_SAVE
	writetext TestroomPokedexDoneText
	waitbutton
	closetext
	end

.DexSure:
	writetext TestroomPokedexSureText
	dialogchoice .DexSureChoices
	end

.Legends:
	writetext TestroomLegendsText
	dialogchoice .Regions
	ifequal 1, .Kanto
	ifequal 2, .Johto
	ifequal 3, .Hoenn
	closetext
	end

.Kanto:
	testroom_gift ARTICUNO
	testroom_gift ZAPDOS
	testroom_gift MOLTRES
	testroom_gift MEWTWO
	closetext
	end

.Johto:
	testroom_gift SUICUNE
	testroom_gift RAIKOU
	testroom_gift ENTEI
	testroom_gift HO_OH
	testroom_gift LUGIA
	closetext
	end

.Hoenn:
	testroom_gift LATIAS
	testroom_gift LATIOS
	testroom_gift KYOGRE
	testroom_gift GROUDON
	testroom_gift RAYQUAZA
	closetext
	end

.Mythicals:
	testroom_gift MEW
	testroom_gift CELEBI
	testroom_gift JIRACHI
	closetext
	end

.Djinn:
	testroom_gift MERCURY
	testroom_gift VENUS
	testroom_gift MARS
	testroom_gift JUPITER
	closetext
	end

.Services:
	choices 0, "Rare #mon", "#dex", "Never mind."

.Groups:
	choices 0, "Legends", "Mythicals", "Djinn", "Never mind."

.DexChoices:
	choices 0, "Seen: all", "Caught: all", "Clear it", "Never mind."

.DexSureChoices:
	choices 0, "Yes.", "No."

.Regions:
	choices 0, "Kanto", "Johto", "Hoenn", "Never mind."

TestroomSetPokedex:
; The Pokedex by [wScriptVar]: 1 every species seen, 2 every species seen and caught, 3 none
; seen or caught.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokedexCaught)
	ldh [rSVBK], a
	ld a, [wScriptVar]
	cp 3
	jr z, .clear
	push af
	ld hl, wPokedexSeen
	call .Fill
	pop af
	cp 2
	ld hl, wPokedexCaught
	call z, .Fill
	jr .done

.clear
	xor a
	ld hl, wPokedexSeen
	ld bc, wEndPokedexSeen - wPokedexSeen
	rst ByteFill
	xor a
	ld hl, wPokedexCaught
	ld bc, wEndPokedexCaught - wPokedexCaught
	rst ByteFill
.done
	pop af
	ldh [rSVBK], a
	ret

.Fill:
; set the flags of species 1 to NUM_POKEMON at hl
	ld a, $ff
	ld bc, NUM_POKEMON / 8
	rst ByteFill
if NUM_POKEMON % 8
	ld a, [hl]
	or (1 << (NUM_POKEMON % 8)) - 1
	ld [hl], a
endc
	ret

Testroom_Items:
	faceplayer
	opentext
	writetext TestroomItemsText
	dialogchoice .Items
	ifequal 1, .Candy
	ifequal 2, .Ability
	ifequal 3, .Boons
	closetext
	end

.Candy:
	verbosegiveitem RARE_CANDY, 99
	closetext
	end

.Ability:
	verbosegiveitem MINT, 99
	verbosegiveitem ABILITY_CAPSULE, 99
	verbosegiveitem ABILITY_PATCH, 99
	closetext
	end

.Boons:
	special GiveAllBoons
	writetext TestroomBoonsGotText
	waitbutton
	closetext
	end

.Items:
	choices 0, "Rare Candies", "Mints, abilities", "Every boon", "Never mind."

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

TestroomBoonsGotText:
	text "<PLAYER> got every"
	line "boon!"
	done

TestroomItemsText:
	text "Need supplies?"
	line "Take your pick."
	done

TestroomPokemonText:
	text "I give away rare"
	line "#mon, and I can"
	cont "fill in a #dex."
	done

TestroomRareText:
	text "Which #mon"
	line "would help?"
	done

TestroomPokedexText:
	text "Mark every species"
	line "seen or caught, or"
	cont "clear the #dex?"
	done

TestroomPokedexSureText:
	text "This can't be"
	line "undone. Sure?"
	done

TestroomPokedexDoneText:
	text "Your #dex is"
	line "updated."
	done

TestroomLegendsText:
	text "Legends of which"
	line "region?"
	done

WelcomeToTheTestroomText:
	text "Hi, welcome to"
	line "the Test Room!"

	para "I keep stuff"
	line "here to test"
	cont "the game with."

	para "Beside me: items,"
	line "rare #mon and"
	cont "a random party."

	para "Behind them: a"
	line "raid, a triple"
	cont "battle and a"
	cont "facility run."

	para "The #mon at the"
	line "back might join"
	cont "you."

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
	checkevent EVENT_GOT_A_POKEMON
	iffalse .NoStarter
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

.NoStarter:
; before the player has a starter: at TESTROOM_NO_STARTER_LEVEL
	setval TESTROOM_STARTERS
	scall TestroomGiveRandomLowMon
	setval TESTROOM_KANTO
	scall TestroomGiveRandomLowMon
	setval TESTROOM_JOHTO
	scall TestroomGiveRandomLowMon
	setval TESTROOM_HOENN
	scall TestroomGiveRandomLowMon
	setval TESTROOM_SINGLE_STAGE
	scall TestroomGiveRandomLowMon
	setval TESTROOM_ALT_FORMS
	scall TestroomGiveRandomLowMon
	closetext
	end

TestroomGiveRandomMon:
	special TestroomOfferMons
	givepoke 0, TESTROOM_LEVEL ; the species in wScriptVar
	end

TestroomGiveRandomLowMon:
	special TestroomOfferMons
	givepoke 0, TESTROOM_NO_STARTER_LEVEL ; the species in wScriptVar
	end

Testroom_Triples:
; a triple battle (a TRIPLES party)
	faceplayer
	opentext
	special CountPartyNoEggs
	ifless 3, Testroom_NeedThree
	writetext TestroomTriplesText
	yesorno
	iffalse .done
	closetext
	special HealParty
	winlosstext TestroomTriplesWinText, TestroomTriplesLossText
	loadtrainer LASS, TESTROOM_TRIPLES
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	reloadmap
	special HealParty
	end

.done
	closetext
	end

Testroom_Raid:
; a raid: the first three of the party against one boss
	faceplayer
	opentext
	special CountPartyNoEggs
	ifless 3, Testroom_NeedThree
	writetext TestroomRaidText
	dialogchoice .Kinds
	ifequal 1, .Legendary
	ifequal 2, .Other
	ifequal 3, .Special
.cancel
	loadboss BOSS_NONE
	closetext
	end

.Other:
	writetext TestroomRaidMonText
	special TestroomPickRaidMon
	iffalse .cancel
	writetext TestroomRaidStyleText
	special TestroomPickRaidStyle
	iffalse .Other
	writetext TestroomRaidRankText
	dialogchoice .Ranks
	ifequal NUM_RAID_RANKS + 1, .cancel
	special LoadRaidRank
	sjump .battle

.Legendary:
	dialogchoice .Regions
	ifequal 1, .mewtwo
	ifequal 2, .Johto
	ifequal 3, .Hoenn
	sjump .cancel

.Johto:
	dialogchoice .JohtoBosses
	ifequal 1, .ho_oh
	ifequal 2, .lugia
	sjump .cancel

.Hoenn:
	dialogchoice .HoennBosses
	ifequal 1, .kyogre
	ifequal 2, .groudon
	ifequal 3, .rayquaza
	sjump .cancel

.Special:
	dialogchoice .SpecialBosses
	ifequal 1, .gyarados
	ifequal 2, .snorlax
	ifequal 3, .unown_x
	ifequal 4, .MoreSpecial
	sjump .cancel

.MoreSpecial:
	dialogchoice .MoreSpecialBosses
	ifequal 1, .rattata
	ifequal 2, .delibird
	ifequal 3, .ironbundle
	sjump .cancel

.gyarados
	loadwildmon GYARADOS, 5
	loadboss BOSS_RAID_GYARADOS
	sjump .battle

.snorlax
	loadwildmon SNORLAX, 5
	loadboss BOSS_RAID_SNORLAX
	sjump .battle

.unown_x
	loadwildmon UNOWNX, 5
	loadboss BOSS_RAID_UNOWN_X
	sjump .battle

.rattata
	loadwildmon RATTATA, 5
	loadboss BOSS_RAID_RATTATA
	sjump .battle

.delibird
	loadwildmon DELIBIRD, 5
	loadboss BOSS_RAID_DELIBIRD
	sjump .battle

.ironbundle
	loadwildmon IRONBUNDLE, 5
	loadboss BOSS_RAID_IRONBUNDLE
	sjump .battle

.mewtwo
	loadwildmon MEWTWO, 5
	loadboss BOSS_RAID_MEWTWO
	sjump .battle

.ho_oh
	loadwildmon HO_OH, 5
	loadboss BOSS_RAID_HO_OH
	sjump .battle

.lugia
	loadwildmon LUGIA, 5
	loadboss BOSS_RAID_LUGIA
	sjump .battle

.kyogre
	loadwildmon KYOGRE, 5
	loadboss BOSS_RAID_KYOGRE
	sjump .battle

.groudon
	loadwildmon GROUDON, 5
	loadboss BOSS_RAID_GROUDON
	sjump .battle

.rayquaza
	loadwildmon RAYQUAZA, 5
	loadboss BOSS_RAID_RAYQUAZA

.battle
	closetext
	special HealParty
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	reloadmap
	iftrue .lost
	special HealParty
	end

.lost
	special HealParty
	opentext
	writetext TestroomRaidLostText
	waitbutton
	closetext
	end

.Kinds:
	choices 0, "Legendary", "Other", "Special", "Never mind."

.SpecialBosses:
	choices 0, "Red Gyarados", "Snorlax", "Unown X", "More"

.MoreSpecialBosses:
	choices 0, "Joey's Rattata", "Delibird", "Iron Bundle", "Never mind."

.Ranks:
	choices 0, "Rank 1", "Rank 2", "Rank 3", "Never mind."
	assert NUM_RAID_RANKS == 3

.Regions:
	choices 0, "Mewtwo", "Johto", "Hoenn", "Never mind."

.JohtoBosses:
	choices 0, "Ho-Oh", "Lugia", "Never mind."

.HoennBosses:
	choices 0, "Kyogre", "Groudon", "Rayquaza", "Never mind."

Testroom_NeedThree:
	writetext TestroomNeedThreeText
	waitbutton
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
	text "I battle three"
	line "against three!"
	cont "I'll heal you."
	cont "Ready?"
	done

TestroomRaidText:
	text "Your first three"
	line "#mon against"
	cont "one raid boss!"

	para "I'll heal you"
	line "first."
	cont "Which boss?"
	done

TestroomRaidMonText:
	text "Which #mon?"
	done

TestroomRaidStyleText:
	text_ram wStringBuffer3
	text "!"
	line "Which style?"
	done

TestroomRaidRankText:
	text "How strong?"
	done

TestroomRaidLostText:
	text "Tough one, huh?"
	line "I patched up your"
	cont "#mon."
	done

TestroomNeedThreeText:
	text "You need three"
	line "#mon for this."
	done

TestroomTriplesWinText:
	text "All three down!"
	done

TestroomTriplesLossText:
	text "Three beats three"
	line "this time!"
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

	def_object_events
	object_event 19, 17, SPRITE_CHRIS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_TEAL, OBJECTTYPE_SCRIPT, 0, Testroom_Guy, -1
	object_event 17, 16, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, Testroom_Items, -1
	object_event 15, 16, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, Testroom_Pokemon, -1
	object_event 13, 16, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, PAL_NPC_TEAL, OBJECTTYPE_SCRIPT, 0, TestroomGenerateTeamScript, -1
	object_event 17, 13, SPRITE_BLACK_BELT, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, Testroom_Raid, -1
	object_event 15, 13, SPRITE_LASS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, Testroom_Triples, -1
	object_event 13, 13, SPRITE_RECEPTIONIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, Testroom_Facility, -1
	object_event  2,  9, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitPichu, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_4
	object_event  4,  9, SPRITE_MON_2, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitGrowlithe, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_5
	object_event  6,  9, SPRITE_MON_3, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitDratini, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_6
	object_event  8,  9, SPRITE_MON_4, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitMachop, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_7
	object_event 10,  9, SPRITE_MON_5, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitBulbasaur, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_8
	; the badge and event recruits (Testroom_RecruitEevee, Testroom_RecruitAbra), hidden;
	; test_recruit.py runs their scripts directly
	; object_event 12,  9, SPRITE_MON_6, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitEevee, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	; object_event 14,  9, SPRITE_MON_7, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Testroom_RecruitAbra, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	; the Pokemon shop test (Testroom_MonShop), hidden; test_mon_shop.py runs its script directly
	; object_event 14, 16, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, Testroom_MonShop, -1
	; the dialogue choice test (Testroom_Chat), hidden; test_dialog_choice.py runs its script directly
	; object_event 14, 16, SPRITE_LASS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, Testroom_Chat, -1
	; the pick-one screen test (Testroom_Pick), hidden; test_pick_one.py runs its script directly
	; object_event 14, 16, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, Testroom_Pick, -1
