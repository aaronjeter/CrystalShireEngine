; The new game's setup pages. Page 1, "Your Trainer": name, look, outfit color and
; the starters the professor offers. Page 2, "Your Adventure": the starting region,
; difficulty, level caps and Nuzlocke mode. Up/Down pick a row, Left/Right change it
; (with a live preview on page 1); A on Name opens the naming screen; Next (or Start)
; goes to page 2, whose Back returns to page 1; Start! applies everything.

	const_def
	const SETUP1_NAME
	const SETUP1_STYLE
	const SETUP1_COLOR
	const SETUP1_STARTERS
	const SETUP1_NEXT
DEF NUM_SETUP1_ROWS EQU const_value

	const_def
	const SETUP2_START
	const SETUP2_DIFFICULTY
	const SETUP2_LEVEL_CAPS
	const SETUP2_NUZLOCKE
	const SETUP2_BUTTONS ; Back, Start!
DEF NUM_SETUP2_ROWS EQU const_value

DEF SETUP1_FIRST_ROW EQU 9 ; screen row of SETUP1_NAME
DEF SETUP2_VALUE_X   EQU 12
DEF SETUP_LABEL_X    EQU 1
DEF SETUP_VALUE_X    EQU 10 ; the "◀" is one column left, the "▶" at column 19
DEF SETUP_PIC_X      EQU 6
DEF SETUP_PIC_Y      EQU 1

; the starter sets (NewGameSetup_StarterFlags)
	const_def
	const SETUP_STARTERS_KANTO
	const SETUP_STARTERS_JOHTO
	const SETUP_STARTERS_HOENN
	const SETUP_STARTERS_ALOLA
	const SETUP_STARTERS_JOHTO_ALT
	const SETUP_STARTERS_BETA
DEF NUM_SETUP_STARTERS EQU const_value

; the starting regions, in the order of NewGameSetup_StartFlags
	const_def
	const SETUP_START_JOHTO
	const SETUP_START_HOENN
	const SETUP_START_KANTO
DEF NUM_SETUP_STARTS EQU const_value

; palettes
	const_def
	const SETUPPAL_TEXT
	const SETUPPAL_PIC
	const SETUPPAL_TITLE
	const SETUPPAL_ROW ; the highlighted row

NewGameSetupPages::
	ld hl, wSetupRow
	ld bc, wSetupEnd - wSetupRow
	xor a
	rst ByteFill
	ld a, SETUP_STARTERS_JOHTO
	ld [wSetupStarters], a
	ld a, CHARACTER_CHRIS + 1 ; wPlayerCharacter holds CHARACTER_* + 1
	ld [wPlayerCharacter], a
	xor a
	ld [wPlayerGender], a
	call NewGameSetup_SetDefaultName
.page1
	call TrainerPage
	xor a
	ld [wSetupRow], a
	inc a ; the buttons' cursor starts on Start!
	ld [wSetupButton], a
	call AdventurePage
	jr nc, .start
	ld a, SETUP1_NEXT
	ld [wSetupRow], a
	jr .page1

.start
	call NewGameSetup_Apply
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	jmp NewGameSetup_Close

NewGameSetup_Apply:
	ld a, [wSetupStarters]
	ld hl, NewGameSetup_StarterFlags
	call .SetFlagFromTable
	ld a, [wSetupStart]
	ld hl, NewGameSetup_StartFlags
	call .SetFlagFromTable
	; difficulty: wHardMode 0 is Hard
	ld a, [wSetupHardMode]
	and a
	ld a, 1
	jr z, .got_hard
	ld de, EVENT_HARDMODE_ENABLED
	ld b, SET_FLAG
	call EventFlagAction
	xor a
.got_hard
	ld [wHardMode], a
	; level caps
	ld a, [wSetupLevelCaps]
	and a
	ld a, MAX_LEVEL
	jr z, .got_cap
	ld de, EVENT_LEVELCAPS_ENABLED
	ld b, SET_FLAG
	call EventFlagAction
	ld a, 16
.got_cap
	ld [wLevelCap], a
	; Nuzlocke
	ld hl, wOptions2
	res NUZLOCKE_ON, [hl]
	ld a, [wSetupNuzlocke]
	and a
	ret z
	set NUZLOCKE_ON, [hl]
	ret

.SetFlagFromTable:
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld b, SET_FLAG
	jmp EventFlagAction

NewGameSetup_StartFlags:
	table_width 2
	dw EVENT_START_JOHTO
	dw EVENT_START_HOENN
	dw EVENT_START_KANTO
	assert_table_length NUM_SETUP_STARTS

TrainerPage:
.redraw
	call NewGameSetup_InitScreen
	call TrainerPage_LoadPic
	call TrainerPage_Draw
	call NewGameSetup_Show
.loop
	call NewGameSetup_GetInput
	bit D_UP_F, a
	jr nz, .up
	bit D_DOWN_F, a
	jr nz, .down
	bit D_LEFT_F, a
	jr nz, .left
	bit D_RIGHT_F, a
	jr nz, .right
	bit START_F, a
	jr nz, .done
	bit A_BUTTON_F, a
	jr z, .loop
	ld a, [wSetupRow]
	cp SETUP1_NEXT
	jr z, .done
	cp SETUP1_NAME
	jr z, .name
	jr .right ; A changes the other rows as Right does

.up
	ld a, [wSetupRow]
	and a
	jr nz, .row_up
	ld a, NUM_SETUP1_ROWS
.row_up
	dec a
	jr .new_row

.down
	ld a, [wSetupRow]
	inc a
	cp NUM_SETUP1_ROWS
	jr c, .new_row
	xor a
.new_row
	ld [wSetupRow], a
	call TrainerPage_Draw
	call NewGameSetup_Show
	jr .loop

.left
	ld c, -1
	jr .change
.right
	ld c, 1
.change
	call TrainerPage_ChangeValue
	jr nc, .loop
	call TrainerPage_Draw
	call NewGameSetup_Show
	jr .loop

.name
	; the naming screen shares RAM with the page: keep the page's state on the stack
	ld hl, wSetupRow
	ld b, wSetupEnd - wSetupRow
.push
	ld a, [hli]
	push af
	dec b
	jr nz, .push
	ld b, NAME_PLAYER
	ld de, wPlayerName
	farcall NamingScreen
	ld hl, wSetupEnd - 1
	ld b, wSetupEnd - wSetupRow
.pop
	pop af
	ld [hld], a
	dec b
	jr nz, .pop
	ld a, [wPlayerName]
	cp "@"
	jr nz, .typed
	call NewGameSetup_SetDefaultName
	jr .redraw_after_name
.typed
	ld a, TRUE
	ld [wSetupNameTyped], a
.redraw_after_name
	jmp .redraw

.done
	ld de, SFX_READ_TEXT_2
	jmp PlaySFX

NewGameSetup_StarterFlags:
	table_width 2
	dw EVENT_ORIGIN_KANTO
	dw EVENT_ORIGIN_JOHTO
	dw EVENT_ORIGIN_HOENN
	dw EVENT_ORIGIN_ALOLA
	dw EVENT_ORIGIN_REDDIT
	dw EVENT_ORIGIN_BETA
	assert_table_length NUM_SETUP_STARTERS

NewGameSetup_SetDefaultName:
; wPlayerName = the character's name (until the player types one)
	ld a, [wSetupNameTyped]
	and a
	ret nz
	call GetPlayerCharacter
	ld hl, PlayerCharacterNames
	call GetNthString
	ld de, wPlayerName
	ld bc, PLAYER_NAME_LENGTH - 1
	call CopyBytes
	ld a, "@"
	ld [de], a
	ret

TrainerPage_ChangeValue:
; c = +1 or -1. Carry if something changed.
	ld a, [wSetupRow]
	cp SETUP1_STYLE
	jr z, .style
	cp SETUP1_COLOR
	jr z, .color
	cp SETUP1_STARTERS
	jr z, .starters
	and a
	ret

.style
	call GetPlayerCharacter
	ld b, NUM_PLAYER_CHARACTERS
	call .Step
	ld e, a
	inc a ; wPlayerCharacter holds CHARACTER_* + 1
	ld [wPlayerCharacter], a
	ld d, 0
	ld hl, PlayerCharacterGenders
	add hl, de
	ld a, [hl]
	ld [wPlayerGender], a
	call NewGameSetup_SetDefaultName
	call TrainerPage_LoadPic
	scf
	ret

.color
	; step through the color menu's order
	push bc
	call NewGameSetup_GetColorID
	pop bc
	ld b, NUM_COLOR_MENU_COLORS
	call .Step
	farcall ColorMenu_GetValue
	ld [wPlayerColor], a
	call TrainerPage_LoadPicPalette
	scf
	ret

.starters
	ld a, [wSetupStarters]
	ld b, NUM_SETUP_STARTERS
	call .Step
	ld [wSetupStarters], a
	scf
	ret

.Step:
; a = (a + c) mod b
	add c
	cp b
	ret c
	bit 7, c
	jr nz, .wrap_down
	xor a
	ret
.wrap_down
	ld a, b
	dec a
	ret

NewGameSetup_GetColorID:
; a = the color menu's ID of wPlayerColor (0 if it isn't one of them)
	ld c, 0
.loop
	ld a, c
	push bc
	farcall ColorMenu_GetValue
	pop bc
	ld b, a
	ld a, [wPlayerColor]
	cp b
	ld a, c
	ret z
	inc c
	ld a, c
	cp NUM_COLOR_MENU_COLORS
	jr c, .loop
	xor a
	ret

TrainerPage_LoadPic:
	ld hl, vTiles2
	call LoadPlayerFrontpic
	; fallthrough

TrainerPage_LoadPicPalette:
	ld a, [wPlayerColor] ; (WRAM bank 1: read it before switching)
	cp NUM_PLAYER_COLORS
	jr c, .got_color
	xor a
.got_color
	ld c, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, c
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld de, PlayerColorPalettes
	add hl, de
	ld de, wBGPals1 palette SETUPPAL_PIC + 2
	ld bc, 2 * PAL_COLOR_SIZE
	ld a, BANK(PlayerColorPalettes)
	call FarCopyBytes
	ld hl, wBGPals1 palette SETUPPAL_PIC
	ld de, wBGPals2 palette SETUPPAL_PIC
	ld bc, 1 palettes
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

NewGameSetup_InitScreen:
; A blank screen with the fonts and this page's palettes loaded.
	call ClearBGPalettes
	call ClearSprites
	call ClearTilemap
	call NewGameSetup_ClearAttrmap
	call LoadStandardFont
	call LoadFontsExtra
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, NewGameSetupPals
	ld de, wBGPals1
	ld bc, 4 palettes
	call CopyBytes
	ld hl, NewGameSetupPals ; the text box (Textbox gives it palette 7)
	ld de, wBGPals1 palette 7
	ld bc, 1 palettes
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ret

NewGameSetup_ClearAttrmap:
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	xor a
	rst ByteFill
	ret

NewGameSetup_Show:
; Copy the tilemap and attributes to the screen and send the palettes.
	call CopyTilemapAtOnce
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 8 palettes
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	jmp DelayFrame

NewGameSetup_GetInput:
; a = the buttons pressed this frame (with key repeat)
	call JoyTextDelay
	ldh a, [hJoyLast]
	ret

NewGameSetup_Close:
	call ClearBGPalettes
	call ClearTilemap
	call NewGameSetup_ClearAttrmap
	call CopyTilemapAtOnce
	call LoadStandardFont
	jmp LoadFontsExtra

NewGameSetup_DrawTitle:
; de = the title
	push de
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH
	ld a, SETUPPAL_TITLE
	rst ByteFill
	pop de
	hlcoord 1, 0
	rst PlaceString
	ret

NewGameSetup_DrawHelp:
; hl = a list of help strings, two per entry (one per line), a = the entry: the box on
; rows 14-17.
	push hl
	push af
	hlcoord 0, 14
	lb bc, 2, SCREEN_WIDTH - 2
	call Textbox
	pop af
	pop hl
	add a
	push af
	push hl
	call GetNthString
	ld d, h
	ld e, l
	hlcoord 1, 15
	rst PlaceString
	pop hl
	pop af
	inc a
	call GetNthString
	ld d, h
	ld e, l
	hlcoord 1, 16
	rst PlaceString
	ret

NewGameSetup_PlaceLabels:
; hl = a list of label strings, b = how many: one per row from row c, at SETUP_LABEL_X.
	xor a
.loop
	push af
	push bc
	push hl
	call GetNthString
	ld d, h
	ld e, l
	pop hl
	pop bc
	pop af
	push af
	push bc
	push hl
	add c
	ld hl, wTilemap + SETUP_LABEL_X
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	rst PlaceString
	pop hl
	pop bc
	pop af
	inc a
	cp b
	jr nz, .loop
	ret

NewGameSetup_HighlightRow:
; Screen row a in the highlight palette, and the cursor at its left.
	ld hl, wAttrmap
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	push hl
	ld a, SETUPPAL_ROW
	ld bc, SCREEN_WIDTH
	rst ByteFill
	pop hl
	ld de, wTilemap - wAttrmap
	add hl, de
	ld [hl], "▶"
	ret

TrainerPage_Draw:
	; everything but the picture
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH
	ld a, " "
	rst ByteFill
	hlcoord 0, SETUP1_FIRST_ROW
	ld bc, SCREEN_WIDTH * (SCREEN_HEIGHT - SETUP1_FIRST_ROW)
	ld a, " "
	rst ByteFill
	hlcoord 0, SETUP1_FIRST_ROW, wAttrmap
	ld bc, SCREEN_WIDTH * (SCREEN_HEIGHT - SETUP1_FIRST_ROW)
	xor a
	rst ByteFill
	hlcoord SETUP_PIC_X, SETUP_PIC_Y, wAttrmap
	lb bc, 7, 7
	ld a, SETUPPAL_PIC
	call FillBoxWithByte
	xor a
	ldh [hGraphicStartTile], a
	hlcoord SETUP_PIC_X, SETUP_PIC_Y
	lb bc, 7, 7
	predef PlaceGraphic

	ld de, .Title
	call NewGameSetup_DrawTitle

	ld a, [wSetupRow]
	add SETUP1_FIRST_ROW
	call NewGameSetup_HighlightRow

	ld hl, .Labels
	lb bc, SETUP1_NEXT, SETUP1_FIRST_ROW
	call NewGameSetup_PlaceLabels

	; values
	ld de, wPlayerName
	hlcoord SETUP_VALUE_X, SETUP1_FIRST_ROW + SETUP1_NAME
	rst PlaceString

	call GetPlayerCharacter
	ld hl, PlayerCharacterNames
	call GetNthString
	ld d, h
	ld e, l
	hlcoord SETUP_VALUE_X, SETUP1_FIRST_ROW + SETUP1_STYLE
	call NewGameSetup_PlaceChoice

	ld de, .Blank
	hlcoord SETUP_VALUE_X, SETUP1_FIRST_ROW + SETUP1_COLOR
	call NewGameSetup_PlaceChoice
	call NewGameSetup_GetColorID
	ld [wMenuSelection], a
	decoord SETUP_VALUE_X, SETUP1_FIRST_ROW + SETUP1_COLOR
	farcall ColorMenu_PlaceName

	ld a, [wSetupStarters]
	ld hl, .StarterNames
	call GetNthString
	ld d, h
	ld e, l
	hlcoord SETUP_VALUE_X, SETUP1_FIRST_ROW + SETUP1_STARTERS
	call NewGameSetup_PlaceChoice

	ld de, .Next
	hlcoord 14, SETUP1_FIRST_ROW + SETUP1_NEXT
	rst PlaceString

	; the highlighted row's help
	ld a, [wSetupRow]
	cp SETUP1_STARTERS
	jr nz, .row_help
	ld a, [wSetupStarters]
	ld hl, .StarterHelp
	jmp NewGameSetup_DrawHelp
.row_help
	ld hl, .Help
	jmp NewGameSetup_DrawHelp

.Title:
	db "Your Trainer@"

.Labels:
	db "Name@"
	db "Style@"
	db "Color@"
	db "Starters@"

.Next:
	db "Next ▶@"
.Blank:
	db "@"

.StarterNames:
	db "Kanto@"
	db "Johto@"
	db "Hoenn@"
	db "Alola@"
	db "Johto Alt@"
	db "Beta@"

.Help:
	db "Press A to choose@", "your name.@"
	db "Your look. Left@", "or Right changes.@"
	db "Your outfit's@", "color.@"
	db "@", "@" ; (the starters row has its own help)
	db "Go on to your@", "adventure!@"

.StarterHelp:
	db "Kanto's starters:@", "Bulbasaur & co.@"
	db "Johto's starters:@", "Chikorita & co.@"
	db "Hoenn's starters:@", "Treecko & co.@"
	db "Alola's starters:@", "Rowlet & co.@"
	db "Johto's starters@", "in other forms.@"
	db "Johto's starters@", "from the betas.@"

NewGameSetup_PlaceChoice:
; Place the string at de at hl (column SETUP_VALUE_X), between "◀" (a mirrored "▶")
; and "▶" (column 19).
	ld c, SETUP_VALUE_X
	; fallthrough

NewGameSetup_PlaceChoiceAt:
; As NewGameSetup_PlaceChoice, with the value at column c.
	ld a, SCREEN_WIDTH - 1
	sub c
	push hl
	dec hl
	ld [hl], "▶"
	push hl
	ld bc, wAttrmap - wTilemap
	add hl, bc
	set OAM_X_FLIP, [hl]
	pop hl
	inc a ; from the "◀" to column 19
	ld c, a
	ld b, 0
	add hl, bc
	ld [hl], "▶"
	pop hl
	rst PlaceString
	ret

NewGameSetupPals:
	; text: white, light gray, dark gray, black
	RGB 31, 31, 31,  21, 21, 21,  10, 10, 10,  00, 00, 00
	; the player pic: white, skin, outfit (loaded), black
	RGB 31, 31, 31,  31, 24, 20,  20, 08, 08,  00, 00, 00
	; title bar: white text on black
	RGB 00, 00, 00,  10, 10, 10,  21, 21, 21,  31, 31, 31
	; the highlighted row: pale blue
	RGB 24, 28, 31,  18, 22, 28,  10, 12, 18,  00, 00, 00

AdventurePage:
; Carry if the player chose Back.
.redraw
	call NewGameSetup_InitScreen
	call AdventurePage_Draw
	call NewGameSetup_Show
.loop
	call NewGameSetup_GetInput
	bit D_UP_F, a
	jr nz, .up
	bit D_DOWN_F, a
	jr nz, .down
	bit D_LEFT_F, a
	jr nz, .left
	bit D_RIGHT_F, a
	jr nz, .right
	bit START_F, a
	jr nz, .start
	bit B_BUTTON_F, a
	jr nz, .back
	bit A_BUTTON_F, a
	jr z, .loop
	ld a, [wSetupRow]
	cp SETUP2_BUTTONS
	jr nz, .right ; A changes the other rows as Right does
	ld a, [wSetupButton]
	and a
	jr nz, .start
.back
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	scf
	ret

.start
	and a
	ret

.up
	ld a, [wSetupRow]
	and a
	jr nz, .row_up
	ld a, NUM_SETUP2_ROWS
.row_up
	dec a
	jr .new_row

.down
	ld a, [wSetupRow]
	inc a
	cp NUM_SETUP2_ROWS
	jr c, .new_row
	xor a
.new_row
	ld [wSetupRow], a
	jr .changed

.left
.right
	call AdventurePage_ChangeValue
.changed
	call AdventurePage_Draw
	call NewGameSetup_Show
	jr .loop

AdventurePage_ChangeValue:
; Left and Right both step: every row but the start region has two values.
	ld a, [wSetupRow]
	cp SETUP2_START
	jr z, .start
	ld hl, wSetupHardMode - SETUP2_DIFFICULTY
	cp SETUP2_BUTTONS
	jr nz, .toggle
	ld hl, wSetupButton - SETUP2_BUTTONS
.toggle
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	xor 1
	ld [hl], a
	ret

.start
	ldh a, [hJoyLast]
	ld c, 1
	bit D_LEFT_F, a
	jr z, .step
	ld c, NUM_SETUP_STARTS - 1
.step
	ld a, [wSetupStart]
	add c
.mod
	cp NUM_SETUP_STARTS
	jr c, .got_start
	sub NUM_SETUP_STARTS
	jr .mod
.got_start
	ld [wSetupStart], a
	ret

	assert wSetupLevelCaps == wSetupHardMode + SETUP2_LEVEL_CAPS - SETUP2_DIFFICULTY
	assert wSetupNuzlocke == wSetupHardMode + SETUP2_NUZLOCKE - SETUP2_DIFFICULTY

AdventurePage_Draw:
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, " "
	rst ByteFill
	call NewGameSetup_ClearAttrmap
	ld de, .Title
	call NewGameSetup_DrawTitle

	; the highlighted row
	ld a, [wSetupRow]
	ld e, a
	ld d, 0
	ld hl, .ScreenRows
	add hl, de
	ld a, [hl]
	call NewGameSetup_HighlightRow

	; labels and values
	ld hl, .Labels
	ld de, .ScreenRows
	ld b, SETUP2_BUTTONS
.labels
	push bc
	push de
	push hl
	ld a, [de]
	ld hl, wTilemap + SETUP_LABEL_X
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	pop de
	rst PlaceString ; de = the next label afterwards
	ld h, d
	ld l, e
	inc hl
	pop de
	inc de
	pop bc
	dec b
	jr nz, .labels

	ld a, [wSetupStart]
	ld hl, .Regions
	ld de, 3 * SCREEN_WIDTH
	call .Value
	ld a, [wSetupHardMode]
	ld hl, .Difficulties
	ld de, 5 * SCREEN_WIDTH
	call .Value
	ld a, [wSetupLevelCaps]
	ld hl, .OffOn
	ld de, 7 * SCREEN_WIDTH
	call .Value
	ld a, [wSetupNuzlocke]
	ld hl, .OffOn
	ld de, 9 * SCREEN_WIDTH
	call .Value

	; Back and Start!: the selected one gets the cursor
	ld de, .Back
	hlcoord 3, 12
	rst PlaceString
	ld de, .Start
	hlcoord 13, 12
	rst PlaceString
	hlcoord 0, 12
	ld [hl], " "
	ld a, [wSetupRow]
	cp SETUP2_BUTTONS
	jr nz, .help
	ld a, [wSetupButton]
	and a
	hlcoord 2, 12
	jr z, .got_button
	hlcoord 12, 12
.got_button
	ld [hl], "▶"

.help
	ld a, [wSetupRow]
	ld e, a
	add a
	ld c, a ; each row's help: 2 entries (its two values; the start region has 3)
	ld a, [wSetupRow]
	cp SETUP2_START
	jr z, .start_help
	cp SETUP2_BUTTONS
	ld hl, wSetupButton
	jr z, .value_help
	ld hl, wSetupHardMode - SETUP2_DIFFICULTY
	ld d, 0
	add hl, de
.value_help
	ld a, [hl]
	add c
	sub 2 ; the start region's row has no entries in .Help
	ld hl, .Help
	jmp NewGameSetup_DrawHelp

.start_help
	ld a, [wSetupStart]
	ld hl, .StartHelp
	jmp NewGameSetup_DrawHelp

.Value:
; a = the value, hl = its names, de = the row's offset in the tilemap
	push de
	call GetNthString
	ld d, h
	ld e, l
	pop bc
	ld hl, wTilemap + SETUP2_VALUE_X
	add hl, bc
	ld c, SETUP2_VALUE_X
	jmp NewGameSetup_PlaceChoiceAt

.ScreenRows:
	db 3, 5, 7, 9, 12

.Title:
	db "Your Adventure@"

.Labels:
	db "Start in@"
	db "Difficulty@"
	db "Level Caps@"
	db "Nuzlocke@"

.Regions:
	db "Johto@"
	db "Hoenn@"
	db "Kanto@"
.Difficulties:
	db "Normal@"
	db "Hard@"
.OffOn:
	db "Off@"
	db "On@"
.Back:
	db "Back@"
.Start:
	db "Start!@"

.StartHelp:
	db "From New Bark Town@", "in Johto.@"
	db "From Littleroot@", "Town in Hoenn.@"
	db "From Pallet Town@", "in Kanto.@"

.Help:
	; difficulty: Normal, Hard
	db "Standard teams.@", "Change in Options.@"
	db "Stronger teams.@", "Change in Options.@"
	; level caps: Off, On
	db "#mon level up@", "freely.@"
	db "Levels stop at a@", "cap set by badges.@"
	; Nuzlocke: Off, On
	db "Catch as you like.@", "No extra rules.@"
	db "1 catch per area,@", "faints are final.@"
	; Back, Start!
	db "Back to your@", "trainer.@"
	db "Begin your@", "adventure!@"
