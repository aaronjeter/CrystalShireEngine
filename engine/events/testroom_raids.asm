; The Test Room's raid picker: the RaidSpecies Pokémon, then one of its styles.

TestroomPickRaidMon::
; special: the player picks a Pokémon of RaidSpecies, or "Random". wTempWildMonSpecies = the
; Pokémon, its name in wStringBuffer3, and wScriptVar = TRUE; or wScriptVar = FALSE.
	ld hl, .MenuHeader
	call TestroomRaidMenu
	ld hl, wScriptVar
	ld [hl], FALSE
	ret z
	ld [hl], TRUE
	and a
	jr nz, .got_entry
	ld a, NUM_RAID_SPECIES
	call RandomRange
	inc a
.got_entry
	call TestroomRaidEntryID
	ld [wTempWildMonSpecies], a
	ld [wNamedObjectIndex], a
	call GetPokemonName
	ld hl, wStringBuffer1
	ld de, wStringBuffer3
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
	ld a, 1 << 7 ; (as loadwildmon)
	ld [wBattleScriptFlags], a
	ret

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 8, 1, SCREEN_WIDTH - 2, TEXTBOX_Y - 2
	dw .MenuData
	db 1 ; default option

.MenuData:
	db SCROLLINGMENU_DISPLAY_ARROWS ; flags
	db 5, 0 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dba .List
	dba .PlaceName
	dba NULL
	dba NULL

.List:
; "Random", then the RaidSpecies entries from 1
	db NUM_RAID_SPECIES + 1
	for n, NUM_RAID_SPECIES + 1
		db n
	endr
	db -1

.PlaceName:
	push de
	ld de, TestroomRaidRandomString
	ld a, [wMenuSelection]
	and a
	jr z, .place
	call TestroomRaidEntryID
	ld [wNamedObjectIndex], a
	call GetPokemonName
.place
	pop hl
	jmp PlaceString

TestroomPickRaidStyle::
; special, after TestroomPickRaidMon: the player picks one of its styles, or "Random".
; wBossID = the style's first record and wScriptVar = TRUE, or wScriptVar = FALSE.
	call TestroomRaidStyles
; the list: "Random" and the styles + 1
	ld hl, wRaidStyleListCount
	push hl
	xor a
	ld [hli], a
	ld [hli], a
	ld b, 1 ; entries
	ld c, b ; style + 1
.loop
	srl d
	jr nc, .next
	ld a, c
	ld [hli], a
	inc b
.next
	inc c
	ld a, d
	and a
	jr nz, .loop
	ld [hl], -1
	pop hl
	ld [hl], b
	ld hl, .MenuHeader
	call TestroomRaidMenu
	ld hl, wScriptVar
	ld [hl], FALSE
	ret z
	ld [hl], TRUE
	dec a
	cp -1
	jr nz, .got_style
	call TestroomRaidStyles
	ld a, d
	call RaidPickStyle
.got_style
	jmp RaidStyleBoss

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 5, 1, SCREEN_WIDTH - 2, TEXTBOX_Y - 2
	dw .MenuData
	db 1 ; default option

.MenuData:
	db 0 ; flags
	db 5, 0 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dbw 0, wRaidStyleListCount
	dba .PlaceName
	dba NULL
	dba NULL

.PlaceName:
	push de
	ld a, [wMenuSelection]
	ld hl, .Names
	call GetNthString
	ld d, h
	ld e, l
	pop hl
	jmp PlaceString

.Names:
	list_start
TestroomRaidRandomString:
	li "Random"
	li "Brute"
	li "Wall"
	li "Speedster"
	li "Elementalist"
	li "Pack leader"
	li "Trickster"
	assert_list_length NUM_RAID_STYLES + 1

TestroomRaidStyles:
; d = the RAID_* flags of wTempWildMonSpecies
	ld a, [wTempWildMonSpecies]
	call GetPokemonIndexFromID
	call RaidFindSpecies
	ld bc, RAIDMON_STYLES
	add hl, bc
	ld d, [hl]
	ret

TestroomRaidEntryID:
; a = the 8-bit ID of the RaidSpecies entry a (from 1)
	dec a
	ld hl, RaidSpecies
	ld bc, RAIDMON_LENGTH
	rst AddNTimes
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jmp GetPokemonIDFromIndex

TestroomRaidMenu:
; The scrolling menu at hl over the map. a = the entry picked, or z if the player backed out.
	push hl
	xor a
	ld [wItemFlags], a ; the list's entries are plain bytes
	call LoadStandardMenuHeader
	pop hl
	call CopyMenuHeader
	call InitScrollingMenu
	call UpdateSprites
	ld a, 1
	ld [wMenuCursorPosition], a
	xor a
	ld [wMenuScrollPosition], a
	call ScrollingMenu
	call CloseWindow
	ld a, [wMenuJoypad]
	cp B_BUTTON
	ret z
	ld a, [wMenuSelection]
	ret
