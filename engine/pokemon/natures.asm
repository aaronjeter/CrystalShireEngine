; Natures: MON_NATURE_MASK of MON_MARKS holds a nature (0 to NUM_NATURES - 1) =
; the stat it raises * NUM_NATURE_STATS + the stat it lowers, in the order
; Attack, Defense, Speed, Sp. Atk, Sp. Def. A nature that raises and lowers the
; same stat changes nothing. Stats change in CalcMonStatC.

ApplyNatureToStat::
; The stat c (STAT_*) just calculated into hMultiplicand + 1 (big endian) for
; the Pokemon whose EVs - 1 are at hl: 11/10 of it if its nature raises the
; stat, 9/10 if it lowers it (rounded down, at most MAX_STAT_VALUE). HP never
; changes.
	ld a, c
	sub STAT_ATK
	ret c ; STAT_HP
	ld c, a ; 0-4
	ld de, MON_MARKS - (MON_EVS - 1)
	add hl, de
	ld a, [hl]
	call GetNatureStats
	ld a, d
	cp e
	ret z
	cp c
	jr z, .raise
	ld a, e
	cp c
	ret nz
; lower: the stat - ceil(the stat / 10)
	call .Tenth
	ld a, e
	and a
	jr z, .no_remainder
	inc bc
.no_remainder
	ldh a, [hMultiplicand + 2]
	sub c
	ldh [hMultiplicand + 2], a
	ldh a, [hMultiplicand + 1]
	sbc b
	ldh [hMultiplicand + 1], a
	ret

.raise
; the stat + floor(the stat / 10)
	call .Tenth
	ldh a, [hMultiplicand + 2]
	add c
	ld l, a
	ldh a, [hMultiplicand + 1]
	adc b
	ld h, a
	ld a, h
	cp HIGH(MAX_STAT_VALUE + 1)
	jr c, .store
	jr nz, .max
	ld a, l
	cp LOW(MAX_STAT_VALUE + 1)
	jr c, .store
.max
	ld hl, MAX_STAT_VALUE
.store
	ld a, h
	ldh [hMultiplicand + 1], a
	ld a, l
	ldh [hMultiplicand + 2], a
	ret

.Tenth:
; bc = the stat / 10, e = the remainder
	ldh a, [hMultiplicand + 1]
	ld h, a
	ldh a, [hMultiplicand + 2]
	ld l, a
	ld bc, 0
.tenth_loop
	ld a, h
	and a
	jr nz, .subtract
	ld a, l
	cp 10
	jr c, .tenth_done
.subtract
	ld a, l
	sub 10
	ld l, a
	jr nc, .no_borrow
	dec h
.no_borrow
	inc bc
	jr .tenth_loop
.tenth_done
	ld e, l
	ret

GetNatureStats::
; a = a MON_MARKS byte -> d = the stat its nature raises, e = the one it lowers
; (0-4: Attack, Defense, Speed, Sp. Atk, Sp. Def), a = the nature.
; Preserves bc and hl.
	call GetNature
	push af
	ld d, 0
.loop
	cp NUM_NATURE_STATS
	jr c, .done
	sub NUM_NATURE_STATS
	inc d
	jr .loop
.done
	ld e, a
	pop af
	ret

GetNature::
; a = a MON_MARKS byte -> a = its nature (0 to NUM_NATURES - 1)
	and MON_NATURE_MASK
	rrca
	rrca
	rrca
	cp NUM_NATURES
	ret c
	xor a
	ret

RollNatureBits::
; a = a random nature as MON_NATURE_MASK bits. Preserves bc, de and hl.
.roll
	call Random
	and MON_NATURE_MASK >> MON_NATURE_SHIFT
	cp NUM_NATURES
	jr nc, .roll
	add a
	add a
	add a
	ret

RollWildNatureBits::
; a = the nature of a new wild Pokemon with DVs bc, as MON_NATURE_MASK bits:
; random, but a roaming Pokemon's always comes from its DVs (which stay with
; it). Preserves bc, de and hl.
	ld a, [wBattleType]
	cp BATTLETYPE_ROAMING
	jr z, .from_dvs
.roll
	call BattleRandom
	and MON_NATURE_MASK >> MON_NATURE_SHIFT
	cp NUM_NATURES
	jr nc, .roll
	jr .got_nature

.from_dvs
	ld a, b
	xor c
.mod
	cp NUM_NATURES
	jr c, .got_nature
	sub NUM_NATURES
	jr .mod

.got_nature
	add a
	add a
	add a
	ret

SetNewMonNature::
; Gives the new Pokemon at hl (box_struct or party_struct) a random nature.
; Preserves af, bc, de and hl.
	push af
	push hl
	push bc
	ld bc, MON_MARKS
	add hl, bc
	call RollNatureBits
	ld b, a
	ld a, [hl]
	and LOW(~MON_NATURE_MASK)
	or b
	ld [hl], a
	pop bc
	pop hl
	pop af
	ret

SetEggNature::
; wEggMonMarks gets a nature: that of a parent holding an Everstone (the first
; Day-Care Pokemon's if both do), else a random one.
	ld hl, wBreedMon1Item
	ld de, wBreedMon1Marks
	call .HoldsEverstone
	jr z, .inherit
	ld hl, wBreedMon2Item
	ld de, wBreedMon2Marks
	call .HoldsEverstone
	jr z, .inherit
	call RollNatureBits
	jr .set
.inherit
	ld a, [de]
	and MON_NATURE_MASK
.set
	ld b, a
	ld a, [wEggMonMarks]
	and LOW(~MON_NATURE_MASK)
	or b
	ld [wEggMonMarks], a
	ret

.HoldsEverstone:
; z if the item at hl is an Everstone. Preserves de.
	ld a, [hl]
	push de
	call GetItemIndexFromID
	pop de
	cphl16 EVERSTONE
	ret

CopyNatureName::
; a = a MON_MARKS byte -> wStringBuffer1 = its nature's name; d = the stat it
; raises, e = the one it lowers (as GetNatureStats).
	ld de, wStringBuffer1
; fallthrough
CopyNatureNameTo:
; As CopyNatureName, with the name copied to de.
	push de
	call GetNatureStats
	pop bc
	push de
	ld hl, NatureNames
	call GetNthString
	ld d, b
	ld e, c
.copy
	ld a, [hli]
	ld [de], a
	inc de
	cp "@"
	jr nz, .copy
	pop de
	ret

NatureNames:
; raised stat * NUM_NATURE_STATS + lowered stat
	db "Hardy@"   ; Attack
	db "Lonely@"
	db "Brave@"
	db "Adamant@"
	db "Naughty@"
	db "Bold@"    ; Defense
	db "Docile@"
	db "Relaxed@"
	db "Impish@"
	db "Lax@"
	db "Timid@"   ; Speed
	db "Hasty@"
	db "Serious@"
	db "Jolly@"
	db "Naive@"
	db "Modest@"  ; Sp. Atk
	db "Mild@"
	db "Quiet@"
	db "Bashful@"
	db "Rash@"
	db "Calm@"    ; Sp. Def
	db "Gentle@"
	db "Sassy@"
	db "Careful@"
	db "Quirky@"

MintChooseNature::
; The Mint's menus for party Pokemon wCurPartyMon (nickname in wStringBuffer1):
; the stat to raise, the stat to lower (the same one: a nature that changes
; nothing), then a question. Returns carry if the player backed out; else nz
; if the Pokemon already has that nature (nothing changes); else z with the
; nature set and its name in wStringBuffer2.
	ld hl, .RaiseText
	call PrintText
	call .StatMenu
	ret c
	push af
	ld hl, .LowerText
	call PrintText
	call .StatMenu
	jr nc, .chosen
	pop bc
	ret
.chosen
	ld e, a
	pop af
	ld d, a
; the new nature; every nature that changes nothing counts as nature 0
	cp e
	ld a, 0
	jr z, .got_new
	ld a, d
	add a
	add a
	add d ; * NUM_NATURE_STATS
	add e
.got_new
	ld c, a
	push bc
	ld a, MON_MARKS
	call GetPartyParamLocation
	ld a, [hl]
	call GetNatureStats
	ld b, a
	ld a, d
	cp e
	jr nz, .got_old
	ld b, 0
.got_old
	ld a, b
	pop bc
	cp c
	jr nz, .different
	or 1 ; nz, no carry
	ret
.different
	push bc
	ld a, c
	add a
	add a
	add a
	ld de, wStringBuffer2
	call CopyNatureNameTo
	ld hl, .ConfirmText
	call PrintText
	call YesNoBox
	pop bc
	ret c
	ld a, MON_MARKS
	call GetPartyParamLocation
	ld a, c
	add a
	add a
	add a
	ld c, a
	ld a, [hl]
	and LOW(~MON_NATURE_MASK)
	or c
	ld [hl], a
	xor a ; z, no carry
	ret

.StatMenu:
; a = the nature stat picked (0-4), or carry if the player backed out
	ld hl, .MenuHeader
	call LoadMenuHeader
	call VerticalMenu
	push af
	call CloseWindow
	pop af
	ret c
	ld a, [wMenuCursorY]
	dec a
	ld hl, .MenuStats
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	and a
	ret

.MenuStats:
; the menu's rows as nature stats (Attack, Defense, Speed, Sp. Atk, Sp. Def)
	db 0, 1, 3, 4, 2

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 10, 0, SCREEN_WIDTH - 1, 11
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR ; flags
	db 5 ; items
	db "Attack@"
	db "Defense@"
	db "Sp. Atk@"
	db "Sp. Def@"
	db "Speed@"

.RaiseText:
	text "Raise which stat?"
	done

.LowerText:
	text "Lower which stat?"
	done

.ConfirmText:
	text "Make @"
	text_ram wStringBuffer1
	text_start
	line "@"
	text_ram wStringBuffer2
	text "?"
	done

MintPrintChanged::
; "<nickname> became <nature>!" (wStringBuffer1, wStringBuffer2)
	ld hl, .Text
	jmp PrintText

.Text:
	text_ram wStringBuffer1
	text_start
	line "became @"
	text_ram wStringBuffer2
	text "!"
	prompt
