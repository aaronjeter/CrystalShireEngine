; Journal: a list of the player's missions, opened from the Start menu.
; Progress is read from the game's state (constants/journal_constants.asm);
; saved: the announced progress and the NEW marks (wJournalSeen,
; wJournalUnread), the offers' answers (wJournalStatus, JournalOffers) and the
; pinned mission (wJournalPinned), the rewards collected (wJournalStatus,
; JournalRewards) and the counters (wJournalCounters, JournalCounters).

; JournalRewards entries (data/events/journal_missions.asm)
	rsreset
DEF JOURNAL_REWARD_MISSION rb
DEF JOURNAL_REWARD_KIND    rb ; JREWARD_*, with JREWARD_AUTO
DEF JOURNAL_REWARD_ARG     rw
DEF JOURNAL_REWARD_COUNT   rb
DEF JOURNAL_REWARD_NAME    rw ; "Ability Patch", "5 BP"
DEF JOURNAL_REWARD_WHERE   rw ; the preview's line: who to see
DEF JOURNAL_REWARD_LENGTH EQU _RS

; JournalCounters entries
	rsreset
DEF JOURNAL_COUNTER_KIND    rb ; JCOUNT_*
DEF JOURNAL_COUNTER_MISSION rb ; it counts while this mission is in progress
DEF JOURNAL_COUNTER_ARG     rw
DEF JOURNAL_COUNTER_LENGTH EQU _RS

; JournalOffers entries (data/events/journal_missions.asm)
	rsreset
DEF JOURNAL_OFFER_MISSION rb
DEF JOURNAL_OFFER_TAKEN   rb 3 ; a check: taken without the offer
DEF JOURNAL_OFFER_OFFERED rb 3 ; a check: offered by the game's own flags
DEF JOURNAL_OFFER_HINT    rw   ; the preview's text while it's only offered
DEF JOURNAL_OFFER_LENGTH EQU _RS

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
	const JT_PIN           ; the pinned mission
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

Journal_GetMission::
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
	dw .Counter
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

.Counter:
	ld a, e
	call Journal_GetCounter
	ld e, d
	jr .at_least_e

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
; a = MISSION_* -> a = MISSION_STARTED_F | MISSION_DONE_F | MISSION_OFFERED_F |
; steps done
	ld [wJournalEvalMission], a
	call Journal_StartState
	ld [wJournalEvalResult], a
	ld a, [wJournalEvalMission]
	call Journal_GetMission
	ld bc, MISSION_NSTEPS
	add hl, bc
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
	bit MISSION_OFFERED_F, b
	jr nz, .not_all ; an offer not taken is never done
	push bc
	ld a, [wJournalEvalMission]
	call Journal_RewardWaiting
	pop bc
	jr c, .reward
	set MISSION_DONE_F, b
	jr .not_all
.reward
	set MISSION_REWARD_F, b ; it stays in progress until the reward is collected
.not_all
	ld a, b
	ret

Journal_StartState:
; a = MISSION_* -> a = 0 (not started), MISSION_STARTED_F, or with
; MISSION_OFFERED_F too. A mission in JournalOffers starts when it's offered or
; taken (its status, or its own checks); the others with their start check.
	push af
	call Journal_FindOffer
	jr c, .offer
	pop af
	call Journal_GetMission
	ld bc, MISSION_START
	add hl, bc
	call Journal_RunCheck
	ld a, 0
	ret nc
	ld a, 1 << MISSION_STARTED_F
	ret

.offer
	pop af
	ld c, a
	push hl
	call Journal_GetStatus
	pop hl
	cp JSTATUS_TAKEN
	jr nc, .started ; taken, or its reward collected
	ld b, a
	push bc
	call Journal_RunCheck ; taken without the offer (an old save, another way in)
	pop bc
	jr c, .started
	ld a, b
	cp JSTATUS_OFFERED
	jr z, .offered
	call Journal_RunCheck ; offered by the game's own flags
	jr c, .offered
	xor a
	ret

.offered
	ld a, 1 << MISSION_STARTED_F | 1 << MISSION_OFFERED_F
	ret

.started
	ld a, 1 << MISSION_STARTED_F
	ret

Journal_FindOffer:
; a = MISSION_* -> carry and hl = its JournalOffers entry (after the mission), if
; it has one
	ld e, a
	ld hl, JournalOffers
.loop
	ld a, [hli]
	cp -1
	ret z ; nc
	cp e
	jr z, .found
	ld bc, JOURNAL_OFFER_LENGTH - 1
	add hl, bc
	jr .loop

.found
	scf
	ret

Journal_StatusAddress:
; c = MISSION_* -> hl = its wJournalStatus byte, e = its bits' shift (0-6)
	ld a, c
	and %11
	add a
	ld e, a
	ld a, c
	srl a
	srl a
	ld hl, wJournalStatus
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ret

Journal_GetStatus:
; c = MISSION_* -> a = its JSTATUS_*. Preserves bc.
	call Journal_StatusAddress
	ld a, BANK(wJournalStatus)
	call GetFarWRAMByte
	inc e
.shift
	dec e
	jr z, .got
	rrca
	jr .shift
.got
	and %11
	ret

Journal_SetStatus:
; c = MISSION_*, a = JSTATUS_*. Preserves bc.
	push bc
	ld b, a
	call Journal_StatusAddress
	ld d, %11
.shift
	ld a, e
	and a
	jr z, .shifted
	sla b
	sla d
	dec e
	jr .shift
.shifted
	ldh a, [rSVBK]
	push af
	ld a, BANK(wJournalStatus)
	ldh [rSVBK], a
	ld a, d
	cpl
	and [hl]
	or b
	ld [hl], a
	pop af
	ldh [rSVBK], a
	pop bc
	ret

Journal_FindReward:
; a = MISSION_* -> carry and hl = its JournalRewards entry (after the mission), if
; it has one
	ld e, a
	ld hl, JournalRewards
.loop
	ld a, [hli]
	cp -1
	ret z ; nc
	cp e
	jr z, .found
	ld bc, JOURNAL_REWARD_LENGTH - 1
	add hl, bc
	jr .loop

.found
	scf
	ret

Journal_RewardWaiting:
; a = MISSION_* (every step done) -> carry if it has a reward not yet collected
	ld c, a
	push bc
	call Journal_FindReward
	pop bc
	ret nc
	call Journal_GetStatus
	cp JSTATUS_COLLECTED
	ret z ; nc
	scf
	ret

Journal_CounterAddress:
; a = counter -> hl = its wJournalCounters byte
	add LOW(wJournalCounters)
	ld l, a
	adc HIGH(wJournalCounters)
	sub l
	ld h, a
	ret

Journal_GetCounter:
; a = counter -> a = its count. Preserves bc and de.
	push hl
	call Journal_CounterAddress
	ld a, BANK(wJournalCounters)
	call GetFarWRAMByte
	pop hl
	ret

Journal_GetPinned:
; a = the pinned mission, or -1. Preserves bc, de, hl.
	push hl
	ld hl, wJournalPinned
	ld a, BANK(wJournalPinned)
	call GetFarWRAMByte
	pop hl
	dec a
	ret

Journal_SetPinned:
; a = the mission to pin, or -1. Preserves c, de and hl.
	inc a
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wJournalPinned)
	ldh [rSVBK], a
	ld a, b
	ld [wJournalPinned], a
	pop af
	ldh [rSVBK], a
	ret

Journal_PinnedActive:
; a = the pinned mission if it's started (offered counts) and not done; carry
; if there's none such. Uses wJournalEvalResult.
	call Journal_GetPinned
	cp -1
	scf
	ret z
	push af
	call Journal_EvalMission
	ld b, a
	pop af
	bit MISSION_STARTED_F, b
	scf
	ret z
	bit MISSION_DONE_F, b
	scf
	ret nz
	and a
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
	ld hl, wJournalEvalResult
	set 0, [hl] ; any update
	call Journal_GetPinned
	cp c
	jr nz, .next
	set 1, [hl] ; the pinned mission's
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
	ld a, [wJournalEvalResult]
	add a
	ld b, a ; bit 1: any update; bit 2: the pinned mission's
	push bc
	call Journal_AutoRewards ; carry if one was paid
	pop bc
	ld hl, wMapNameSignFlags
	jr c, .banner
	bit 1, b
	ret z ; nothing new
.banner
	set JOURNAL_BANNER_WAITING, [hl]
	bit 2, b
	jr z, .waiting
	set JOURNAL_BANNER_PIN, [hl] ; the pinned mission moved on: show its title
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

Journal_AutoRewards:
; Pay the automatic rewards (JREWARD_AUTO) of missions with every step done.
; Returns carry if any was paid. An item waits while the Pack has no room.
	ld hl, JournalRewards
	and a
	push af
.loop
	ld a, [hli]
	cp -1
	jr z, .done
	ld c, a
	ld a, [hl] ; JOURNAL_REWARD_KIND
	bit JREWARD_AUTO_F, a
	jr z, .next
	push hl
	ld a, c
	push bc
	call Journal_EvalMission
	pop bc
	pop hl
	bit MISSION_REWARD_F, a
	jr z, .next
	push hl
	push bc
	dec hl
	call Journal_PayReward
	pop bc
	pop hl
	jr nc, .next ; no room
	push hl
	ld a, JSTATUS_COLLECTED
	call Journal_SetStatus
	pop hl
	pop af
	scf
	push af
.next
	ld bc, JOURNAL_REWARD_LENGTH - 1
	add hl, bc
	jr .loop

.done
	pop af
	ret

Journal_PayReward:
; hl = a JournalRewards entry: pay its item, money or BP. Returns carry if paid
; (no carry: the Pack has no room for the item).
	inc hl
	ld a, [hli] ; JOURNAL_REWARD_KIND
	and ~JREWARD_AUTO
	ld e, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a ; bc = JOURNAL_REWARD_ARG
	ld d, [hl] ; JOURNAL_REWARD_COUNT
	ld a, e
	cp JREWARD_MONEY
	jr z, .money
	cp JREWARD_BP
	jr z, .bp
; an item
	push de
	ld h, b
	ld l, c
	call GetItemIDFromIndex
	ld [wCurItem], a
	pop de
	ld a, d
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	jmp ReceiveItem

.money
	xor a
	ldh [hMoneyTemp], a
	ld a, b
	ldh [hMoneyTemp + 1], a
	ld a, c
	ldh [hMoneyTemp + 2], a
	ld bc, hMoneyTemp
	ld de, wMoney
	farcall GiveMoney
	scf
	ret

.bp
	ld a, [wScriptVar]
	push af
	ld a, c
	ld [wScriptVar], a
	farcall GiveBattlePoints
	pop af
	ld [wScriptVar], a
	scf
	ret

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
	cp 2
	jr c, .got_array
	sub 2
	ld hl, wJournalSeen3 ; (wMonFlagsFormat is between)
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
	; a pinned mission in progress: open its page (B goes to the list)
	ld a, [wJournalCount]
	and a
	jr z, .loop
	call Journal_GetPinned
	ld hl, wJournalList
	cp [hl]
	jmp z, .open

.loop
	call JoyTextDelay
	ldh a, [hJoyLast]
	ld b, a
	and B_BUTTON
	jmp nz, .quit
	ld a, b
	and A_BUTTON
	jmp nz, .open
	ld a, b
	and START
	jr nz, .pin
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

.pin
; Start: pin the highlighted mission, or unpin it (missions in progress only)
	ld a, [wJournalTab]
	and a ; JOURNALTAB_ACTIVE
	jr nz, .loop
	ld a, [wJournalCount]
	and a
	jr z, .loop
	ld a, [wJournalCursor]
	ld c, a
	ld b, 0
	ld hl, wJournalList
	add hl, bc
	call Journal_GetPinned
	cp [hl]
	ld a, -1
	jr z, .got_pin
	ld a, [hl]
.got_pin
	call Journal_SetPinned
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
	jp .loop

.up
	ld hl, wJournalCursor
	ld a, [hl]
	and a
	jp z, .loop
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
	jp z, .loop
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
	and A_BUTTON | B_BUTTON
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
	farcall MenuColorsOff
	pop af
	ld [wOptions], a
	pop af
	ld [wStateFlags], a
	ret

Journal_ShowPage:
	farjp JournalShowPage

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
; in JournalOrder, the pinned one first
	ld hl, wJournalList
	ld c, 0 ; count
	call Journal_GetPinned
	cp -1
	jr z, .all
	ld b, a
	ld de, .NoMore
	jr .check
.all
	ld de, JournalOrder
.loop
	ld a, [de]
	inc de
	cp -1
	jr z, .done
	ld b, a ; mission
	call Journal_GetPinned
	cp b
	jr z, .loop ; listed first already
.check
	ld a, b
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
	ld a, e
	cp LOW(.NoMore + 1)
	jr nz, .finished
	ld a, d
	cp HIGH(.NoMore + 1)
	jr z, .all ; the pinned one is checked: now the rest
.finished
	ld a, c
	ld [wJournalCount], a
	ret

.NoMore:
	db -1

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
	ld a, ' '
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
	ld [hl], '◂'
	hlcoord 18, 0
	ld [hl], '▶'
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
	ld [hl], '▶'
; arrows at the right where missions are hidden
	ld a, [wJournalScroll]
	and a
	jr z, .no_up
	hlcoord SCREEN_WIDTH - 1, 2
	ld [hl], '▲'
.no_up
	ld a, [wJournalScroll]
	add JOURNAL_LIST_ROWS
	ld b, a
	ld a, [wJournalCount]
	cp b
	jr z, .no_down
	jr c, .no_down
	hlcoord SCREEN_WIDTH - 1, 2 * JOURNAL_LIST_ROWS + 1
	ld [hl], '▼'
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
; colour, the title, a pin and a dot for news; below, the region and a square per
; step. An offered mission is gray, with "Offered" for its region.
	push af
	push hl
	ld c, a
	ld b, 0
	ld hl, wJournalState
	add hl, bc
	ld a, [hl]
	ld [wJournalEvalResult], a
	ld a, c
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
	ld a, [wJournalEvalResult]
	bit MISSION_OFFERED_F, a
	ld a, JOURNALPAL_GRAY
	jr nz, .got_pal
	ld a, b
	add JOURNALPAL_JOHTO
.got_pal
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
	ld a, [wJournalEvalResult]
	bit MISSION_OFFERED_F, a
	jr z, .got_region
	ld de, JournalOfferedText
.got_region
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
	ld b, a
	ld a, [wJournalEvalResult]
	bit MISSION_OFFERED_F, a ; "Offered" takes the squares' place
	ld a, b
	call z, Journal_DrawSquares
	pop hl
	pop af
	ld c, a
	; the pin, at the title's end
	push hl
	push bc
	call Journal_GetPinned
	cp c
	jr nz, .no_pin
	ld bc, SCREEN_WIDTH - 3
	add hl, bc
	ld [hl], JT_PIN
.no_pin
	pop bc
	pop hl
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
	bit MISSION_OFFERED_F, b
	jr nz, .offered
	bit MISSION_REWARD_F, b
	jr nz, .reward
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
; the first step not done (and its count, for a counter's)
	push bc
	ld a, c
	call Journal_FirstOpenStep ; hl = the step
	push hl
	call Journal_CountText
	jr nc, .no_count
	hlcoord 7, 13
	ld de, wStringBuffer2
	rst PlaceString
.no_count
	pop hl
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

.reward
; every step done: the reward, and who to see for it (JournalRewards)
	ld a, c
	call Journal_FindReward
	ld bc, JOURNAL_REWARD_NAME - 1
	add hl, bc
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	push hl
	hlcoord 1, 14
	rst PlaceString
	pop hl
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 1, 15
	rst PlaceString
	hlcoord 1, 13
	ld de, JournalRewardText
	rst PlaceString
	hlcoord 1, 13, wAttrmap
	ld bc, 7
	ld a, JOURNALPAL_GRAY
	rst ByteFill
	ret

.offered
; who to see to take it (JournalOffers)
	ld a, c
	call Journal_FindOffer
	ld bc, JOURNAL_OFFER_HINT - 1
	add hl, bc
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 1, 14
	rst PlaceString
	hlcoord 1, 13
	ld de, JournalOfferedText
	rst PlaceString
	hlcoord 1, 13, wAttrmap
	ld bc, 7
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
	ld [hl], '▶'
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
	ld h, [hl]
	ld l, a
	ld de, wStringBuffer1
	ldh a, [hROMBank]
	farcall HfCopyFarString
	ld hl, wStringBuffer1
.line_feeds
	ld a, [hl]
	cp '<LF>'
	jr nz, .next_char
	ld [hl], '<NEXT>'
.next_char
	inc hl
	cp '@'
	jr nz, .line_feeds
	hlcoord 1, 12
	ld de, wStringBuffer1
	rst PlaceString
	call Journal_DrawCounts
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

Journal_DrawCounts:
; the mission page: "n/X" at the end of each named counter step's row (its
; text must leave room)
	ld a, [wJournalMission]
	call Journal_GetMission
	ld bc, MISSION_NSTEPS
	add hl, bc
	ld a, [hli]
	ld b, a
	ld c, 0
	decoord 0, 3
.loop
	push bc
	push de
	push hl
	ld a, [wJournalStepsShown]
	inc c
.shift
	rrca
	dec c
	jr nz, .shift
	jr nc, .next ; not named
	call Journal_CountText
	jr nc, .next
	pop hl
	pop de
	push de
	push hl
	ld a, SCREEN_WIDTH - 1
	sub c
	add e
	ld l, a
	adc d
	sub l
	ld h, a
	ld de, wStringBuffer2
	rst PlaceString
.next
	pop hl
	ld bc, MSTEP_LENGTH
	add hl, bc
	pop de
	ld a, SCREEN_WIDTH
	add e
	ld e, a
	adc d
	sub e
	ld d, a
	pop bc
	inc c
	dec b
	jr nz, .loop
	ret

Journal_CountText:
; hl = a step's check -> carry, wStringBuffer2 = "n/X" and c = its length if
; it's a counter's (n is shown up to X)
	ld a, [hl]
	cp MC_COUNTER
	jr z, .counter
	and a
	ret

.counter
	inc hl
	ld a, [hli] ; the counter
	ld d, [hl] ; X
	call Journal_GetCounter
	cp d
	jr c, .got_count
	ld a, d
.got_count
	ld [wJournalEvalSteps], a
	push de
	ld hl, wStringBuffer2
	ld de, wJournalEvalSteps
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	call PrintNum
	pop de
	ld [hl], '/'
	inc hl
	ld a, d
	ld [wJournalEvalSteps], a
	ld de, wJournalEvalSteps
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	call PrintNum
	ld [hl], '@'
	ld a, l
	sub LOW(wStringBuffer2)
	ld c, a
	scf
	ret

; Offers (specials) -----------------------------------------------------------

JournalCheckOffer::
; special: wScriptVar = a mission in JournalOffers -> wScriptVar = TRUE if the
; player has taken it, else FALSE; the mission is kept for JournalTakeOffer and
; JournalDeclineOffer.
	ld a, [wScriptVar]
	ld [wJournalOfferMission], a
	call Journal_StartState
	ld b, FALSE
	bit MISSION_STARTED_F, a
	jr z, .got
	bit MISSION_OFFERED_F, a
	jr nz, .got
	ld b, TRUE
.got
	ld a, b
	ld [wScriptVar], a
	ret

JournalOfferDeclined::
; special: wScriptVar = TRUE if the player turned down the mission
; JournalCheckOffer looked up (its status is JSTATUS_OFFERED)
	ld a, [wJournalOfferMission]
	ld c, a
	call Journal_GetStatus
	cp JSTATUS_OFFERED
	ld a, TRUE
	jr z, .got
	xor a
.got
	ld [wScriptVar], a
	ret

JournalTakeOffer::
; special: the player takes the mission JournalCheckOffer looked up
	ld a, JSTATUS_TAKEN
	jr JournalAnswerOffer

JournalDeclineOffer::
; special: the player turns it down for now (it shows as offered)
	ld a, JSTATUS_OFFERED
JournalAnswerOffer:
	ld b, a
	ld a, [wJournalOfferMission]
	ld c, a
	ld a, b
	call Journal_SetStatus
	ld hl, wMapNameSignFlags
	set JOURNAL_CHECK_PENDING, [hl]
	ret

JournalAideMission::
; special: wScriptVar = the Aides mission of the region the player is in
	call IsInJohto ; a = the region
	add MISSION_JOHTO_AIDES
	ld [wScriptVar], a
	ret

	assert MISSION_KANTO_AIDES == MISSION_JOHTO_AIDES + KANTO_REGION - JOHTO_REGION
	assert MISSION_HOENN_AIDES == MISSION_JOHTO_AIDES + HOENN_REGION - JOHTO_REGION
	assert JOHTO_REGION == 0

; Rewards (JournalRewards) ----------------------------------------------------

JournalRewardScript::
; farscall with wScriptVar = MISSION_*, a text box open: if the mission's
; reward waits to be collected, the giver hands it over. wScriptVar = TRUE if
; they spoke (the reward given, or no room in the Pack for it), else FALSE.
	special JournalCheckReward
	iffalse .none
	writetext JournalRewardThanksText
	promptbutton
	ifequal JREWARD_ITEM, .item
	ifequal JREWARD_SCRIPT, .script
; money or BP
	special JournalPayReward
	writetext JournalRewardReceivedText
	playsound SFX_ITEM
	waitsfx
	waitbutton
	sjump .collected

.item
	special JournalRewardItem
	verbosegiveitemvar ITEM_FROM_MEM, VAR_STRINGBUFFER2
	iffalse .spoke ; no room: it waits
.collected
	special JournalCollectReward
.spoke
	setval TRUE
	end

.script
	special JournalCollectReward
	memcall wStringBuffer2
	setval TRUE
	end

.none
	end

JournalRewardThanksText:
	text "Thanks for all"
	line "your help!"
	para "Please take this"
	line "as a reward."
	done

JournalRewardReceivedText:
	text "<PLAYER> received"
	line "@"
	text_ram wStringBuffer3
	text "!"
	done

JournalCheckReward::
; special: wScriptVar = MISSION_* -> wScriptVar = the JREWARD_* kind of its
; reward if it waits to be collected (every step done), else FALSE (none, or
; paid by itself); the mission is kept for the other reward specials.
	ld a, [wScriptVar]
	ld [wJournalRewardMission], a
	call Journal_EvalMission
	bit MISSION_REWARD_F, a
	jr z, .none
	call Journal_RewardEntry
	ld a, [hl] ; JOURNAL_REWARD_KIND
	bit JREWARD_AUTO_F, a
	jr nz, .none
	ld [wScriptVar], a
	ret

.none
	xor a
	ld [wScriptVar], a
	ret

Journal_RewardEntry:
; hl = wJournalRewardMission's JournalRewards entry, after the mission
	ld a, [wJournalRewardMission]
	jmp Journal_FindReward

JournalRewardItem::
; special: for verbosegiveitemvar ITEM_FROM_MEM, VAR_STRINGBUFFER2: wScriptVar
; = the reward's item, wStringBuffer2 = how many
	call Journal_RewardEntry
	inc hl ; JOURNAL_REWARD_ARG
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hl] ; JOURNAL_REWARD_COUNT
	ld [wStringBuffer2], a
	ld h, d
	ld l, e
	call GetItemIDFromIndex
	ld [wScriptVar], a
	ret

JournalPayReward::
; special: pay the reward's money or BP; wStringBuffer3 = its name
	call Journal_RewardEntry
	dec hl
	push hl
	call Journal_PayReward
	pop hl
	ld bc, JOURNAL_REWARD_NAME
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wStringBuffer3
.copy
	ld a, [hli]
	ld [de], a
	inc de
	cp '@'
	jr nz, .copy
	ret

JournalCollectReward::
; special: the reward is collected; for a script reward, wStringBuffer2 = its
; bank and address (memcall)
	ld a, [wJournalRewardMission]
	ld c, a
	ld a, JSTATUS_COLLECTED
	call Journal_SetStatus
	ld hl, wMapNameSignFlags
	set JOURNAL_CHECK_PENDING, [hl]
	call Journal_RewardEntry
	inc hl ; JOURNAL_REWARD_ARG
	ld a, BANK(JournalRewards)
	ld [wStringBuffer2], a
	ld a, [hli]
	ld [wStringBuffer2 + 1], a
	ld a, [hl]
	ld [wStringBuffer2 + 2], a
	ret

; Counters (JournalCounters) ---------------------------------------------------

JournalCount::
; special (journalcount): wScriptVar = a JCOUNT_SCRIPT counter: count one, if
; its mission is in progress
	ld a, [wScriptVar]
	ld c, a
	ld b, 0
	ld hl, JournalCounters
	add hl, bc
	add hl, bc
	add hl, bc
	add hl, bc
	assert JOURNAL_COUNTER_LENGTH == 4
	jr Journal_CountEntry

Journal_CountEvent::
; a = JCOUNT_*, de = its argument (a species index, a type, a map group and
; number): count one for each counter of that kind that matches, if its mission
; is in progress. Works in battle: it reads only the saved journal data.
	ld b, a
	ld c, 0 ; counter
	ld hl, JournalCounters
.loop
	ld a, [hl] ; JOURNAL_COUNTER_KIND
	cp -1
	ret z
	cp b
	jr nz, .next
	push bc
	push de
	push hl
	inc hl
	inc hl ; JOURNAL_COUNTER_ARG
	call .Matches
	pop hl
	push hl
	call c, Journal_CountEntry
	pop hl
	pop de
	pop bc
.next
	ld a, JOURNAL_COUNTER_LENGTH
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	inc c
	jr .loop

.Matches:
; carry if the event's argument de matches the counter's at hl
	ld a, b
	cp JCOUNT_CATCH_TYPE
	jr z, .low_byte
	cp JCOUNT_TRAINER_WINS
	jr z, .map
; a species index (0: any)
	ld a, [hli]
	ld h, [hl]
	ld l, a
	or h
	scf
	ret z ; any
	ld a, l
	cp e
	jr nz, .no
	ld a, h
	cp d
	jr nz, .no
	scf
	ret

.low_byte
	ld a, [hl]
	cp e
	jr nz, .no
	scf
	ret

.map
; the counter's group and number (0: any map of the group)
	ld a, [hli]
	cp d
	jr nz, .no
	ld a, [hl]
	and a
	scf
	ret z
	cp e
	jr nz, .no
	scf
	ret

.no
	and a
	ret

Journal_CountEntry:
; hl = counter c's JournalCounters entry: count one if its mission is in
; progress (by the announced progress: started, steps left, not just offered)
	inc hl
	ld a, [hl] ; JOURNAL_COUNTER_MISSION
	push bc
	ld c, a
	call Journal_GetStatus
	cp JSTATUS_OFFERED
	jr z, .not_counting
	push bc
	call Journal_GetSeen
	pop bc
	and a
	jr z, .not_counting ; not started
	dec a
	ld b, a ; steps done
	ld a, c
	push bc
	call Journal_GetMission
	pop bc
	ld de, MISSION_NSTEPS
	add hl, de
	ld a, b
	cp [hl]
	jr nc, .not_counting ; every step done
	pop bc
	ld a, c
	call Journal_CounterAddress
	ldh a, [rSVBK]
	push af
	ld a, BANK(wJournalCounters)
	ldh [rSVBK], a
	inc [hl]
	jr nz, .counted
	dec [hl] ; up to 255
.counted
	pop af
	ldh [rSVBK], a
	ld hl, wMapNameSignFlags
	set JOURNAL_CHECK_PENDING, [hl]
	ret

.not_counting
	pop bc
	ret

Journal_CaughtMon::
; a wild Pokémon was caught (wEnemyMon): count catches of its species and type
	ld a, [wEnemyMonSpecies]
	call GetPokemonIndexFromID
	ld d, h
	ld e, l
	ld a, JCOUNT_CATCH
	call Journal_CountEvent
	ld a, [wEnemyMonType1]
	ld e, a
	ld a, JCOUNT_CATCH_TYPE
	call Journal_CountEvent
	ld a, [wEnemyMonType2]
	ld hl, wEnemyMonType1
	cp [hl]
	ret z
	ld e, a
	ld a, JCOUNT_CATCH_TYPE
	jmp Journal_CountEvent

Journal_EnemyFainted::
; the enemy's Pokémon fainted: count it if it was wild
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE
	ret nz
	ld a, [wEnemyMonSpecies]
	call GetPokemonIndexFromID
	ld d, h
	ld e, l
	ld a, JCOUNT_WILD_KO
	jmp Journal_CountEvent

Journal_TrainerWin::
; a trainer battle was won on the current map
	ld a, [wMapGroup]
	ld d, a
	ld a, [wMapNumber]
	ld e, a
	ld a, JCOUNT_TRAINER_WINS
	jmp Journal_CountEvent

; The pinned mission's banner --------------------------------------------------

Journal_RegionCheck::
; A map name sign for landmark a: on arriving in another region, the banner
; shows the pinned mission's title (after the sign), if one is in progress.
	cp -1
	ret z
	cp LANDMARK_SPECIAL
	ret z
	call LandmarkToRegion
	inc a
	ld hl, wJournalLastRegion
	ld b, [hl]
	ld [hl], a
	cp b
	ret z
	ld a, b
	and a
	ret z ; the first sign since the game was loaded
	call Journal_PinnedActive
	ret c
	ld hl, wMapNameSignFlags
	set JOURNAL_BANNER_WAITING, [hl]
	set JOURNAL_BANNER_PIN, [hl]
	ret

Journal_PinBannerText::
; wStringBuffer1 = "▶" and the pinned mission's title ("Journal updated!" if
; there's none)
	call Journal_GetPinned
	cp -1
	jr z, .updated
	call Journal_GetMission
	inc hl ; MISSION_TITLE
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wStringBuffer1
	ld a, '▶'
	ld [de], a
	inc de
.copy
	ld a, [hli]
	ld [de], a
	inc de
	cp '@'
	jr nz, .copy
	ret

.updated
	ld hl, JournalUpdatedText
	ld de, wStringBuffer1
	ld bc, JournalUpdatedText.End - JournalUpdatedText
	rst CopyBytes
	ret

JournalUpdatedText:
	db "Journal updated!@"
.End

JournalActiveText:   db "Active@"
JournalOfferedText:  db "Offered@"
JournalRewardText:   db "Reward:@"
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
