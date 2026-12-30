; Stats screen pages (roadmap §25): the pink, blue and orange pages and their
; helpers. "bank13_2" (stats_screen.asm) is full, so they live here and are
; reached by farcall/farjp from StatsScreen_LoadGFX and friends.
;
; Blue page sub-pages: bits 2-3 of wStatsScreenFlags (STAT_SUBPAGE_MASK):
; 0 = stats, 1 = DVs (+ Hidden Power), 2 = EVs (+ total). A cycles them.
;
; Bars: 9 exp bar tiles between end caps, filled from the left. The exp bar's
; partial tiles fill from the right, so the bar tiles are X-flipped in
; wAttrmap; StatsScreen_ClearBottom undoes the flips when the page changes.

; A full stat bar on the main page is a base-130 stat with 15 DVs and 252 EVs
; at the mon's level (user's choice, Nov 3: "scale B").
DEF STATS_BAR_GREAT_BASE EQU 130
DEF STATS_BAR_GREAT_CORE EQU (STATS_BAR_GREAT_BASE + 15) * 2 + 252 / 4
DEF STATS_BAR_PIXELS EQU 9 * TILE_WIDTH

; BG palettes of the stats screen that the nature tints use (_CGB_StatsScreenHPPals)
DEF PAL_STATS_EXP    EQU 2
DEF PAL_STATS_NATURE EQU 7

; Pictures (StatsScreenItemPicture): 3x3 tiles each in VRAM bank 0 (vTiles2 $42-$53 and
; $79-$7e are unused on the stats screen).
; The held item's, in the top half on every page, right of the Pokémon: palette 6 (the
; orange page square's, which shares the pink one's: StatsScreen_PageIndicators).
DEF STATS_TOP_PICTURE_TILE EQU $42
DEF PAL_STATS_TOP_PICTURE  EQU 6
DEF STATS_TOP_PICTURE_X EQU 7
DEF STATS_TOP_PICTURE_Y EQU 4
; The ball's, on the orange page: colours 1-2 of palette 0 (the HP bar's colours; the
; page shows no bar). StatsScreen_SetPagePals puts them back.
DEF STATS_BALL_PICTURE_TILE EQU $4b
DEF PAL_STATS_BALL_PICTURE  EQU 0
DEF STATS_BALL_PICTURE_X EQU 17
DEF STATS_BALL_PICTURE_Y EQU 8
; The orange page square's tiles in colour 1 (StatsScreen_LoadTabVariants)
DEF STATS_TAB_VARIANT_TILE EQU $79
; Low PP (a quarter or less) shows in colour 2 of the exp bar's palette, orange on the
; green page; no PP in the nature palette's red.
DEF PAL_STATS_PP_LOW   EQU PAL_STATS_EXP
DEF PAL_STATS_PP_EMPTY EQU PAL_STATS_NATURE

StatsScreen_PageTilemap:
	ld a, [wStatsScreenFlags]
	maskbits NUM_STAT_PAGES
	ld hl, .Jumptable
	jmp JumpTable

.Jumptable:
; entries correspond to *_PAGE constants
	table_width 2
	dw LoadPinkPage
	dw .Green
	dw LoadBluePage
	dw LoadOrangePage
	assert_table_length NUM_STAT_PAGES

.Green:
	jmp StatsScreen_GreenPage

StatsScreen_ClearBottom:
; Clear rows 8-17 and undo the blue page's X-flipped bar tiles and nature tints.
	hlcoord 0, 8
	lb bc, 10, SCREEN_WIDTH
	call ClearBox
	hlcoord 0, 8, wAttrmap
	ld bc, 10 * SCREEN_WIDTH
	ld d, FALSE
.loop
	bit OAM_TILE_BANK, [hl]
	jr z, .no_tint
	ld [hl], 0 ; a nature-tinted cell
	jr .changed

.no_tint
	bit OAM_X_FLIP, [hl]
	jr z, .next
	res OAM_X_FLIP, [hl]
.changed
	ld d, TRUE
.next
	inc hl
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ld a, d
	and a
	ret z
	; the old page's tiles are still on screen: only its bars change, so
	; put the attributes back now rather than after the new tiles
	farjp HDMATransferAttrmapToWRAMBank3

StatsScreen_TransferTilemap:
; StatsScreen_WaitAnim's transfer: the blue page also needs its bar flips.
	farcall HDMATransferTilemapToWRAMBank3
	ld a, [wStatsScreenFlags]
	maskbits NUM_STAT_PAGES
	cp GREEN_PAGE ; the PP tints
	jr z, .attrmap
	cp BLUE_PAGE
	jr z, .attrmap
	farjp StatsPicWhite_SendAttrs ; (the pic's, if they changed with the page)
.attrmap
	farcall StatsPicWhite_SendAttrs ; (clears its flag)
	farjp HDMATransferAttrmapToWRAMBank3

StatsScreen_PlaceTypeIconsFar:
; Type and category icons, once the page's tilemap is on screen.
	ld a, [wStatsScreenFlags]
	maskbits NUM_STAT_PAGES
	cp GREEN_PAGE
	jr z, .move_icons
	cp PINK_PAGE
	jr z, .mon_types
	cp BLUE_PAGE
	ret nz
	ld a, [wStatsScreenFlags]
	and STAT_SUBPAGE_MASK
	cp STAT_SUBPAGE_DVS
	ret nz
	call StatsScreen_GetHiddenPower
	lb bc, 16, 11 ; next to "Hid.Power"
	lb de, 0, 0
	farjp PlaceTypeIconForType

.move_icons
	; with the pic's white, the icons get sprites of their own below the pic
	farcall StatsPicWhite_StartIcons
	call .place_move_icons
	farjp StatsPicWhite_SplitIcons

.place_move_icons
	farcall PlaceStatsMoveIcons ; category and type icons on each PP row
	; Hidden Power's row shows this Pokémon's real type
	ld hl, wTempMonMoves
	ld b, 11 ; row
	ld d, 0 ; move number = icon slot = OBJ palette
.hp_loop
	ld a, [hli]
	and a
	ret z
	push hl
	push bc
	push de
	ld l, a
	ld a, MOVE_EFFECT
	call GetMoveAttribute
	cp EFFECT_HIDDEN_POWER
	jr nz, .hp_next
	call StatsScreen_GetHiddenPower
	farcall GetTypeIcon
	pop de
	pop bc
	push bc
	push de
	ld c, 84 ; x in pixels, as in PlaceStatsMoveIcons
	ld e, d
	farcall PlaceTypeIconAtX
.hp_next
	pop de
	pop bc
	pop hl
	inc b
	inc b
	inc d
	ld a, d
	cp NUM_MOVES
	jr c, .hp_loop
	ret

.mon_types
; Under "Type/": one icon, or two side by side (row 16 is "Happy/").
	call GetBaseData
	ld a, [wBaseType2]
	ld hl, wBaseType1
	cp [hl]
	ld a, [hl]
	jr nz, .two_types
	lb bc, 15, 1
	lb de, 0, 0
	farjp PlaceTypeIconForType

.two_types
	farcall GetTypeIcon
	lb bc, 15, 4 ; x in pixels
	lb de, 0, 0
	farcall PlaceTypeIconAtX
	ld a, [wBaseType2]
	farcall GetTypeIcon
	lb bc, 15, 38
	lb de, 1, 1
	farjp PlaceTypeIconAtX

; Pink page

LoadPinkPage:
	hlcoord 0, 9
	ld b, $0
	predef DrawPlayerHP
	hlcoord 8, 9
	ld [hl], $41 ; right HP/exp bar end cap
	ld de, .Status_Type
	hlcoord 0, 12
	rst PlaceString
	ld a, [wMonType]
	cp BOXMON
	jr z, .StatusOK
	hlcoord 6, 13
	push hl
	ld de, wTempMonStatus
	predef PlaceStatusString
	pop hl
	jr nz, .done_status
	; fallthrough
.StatusOK:
	ld de, .OK_str
	rst PlaceString
.done_status
	ld de, .HappyStr
	hlcoord 0, 16
	rst PlaceString
	hlcoord 6, 17
	lb bc, 1, 3
	ld de, wTempMonHappiness
	call PrintNum
	hlcoord 9, 8
	ld de, SCREEN_WIDTH
	ld b, 10
	ld a, $31 ; vertical divider
.vertical_divider
	ld [hl], a
	add hl, de
	dec b
	jr nz, .vertical_divider
	ld de, .ExpPointStr
	hlcoord 10, 9
	rst PlaceString
	hlcoord 17, 14
	call .PrintNextLevel
	hlcoord 13, 10
	lb bc, 3, 7
	ld de, wTempMonExp
	call PrintNum
	call .CalcExpToNextLevel
	hlcoord 13, 13
	lb bc, 3, 7
	ld de, wExpToNextLevel
	call PrintNum
	ld de, .LevelUpStr
	hlcoord 10, 12
	rst PlaceString
	ld de, .ToStr
	hlcoord 14, 14
	rst PlaceString
	hlcoord 11, 16
	ld a, [wTempMonLevel]
	ld b, a
	ld de, wTempMonExp + 2
	predef FillInExpBar
	hlcoord 10, 16
	ld [hl], $40 ; left exp bar end cap
	hlcoord 19, 16
	ld [hl], $41 ; right exp bar end cap
	ret

.PrintNextLevel:
	ld a, [wTempMonLevel]
	push af
	cp MAX_LEVEL
	jr z, .AtMaxLevel
	inc a
	ld [wTempMonLevel], a
.AtMaxLevel:
	call PrintLevel
	pop af
	ld [wTempMonLevel], a
	ret

.CalcExpToNextLevel:
	ld a, [wTempMonLevel]
	cp MAX_LEVEL
	jr z, .AlreadyAtMaxLevel
	inc a
	ld d, a
	farcall CalcExpAtLevel
	ld hl, wTempMonExp + 2
	ldh a, [hQuotient + 3]
	sub [hl]
	dec hl
	ld [wExpToNextLevel + 2], a
	ldh a, [hQuotient + 2]
	sbc [hl]
	dec hl
	ld [wExpToNextLevel + 1], a
	ldh a, [hQuotient + 1]
	sbc [hl]
	ld [wExpToNextLevel], a
	ret

.AlreadyAtMaxLevel:
	ld hl, wExpToNextLevel
	xor a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ret

.Status_Type:
	db   "Status/"
	next "Type/@"

.OK_str:
	db "OK @"

.HappyStr:
	db "Happy/@"

.ExpPointStr:
	db "Exp Points@"

.LevelUpStr:
	db "Level Up@"

.ToStr:
	db "To@"

; Blue page

LoadBluePage:
	call StatsScreen_PlaceStatNames
	ld a, [wStatsScreenFlags]
	and STAT_SUBPAGE_MASK
	jmp z, .stats
	cp STAT_SUBPAGE_DVS
	jr z, .dvs

; EVs: value and bar out of 252 per stat, the total on row 16
	ld de, .EVsStr
	hlcoord 1, 8
	rst PlaceString
	xor a
.ev_loop
	push af
	call StatsScreen_GetEV
	ld e, a
	ld d, 0
	pop af
	push af
	call StatsScreen_StatRowCoord
	lb bc, 72, 252
	call StatsScreen_PrintValueAndBar
	pop af
	inc a
	cp NUM_STATS
	jr c, .ev_loop
	ld de, .TotalStr
	hlcoord 1, 16
	rst PlaceString
	ld hl, wTempMonEVs
	ld b, NUM_STATS
	ld de, 0
.sum
	ld a, [hli]
	add e
	ld e, a
	adc d
	sub e
	ld d, a
	dec b
	jr nz, .sum
	ld hl, wStringBuffer2
	ld a, d
	ld [hli], a
	ld [hl], e
	hlcoord 7, 16
	lb bc, 2, 4
	ld de, wStringBuffer2
	jmp PrintNum

.dvs
; DVs: value and bar out of 15 per stat, Hidden Power on row 16
	ld de, .DVsStr
	hlcoord 1, 8
	rst PlaceString
	xor a
.dv_loop
	push af
	call StatsScreen_GetDV
	ld e, a
	ld d, 0
	pop af
	push af
	call StatsScreen_StatRowCoord
	lb bc, 72, 15
	call StatsScreen_PrintValueAndBar
	pop af
	inc a
	cp NUM_STATS
	jr c, .dv_loop
	ld de, .HiddenPowerStr
	hlcoord 1, 16
	rst PlaceString
	; the icon comes later (StatsScreen_PlaceTypeIconsFar); the power is the move's
	ld hl, HIDDEN_POWER
	call GetMoveIDFromIndex
	ld l, a
	ld a, MOVE_POWER
	call GetMoveAttribute
	ld hl, wStringBuffer2
	ld [hl], a
	ld d, h
	ld e, l
	hlcoord 16, 16
	lb bc, 1, 3
	jmp PrintNum

.stats
; Stats: value and bar against a great stat at this level (STATS_BAR_GREAT_*)
	xor a
.stat_loop
	push af
	call StatsScreen_GetStat
	pop af
	push af
	push de
	call StatsScreen_GreatStatHalf
	pop de
	pop af
	push af
	push bc
	call StatsScreen_StatRowCoord
	pop bc
	call StatsScreen_PrintValueAndBar
	pop af
	inc a
	cp NUM_STATS
	jr c, .stat_loop
	ld de, .HintStr
	hlcoord 1, 16
	rst PlaceString
; the nature on row 15, and marks beside the stats it raises and lowers
	ld a, [wTempMonMarks]
	farcall CopyNatureName ; d, e = the raised and lowered stats
	push de
	ld de, wStringBuffer1
	hlcoord 1, 15
	rst PlaceString
	ld h, b
	ld l, c
	ld de, .NatureStr
	rst PlaceString
	pop de
	ld a, d
	cp e
	ret z
	push de
	ld b, '▲'
	call .NatureMark
	ld d, e
	ld b, '▼'
	call .NatureMark
	pop de
	jr StatsScreen_TintNatureRows

.NatureMark:
; b at column 4 of the row of nature stat d
	ld a, d
	ld hl, .NatureStatRows
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	hlcoord 4, 9
	push bc
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	pop bc
	ld [hl], b
	ret

.NatureStatRows:
; the stat rows (from HP's) of Attack, Defense, Speed, Sp. Atk, Sp. Def
	db 1, 2, 5, 3, 4

.NatureStr:
	db " nature@"

.DVsStr:
	db "DVs@"

.EVsStr:
	db "EVs@"

.TotalStr:
	db "Total@"

.HiddenPowerStr:
	db "Hid.Power@"

.HintStr:
	db "A: DVs and EVs@"

StatsScreen_TintNatureRows:
; d, e = the stats the nature raises and lowers. Their label, mark and value (columns 1-7)
; turn blue and red. The font has two colours, so each tile is copied to the same tile of
; VRAM bank 1 with only its second bit plane; there it shows in colour 2 of the exp bar's
; palette (blue) or of the nature palette (red).
	ld a, d
	ld c, VRAM_BANK_1 | PAL_STATS_EXP
	call .Row
	ld a, e
	ld c, VRAM_BANK_1 | PAL_STATS_NATURE
.Row:
	push de
	ld hl, LoadBluePage.NatureStatRows
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	hlcoord 1, 9
	push bc
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	pop bc
	ld b, 7
.cell
	ld a, [hl]
	cp $80
	jr c, .next ; a blank
	push hl
	push bc
	call .CopyTile
	pop bc
	pop hl
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld [hl], c
	pop hl
.next
	inc hl
	dec b
	jr nz, .cell
	pop de
	ret

.CopyTile:
; Copy tile a ($80 or more) from VRAM bank 0 to bank 1 without its first bit plane.
	ld l, a
	ld h, HIGH(vTiles0) >> 4
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld b, TILE_WIDTH
.row
	di
.wait_draw
	ldh a, [rSTAT]
	bit 1, a
	jr z, .wait_draw
.wait_hblank
	ldh a, [rSTAT]
	bit 1, a
	jr nz, .wait_hblank
	ld a, [hli]
	or [hl]
	ld e, a
	dec hl
	ld a, 1
	ldh [rVBK], a
	xor a
	ld [hli], a
	ld a, e
	ld [hli], a
	xor a
	ldh [rVBK], a
	ei
	dec b
	jr nz, .row
	ret

StatsScreen_PlaceStatNames:
	ld hl, .Names
	decoord 1, 9
	ld b, NUM_STATS
.loop
	ld c, 3
.char
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .char
	ld a, e
	add SCREEN_WIDTH - 3
	ld e, a
	adc d
	sub e
	ld d, a
	dec b
	jr nz, .loop
	ret

.Names:
; display order: HP, Attack, Defense, Sp.Atk, Sp.Def, Speed
	db "HP "
	db "Atk"
	db "Def"
	db "SpA"
	db "SpD"
	db "Spe"

StatsScreen_StatRowCoord:
; hl = coord 5, 9 + a
	hlcoord 5, 9
	push bc
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	pop bc
	ret

StatsScreen_GetStat:
; de = stat a (display order) of wTempMon
	ld hl, .Offsets
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ld hl, wTempMonMaxHP
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ret

.Offsets:
	db wTempMonMaxHP - wTempMonMaxHP
	db wTempMonAttack - wTempMonMaxHP
	db wTempMonDefense - wTempMonMaxHP
	db wTempMonSpclAtk - wTempMonMaxHP
	db wTempMonSpclDef - wTempMonMaxHP
	db wTempMonSpeed - wTempMonMaxHP

StatsScreen_GetEV:
; a = EV of stat a (display order)
	ld hl, .Offsets
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ld hl, wTempMonEVs
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ret

.Offsets:
	db wTempMonHPEV - wTempMonEVs
	db wTempMonAtkEV - wTempMonEVs
	db wTempMonDefEV - wTempMonEVs
	db wTempMonSpclAtkEV - wTempMonEVs
	db wTempMonSpclDefEV - wTempMonEVs
	db wTempMonSpdEV - wTempMonEVs

StatsScreen_GetDV:
; a = DV of stat a (display order); Sp.Atk and Sp.Def share the Special DV
	ld hl, wTempMonDVs
	ld b, [hl] ; Atk:Def
	inc hl
	ld c, [hl] ; Spd:Spc
	and a
	jr z, .hp
	dec a
	jr z, .high_b ; Attack
	dec a
	jr z, .low_b ; Defense
	cp 3 - 1 + 1
	jr z, .high_c ; Speed
	ld a, c ; Special
	and $f
	ret

.high_b
	ld a, b
	swap a
	and $f
	ret

.low_b
	ld a, b
	and $f
	ret

.high_c
	ld a, c
	swap a
	and $f
	ret

.hp
; HP DV = (Atk & 1) << 3 | (Def & 1) << 2 | (Spd & 1) << 1 | (Spc & 1)
	ld a, b
	and $10 ; Atk & 1
	rrca
	ld d, a ; bit 3
	ld a, b
	and 1
	add a
	add a ; bit 2
	or d
	ld d, a
	ld a, c
	and $10 ; Spd & 1
	swap a
	add a ; bit 1
	or d
	ld d, a
	ld a, c
	and 1
	or d
	ret

StatsScreen_GreatStatHalf:
; c = half of a great stat (STATS_BAR_GREAT_*) at wTempMonLevel for stat a
; (0 = HP), at most 255; b = 36, so a bar is value * 36 / c.
	push af
	xor a
	ldh [hMultiplicand], a
	ld a, HIGH(STATS_BAR_GREAT_CORE)
	ldh [hMultiplicand + 1], a
	ld a, LOW(STATS_BAR_GREAT_CORE)
	ldh [hMultiplicand + 2], a
	ld a, [wTempMonLevel]
	ldh [hMultiplier], a
	call Multiply
	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	ld h, a
	ldh a, [hQuotient + 3]
	ld l, a
	pop af
	ld bc, 5
	and a
	jr nz, .got_bonus
	ld a, [wTempMonLevel] ; HP: + level + 10
	add 10
	ld c, a
	adc b
	sub c
	ld b, a
.got_bonus
	add hl, bc
	srl h
	rr l
	ld c, l
	ld a, h
	and a
	jr z, .ok
	ld c, $ff
.ok
	ld b, STATS_BAR_PIXELS / 2
	ret

StatsScreen_PrintValueAndBar:
; At hl (column 5 of a stat row): print value de, then a bar of de * b / c
; pixels at column 9.
	push bc
	push de
	push hl
	ld hl, wStringBuffer2
	ld a, d
	ld [hli], a
	ld [hl], e
	pop hl
	push hl
	ld de, wStringBuffer2
	lb bc, 2, 3
	call PrintNum
	pop hl
	ld de, 4
	add hl, de
	pop de
	pop bc
	; fallthrough

StatsScreen_DrawBar:
; Draw a bar at hl (its left cap): de * b / c pixels out of STATS_BAR_PIXELS.
	push hl
	xor a
	ldh [hMultiplicand], a
	ld a, d
	ldh [hMultiplicand + 1], a
	ld a, e
	ldh [hMultiplicand + 2], a
	ld a, b
	ldh [hMultiplier], a
	call Multiply
	ld a, c
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 1]
	ld b, a
	ldh a, [hQuotient + 2]
	or b
	jr nz, .full
	ldh a, [hQuotient + 3]
	cp STATS_BAR_PIXELS
	jr c, .got_pixels
.full
	ld a, STATS_BAR_PIXELS
.got_pixels
	ld b, a
	pop hl
	ld [hl], $40 ; left exp bar end cap
	inc hl
	ld c, 9
.loop
	ld a, b
	cp TILE_WIDTH
	jr c, .partial
	sub TILE_WIDTH
	ld b, a
	ld a, $6a ; full bar
	jr .place
.partial
	and a
	ld a, $62 ; empty bar
	jr z, .place
	ld a, b
	add $54 ; 1-7 pixels (filled from the right; X-flipped below)
	ld b, 0
.place
	ld [hli], a
	dec c
	jr nz, .loop
	ld [hl], $41 ; right exp bar end cap
	ld de, wAttrmap - wTilemap - 9
	add hl, de
	ld b, 9
.flip
	set OAM_X_FLIP, [hl]
	inc hl
	dec b
	jr nz, .flip
	ret

StatsScreen_GetHiddenPower:
; a = Hidden Power's type for wTempMon. (Its power is the move's own.)
	ld a, [wTempMonAbilitySlot]
	farjp HiddenPowerTypeFromByte

; Orange page

LoadOrangePage:
	ld hl, wTempMon
	farcall GetMonAbility
	ld [wTempAbility], a

; Label a hidden ability as one, unless the species has none (ability 1 is used then).
	ld de, AbilityNameString
	jr c, .got_label
	farcall GetMonAbilitySlot
	cp ABILITY_SLOT_HIDDEN
	jr nz, .got_label
	ld de, HiddenAbilityNameString
.got_label
	hlcoord 1, 8
	rst PlaceString
	call PrintAbility

	hlcoord 0, 13
	ld bc, SCREEN_WIDTH
	ld a, $62 ; horizontal divider (empty HP/exp bar)
	rst ByteFill

; OT/ name and caught gender
	ld de, .OTStr
	hlcoord 1, 14
	rst PlaceString
	call StatsScreen_GetOTName
	hlcoord 4, 14
	rst PlaceString
	ld a, [wTempMonCaughtLocation]
	and a
	jr z, .no_gender
	cp LANDMARK_EVENT
	jr z, .no_gender
	ld a, [wTempMonCaughtGender]
	and CAUGHT_GENDER_MASK
	ld a, '♂'
	jr z, .got_gender
	ld a, '♀'
.got_gender
	hlcoord 12, 14
	ld [hl], a
.no_gender

; ID№.
	ld de, .IDNoStr
	hlcoord 1, 15
	rst PlaceString
	hlcoord 4, 15
	lb bc, PRINTNUM_LEADINGZEROS | 2, 5
	ld de, wTempMonID
	call PrintNum

; the picture of the ball it was caught in, right of the ability
	ld a, [wTempMonCaughtTime]
	farcall GetCaughtBallItem
	ld c, PAL_STATS_BALL_PICTURE
	ld hl, vTiles2 tile STATS_BALL_PICTURE_TILE
	farcall StatsScreenItemPicture
	hlcoord STATS_BALL_PICTURE_X, STATS_BALL_PICTURE_Y
	ld a, STATS_BALL_PICTURE_TILE
	ld d, PAL_STATS_BALL_PICTURE
	call StatsScreen_PlacePicture

; Met/ level and time; the place on the next row
	ld de, .MetStr
	hlcoord 1, 16
	rst PlaceString
	ld a, [wTempMonCaughtLevel]
	and CAUGHT_LEVEL_MASK
	jr nz, .met
	; no level: a gift, an event mon or no data (trades)
	ld a, [wTempMonCaughtLocation]
	ld de, .GiftStr
	cp LANDMARK_GIFT
	jr z, .place_met
	ld de, .EventStr
	cp LANDMARK_EVENT
	jr z, .place_met
	ld de, .UnknownStr
.place_met
	hlcoord 5, 16
	rst PlaceString
	ret

.met
	cp CAUGHT_EGG_LEVEL
	jr nz, .level
	ld de, .HatchedStr
	hlcoord 5, 16
	rst PlaceString
	hlcoord 13, 16
	jr .time

.level
	ld [wStringBuffer2], a
	ld de, .LvStr
	hlcoord 5, 16
	rst PlaceString
	hlcoord 8, 16
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	ld de, wStringBuffer2
	call PrintNum
	hlcoord 11, 16
	ld a, [wStringBuffer2]
	cp 100
	jr c, .time
	inc hl
.time
	ld a, [wTempMonCaughtTime]
	and CAUGHT_TIME_MASK
	jr z, .location ; unknown
	cp NUM_DAYTIMES + 1
	jr nc, .location
	dec a
	push hl
	ld hl, .TimeStrings
	add a
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hli]
	ld d, [hl]
	ld e, a
	pop hl
	rst PlaceString
.location
	ld a, [wTempMonCaughtLocation]
	and a
	ret z
	cp NUM_LANDMARKS
	ret nc ; LANDMARK_GIFT, LANDMARK_EVENT
	ld e, a
	farcall GetLandmarkName
	; a breakable space prints as a space (landmark names have no "<WBR>")
	ld hl, wStringBuffer1
.space_loop
	ld a, [hl]
	cp '@'
	jr z, .place_location
	cp '<BSP>'
	jr nz, .next_char
	ld [hl], ' '
.next_char
	inc hl
	jr .space_loop

.place_location
	ld de, wStringBuffer1
	hlcoord 4, 17
	rst PlaceString
	ret

.TimeStrings:
; entries correspond to the times of day (MORN_F, DAY_F, NITE_F, EVE_F)
	dw .MorningStr
	dw .DayStr
	dw .NightStr
	dw .EveningStr

.OTStr:
	db "OT/@"

.IDNoStr:
	db "<ID>№.@"

.MetStr:
	db "Met/@"

.LvStr:
	db "Lv.@"

.HatchedStr:
	db "Hatched@"

.GiftStr:
	db "Gift@"

.EventStr:
	db "Event@"

.UnknownStr:
	db "Unknown@"

.MorningStr:
	db "Morning@"

.DayStr:
	db "Day@"

.NightStr:
	db "Night@"

.EveningStr:
	db "Evening@"

AbilityNameString:
	db "Ability:@"

HiddenAbilityNameString:
	db "Hidden Ability:@"

StatsScreen_GetOTName:
; de = wStringBuffer1 = the OT's name
	ld hl, .OTNamePointers
	ld a, [wMonType]
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wMonType]
	cp BUFFERMON
	jr z, .got_name
	ld a, [wCurPartyMon]
	call SkipNames
.got_name
	ld de, wStringBuffer1
	ld bc, MON_NAME_LENGTH
	push de
	rst CopyBytes
	pop de
	farcall CorrectNickErrors
	ld de, wStringBuffer1
	ret

.OTNamePointers:
	dw wPartyMonOTs
	dw wOTPartyMonOTs
	dw wBufferMonOT ; unused
	dw wBufferMonOT ; unused
	dw wBufferMonOT ; unused
	dw wBufferMonOT


; Green page sub-page (A): a cursor on the moves, the highlighted move's
; details in the top half instead of the picture. Party Pokémon outside battle
; can reorder their moves (A, A); elsewhere it's view-only. B leaves.
; The type icons stay on the move rows (all 8 icon slots are in use there).

DEF wMovesSubpageCursor EQUS "wStringBuffer4"     ; 0-3
DEF wMovesSubpageMark   EQUS "wStringBuffer4 + 1" ; 0 = none, else move + 1

StatsScreen_MovesSubpage:
	ld a, [wTempMonMoves]
	and a
	ret z
	xor a
	ld [wMovesSubpageCursor], a
	ld [wMovesSubpageMark], a
	farcall StatsPicWhite_Hide ; text takes the pic's place
	; an animated picture's cells can use VRAM bank 1; the text needs bank 0
	ld a, [wAttrmap]
	and ~VRAM_BANK_1
	call .SetPicAttr
	call PlayClickSFX
.redraw
	call .Draw
.loop
	call DelayFrame
	call GetJoypad
	xor a
	ldh [hJoypadSum], a ; (the presses read here aren't StatsPicWhite_GetJoypad's)
	ldh a, [hJoyPressed]
	bit B_BUTTON_F, a
	jr nz, .b_button
	bit A_BUTTON_F, a
	jr nz, .a_button
	bit D_UP_F, a
	jr nz, .d_up
	bit D_DOWN_F, a
	jr z, .loop
	call .NumMoves
	ld b, a
	ld a, [wMovesSubpageCursor]
	inc a
	cp b
	jr nc, .loop
	ld [wMovesSubpageCursor], a
	jr .redraw

.d_up
	ld a, [wMovesSubpageCursor]
	and a
	jr z, .loop
	dec a
	ld [wMovesSubpageCursor], a
	jr .redraw

.b_button
	call PlayClickSFX
	ld a, [wMovesSubpageMark]
	and a
	jr z, .exit
.unmark
	xor a
	ld [wMovesSubpageMark], a
	jr .redraw

.a_button
	call .CanSwap
	jr nc, .loop
	call PlayClickSFX
	ld a, [wMovesSubpageCursor]
	inc a
	ld b, a
	ld a, [wMovesSubpageMark]
	and a
	jr nz, .swap
	ld a, b
	ld [wMovesSubpageMark], a
	jr .redraw

.swap
	cp b
	jr z, .unmark
	ld hl, wPartyMon1Moves
	ld bc, PARTYMON_STRUCT_LENGTH
	ld a, [wCurPartyMon]
	rst AddNTimes
	push hl
	call .SwapAt
	pop hl
	ld bc, wPartyMon1PP - wPartyMon1Moves
	add hl, bc
	call .SwapAt
	ld hl, wTempMonMoves
	call .SwapAt
	ld hl, wTempMonPP
	call .SwapAt
	xor a
	ld [wMovesSubpageMark], a
	ld de, SFX_SWITCH_POKEMON
	call PlaySFX
	call WaitSFX
	ld de, SFX_SWITCH_POKEMON
	call PlaySFX
	call WaitSFX
	; redraw the move list and its icons
	farcall HideTypeIcons
	hlcoord 0, 8
	lb bc, 10, SCREEN_WIDTH
	call ClearBox
	call StatsScreen_GreenPage
	call .Draw
	call StatsScreen_PlaceTypeIconsFar
	jmp .loop

.exit
; put the top half back (StatsScreen_JoypadAction then reloads the page)
	xor a
	ld [wMovesSubpageMark], a
	ldh [hBGMapMode], a
	hlcoord 0, 0
	lb bc, 7, SCREEN_WIDTH
	call ClearBox
	farcall StatsScreen_InitUpperHalfText ; the colors haven't changed
	; the picture as StatsScreen_PlaceFrontpic places it, without the cry
	; (animated pictures set their own VRAM bank attributes)
	ld hl, wTempMonDVs
	predef GetUnownLetter
	farcall StatsScreen_GetAnimationParam
	jr c, .animated
	farcall StatsScreen_PlaceFrontpic.AnimateMon
	jr .placed
.animated
	farcall StatsScreen_PlaceFrontpic.AnimateEgg
.placed
	farjp HDMATransferAttrmapAndTilemapToWRAMBank3

.SetPicAttr:
; attribute a for the picture's 7x7 cells
	hlcoord 0, 0, wAttrmap
	ld c, 7
.attr_row
	ld b, 7
.attr_col
	ld [hli], a
	dec b
	jr nz, .attr_col
	ld de, SCREEN_WIDTH - 7
	add hl, de
	dec c
	jr nz, .attr_row
	ret

.Draw:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 0
	lb bc, 7, SCREEN_WIDTH
	call ClearBox
	call .Cursors
	call .Details
	farjp HDMATransferAttrmapAndTilemapToWRAMBank3

.CanSwap:
; carry if the moves can be reordered: a party Pokémon, outside battle
	ld a, [wBattleMode]
	and a
	ret nz
	ld a, [wMonType]
	and a ; PARTYMON
	ret nz
	scf
	ret

.NumMoves:
	ld hl, wTempMonMoves
	ld b, 0
.count
	ld a, [hli]
	and a
	jr z, .counted
	inc b
	ld a, b
	cp NUM_MOVES
	jr c, .count
.counted
	ld a, b
	ret

.CurMove:
; a = the highlighted move
	ld a, [wMovesSubpageCursor]
	ld hl, wTempMonMoves
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ret

.SwapAt:
; swap [hl + cursor] and [hl + mark - 1]
	ld a, [wMovesSubpageCursor]
	add l
	ld e, a
	adc h
	sub e
	ld d, a
	ld a, [wMovesSubpageMark]
	dec a
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [de]
	ld b, [hl]
	ld [hl], a
	ld a, b
	ld [de], a
	ret

.Cursors:
; ▶ on the highlighted move, ▷ on the marked one, left of each name (rows 10-16)
	hlcoord 1, 10
	ld d, 0
.cursor_loop
	push hl
.find_name
	ld a, [hli]
	cp ' '
	jr z, .find_name
	cp '▶'
	jr z, .find_name
	cp '▷'
	jr z, .find_name
	dec hl
	dec hl
	ld e, ' '
	ld a, [wMovesSubpageMark]
	dec a
	cp d
	jr nz, .not_marked
	ld e, '▷'
.not_marked
	ld a, [wMovesSubpageCursor]
	cp d
	jr nz, .place_cursor
	ld e, '▶'
.place_cursor
	ld [hl], e
	pop hl
	ld bc, SCREEN_WIDTH * 2
	add hl, bc
	inc d
	ld a, d
	cp NUM_MOVES
	jr nz, .cursor_loop
	ret

.Details:
; name (row 0), Pow/ and Acc/ (row 2), Eff/ (row 3), description (rows 5-6)
	call .CurMove
	ld [wNamedObjectIndex], a
	ld [wCurSpecies], a ; for PrintMoveDescription
	call GetMoveName
	hlcoord 1, 0
	rst PlaceString
	ld de, .PowStr
	hlcoord 1, 2
	rst PlaceString
	ld de, .AccStr
	hlcoord 10, 2
	rst PlaceString
	ld de, .EffStr
	hlcoord 1, 3
	rst PlaceString

	call .CurMove
	ld l, a
	ld a, MOVE_POWER
	call GetMoveAttribute
	hlcoord 5, 2
	ld c, 2 ; 0 and 1 (no or variable power) show "---"
	call .NumberOrDashes

	call .CurMove
	ld l, a
	ld a, MOVE_ACC
	call GetMoveAttribute
	farcall ConvertPercentages
	hlcoord 14, 2
	ld c, 0
	call .NumberOrDashes

	call .CurMove
	ld l, a
	ld a, MOVE_CHANCE
	call GetMoveAttribute
	and a
	jr z, .no_chance
	farcall ConvertPercentages
.no_chance
	hlcoord 5, 3
	ld c, 1
	call .NumberOrDashes

	; the description's second line lands on row 7 (the divider): blank the
	; row, print, then move the line up to row 6 and put the divider back
	hlcoord 0, 7
	ld bc, SCREEN_WIDTH
	ld a, ' '
	rst ByteFill
	hlcoord 1, 5
	predef PrintMoveDescription
	hlcoord 0, 7
	decoord 0, 6
	ld bc, SCREEN_WIDTH
	rst CopyBytes
	hlcoord 0, 7
	ld bc, SCREEN_WIDTH
	ld a, $62 ; horizontal divider (empty HP/exp bar)
	rst ByteFill
	ret

.NumberOrDashes:
; at hl: a as 3 digits, or "---" if a < c
	cp c
	jr c, .dashes
	ld [wStringBuffer2], a
	ld de, wStringBuffer2
	lb bc, 1, 3
	jmp PrintNum
.dashes
	ld de, .DashesStr
	rst PlaceString
	ret

.PowStr:
	db "Pow/@"

.AccStr:
	db "Acc/@"

.EffStr:
	db "Eff/@"

.DashesStr:
	db "---@"

StatsScreen_GreenPage:
; The item's name (row 8), the moves' names (rows 10-16) and their PP
; (rows 11-17, low PP tinted).
	ld de, .ItemStr
	hlcoord 0, 8
	rst PlaceString
	ld de, .ThreeDashesStr
	ld a, [wTempMonItem]
	and a
	jr z, .got_item_name
	ld [wNamedObjectIndex], a
	call GetItemName
.got_item_name
	hlcoord 8, 8
	rst PlaceString
	ld hl, wTempMonMoves
	ld de, wListMoves_MoveIndicesBuffer
	ld bc, NUM_MOVES
	rst CopyBytes
	hlcoord 1, 10
	ld a, SCREEN_WIDTH * 2
	ld [wListMovesLineSpacing], a
	predef ListMoves ; (sets wNumMoves for ListMovePP)
	hlcoord 12, 11
	ld a, SCREEN_WIDTH * 2
	ld [wListMovesLineSpacing], a
	predef ListMovePP
	call StatsScreen_ClearPPLabels
	jmp StatsScreen_TintPP

.ItemStr:
	db "Item@"

.ThreeDashesStr:
	db "---@"

StatsScreen_PlacePicture:
; The 3x3 picture tiles from tile a (StatsScreenItemPicture) at hl, in BG palette d.
	ld c, 3
.row
	ld b, 3
.col
	ld [hli], a
	push hl
	push de
	ld de, wAttrmap - wTilemap - 1
	add hl, de
	pop de
	ld [hl], d
	pop hl
	inc a
	dec b
	jr nz, .col
	push de
	ld de, SCREEN_WIDTH - 3
	add hl, de
	pop de
	dec c
	jr nz, .row
	ret

StatsScreen_PlaceTopItem:
; The held item's picture right of the Pokémon (rows 4-6), on every page.
	ld a, [wTempMonItem]
	and a
	jr z, .none
	ld c, PAL_STATS_TOP_PICTURE
	ld hl, vTiles2 tile STATS_TOP_PICTURE_TILE
	farcall StatsScreenItemPicture
	hlcoord STATS_TOP_PICTURE_X, STATS_TOP_PICTURE_Y
	ld a, STATS_TOP_PICTURE_TILE
	ld d, PAL_STATS_TOP_PICTURE
	jr StatsScreen_PlacePicture

.none
	hlcoord STATS_TOP_PICTURE_X, STATS_TOP_PICTURE_Y
	lb bc, 3, 3
	jmp ClearBox

StatsScreen_LoadTabVariants:
; The orange page's square shares the pink page's palette, in its colour 1: copies of the
; small square's bottom tiles ($38-$39) and the large square's ($3a-$3d) with colour 2
; turned into colour 1, in vTiles2 tiles STATS_TAB_VARIANT_TILE (6).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld hl, StatsScreenPageTilesGFX + ($38 - $31) tiles
	ld de, wDecompressScratch
	ld bc, 6 tiles
	ld a, BANK(StatsScreenPageTilesGFX)
	call FarCopyBytes
	ld hl, wDecompressScratch
	ld b, 6 * TILE_WIDTH ; rows
.loop
	ld a, [hli]
	ld c, a ; first bit plane
	ld e, [hl] ; second bit plane
	or e
	dec hl
	ld [hli], a ; colours 1, 2 and 3 set the first plane
	ld a, c
	and e
	ld [hli], a ; only colour 3 sets the second
	dec b
	jr nz, .loop
	ld de, wDecompressScratch
	ld hl, vTiles2 tile STATS_TAB_VARIANT_TILE
	lb bc, BANK(@), 6 ; (the source is in WRAM)
	call Get2bppViaHDMA
	pop af
	ldh [rSVBK], a
	ret

StatsScreen_PageIndicators::
; The four page squares on rows 5-6, page c's the large one. The blue and orange pages'
; use the tiles in colour 1 (StatsScreen_LoadTabVariants): they share the green and pink
; squares' palettes. Preserves bc.
	push bc
	hlcoord 11, 5
	ld b, PINK_PAGE
.square
	ld a, b
	cp c
	ld e, 0
	jr nz, .small
	ld e, 4
.small
	cp BLUE_PAGE
	jr c, .got_tiles
	ld a, e
	add 8
	ld e, a
.got_tiles
	ld d, 0
	push hl
	ld hl, .Squares
	add hl, de
	ld d, h
	ld e, l
	pop hl
	push hl
	ld a, [de]
	inc de
	ld [hli], a
	ld a, [de]
	inc de
	ld [hl], a
	push bc
	ld bc, SCREEN_WIDTH - 1
	add hl, bc
	pop bc
	ld a, [de]
	inc de
	ld [hli], a
	ld a, [de]
	ld [hl], a
	pop hl
	inc hl
	inc hl
	inc b
	ld a, b
	cp NUM_STAT_PAGES
	jr nz, .square
	pop bc
	ret

.Squares:
	db $36, $37, $38, $39 ; small: top left, top right, bottom left, bottom right
	db $3a, $3b, $3c, $3d ; large
	db $36, $37, STATS_TAB_VARIANT_TILE, STATS_TAB_VARIANT_TILE + 1 ; orange, small
	db STATS_TAB_VARIANT_TILE + 2, STATS_TAB_VARIANT_TILE + 3, STATS_TAB_VARIANT_TILE + 4, STATS_TAB_VARIANT_TILE + 5 ; orange, large

StatsScreen_MoveRow:
; hl = column 0 of move a's name row (row 10 + 2a). Preserves bc.
	hlcoord 0, 10
	ld de, SCREEN_WIDTH * 2
	and a
	ret z
.loop
	add hl, de
	dec a
	jr nz, .loop
	ret

StatsScreen_ClearPPLabels:
; Take away ListMovePP's "PP" (or "-") at column 12 of rows 11-17.
	hlcoord 12, 11
	ld de, SCREEN_WIDTH * 2 - 1
	ld b, NUM_MOVES
	ld a, ' '
.loop
	ld [hli], a
	ld [hl], a
	add hl, de
	dec b
	jr nz, .loop
	ret

StatsScreen_TintPP:
; Each move's PP numbers (columns 15-19 of the row under its name): orange when a quarter
; or less of its PP is left, red when none is (StatsScreen_TintNatureRows's way).
	ld b, 0
.loop
	push bc
	ld a, b
	call StatsScreen_MoveRow
	ld bc, SCREEN_WIDTH + 15
	add hl, bc
	push hl
	; untinted first (a reordered move's row may have been tinted)
	ld de, wAttrmap - wTilemap
	add hl, de
	xor a
	ld bc, 5
	rst ByteFill
	pop hl
	pop bc
	push bc
	push hl
	ld a, [wNumMoves]
	cp b
	jr z, .done
	jr c, .done
	; the max PP (as ListMovePP gets it)
	ld hl, wMenuCursorY
	ld a, [hl]
	push af
	ld [hl], b
	push hl
	farcall GetMaxPPOfMove
	pop hl
	pop af
	ld [hl], a
	pop hl
	pop bc
	push bc
	push hl
	ld a, b
	ld hl, wTempMonPP
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	and PP_MASK
	ld c, VRAM_BANK_1 | PAL_STATS_PP_EMPTY
	jr z, .tint
	add a
	add a
	ld b, a
	ld a, [wTempPP]
	cp b
	jr c, .done ; more than a quarter left
	ld c, VRAM_BANK_1 | PAL_STATS_PP_LOW
.tint
	pop hl
	push hl
	ld b, 5
.cell
	ld a, [hl]
	cp $80
	jr c, .next_cell ; a blank
	push hl
	push bc
	call StatsScreen_TintNatureRows.CopyTile
	pop bc
	pop hl
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld [hl], c
	pop hl
.next_cell
	inc hl
	dec b
	jr nz, .cell
.done
	pop hl
	pop bc
	inc b
	ld a, b
	cp NUM_MOVES
	jr nz, .loop
	ret

StatsScreen_PlaceSpeciesAndItem:
; The species' name on row 4 (unless the nickname on row 2 is that name), the held item's
; picture and the orange page square's tiles.
	call StatsScreen_LoadTabVariants
	call StatsScreen_PlaceTopItem
	ld a, [wBaseSpecies]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	hlcoord 8, 2
	push de
.compare
	ld a, [de]
	cp '@'
	jr z, .name_end
	cp [hl]
	jr nz, .different
	inc de
	inc hl
	jr .compare

.name_end
	ld a, [hl]
	cp ' '
	jr nz, .different
	pop de
	ret

.different
	pop de
	hlcoord 10, 4 ; (right of the item's picture)
	rst PlaceString
	ret

StatsScreen_SetPagePals:
; c = the page about to show (before LoadStatsScreenPals applies the palettes). The pink
; and blue pages get the HP bar's colours back in palette 0 (the pictures borrow them);
; the green page's colour 2 of palette 2 is the low PP's orange, the others' the exp
; bar's blue. Preserves bc.
	push bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, c
	push af
	cp GREEN_PAGE
	jr z, .no_hp
	cp ORANGE_PAGE
	jr z, .no_hp
	ld a, [wCurHPPal]
	add a
	add a
	ld e, a
	ld d, 0
	ld hl, HPBarPals
	add hl, de
	ld de, wBGPals1 palette 0 + PAL_COLOR_SIZE
	ld bc, PAL_COLOR_SIZE * 2
	ld a, BANK(HPBarPals)
	call FarCopyBytes
.no_hp
	pop af
	cp GREEN_PAGE
	ld hl, .LowPPOrange
	ld a, BANK(@)
	jr z, .got_color
	ld hl, ExpBarPalette + PAL_COLOR_SIZE
	ld a, BANK(ExpBarPalette)
.got_color
	ld de, wBGPals1 palette PAL_STATS_EXP + PAL_COLOR_SIZE * 2
	ld bc, PAL_COLOR_SIZE
	call FarCopyBytes
	pop af
	ldh [rSVBK], a
	pop bc
	ret

.LowPPOrange:
	RGB 31, 15, 00

INCLUDE "engine/pokemon/print_abilities.asm"
