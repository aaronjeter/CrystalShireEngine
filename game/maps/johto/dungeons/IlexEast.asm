	object_const_def	
	const ILEXEAST_MR_MIME
	const ILEXEAST_VENOMOTH
	const ILEXEAST_FORGE
	const ILEXEAST_URSA_FOSSIL

IlexEast_MapScripts:
	def_scene_scripts

	def_callbacks	
	callback MAPCALLBACK_SPRITES, IlexEastMonSpritesCallback

IlexEastMonSpritesCallback:
	setmonsprite SPRITE_MON_1, MR__MIME
	setmonsprite SPRITE_MON_2, VENOMOTH
	setmonsprite SPRITE_MON_3, MARS
	endcallback

IlexEastWaterShrineScript:
	opentext
	checkevent EVENT_GOT_CELEBI_EGG
	iftrue .GotEgg
	checkevent EVENT_DEFEATED_CELEBI_GUARDIAN_MR_MIME
	iftrue .DefeatedMrMime	
	writetext IlexEastMrMimeNotDefeatedText
	waitbutton
	closetext
	end

.GotEgg
	writetext IlexEastWaterShrineEmptyText
	waitbutton

	monpaletteservice .Offerings
	ifequal MONPALSERVICE_DONE, .Done
	writetext IlexShrineNoOfferingText
.Done
	waitbutton
	closetext
	end

.Offerings:
	monpal_item SILVER_LEAF, HP_TYPE_GRASS, MONPAL_ALIGN, IlexShrineAlignedWithGrassText
	monpal_item GOLD_LEAF, HP_TYPE_GRASS, MONPAL_TYPE_COLORS, IlexShrineForestBlessingText
	monpal_item MARVEL_SCALE, HP_TYPE_GRASS, MONPAL_SHINY, IlexShrineCelebiBlessingText
	monpal_end

.DefeatedMrMime
	checkevent EVENT_DEFEATED_CELEBI_GUARDIAN_SUNFLORA
	iftrue .DefeatedSunflora
	writetext IlexEastVenomothNotDefeatedText
	waitbutton
	closetext
	end

.DefeatedSunflora
	checkevent EVENT_DEFEATED_CELEBI_GUARDIAN_HYPNO
	iftrue .DefeatedHypno
	writetext IlexEastVenomothNotDefeatedText
	waitbutton
	closetext

.DefeatedHypno
	checkevent EVENT_DEFEATED_CELEBI_GUARDIAN_VENOMOTH
	iftrue .DefeatedVenomoth
	writetext IlexEastVenomothNotDefeatedText
	waitbutton
	closetext

.DefeatedVenomoth
	writetext IlexEastTakeEggText
	yesorno
	iftrue .TakeEgg
	closetext
	end

.TakeEgg
	readvar VAR_PARTYCOUNT
	ifequal PARTY_LENGTH, .PartyFull
	giveegg CELEBI, EGG_LEVEL
	setevent EVENT_GOT_CELEBI_EGG
	closetext
	end

.PartyFull:
	writetext IlexEastPartyFullText
	waitbutton
	closetext
	end


IlexShrineNoOfferingText:
	text "You choose not"
	line "to make an"
	cont "offering."
	done

IlexShrineAlignedWithGrassText:
	text_ram wStringBuffer1
	text " has"
	line "aligned"
	cont "with Grass!"
	done

IlexShrineForestBlessingText:
	text_ram wStringBuffer1
	text " has"
	line "received the"
	cont "Forest's Blessing!"
	done

IlexShrineCelebiBlessingText:
	text_ram wStringBuffer1
	text " has"
	line "received"
	cont "Celebi's Blessing!"
	done

IlexEastPartyFullText:
	text "Your party is"
	line "full. You leave"
	cont "the egg."
	done

IlexEastWaterShrineEmptyText:
	text "The shrine is"
	line "empty..."

	para "You sense that it"
	line "awaits an"
	cont "offering..."
	done

IlexEastMrMimeNotDefeatedText:
	text "You see an egg"
	line "nestled within."

	para "It's protected"
	line "by a very power-"
	cont "full barrier."
	done

IlexEastVenomothNotDefeatedText:
	text "You see an egg"
	line "nestled within."

	para "It's protected"
	line "by a power-"
	cont "full barrier."
	done

IlexEastTakeEggText:
	text "You see an egg"
	line "nestled within."

	para "Take the egg?"
	done

IlexEastBarrierWeakenedText:
	text "You feel the"
	line "shadows shift."
	done

IlexEast_MrMime:
	cry MR__MIME
	loadvar VAR_BATTLETYPE, BATTLETYPE_TRAP
	loadwildmon MR__MIME, 10
	startbattle
	reloadmapafterbattle
	setevent EVENT_DEFEATED_CELEBI_GUARDIAN_MR_MIME
	disappear ILEXEAST_MR_MIME
	opentext
	writetext IlexEastBarrierWeakenedText
	waitbutton
	closetext
	end

IlexEast_Venomoth:
	cry VENOMOTH
	loadvar VAR_BATTLETYPE, BATTLETYPE_TRAP
	loadwildmon VENOMOTH, 10
	startbattle
	reloadmapafterbattle
	setevent EVENT_DEFEATED_CELEBI_GUARDIAN_VENOMOTH
	disappear ILEXEAST_VENOMOTH
	opentext
	writetext IlexEastBarrierWeakenedText
	waitbutton
	closetext
	end


Djinn_ForgeScript:
	recruit MARS, 0, FIRE_STONE, EVENT_GOT_FORGE, ILEXEAST_FORGE, RECRUIT_ASK | RECRUIT_PORTRAIT, 0, Djinn_Forge, Djinn_ForgeName, Djinn_ForgeOTName

Djinn_ForgeAnswers:
	choices 0, "Yes", "No"

Djinn_ForgeLeave:
	text "Maybe next time,"
	line "then."
	done

Djinn_ForgeName:
	db "Forge@"

Djinn_ForgeOTName:
	db "Jenna@" 

Djinn_ForgeAsk:
	text "I'm so freaking"
	line "lost! I'm gonna"
	cont "burn this stupid"
	cont "forest down!"

	para "Or...maybe you"
	line "could show me the"
	cont "way out?"

	para "Invite Forge to"
	line "join your party?"
	done

IlexEastUrsaFossil:
	itemball URSA_FOSSIL

IlexEast_MapEvents:
	db 0, 0 ; filler

	def_warp_events	
	warp_event  0, 26, ILEX_FOREST, 6
	warp_event  0, 27, ILEX_FOREST, 7

	def_coord_events

	def_bg_events	
	bg_event 20, 24, BGEVENT_UP, IlexEastWaterShrineScript

	def_object_events
	object_event 21,  4, SPRITE_MON_1, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, IlexEast_MrMime, EVENT_DEFEATED_CELEBI_GUARDIAN_MR_MIME
	object_event 38, 10, SPRITE_MON_2, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, IlexEast_Venomoth, EVENT_DEFEATED_CELEBI_GUARDIAN_VENOMOTH
	object_event 30, 30, SPRITE_MON_3, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Djinn_ForgeScript, EVENT_GOT_FORGE
	object_event 26, 21, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, IlexEastUrsaFossil, EVENT_GOT_FOSSIL_URSA_ILEX_EAST
