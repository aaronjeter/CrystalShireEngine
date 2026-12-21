	object_const_def
	const MOSSDEEPSPACECENTER_DIRECTOR
	const MOSSDEEPSPACECENTER_TELESCOPE
	const MOSSDEEPSPACECENTER_COUNTDOWN

MossdeepSpaceCenter_MapScripts:
	def_scene_scripts

	def_callbacks

MossdeepSpaceCenterDirectorScript:
	faceplayer
	opentext
	checkevent EVENT_GOT_IRON_BUNDLE
	iftrue .AlreadyGave
	checkevent EVENT_BEAT_HOENN_LEAGUE
	iftrue .Offer
	writetext MossdeepSpaceCenterSignalText
	waitbutton
	closetext
	end

.Offer:
	writetext MossdeepSpaceCenterOfferText
	cry IRONBUNDLE
	waitsfx
	callstd RaidReadyScript
	iffalse .NotYet
	closetext
	loadwildmon IRONBUNDLE, 15
	loadboss BOSS_RAID_IRONBUNDLE
	startbattle
	reloadmapafterbattle
	setevent EVENT_GOT_IRON_BUNDLE
	faceplayer
	opentext
	writetext MossdeepSpaceCenterThanksText
	waitbutton
	closetext
	end

.NotYet:
	writetext MossdeepSpaceCenterNotYetText
	waitbutton
	closetext
	end

.AlreadyGave:
	writetext MossdeepSpaceCenterAfterText
	waitbutton
	closetext
	end

MossdeepSpaceCenterTelescopeScript:
	jumptextfaceplayer MossdeepSpaceCenterTelescopeText

MossdeepSpaceCenterCountdownScript:
	jumptextfaceplayer MossdeepSpaceCenterCountdownText

MossdeepSpaceCenterBookshelf:
	jumptext MossdeepSpaceCenterBookshelfText

MossdeepSpaceCenterSignalText:
	text "We've been picking"
	line "up a strange"
	cont "signal lately."

	para "It's coming from"
	line "something that"
	cont "fell from the sky."

	para "Only the League"
	line "Champion would be"

	para "strong enough to"
	line "help us with it..."
	done

MossdeepSpaceCenterOfferText:
	text "The Champion!"
	line "Perfect timing."

	para "The signal came"
	line "from a #mon"
	cont "inside a capsule."

	para "Its body is made"
	line "of metal parts…"

	para "Wait, the capsule"
	line "is opening! It's"
	cont "breaking loose!"
	prompt

MossdeepSpaceCenterNotYetText:
	text "We'll hold it as"
	line "long as we can."
	cont "Please hurry!"
	done

MossdeepSpaceCenterThanksText:
	text "Phew! You saved"
	line "our center."

	para "Was it from the"
	line "future? We still"
	cont "can't tell!"
	done

MossdeepSpaceCenterAfterText:
	text "The signal has"
	line "stopped for now."

	para "It gets stronger"
	line "each time someone"
	cont "wins at a League."

	para "Another capsule"
	line "may fall then!"
	done

MossdeepSpaceCenterTelescopeText:
	text "I watch the sky"
	line "every night."

	para "Sometimes a star"
	line "seems to fall"

	para "toward the tunnels"
	line "near Meteor Falls."

	para "They say a #mon"
	line "that grants wishes"
	cont "sleeps there..."
	done

MossdeepSpaceCenterCountdownText:
	text "T minus..."
	line "Oh, sorry!"

	para "I practice the"
	line "launch countdown"
	cont "every day."

	para "One day we'll"
	line "send a rocket up"
	cont "for real!"
	done

MossdeepSpaceCenterBookshelfText:
	text "Books about stars"
	line "and planets."
	done

MossdeepSpaceCenter_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  4, 11, MOSSDEEP_CITY, 7
	warp_event  5, 11, MOSSDEEP_CITY, 7

	def_coord_events

	def_bg_events
	bg_event  6,  1, BGEVENT_READ, MossdeepSpaceCenterBookshelf
	bg_event  7,  1, BGEVENT_READ, MossdeepSpaceCenterBookshelf
	bg_event  8,  1, BGEVENT_READ, MossdeepSpaceCenterBookshelf
	bg_event  9,  1, BGEVENT_READ, MossdeepSpaceCenterBookshelf
	bg_event  0,  7, BGEVENT_READ, MossdeepSpaceCenterBookshelf
	bg_event  1,  7, BGEVENT_READ, MossdeepSpaceCenterBookshelf
	bg_event  2,  7, BGEVENT_READ, MossdeepSpaceCenterBookshelf
	bg_event  3,  7, BGEVENT_READ, MossdeepSpaceCenterBookshelf
	bg_event  6,  7, BGEVENT_READ, MossdeepSpaceCenterBookshelf
	bg_event  7,  7, BGEVENT_READ, MossdeepSpaceCenterBookshelf
	bg_event  8,  7, BGEVENT_READ, MossdeepSpaceCenterBookshelf
	bg_event  9,  7, BGEVENT_READ, MossdeepSpaceCenterBookshelf

	def_object_events
	object_event  4,  2, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, MossdeepSpaceCenterDirectorScript, -1
	object_event  1,  4, SPRITE_SCIENTIST, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, MossdeepSpaceCenterTelescopeScript, -1
	object_event  8,  9, SPRITE_SCIENTIST, SPRITEMOVEDATA_WALK_UP_DOWN, 0, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, MossdeepSpaceCenterCountdownScript, -1
