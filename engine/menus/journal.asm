; Journal: a list of the player's missions, opened from the Start menu.
; Progress is read from the game's state (constants/journal_constants.asm);
; only the announced progress and the NEW marks are saved (wJournalSeen,
; wJournalUnread).

; mission record offsets (data/events/journal_missions.asm)
	rsreset
DEF MISSION_REGION  rb
DEF MISSION_TITLE   rw
DEF MISSION_DESC    rw
DEF MISSION_SUMMARY rw
DEF MISSION_START   rb 3
DEF MISSION_NSTEPS  rb
DEF MISSION_STEPS   rb
	rsreset
DEF MSTEP_CHECK rb 3
DEF MSTEP_TEXT  rw
DEF MSTEP_NEXT  rw
DEF MSTEP_LENGTH EQU _RS

; tiles in vTiles2 (gfx/journal/journal.png)
	const_def
	const JT_BOX_DONE      ; a done step's box on the mission page
	const JT_STRIPE_TOP    ; the left edge of a mission's two list rows
	const JT_STRIPE_BOTTOM
	const JT_SQUARE_DONE   ; a step
	const JT_SQUARE
	const JT_DOT           ; a mission with news
DEF NUM_JOURNAL_TILES EQU const_value

; BG palettes (JournalPalettes)
	const_def
	const JOURNALPAL_TEXT   ; 0 frame and text
	const JOURNALPAL_GRAY   ; 1 the other tab, region names, unknown steps
	const JOURNALPAL_BAND   ; 2 the mission page's region band and done boxes (Journal_LoadBandPalette)
	const JOURNALPAL_BAR    ; 3 the title bar
	const JOURNALPAL_JOHTO  ; 4 a mission's rows, per MREGION_*
	const JOURNALPAL_KANTO
	const JOURNALPAL_HOENN
	const JOURNALPAL_WORLD
DEF NUM_JOURNAL_PALS EQU const_value

Journal_GetMission:
; a = MISSION_* -> hl = its record
	ld e, a
	ld d, 0
	ld hl, JournalMissions
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

Journal_RunCheck:
; hl = a check (db MC_*; dw argument) -> carry if it passes; hl after it
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	push hl
	ld a, c
	ld hl, .Checks
	call JumpTable
	pop hl
	ret

.Checks:
; entries correspond to MC_* constants
	table_width 2
	dw .None
	dw .Event
	dw .NotEvent
	dw .Engine
	dw .JohtoBadges
	dw .KantoBadges
	dw .HoennBadges
	dw .Badges
	dw .Item
	dw .HallOfFame
	dw .Rematch
	dw .Tower
	dw .Defenses
	dw .Caught
	dw .Call
	assert_table_length NUM_MISSION_CHECKS

.None:
	scf
	ret

.Event:
	ld b, CHECK_FLAG
	call EventFlagAction
.c_nonzero
	ld a, c
	and a
	ret z
	scf
	ret

.NotEvent:
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	ret nz
	scf
	ret

.Engine:
	ld b, CHECK_FLAG
	farcall EngineFlagAction
	jr .c_nonzero

.JohtoBadges:
	ld hl, wJohtoBadges
	ld b, NUM_JOHTO_BADGES / 8
	jr .count_badges

.KantoBadges:
	ld hl, wKantoBadges
	ld b, NUM_KANTO_BADGES / 8
	jr .count_badges

.HoennBadges:
	ld hl, wHoennBadges
	ld b, NUM_HOENN_BADGES / 8
	jr .count_badges

.Badges:
	ld hl, wBadges
	ld b, (NUM_JOHTO_BADGES + NUM_KANTO_BADGES + NUM_HOENN_BADGES) / 8
.count_badges
	push de
	call CountSetBits
	pop de
.at_least_e
; carry if a >= e
	cp e
	ccf
	ret

.Item:
	ld h, d
	ld l, e
	call GetItemIDFromIndex
	ld [wCurItem], a
	ld hl, wNumItems
	jmp CheckItem

.HallOfFame:
	ld hl, wHallOfFameCounts
	jr .league_nonzero

.Rematch:
	ld hl, wLeagueRematchWins
.league_nonzero
	ld d, 0
	add hl, de
	ld a, BANK(wSaveExtension)
	call GetFarWRAMByte
	and a
	ret z
	scf
	ret

.Tower:
	ld hl, wTowerBestStreak
	jr .word_at_least_de

.Caught:
	call CheckCaughtMonIndex
	jr .c_nonzero_far

.Call:
	ld h, d
	ld l, e
	jp hl

.c_nonzero_far
	ld a, c
	and a
	ret z
	scf
	ret

.Defenses:
	ld hl, wTitleDefenses
.word_at_least_de
; carry if the big-endian word at hl (save extension) >= de
	ld a, BANK(wSaveExtension)
	call GetFarWRAMByte
	cp d
	jr nz, .high_differs
	inc hl
	ld a, BANK(wSaveExtension)
	call GetFarWRAMByte
	cp e
.high_differs
	ccf
	ret

Journal_CountFlags:
; hl = event flags (dw, ending with -1) -> a = how many are set
	ld c, 0
.loop
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	and e
	inc a
	jr z, .done
	push bc
	push hl
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	pop hl
	pop bc
	and a
	jr z, .loop
	inc c
	jr .loop

.done
	ld a, c
	ret

Journal_EvalMission:
; a = MISSION_* -> a = MISSION_STARTED_F | MISSION_DONE_F | steps done
	call Journal_GetMission
	ld bc, MISSION_START
	add hl, bc
	call Journal_RunCheck
	ld a, 0
	jr nc, .not_started
	ld a, 1 << MISSION_STARTED_F
.not_started
	ld [wJournalEvalResult], a
	ld a, [hli] ; steps
	ld [wJournalEvalSteps], a
	ld b, a
	ld c, 0 ; steps done
.loop
	push bc
	call Journal_RunCheck
	pop bc
	jr nc, .not_done
	inc c
.not_done
	ld de, MSTEP_LENGTH - MSTEP_TEXT
	add hl, de
	dec b
	jr nz, .loop
	ld a, [wJournalEvalResult]
	or c
	ld b, a
	ld a, [wJournalEvalSteps]
	cp c
	jr nz, .not_all
	set MISSION_DONE_F, b
.not_all
	ld a, b
	ret

Journal_EvalAll:
; fill wJournalState
	ld hl, wJournalState
	xor a
.loop
	push hl
	push af
	call Journal_EvalMission
	ld b, a
	pop af
	pop hl
	ld [hl], b
	inc hl
	inc a
	cp NUM_MISSIONS
	jr nz, .loop
	ret

Journal_AnyStarted::
; nz if any mission has started (the Start menu shows the Journal then)
	xor a
.loop
	push af
	call Journal_EvalMission
	ld b, a
	pop af
	bit MISSION_STARTED_F, b
	ret nz
	inc a
	cp NUM_MISSIONS
	jr nz, .loop
	xor a
	ret

Journal_CheckUpdates::
; Announce new progress: for each mission whose progress (0: not started,
; else 1 + steps done) is above the announced one, save it and mark the
; mission NEW. Returns carry if any mission moved on.
	call Journal_EvalAll
	xor a
	ld [wJournalEvalResult], a ; any update
	ld c, 0
.loop
	ld hl, wJournalState
	ld b, 0
	add hl, bc
	ld a, [hl]
	bit MISSION_STARTED_F, a
	ld b, 0
	jr z, .got_progress
	and MISSION_STEPS_MASK
	inc a
	ld b, a
.got_progress
; the announced progress
	push bc
	call Journal_GetSeen
	pop bc
	cp b
	jr nc, .next ; no new progress (or less: a flag was cleared)
	ld a, b
	push bc
	call Journal_SetSeen
	pop bc
	push bc
	ld b, SET_FLAG
	call Journal_UnreadAction
	pop bc
	ld a, TRUE
	ld [wJournalEvalResult], a
.next
	inc c
	ld a, c
	cp NUM_MISSIONS
	jr nz, .loop
	ld a, [wJournalEvalResult]
	and a
	ret z
	scf
	ret

Journal_OverworldCheck::
; With the player free again after a script, a battle or a map change: check
; the journal for news, and show the banner once no map name sign is up.
	ld hl, wMapNameSignFlags
	bit JOURNAL_BANNER_WAITING, [hl]
	jr nz, .waiting
	bit JOURNAL_CHECK_PENDING, [hl]
	ret z
	res JOURNAL_CHECK_PENDING, [hl]
	call Journal_CheckUpdates
	ret nc
	ld hl, wMapNameSignFlags
	set JOURNAL_BANNER_WAITING, [hl]
.waiting
	ld a, [wLandmarkSignTimer]
	and a
	ret nz
	res JOURNAL_BANNER_WAITING, [hl]
	set JOURNAL_BANNER, [hl]
	ld a, MAPSIGNSTAGE_2_LOADGFX
	ld [wLandmarkSignTimer], a
	ld de, SFX_REGISTER_PHONE_NUMBER
	jmp PlaySFX

Journal_GetSeen:
; c = MISSION_* -> a = its announced progress
	call Journal_SeenAddress
	ld a, BANK(wJournalSeen)
	call GetFarWRAMByte
	bit 0, c
	jr z, .low
	swap a
.low
	and $f
	ret

Journal_SetSeen:
; c = MISSION_*, a = progress
	and $f
	ld b, a
	call Journal_SeenAddress
	ldh a, [rSVBK]
	push af
	ld a, BANK(wJournalSeen)
	ldh [rSVBK], a
	ld a, [hl]
	bit 0, c
	jr nz, .high
	and $f0
	or b
	jr .write
.high
	and $f
	swap b
	or b
.write
	ld [hl], a
	pop af
	ldh [rSVBK], a
	ret

Journal_SeenAddress:
; c = MISSION_* -> hl = its nibble's byte
	ld a, c
	ld hl, wJournalSeen
	cp JOURNAL_SEEN_MISSIONS
	jr c, .got_array
	sub JOURNAL_SEEN_MISSIONS
	ld hl, wJournalSeen2
.got_array
	srl a
	ld e, a
	ld d, 0
	add hl, de
	ret

Journal_UnreadAction:
; c = MISSION_*, b = RESET_FLAG, SET_FLAG or CHECK_FLAG (result in c)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wJournalUnread)
	ldh [rSVBK], a
	ld e, c
	ld d, 0
	ld hl, wJournalUnread
	call FlagAction
	pop af
	ldh [rSVBK], a
	ret

; The journal screen ----------------------------------------------------------

Journal::
	ld a, [wStateFlags]
	push af
	xor a
	ld [wStateFlags], a
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]

	call ClearBGPalettes
	call ClearSprites
	call ClearTilemap
	call DisableLCD
	ld hl, JournalGFX
	ld de, vTiles2
	ld bc, NUM_JOURNAL_TILES tiles
	ld a, BANK(JournalGFX)
	call FarCopyBytes
	call EnableLCD
	call Journal_LoadPalettes

	call Journal_CheckUpdates ; also marks news not announced yet
	xor a
	ld [wJournalTab], a
	ld [wJournalRegion], a ; JOURNALREGION_ALL
	ld [wJournalCursor], a
	ld [wJournalScroll], a
	call Journal_BuildList
	call Journal_DrawList

.loop
	call JoyTextDelay
	ldh a, [hJoyLast]
	ld b, a
	and B_BUTTON | START
	jmp nz, .quit
	ld a, b
	and A_BUTTON
	jmp nz, .open
	ld a, b
	and SELECT
	jr nz, .switch_tab
	ld a, b
	and D_LEFT
	jr nz, .region_left
	ld a, b
	and D_RIGHT
	jr nz, .region_right
	ld a, b
	and D_UP
	jr nz, .up
	ld a, b
	and D_DOWN
	jr nz, .down
	call DelayFrame
	jr .loop

.region_left
	ld a, [wJournalRegion]
	and a
	jr nz, .previous_region
	ld a, NUM_JOURNAL_REGIONS
.previous_region
	dec a
	jr .new_list

.region_right
	ld a, [wJournalRegion]
	inc a
	cp NUM_JOURNAL_REGIONS
	jr c, .new_list
	xor a
.new_list
	ld [wJournalRegion], a
	jr .reset_list

.switch_tab
	ld a, [wJournalTab]
	xor 1
	ld [wJournalTab], a
.reset_list
	xor a
	ld [wJournalCursor], a
	ld [wJournalScroll], a
	call Journal_BuildList
	ld de, SFX_MENU
	call PlaySFX
	call Journal_DrawList
	jr .loop

.up
	ld hl, wJournalCursor
	ld a, [hl]
	and a
	jr z, .loop
	dec [hl]
	ld hl, wJournalScroll
	cp [hl]
	jr nz, .moved
	dec [hl] ; the cursor was on the top row: scroll
	jr .moved

.down
	ld hl, wJournalCursor
	ld a, [wJournalCount]
	dec a
	cp [hl]
	jr z, .loop
	jmp c, .loop
	inc [hl]
	ld a, [hl]
	ld hl, wJournalScroll
	sub [hl]
	cp JOURNAL_LIST_ROWS
	jr c, .moved
	inc [hl] ; past the bottom row: scroll
.moved
	call Journal_DrawList
	jmp .loop

.open
	ld a, [wJournalCount]
	and a
	jmp z, .loop
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	ld a, [wJournalCursor]
	ld c, a
	ld b, 0
	ld hl, wJournalList
	add hl, bc
	ld a, [hl]
	ld [wJournalMission], a
	ld c, a
	ld b, RESET_FLAG
	call Journal_UnreadAction
	ld a, -1 ; the title
	ld [wJournalStepCursor], a
	call Journal_DrawDetail
.detail_loop
	call JoyTextDelay
	ldh a, [hJoyLast]
	ld b, a
	and A_BUTTON | B_BUTTON | START
	jr nz, .close_detail
	ld c, -1
	ld a, b
	and D_UP
	jr nz, .move_step
	ld c, 1
	ld a, b
	and D_DOWN
	jr nz, .move_step
	call DelayFrame
	jr .detail_loop

.move_step
	call Journal_MoveStep
	call Journal_DrawDetail
	jr .detail_loop

.close_detail
	ld de, SFX_MENU
	call PlaySFX
	call Journal_DrawList
	jmp .loop

.quit
; leave with BG map 0 shown, holding the current page
	ldh a, [rLCDC]
	bit rLCDC_BG_TILEMAP, a
	call nz, Journal_ShowPage
	pop af
	ld [wOptions], a
	pop af
	ld [wStateFlags], a
	ret

Journal_ShowPage:
	farjp Passport_ShowPage

Journal_LoadPalettes:
	ld hl, JournalPalettes
	ld de, wBGPals1
	ld bc, NUM_JOURNAL_PALS palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ld hl, JournalPalettes
	ld de, wBGPals2
	ld bc, NUM_JOURNAL_PALS palettes
	ld a, BANK(wBGPals2)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

DEF JOURNAL_JOHTO_RGB EQUS "22, 16, 28"
DEF JOURNAL_KANTO_RGB EQUS "12, 17, 24"
DEF JOURNAL_HOENN_RGB EQUS "31, 18, 06"
DEF JOURNAL_WORLD_RGB EQUS "08, 22, 10"

JournalPalettes:
; entries correspond to JOURNALPAL_* constants
	RGB 31, 31, 31,  18, 24, 31,  04, 08, 20,  00, 00, 00 ; text
	RGB 31, 31, 31,  18, 24, 31,  04, 08, 20,  16, 16, 16 ; gray
	RGB 31, 31, 31,  31, 31, 31,  02, 18, 04,  00, 00, 00 ; band
	RGB 00, 00, 00,  18, 24, 31,  04, 08, 20,  31, 31, 31 ; bar
; a region: its colour (stripe, done steps), red (news), black
	RGB 31, 31, 31,  {JOURNAL_JOHTO_RGB},  27, 06, 06,  00, 00, 00
	RGB 31, 31, 31,  {JOURNAL_KANTO_RGB},  27, 06, 06,  00, 00, 00
	RGB 31, 31, 31,  {JOURNAL_HOENN_RGB},  27, 06, 06,  00, 00, 00
	RGB 31, 31, 31,  {JOURNAL_WORLD_RGB},  27, 06, 06,  00, 00, 00

JournalBandPalettes:
; per MREGION_*: the region's colour as the background, white, green, black
	RGB {JOURNAL_JOHTO_RGB},  31, 31, 31,  02, 18, 04,  00, 00, 00
	RGB {JOURNAL_KANTO_RGB},  31, 31, 31,  02, 18, 04,  00, 00, 00
	RGB {JOURNAL_HOENN_RGB},  31, 31, 31,  02, 18, 04,  00, 00, 00
	RGB {JOURNAL_WORLD_RGB},  31, 31, 31,  02, 18, 04,  00, 00, 00

Journal_LoadBandPalette:
; a = MREGION_*
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, JournalBandPalettes
	add hl, de
	push hl
	ld de, wBGPals1 palette JOURNALPAL_BAND
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	pop hl
	ld de, wBGPals2 palette JOURNALPAL_BAND
	ld bc, 1 palettes
	ld a, BANK(wBGPals2)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

Journal_BuildList:
; wJournalList = the current tab's missions (started and not done, or done),
; in JournalOrder
	ld hl, wJournalList
	ld de, JournalOrder
	ld c, 0 ; count
.loop
	ld a, [de]
	inc de
	cp -1
	jr z, .done
	ld b, a ; mission
	push de
	push hl
	ld e, a
	ld d, 0
	ld hl, wJournalState
	add hl, de
	ld a, [hl]
	pop hl
	pop de
	bit MISSION_STARTED_F, a
	jr z, .loop
	and 1 << MISSION_DONE_F
	jr z, .active
	ld a, [wJournalTab]
	cp JOURNALTAB_DONE
	jr nz, .loop
	jr .add
.active
	ld a, [wJournalTab]
	cp JOURNALTAB_ACTIVE
	jr nz, .loop
.add
	call .InRegion
	jr nz, .loop
	ld [hl], b
	inc hl
	inc c
	jr .loop

.done
	ld a, c
	ld [wJournalCount], a
	ret

.InRegion:
; z if mission b is in the shown region. Preserves bc, de, hl.
	ld a, [wJournalRegion]
	and a ; JOURNALREGION_ALL
	ret z
	push bc
	push de
	push hl
	dec a
	push af
	ld a, b
	call Journal_GetMission
	pop af
	cp [hl] ; MISSION_REGION
	pop hl
	pop de
	pop bc
	ret

Journal_ClearScreen:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, " "
	rst ByteFill
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, JOURNALPAL_TEXT
	rst ByteFill
	ret

Journal_DrawList:
	call Journal_ClearScreen
; the title bar: the screen's name and the region filter
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH
	ld a, JOURNALPAL_BAR
	rst ByteFill
	hlcoord 1, 0
	ld de, JournalTitleText
	rst PlaceString
	hlcoord 10, 0
	ld [hl], "◂"
	hlcoord 18, 0
	ld [hl], "▶"
	ld a, [wJournalRegion]
	ld e, a
	ld d, 0
	ld hl, JournalRegionFilterTexts
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 12, 0
	rst PlaceString
; the tabs
	hlcoord 2, 1
	ld de, JournalActiveText
	rst PlaceString
	hlcoord 10, 1
	ld de, JournalDoneText
	rst PlaceString
	ld a, [wJournalTab]
	and a ; JOURNALTAB_ACTIVE
	hlcoord 10, 1, wAttrmap
	jr z, .gray_tab
	hlcoord 2, 1, wAttrmap
.gray_tab
	ld bc, 6
	ld a, JOURNALPAL_GRAY
	rst ByteFill
; the list: two rows per mission
	ld a, [wJournalCount]
	and a
	jr nz, .rows
	hlcoord 2, 3
	ld de, JournalNoneText
	rst PlaceString
	jr .preview_box

.rows
	ld a, [wJournalScroll]
	ld c, a
	ld b, 0
	ld hl, wJournalList
	add hl, bc
	ld d, h
	ld e, l ; de = the first shown mission
	hlcoord 0, 2
	ld b, 0 ; row
.row
	ld a, [wJournalScroll]
	add b
	ld c, a
	ld a, [wJournalCount]
	cp c
	jr z, .rows_done
	push bc
	push de
	push hl
	ld a, [de]
	call Journal_DrawListRow
	pop hl
	pop de
	pop bc
	inc de
	push bc
	ld bc, 2 * SCREEN_WIDTH
	add hl, bc
	pop bc
	inc b
	ld a, b
	cp JOURNAL_LIST_ROWS
	jr nz, .row
.rows_done
; the cursor
	ld a, [wJournalScroll]
	ld b, a
	ld a, [wJournalCursor]
	sub b
	ld bc, 2 * SCREEN_WIDTH
	hlcoord 1, 2
	and a
	jr z, .got_cursor
.cursor_row
	add hl, bc
	dec a
	jr nz, .cursor_row
.got_cursor
	ld [hl], "▶"
; arrows at the right where missions are hidden
	ld a, [wJournalScroll]
	and a
	jr z, .no_up
	hlcoord SCREEN_WIDTH - 1, 2
	ld [hl], "▲"
.no_up
	ld a, [wJournalScroll]
	add JOURNAL_LIST_ROWS
	ld b, a
	ld a, [wJournalCount]
	cp b
	jr z, .no_down
	jr c, .no_down
	hlcoord SCREEN_WIDTH - 1, 2 * JOURNAL_LIST_ROWS + 1
	ld [hl], "▼"
.no_down
.preview_box
	hlcoord 0, 12
	lb bc, 4, SCREEN_WIDTH - 2
	call TextboxBorder
	ld a, [wJournalCount]
	and a
	jr z, .show
	call Journal_DrawPreview
.show
	jmp Journal_ShowPage

Journal_DrawListRow:
; a = MISSION_*, hl = the left end of its two rows: a stripe in the region's
; colour, the title and a dot for news; below, the region and a square per step
	push af
	push hl
	call Journal_GetMission
	ld a, [hli] ; MISSION_REGION
	ld b, a
	ld a, [hli] ; MISSION_TITLE
	ld e, a
	ld d, [hl]
	pop hl
	push hl
	push bc
	push de
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld a, b
	add JOURNALPAL_JOHTO
	ld bc, 2 * SCREEN_WIDTH
	rst ByteFill
	pop hl
	ld [hl], JT_STRIPE_TOP
	inc hl
	inc hl
	pop de
	rst PlaceString
	pop bc ; b = region
	pop hl
	push hl
	ld de, SCREEN_WIDTH
	add hl, de
	ld [hl], JT_STRIPE_BOTTOM
	inc hl
	inc hl
	push hl
	ld e, b
	ld d, 0
	ld hl, JournalRegionTexts
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	pop hl
	push hl
	rst PlaceString
	pop hl
	push hl
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld bc, 5
	ld a, JOURNALPAL_GRAY
	rst ByteFill
	pop hl
	ld bc, 7
	add hl, bc
	pop de ; the rows
	pop af ; mission
	push af
	push de
	call Journal_DrawSquares
	pop hl
	pop af
	ld c, a
	push hl
	ld b, CHECK_FLAG
	call Journal_UnreadAction
	pop hl
	ld a, c
	and a
	ret z
	ld bc, SCREEN_WIDTH - 2
	add hl, bc
	ld [hl], JT_DOT
	ret

Journal_DrawSquares:
; a = MISSION_*, hl = where: a square per step, the done ones filled
	push hl
	ld c, a
	ld b, 0
	ld hl, wJournalState
	add hl, bc
	ld a, [hl]
	and MISSION_STEPS_MASK
	push af
	ld a, c
	call Journal_GetMission
	ld bc, MISSION_NSTEPS
	add hl, bc
	ld b, [hl]
	pop af
	ld c, a ; steps done
	pop hl
.square
	ld a, c
	and a
	ld a, JT_SQUARE
	jr z, .put_square
	dec c
	ld a, JT_SQUARE_DONE
.put_square
	ld [hli], a
	dec b
	jr nz, .square
	ret

Journal_DrawPreview:
; the highlighted mission: its next step, or its summary once done
	ld a, [wJournalCursor]
	ld c, a
	ld b, 0
	ld hl, wJournalList
	add hl, bc
	ld a, [hl]
	ld c, a
	ld hl, wJournalState
	add hl, bc
	ld b, [hl]
	push bc
	ld a, c
	call Journal_GetMission
	pop bc
	bit MISSION_DONE_F, b
	jr z, .next_step
	ld de, MISSION_SUMMARY
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 1, 13
	rst PlaceString
	hlcoord 10, 16
	ld de, JournalCompleteText
	rst PlaceString
	ret

.next_step
; the first step not done
	push bc
	ld a, c
	call Journal_FirstOpenStep ; hl = the step
	ld de, MSTEP_NEXT
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 1, 14
	rst PlaceString
	pop bc
	hlcoord 1, 13
	ld de, JournalNextText
	rst PlaceString
	hlcoord 1, 13, wAttrmap
	ld bc, 5
	ld a, JOURNALPAL_GRAY
	rst ByteFill
	ret

Journal_FirstOpenStep:
; a = MISSION_* -> a = the index of its first step not done, hl = that step
; (the last step if all are done)
	call Journal_GetMission
	ld bc, MISSION_NSTEPS
	add hl, bc
	ld a, [hli]
	ld b, a
	ld c, 0
.loop
	push hl
	push bc
	call Journal_RunCheck
	pop bc
	pop hl
	jr nc, .found
	inc c
	ld a, c
	cp b
	jr z, .last
	ld de, MSTEP_LENGTH
	add hl, de
	jr .loop

.last
	dec c
	ld de, -MSTEP_LENGTH
	add hl, de
.found
	ld a, c
	ret

Journal_MoveStep:
; c = -1 or 1: moves the mission page's cursor to the next named step that way,
; if there is one; the title is above the first step
	ld a, [wJournalStepCursor]
	ld b, a
.next
	ld a, b
	add c
	ld b, a
	cp MAX_MISSION_STEPS
	jr c, .step
	inc a
	ret nz ; past the last step
	ld a, -1
	ld [wJournalStepCursor], a
	ret

.step
	ld a, [wJournalStepsShown]
	ld e, b
	inc e
.shift
	rrca
	dec e
	jr nz, .shift
	jr nc, .next
	ld a, b
	ld [wJournalStepCursor], a
	ret

Journal_DrawDetail:
	call Journal_ClearScreen
	xor a
	ld [wJournalStepsShown], a
	ld a, [wJournalMission]
	call Journal_GetMission
	push hl
	ld a, [hl] ; MISSION_REGION
	call Journal_LoadBandPalette
; the title bar, and a band in the region's colour with its name and the steps
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH
	ld a, JOURNALPAL_BAR
	rst ByteFill
	hlcoord 0, 1, wAttrmap
	ld bc, SCREEN_WIDTH
	ld a, JOURNALPAL_BAND
	rst ByteFill
	pop hl
	push hl
	inc hl ; MISSION_TITLE
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 1, 0
	rst PlaceString
	pop hl
	push hl
	ld a, [hl] ; MISSION_REGION
	ld e, a
	ld d, 0
	ld hl, JournalRegionTexts
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 1, 1
	rst PlaceString
	ld a, [wJournalMission]
	hlcoord 8, 1
	call Journal_DrawSquares
; the steps, each with a box: done ones ticked and gray, later ones than the
; first open one hidden (except in JournalAllStepsMissions)
	pop hl
	push hl
	ld bc, MISSION_NSTEPS
	add hl, bc
	ld a, [hli]
	ld b, a
	ld c, 0 ; step
	ld a, TRUE
	ld [wJournalEvalResult], a ; the current step is still to come
	decoord 0, 3
.step
	push bc
	push de
	push hl
	call Journal_RunCheck
	pop hl
	pop de
	push hl
	push de
	jr c, .step_done
	ld a, [wJournalEvalResult]
	and a
	jr z, .step_hidden
	xor a
	ld [wJournalEvalResult], a
	inc de
	ld a, JT_SQUARE
	ld [de], a
	jr .step_text

.step_hidden
	push de
	ld a, [wJournalMission]
	ld hl, JournalAllStepsMissions
	ld de, 1
	call IsInArray
	pop de
	jr nc, .step_unknown
; this mission names every step from the start
	inc de
	ld a, JT_SQUARE
	ld [de], a
	jr .step_text

.step_unknown
	inc de
	ld a, JT_SQUARE
	ld [de], a
	call .Gray
	inc de
	inc de
	ld h, d
	ld l, e
	ld de, JournalUnknownText
	rst PlaceString
	jr .step_next

.step_done
	inc de
	ld a, JT_BOX_DONE
	ld [de], a
	call .Gray
	ld hl, wAttrmap - wTilemap
	add hl, de
	ld [hl], JOURNALPAL_BAND
.step_text
; a named step: the cursor can go to it
	ld hl, sp+4
	ld b, [hl] ; the step
	inc b
	xor a
	scf
.step_flag
	rla
	dec b
	jr nz, .step_flag
	ld hl, wJournalStepsShown
	or [hl]
	ld [hl], a
	inc de
	inc de
	ld hl, sp+2
	ld a, [hli]
	ld h, [hl]
	ld l, a ; the step
	ld bc, MSTEP_TEXT
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl
	ld h, d
	ld l, e
	pop de
	rst PlaceString
.step_next
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld bc, MSTEP_LENGTH
	add hl, bc
	pop bc
	inc c
	ld a, c
	cp b
	jmp nz, .step
; the cursor: by the title, or by a step
	ld a, [wJournalStepCursor]
	hlcoord 0, 0
	cp -1
	jr z, .got_cursor
	hlcoord 0, 3
	ld bc, SCREEN_WIDTH
	and a
	jr z, .got_cursor
.cursor_row
	add hl, bc
	dec a
	jr nz, .cursor_row
.got_cursor
	ld [hl], "▶"
; the description for the title, or the highlighted step's hint, a row apart
	hlcoord 0, 11
	lb bc, 5, SCREEN_WIDTH - 2
	call TextboxBorder
	pop hl
	ld a, [wJournalStepCursor]
	cp -1
	ld bc, MISSION_DESC
	jr z, .got_text
	ld bc, MISSION_STEPS
	add hl, bc
	ld bc, MSTEP_LENGTH
	and a
	jr z, .got_step
.hint_step
	add hl, bc
	dec a
	jr nz, .hint_step
.got_step
	ld bc, MSTEP_NEXT
.got_text
	add hl, bc
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld hl, wStringBuffer1
.copy
	ld a, [de]
	inc de
	cp "<LF>"
	jr nz, .copy_char
	ld a, "<NEXT>"
.copy_char
	ld [hli], a
	cp "@"
	jr nz, .copy
	hlcoord 1, 12
	ld de, wStringBuffer1
	rst PlaceString
	jmp Journal_ShowPage

.Gray:
; the box at de and the text after it in gray
	push de
	ld hl, wAttrmap - wTilemap
	add hl, de
	ld bc, SCREEN_WIDTH - 2
	ld a, JOURNALPAL_GRAY
	rst ByteFill
	pop de
	ret

JournalActiveText:   db "Active@"
JournalDoneText:     db "Done@"
JournalNoneText:     db "No missions yet.@"
JournalCompleteText: db "Complete!@"
JournalNextText:     db "Next:@"
JournalTitleText:    db "Journal@"
JournalUnknownText:  db "???@"

JournalRegionFilterTexts:
; entries correspond to JOURNALREGION_* (all, then MREGION_* + 1)
	table_width 2
	dw .All
	dw .Johto
	dw .Kanto
	dw .Hoenn
	dw .World
	assert_table_length NUM_JOURNAL_REGIONS
.All:   db " All@"
.Johto: db "Johto@"
.Kanto: db "Kanto@"
.Hoenn: db "Hoenn@"
.World: db "World@"

JournalRegionTexts:
; entries correspond to MREGION_* constants
	table_width 2
	dw .Johto
	dw .Kanto
	dw .Hoenn
	dw .World
	assert_table_length NUM_MISSION_REGIONS
.Johto: db "Johto@"
.Kanto: db "Kanto@"
.Hoenn: db "Hoenn@"
.World: db "World@"

JournalGFX: INCBIN "gfx/journal/journal.2bpp"

INCLUDE "data/events/journal_missions.asm"
