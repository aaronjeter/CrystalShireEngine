PaintressScript::
; The Lilycove paintress (after faceplayer and opentext).
	writetext PaintressWelcomeText
PaintressMenuScript::
; A paintress's services (after faceplayer, opentext and her greeting), with a menu:
; - for a Marvel Scale she makes a Pokémon shiny;
; - she exchanges a Pokémon's light and dark colors (MON_COLOR_INVERT_F), or
;   puts them back: free for a shiny, recolored or inverted Pokémon, else for
;   a Mirror Scale;
; - she washes a Pokémon back to its species' normal colors for free.
	loadmenu .MenuHeader
	verticalmenu
	closewindow
	ifequal 1, .glow
	ifequal 2, .swap
	ifequal 3, .wash
	sjump .done

.glow
	checkitem MARVEL_SCALE
	iffalse .no_marvel_scale
	writetext PaintressGlowText
	waitbutton
	monpaletteservice .GlowOption
	ifequal MONPALSERVICE_DONE, .wait
	sjump .done

.no_marvel_scale
	writetext PaintressNoMarvelScaleText
	sjump .wait

.swap
	writetext PaintressSwapText
	waitbutton
	monpaletteservice .SwapOption
	ifequal MONPALSERVICE_DONE, .wait
	ifequal MONPALSERVICE_RESTORED, .touched_up
	ifequal MONPALSERVICE_INVERTED_FREE, .touched_up
	ifnotequal MONPALSERVICE_CANT_PAY, .done
	writetext PaintressNoMirrorScaleText
	sjump .wait

.touched_up
	playsound SFX_CAUGHT_MON
	waitsfx
	writetext PaintressTouchUpText
	sjump .wait

.wash
	monpaletteservice .WashOption
	ifequal MONPALSERVICE_WASHED, .washed
	ifnotequal MONPALSERVICE_NO_CHANGE, .done
	writetext PaintressNothingToWashText
	sjump .wait

.washed
	playsound SFX_FULL_HEAL
	waitsfx
	writetext PaintressWashedText
.wait
	waitbutton
.done
	closetext
	end

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 2, 15, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR ; flags
	db 4 ; items
	db "Make it glow@"
	db "Swap colors@"
	db "Wash off@"
	db "Cancel@"

.GlowOption:
	monpal_item MARVEL_SCALE, HP_TYPE_DARK, MONPAL_SHINY, PaintressPaintsText
	monpal_end

.SwapOption:
	monpal_item MIRROR_SCALE, HP_TYPE_DARK, MONPAL_INVERT, PaintressMirrorPaintsText
	monpal_end

.WashOption:
	monpal_money 0, HP_TYPE_DARK, MONPAL_WASH, PaintressWashedText
	monpal_end

PaintressWelcomeText:
	text "Hi, welcome to"
	line "my Paint Shop!"

	para "I love to Paint"
	line "#mon!"

	para "What'll it be?"
	done

PaintressGlowText:
	text "A Marvel Scale!"

	para "I'll make Ink with"
	line "it, and make one"

	para "of your #mon"
	line "GLOW!"
	done

PaintressNoMarvelScaleText:
	text "I'm out of Ink…"

	para "Bring me a Marvel"
	line "Scale, and I'll"

	para "make one of your"
	line "#mon GLOW!"
	done

PaintressSwapText:
	text "I'll swap the"
	line "light and dark"
	cont "colors of one!"

	para "Painted or shiny"
	line "#mon are free."

	para "Others take ink"
	line "from a Mirror"
	cont "Scale."
	done

PaintressNoMirrorScaleText:
	text_ram wStringBuffer1
	text_start
	line "isn't painted."

	para "I'd need a Mirror"
	line "Scale for that!"
	done

PaintressPaintsText:
	text "She grinds up"
	line "the Scale and"
	cont "makes Ink..."

	para "Then she artfully"
	line "paints @"
	text_ram wStringBuffer1
	text "!"
	done

PaintressMirrorPaintsText:
	text "She grinds up"
	line "the Scale and"
	cont "makes Mirror Ink…"

	para "The colors of"
	line "@"
	text_ram wStringBuffer1
	text_start
	cont "changed places!"
	done

PaintressTouchUpText:
	text "She touches up"
	line "the paint on"
	cont "@"
	text_ram wStringBuffer1
	text "!"

	para "Its colors"
	line "changed places!"
	done

PaintressWashedText:
	text "She washes"
	line "@"
	text_ram wStringBuffer1
	text_start
	cont "clean!"

	para "It's back to its"
	line "natural colors."
	done

PaintressNothingToWashText:
	text_ram wStringBuffer1
	text_start
	line "has no paint on."
	done
