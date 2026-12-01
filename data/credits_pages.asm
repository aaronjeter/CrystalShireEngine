; The credits, one screen per page (engine/movie/credits.asm). A turns the
; page; the last page ends the credits.
; credits_page ROW starts a page at screen row ROW (0-17). Each credits_line
; and credits_heading takes its row and leaves the next one empty; a
; CREDITS_GAP is one more empty row. Text is centered.

CreditsPages:
	table_width 2
	dw .Title
	dw .DisassemblyAndEngine
	dw .Followers
	dw .Sprites1
	dw .Sprites2
	dw .PlayersAndTiles
	dw .InteriorsAndMoveReminder
	dw .AbilitiesAndWeather
	dw .Documentation
	dw .Copyright
	dw .Thanks
	dw .TheEnd
	assert_table_length NUM_CREDITS_PAGES

.Title:
	credits_page 8
	credits_heading "LOW BUDGET CRYSTAL"
	db CREDITS_PAGE_END

.DisassemblyAndEngine:
	credits_page 1
	credits_heading "Disassembly and"
	credits_heading "technical support"
	credits_line "pret pokecrystal"
	credits_line "Discord"
	db CREDITS_GAP
	db CREDITS_GAP
	credits_heading "CrystalShireEngine"
	credits_line "Fellowship of"
	credits_line "the Roms"
	db CREDITS_PAGE_END

.Followers:
	credits_page 2
	credits_heading "Following Pokémon"
	credits_line "Rosie"
	credits_line "Megaman-Omega"
	credits_line "FrenchOrange"
	credits_line "Sour"
	credits_line "LuigiTKO"
	credits_line "Eeveeee1999"
	db CREDITS_PAGE_END

.Sprites1:
	credits_page 3
	credits_heading "Pokémon sprites"
	credits_heading "and animations"
	credits_line "Nuuz"
	credits_line "SageDeoxys"
	credits_line "Rosie"
	credits_line "Accad501"
	db CREDITS_PAGE_END

.Sprites2:
	credits_page 3
	credits_heading "Pokémon sprites"
	credits_heading "and animations"
	credits_line "HexTheSpriter"
	credits_line "Kester Henrick"
	credits_line "rainbowdevs"
	credits_line "Aonyx"
	db CREDITS_PAGE_END

.PlayersAndTiles:
	credits_page 1
	credits_heading "Player character"
	credits_heading "sprites"
	credits_line "Molly"
	db CREDITS_GAP
	db CREDITS_GAP
	credits_heading "Tiles"
	credits_line "SkidMarc25"
	credits_line "Luna"
	credits_line "Sylvie"
	db CREDITS_PAGE_END

.InteriorsAndMoveReminder:
	credits_page 3
	credits_heading "Interior tiles"
	credits_line "Polished Crystal"
	credits_line "and its artists"
	db CREDITS_GAP
	db CREDITS_GAP
	credits_heading "Move Reminder"
	credits_line "Shasocastris"
	db CREDITS_PAGE_END

.AbilitiesAndWeather:
	credits_page 1
	credits_heading "Abilities"
	credits_line "RaJah239"
	db CREDITS_GAP
	db CREDITS_GAP
	credits_heading "Overworld weather"
	credits_line "Vulcandth"
	db CREDITS_GAP
	db CREDITS_GAP
	credits_heading "Weather art"
	credits_line "Sour"
	db CREDITS_PAGE_END

.Documentation:
	credits_page 3
	credits_heading "Documentation site"
	credits_line "CrystalDex"
	credits_line "by Snorelaxe"
	db CREDITS_GAP
	db CREDITS_GAP
	credits_line "crystaldex."
	credits_line "vercel.app"
	db CREDITS_PAGE_END

.Copyright:
	credits_page 6
	db CREDITS_COPYRIGHT
	db CREDITS_PAGE_END

.Thanks:
	credits_page 5
	credits_line "Thanks for"
	credits_line "playing!"
	db CREDITS_GAP
	db CREDITS_GAP
	credits_line "-Aaron"
	db CREDITS_PAGE_END

.TheEnd:
	credits_page 8
	db CREDITS_THE_END
	db CREDITS_PAGE_END
