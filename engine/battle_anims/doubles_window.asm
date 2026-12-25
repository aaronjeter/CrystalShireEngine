; Per-line battle effects on the double battle screen (Tackle, wobbles, Night Shade...)
; shift whole screen lines, and the pics on a side share their lines. To move only the
; targeted pic, the screen from one of the pics to the right and bottom edges is copied onto
; the window layer while the effect runs (a "held" pic, whose copy on the background is
; blanked):
; - the window holds the pic to the right of the moving one: the background moves (SCX or
;   SCY), and the window keeps that pic and all that's right of it still;
; - the window holds the moving pic (SCX only): LCDDoublesWX moves the window instead
;   (rWX = hWX - the line's SCX value), and the background, all that's left of it, stays
;   still.
; What's on the moving side of the window's edge moves too: a double battle's left pic with
; an SCY effect on the right one; in triples and raids, also the pic left of a middle one.
; DoublesAnimLYRange starts it (BGEffect_DoublesLYRange), DoublesAnimWindowOff ends it (the
; effects' LCD resets, and the end of every battle animation).

DEF DOUBLES_WINDOW_WX_F EQU 7 ; wDoublesAnimWindow: the window moves (LCDDoublesWX)
DEF DOUBLES_WINDOW_ON_F EQU 6 ; wDoublesAnimWindow: the window is shown
DEF DOUBLES_WINDOW_BLANK_ATTR EQU PAL_BATTLE_BG_ENEMY_HP ; the empty field's palette (DoublesBuildAttrmap)
DEF DOUBLES_WINDOW_MARGIN EQU 4 ; blank columns after the copy of a moving pic (it goes up to 32 pixels left)

DEF WINDOW_NONE EQU -1
DEF WINDOW_MOVES EQU 1 << DOUBLES_WINDOW_WX_F

MACRO window_row
; For effects on a slot's pic: the line before its rows (a line takes the value of the one
; before; 0 at the top) and their last one's number - 1 (most effects go one further), the size
; of the held pic, and the held pic's x for SCX effects (with WINDOW_MOVES if it's the moving
; pic itself) and for SCY ones, or WINDOW_NONE. The held pic is in the same rows.
	db \1, \2, \3, \4, \5
ENDM

MACRO small_window_row
; the cell's first row, then as above
	window_row (\1) * TILE_WIDTH - 1, (\1 + SMALL_PIC_SIZE) * TILE_WIDTH - 2, SMALL_PIC_SIZE, \2, \3
ENDM

DEF DOUBLES_WINDOW_ROW_SIZE EQU 5

DoublesWindowRows: ; (DoublesSlotGeometry)
	table_width DOUBLES_WINDOW_ROW_SIZE
	window_row 7 * TILE_WIDTH - 1, 13 * TILE_WIDTH - 2, 6, 6, 6 ; BATTLER_SLOT_P1
	window_row 7 * TILE_WIDTH - 1, 13 * TILE_WIDTH - 2, 6, 6 | WINDOW_MOVES, WINDOW_NONE ; BATTLER_SLOT_P2
	ds 2 * DOUBLES_WINDOW_ROW_SIZE, 0
	window_row 0, 7 * TILE_WIDTH - 2, 7, 13, 13 ; BATTLER_SLOT_E1
	window_row 0, 7 * TILE_WIDTH - 2, 7, 13 | WINDOW_MOVES, WINDOW_NONE ; BATTLER_SLOT_E2
	ds 1 * DOUBLES_WINDOW_ROW_SIZE, 0
	assert_table_length NUM_BATTLER_SLOTS

TriplesWindowRows: ; (TriplesSlotGeometry)
	table_width DOUBLES_WINDOW_ROW_SIZE
	small_window_row 9, 4, 4 ; BATTLER_SLOT_P1
	small_window_row 9, 8, 8 ; BATTLER_SLOT_P2
	small_window_row 9, 8 | WINDOW_MOVES, 12 ; BATTLER_SLOT_P3 (12: the HP boxes)
	ds 1 * DOUBLES_WINDOW_ROW_SIZE, 0
	small_window_row 1, 12, 12 ; BATTLER_SLOT_E1
	small_window_row 1, 12 | WINDOW_MOVES, 16 ; BATTLER_SLOT_E2
	small_window_row 1, 16 | WINDOW_MOVES, WINDOW_NONE ; BATTLER_SLOT_E3
	assert_table_length NUM_BATTLER_SLOTS

RaidWindowRows: ; (RaidSlotGeometry)
	table_width DOUBLES_WINDOW_ROW_SIZE
	small_window_row 9, 4, 4 ; BATTLER_SLOT_P1
	small_window_row 9, 8, 8 ; BATTLER_SLOT_P2
	small_window_row 9, 8 | WINDOW_MOVES, 12 ; BATTLER_SLOT_P3
	ds 1 * DOUBLES_WINDOW_ROW_SIZE, 0
	small_window_row 3, 8, 8 ; BATTLER_SLOT_E1
	window_row 0, 7 * TILE_WIDTH - 2, 7, 13 | WINDOW_MOVES, WINDOW_NONE ; BATTLER_SLOT_E2: the boss
	small_window_row 3, 13, 13 ; BATTLER_SLOT_E3
	assert_table_length NUM_BATTLER_SLOTS

DoublesAnimLYRange::
; A per-line effect starts on the double battle screen: hLCDCPointer = its register, d = 0 for
; the enemy's side. Returns its lines in d (the first) and e (the last + 1), and starts the
; window. Preserves bc, hl.
	push bc
	push hl
	ld bc, wAreaSlots ; area = side (no ally hits)
	ld a, d
	and a
	jr nz, .got_area
	inc bc ; the enemy's side
.got_area
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	ld hl, DoublesWindowRows
	jr z, .got_table
	ld hl, TriplesWindowRows
	cp DOUBLES_LAYOUT_TRIPLES
	jr z, .got_table
	ld hl, RaidWindowRows
.got_table
	ld a, [bc]
	ld c, a
	ld b, 0
rept DOUBLES_WINDOW_ROW_SIZE
	add hl, bc
endr
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	push de
	call .window
	pop de
	pop hl
	pop bc
	ret

.window
; hl = the rest of the row
	ld a, [wDoublesAnimWindow]
	and a
	ret nz ; already on
	ld a, [hli]
	ld b, a ; the size
	ldh a, [hLCDCPointer]
	cp LOW(rSCX)
	jr z, .got_x
	cp LOW(rSCY)
	ret nz
	inc hl
.got_x
	ld a, [hl]
	cp WINDOW_NONE
	ret z
	ld c, a
	and WINDOW_MOVES
	or 1 << DOUBLES_WINDOW_ON_F
	ld [wDoublesAnimWindow], a
	ld a, c
	and ~WINDOW_MOVES
	ld [wDoublesAnimWindowX], a
	ld a, d
	inc a ; (the line before its rows, or their first one)
	srl a
	srl a
	srl a
	ld [wDoublesAnimWindowY], a
	ld a, b
	ld [wDoublesAnimWindowSize], a
	ldh a, [hWX]
	ld [wDoublesAnimWindowSavedWX], a
	ldh a, [hWY]
	ld [wDoublesAnimWindowSavedWY], a

	call DoublesWindowCopyScreen
	ld a, [wDoublesAnimWindowX]
	add a
	add a
	add a
	add 7 ; (rWX is the window's x + 7)
	ldh [hWX], a
	ldh [rWX], a ; (the cutscene VBlank handlers don't copy hWX and hWY)
	ld a, [wDoublesAnimWindowY]
	add a
	add a
	add a
	ldh [hWY], a
	ldh [rWY], a
	ld a, [wDoublesAnimWindow]
	bit DOUBLES_WINDOW_WX_F, a
	jr z, .blank
; the window moves the held pic
	farcall FieldGradientEffectWX ; LCDDoublesWX has the LCD interrupt (beside the field's gradient)
.blank
; the background's copy of the held pic is blanked once the window is shown (next frame),
; so neither the held pic moving away nor one moving under it shows a stray copy
	call DelayFrame
	ld a, TRUE
	jr DoublesWindowSwapPic

DoublesAnimWindowOff::
; The per-line effect ends: put the background back and hide the window. Preserves bc, de, hl.
	push bc
	push de
	push hl
	call .off
	pop hl
	pop de
	pop bc
	ret

.off
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	ret nc ; (wDoublesAnimWindow is in the battle variables' union)
	ld a, [wDoublesAnimWindow]
	and a
	ret z
	bit DOUBLES_WINDOW_WX_F, a
	jr z, .restore
	ld hl, rIE
	res LCD_STAT, [hl] ; (LCDGeneric would move the background)
	di
	ld a, LOW(LCDGeneric)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDGeneric)
	ldh [hFunctionTargetHi], a
	ei
	ldh a, [hWX]
	ldh [rWX], a
	farcall FieldGradientEffectOff ; (the field's gradient has the LCD interrupt again)
.restore
	xor a
	call DoublesWindowSwapPic
	ld a, [wDoublesAnimWindowSavedWY]
	ldh [hWY], a
	ldh [rWY], a
; (once it has started, the window stays on to the end of the frame whatever rWY is: at its
; old x for that long)
	ld a, [wDoublesAnimWindowY]
	add a
	add a
	add a
	ld b, a
	ldh a, [rLY]
	cp b
	jr c, .hidden ; not started
.wait
	ld b, a
	ldh a, [rLY]
	cp SCREEN_HEIGHT_PX
	jr nc, .hidden
	cp b
	jr nc, .wait ; (lower: the next frame)
.hidden
	ld a, [wDoublesAnimWindowSavedWX]
	ldh [hWX], a
	ldh [rWX], a
	xor a
	ld [wDoublesAnimWindow], a
	ret

DoublesWindowSwapPic:
; a = TRUE: save the held pic's tiles and attributes (wTilemap, wAttrmap) and blank
; them; FALSE: put them back. Then the background map gets them too.
	ld [wDoublesAnimWindowSaving], a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDoublesAnimWindowBuf)
	ldh [rSVBK], a
	call DoublesWindowPicPos
	push hl
	ld de, wDoublesAnimWindowBuf
	ld a, [wDoublesAnimWindowSize]
	ld [wDoublesAnimWindowRows], a
.row
	push hl
	ld a, [wDoublesAnimWindowSize]
	ld [wDoublesAnimWindowCols], a
.col
	ld bc, wAttrmap - wTilemap
	ld a, [wDoublesAnimWindowSaving]
	and a
	jr z, .restore
	ld a, [hl]
	ld [de], a
	inc de
	ld [hl], ' '
	push hl
	add hl, bc
	ld a, [hl]
	ld [de], a
	inc de
	ld [hl], DOUBLES_WINDOW_BLANK_ATTR
	pop hl
	jr .next

.restore
	ld a, [de]
	inc de
	ld [hl], a
	push hl
	add hl, bc
	ld a, [de]
	inc de
	ld [hl], a
	pop hl
.next
	inc hl
	ld a, [wDoublesAnimWindowCols]
	dec a
	ld [wDoublesAnimWindowCols], a
	jr nz, .col
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld a, [wDoublesAnimWindowRows]
	dec a
	ld [wDoublesAnimWindowRows], a
	jr nz, .row
	pop hl
	pop af
	ldh [rSVBK], a
; the background map
	ld a, [wDoublesAnimWindowY]
	ld e, a
	ld d, 0
	ld b, 5
.times32
	sla e
	rl d
	dec b
	jr nz, .times32
	ld a, [wDoublesAnimWindowX]
	add e
	ld e, a
	ld a, HIGH(vBGMap0)
	adc d
	ld d, a ; de = vBGMap0 + y * BG_MAP_WIDTH + x
	ld a, [wDoublesAnimWindowSize]
	ld b, a
	ld c, 0
	jr DoublesWindowCopyRect

DoublesWindowClearPic::
; A battle animation has cleared the pic of area a (0: the player's, 1: the enemy's): if it's
; the moving one that the window holds, clear it there too, and don't bring it back when the
; window closes. Clobbers everything.
	ld c, a
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	ret nc
	ld a, [wDoublesAnimWindow]
	bit DOUBLES_WINDOW_WX_F, a
	ret z
	ld a, [wDoublesAnimWindowY]
	cp 7 ; the player's pics' first row in a double battle; the enemy's are all above it
	ld a, 0
	adc a ; 1: the held pic is an enemy
	cp c
	ret nz
	call DoublesWindowPicPos
	push hl
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDoublesAnimWindowBuf)
	ldh [rSVBK], a
	ld hl, wDoublesAnimWindowBuf
	ld b, (wDoublesAnimWindowBufEnd - wDoublesAnimWindowBuf) / 2
.blank
	ld a, ' '
	ld [hli], a
	ld a, DOUBLES_WINDOW_BLANK_ATTR
	ld [hli], a
	dec b
	jr nz, .blank
	pop af
	ldh [rSVBK], a
	pop hl ; (blank there)
	ld de, vBGMap1
	ld a, [wDoublesAnimWindowSize]
	ld b, a
	ld c, 0
	jr DoublesWindowCopyRect

DoublesWindowPicPos:
; hl = wTilemap at the held pic (wDoublesAnimWindowX, Y)
	ld a, [wDoublesAnimWindowY]
	ld l, a
	ld h, 0
	ld e, l
	ld d, h
	add hl, hl
	add hl, hl
	add hl, de
	add hl, hl
	add hl, hl ; y * SCREEN_WIDTH
	ld a, [wDoublesAnimWindowX]
	ld e, a
	add hl, de
	ld de, wTilemap
	add hl, de
	ret

DoublesWindowCopyScreen:
; The window map: the screen from the held pic's x and y to the right and bottom
; edges, then DOUBLES_WINDOW_MARGIN blank columns if the window moves.
	call DoublesWindowPicPos
	ld de, vBGMap1
	ld a, [wDoublesAnimWindowX]
	cpl
	add SCREEN_WIDTH + 1
	ld [wDoublesAnimWindowCols], a ; (a = SCREEN_WIDTH - x)
	ld a, [wDoublesAnimWindowY]
	cpl
	add SCREEN_HEIGHT + 1
	ld b, a
	ld c, 0
	ld a, [wDoublesAnimWindow]
	bit DOUBLES_WINDOW_WX_F, a
	jr z, .got_margin
	ld c, DOUBLES_WINDOW_MARGIN
.got_margin
	ld a, [wDoublesAnimWindowCols]
	; fallthrough

DoublesWindowCopyRect:
; Copy a ROWS (b) x COLS (a) block of wTilemap at hl (and wAttrmap's) to the BG map at de
; in VRAM, with c blank columns after each row, while the screen is on.
	ld [wDoublesAnimWindowCols], a
	ld a, c
	ld [wDoublesAnimWindowMargin], a
	ld a, b
	ld [wDoublesAnimWindowRows], a
.row
	push hl
	push de
	ld a, [wDoublesAnimWindowCols]
	ld b, a
.col
	ld a, [hl]
	call DoublesWindowPut0
	push hl
	push bc
	ld bc, wAttrmap - wTilemap
	add hl, bc
	pop bc
	ld a, [hl]
	pop hl
	call DoublesWindowPut1
	inc hl
	inc de
	dec b
	jr nz, .col
	ld a, [wDoublesAnimWindowMargin]
	and a
	jr z, .next_row
	ld b, a
.margin
	ld a, ' '
	call DoublesWindowPut0
	ld a, DOUBLES_WINDOW_BLANK_ATTR
	call DoublesWindowPut1
	inc de
	dec b
	jr nz, .margin
.next_row
	pop hl ; the map row
	ld de, BG_MAP_WIDTH
	add hl, de
	ld e, l
	ld d, h
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld a, [wDoublesAnimWindowRows]
	dec a
	ld [wDoublesAnimWindowRows], a
	jr nz, .row
	ret

DoublesWindowPut0:
; [de] = a in VRAM bank 0, when VRAM can be written. Preserves bc, de, hl.
	push bc
	ld c, 0
	jr DoublesWindowPut

DoublesWindowPut1:
; [de] = a in VRAM bank 1
	push bc
	ld c, 1
DoublesWindowPut:
	ld b, a
	di ; (the VBlank handler may switch VRAM banks)
.wait
	ldh a, [rSTAT]
	bit 1, a ; mode 2 or 3
	jr nz, .wait
	ld a, c
	ldh [rVBK], a
	ld a, b
	ld [de], a
	xor a
	ldh [rVBK], a
	ei
	pop bc
	ret
