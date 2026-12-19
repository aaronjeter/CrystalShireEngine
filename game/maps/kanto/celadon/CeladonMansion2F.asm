	object_const_def
	const CELADONMANSION2F_ALINE

CeladonMansion2F_MapScripts:
	def_scene_scripts

	def_callbacks

CeladonMansion2FAlineScript:
	faceplayer
	opentext
	writetext CeladonMansion2FAlineText
	farsjump PaintressMenuScript

CeladonMansion2FComputer:
	jumptext CeladonMansion2FComputerText

CeladonMansion2FStudioSign:
	jumptext CeladonMansion2FStudioSignText

CeladonMansion2FBookshelf:
	jumpstd DifficultBookshelfScript

CeladonMansion2FAlineText:
	text "I'm Aline. Welcome"
	line "to my studio!"

	para "A #mon is the"
	line "finest canvas"
	cont "there is."

	para "What'll it be?"
	done

CeladonMansion2FComputerText:
	text "<PLAYER> turned"
	line "on the PC."

	para "…"

	para "Someone was in the"
	line "middle of compos-"
	cont "ing an e-mail."

	para "…I hope you'll"
	line "come visit Kanto."

	para "I think you'll be"
	line "surprised at how"
	cont "much things have"
	cont "changed here."

	para "You'll also see"
	line "many #mon that"
	cont "aren't native to"
	cont "Johto."

	para "To the Producer …"
	done

CeladonMansion2FStudioSignText:
	text "Aline's Studio"
	done

CeladonMansion2F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  0,  0, CELADON_MANSION_1F, 4
	warp_event  1,  0, CELADON_MANSION_3F, 2
	warp_event  6,  0, CELADON_MANSION_3F, 3
	warp_event  7,  0, CELADON_MANSION_1F, 5

	def_coord_events

	def_bg_events
	bg_event  0,  3, BGEVENT_READ, CeladonMansion2FComputer
	bg_event  5,  8, BGEVENT_UP, CeladonMansion2FStudioSign
	bg_event  2,  3, BGEVENT_READ, CeladonMansion2FBookshelf

	def_object_events
	object_event  2,  5, SPRITE_TEACHER, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, CeladonMansion2FAlineScript, -1
