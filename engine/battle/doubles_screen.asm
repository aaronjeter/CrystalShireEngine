; The double battle screen (double battles phase 4; see claude/double-battles-phase4.md).
;
; Layout (tile coordinates), one entry per battler slot in DoublesSlotGeometry:
;   E1's pic 7x7 at (6, 0), E2's at (13, 0); P1's back pic 6x6 at (0, 7), P2's at (6, 7).
;   HP boxes, one tile row each, drawn into tiles in a 3x5 font: E1 (0, 1) and E2 (0, 3),
;   6 tiles; P1 (12, 9) and P2 (12, 11), 8 tiles. No HP numbers.
;   The text box is rows 13-17 (SpeechTextbox and TextScroll check hDoublesScreen).
; VRAM: E1 and P1 keep the singles tiles (bank 0, $00 and $31); E2 and P2 are in bank 1
; ($ab and $dc), above the room a front pic's animation frames take there; the HP boxes
; are bank 0 tiles $55-$70 (the singles HUD's, unused here).
; Palettes: pics 0 (P1), 1 (E1), 5 (P2), 6 (E2); HP boxes 2 (E1), 3 (P1), 4 (E2), 7 (P2;
; the text only uses its white and black). See _CGB_DoublesBattleColors.
;
; Two more layouts use the same routines (hDoublesScreen & DOUBLES_LAYOUT_MASK), each with its
; own geometry table: triples (TriplesSlotGeometry) and raids (RaidSlotGeometry). There a pic
; of SMALL_PIC_SIZE is a half-size pic in a 4x4 cell (GetSmallMonPic; 16 tiles, row by row),
; the HP boxes' tiles are in VRAM bank 1, and the boxes share two palettes by the bar's
; color: PAL_BATTLE_BG_HUD_1 (green as color 1, yellow as color 2) and _HUD_2 (red).
;
; The screen is on while hDoublesScreen has DOUBLES_SCREEN_F (DoublesEnterScreen until
; DoublesLeaveScreen or the end of the battle). Each pic is on the screen while its slot is
; in wDoublesShown (from its send-out to its faint or withdrawal).

	assert DOUBLES_SCREEN_F == 0 ; tested with rra

; Tiles, first in the section (aligned) so they're copied with GDMA, safe in VRAM bank 1.
DoublesBlankTile:
	ds 1 tiles, 0

DoublesArrowGFX:
; The target arrow: solid color 3 (black in every OBJ palette)
	db $ff, $ff ; ########
	db $ff, $ff ; ########
	db $7e, $7e ; .######.
	db $3c, $3c ; ..####..
	db $18, $18 ; ...##...
	db $00, $00
	db $00, $00
	db $00, $00

rsreset
DEF DSG_PIC_X     rb
DEF DSG_PIC_Y     rb
DEF DSG_PIC_SIZE  rb
DEF DSG_PIC_TILE  rb
DEF DSG_PIC_ATTR  rb ; palette | VRAM_BANK_1
DEF DSG_HUD_X     rb
DEF DSG_HUD_Y     rb
DEF DSG_HUD_TILES rb ; the HP box's width
DEF DSG_HUD_TILE  rb ; its first tile
DEF DSG_HUD_ATTR  rb ; VRAM_BANK_1, DSG_HUD_BAR_ONLY; its palette (the doubles layout only)
DEF DSG_LENGTH EQU _RS
DEF DSG_HUD_BAR_ONLY EQU 1 << 7 ; no name or level, just the bar
DEF DSG_HUD_PANEL_F  EQU 6 ; the raid boss's panel: the bar of three rows (see DoublesPlaceBossPanel)

DEF RAID_PANEL_WIDTH    EQU 13 ; the raid boss's panel, beside its pic (rows 0-2)
DEF RAID_BAR_TILES      EQU 12
DEF RAID_BAR_TILE       EQU $61 ; VRAM bank 0, after the player's cells
DEF RAID_STATE_TILES    EQU 11
DEF RAID_STATE_TILE     EQU $f5 ; VRAM bank 1, after the reinforcements' cells
DEF RAID_ICON_ROWS      EQU 6
DEF RAID_STATE_KEY_SIZE EQU 4 ; bars (total << 4 | left), damage taken, actions, valid
DEF TARGET_MENU_ALLIES_F EQU 7 ; in TriplesTargetMenu's default slot: only allies can be picked

DEF DOUBLES_PP_TILE    EQU $71 ; 4 tiles (VRAM bank 0): the move menu's PP
DEF DOUBLES_POWER_TILE EQU $75 ; 4 tiles (VRAM bank 0): the move menu's power (singles' HUD border tiles)
DEF DOUBLES_JUNCTION_TILE EQU $79 ; 2 tiles (VRAM bank 0): the move menu divider's "┬" and "┴" (unused in battle)
DEF DIVIDER_FRAME_BUF EQUS "(wDoublesTileBuf + 2 tiles)" ; 3 frame tiles (1bpp)
DEF DOUBLES_ARROW_TILE EQU NUM_TYPE_ICONS * TYPE_ICON_WIDTH ; VRAM bank 1 vTiles3, after the type icons
	assert DOUBLES_ARROW_TILE < $80
DEF DOUBLES_TARGET_ARROW_PAL EQU PAL_BATTLE_OB_YELLOW ; the target arrow's OBJ palette (the arrow only uses color 3)

; wDoublesPicKeys flags
DEF DOUBLES_PIC_SUB_F   EQU 0
DEF DOUBLES_PIC_MIN_F   EQU 1
DEF DOUBLES_PIC_VALID_F EQU 7

DEF DOUBLES_HUD_KEY_SIZE EQU 6 ; HP (2), status, level, marker, valid

; wDoublesScratch
DEF DSCR_AREA EQUS "wDoublesScratch + 0"
DEF DSCR_SLOT EQUS "wDoublesScratch + 1"
DEF DSCR_VBANK EQUS "wDoublesScratch + 2"
DEF DSCR_DEST EQUS "wDoublesScratch + 3" ; 2 bytes
DEF DSCR_COLUMNS EQUS "wDoublesScratch + 5"
DEF DSCR_ANIMSLOT EQUS "wDoublesScratch + 6"
DEF DSCR_STEP EQUS "wDoublesScratch + 7"
DEF DSCR_WIDTH EQUS "wDoublesScratch + 8" ; HP box width in pixels
DEF DSCR_BARPX EQUS "wDoublesScratch + 9"
DEF DSCR_RIGHTX EQUS "wDoublesScratch + 10"
DEF DSCR_HUDSLOT EQUS "wDoublesScratch + 11"
DEF DSCR_TEXT EQUS "wDoublesScratch + 12" ; 4 bytes
DEF DSCR_CURPX EQUS "wDoublesScratch + 16"
DEF DSCR_TARGETPX EQUS "wDoublesScratch + 17"
DEF DSCR_LEN EQUS "wDoublesScratch + 18"
DEF DSCR_FRAME EQUS "wDoublesScratch + 19"
DEF DSCR_HPPAL EQUS "wDoublesScratch + 20" ; HP_* of the HP box being drawn
DEF DSCR_STAGED EQUS "wDoublesScratch + 7" ; (DoublesLoadAreaPicTo; DSCR_STEP isn't in use then)

	assert wDoublesHUDMaxHP + 2 - wDoublesHUDLevel == 7
	assert BATTLEMON_MAX_HP + 2 - BATTLEMON_LEVEL == 7
	assert wBattleMonMaxHP + 2 - wBattleMonLevel == 7
	assert wEnemyMonMaxHP + 2 - wEnemyMonLevel == 7
	assert wPlayerSubStatus4 - wPlayerSubStatus1 == 3
	assert wDoublesHUDKeys == wDoublesPicKeys + NUM_BATTLER_SLOTS * 2
	assert wDoublesHUDKeys + NUM_BATTLER_SLOTS * DOUBLES_HUD_KEY_SIZE == wDoublesSlotPals

DoublesSlotGeometry:
	table_width DSG_LENGTH
	; BATTLER_SLOT_P1
	db  0,  7, 6, $31, PAL_BATTLE_BG_PLAYER
	db 12,  9, 8, $61, PAL_BATTLE_BG_PLAYER_HP
	; BATTLER_SLOT_P2
	db  6,  7, 6, $dc, PAL_BATTLE_BG_5 | VRAM_BANK_1
	db 12, 11, 8, $69, PAL_BATTLE_BG_TEXT
	; BATTLER_SLOT_P3, slot 3: not on this screen
	ds 2 * DSG_LENGTH, 0
	; BATTLER_SLOT_E1
	db  6,  0, 7, $00, PAL_BATTLE_BG_ENEMY
	db  0,  1, 6, $55, PAL_BATTLE_BG_ENEMY_HP
	; BATTLER_SLOT_E2
	db 13,  0, 7, $ab, PAL_BATTLE_BG_6 | VRAM_BANK_1
	db  0,  3, 6, $5b, PAL_BATTLE_BG_EXP
	; BATTLER_SLOT_E3: not on this screen
	ds DSG_LENGTH, 0
	assert_table_length NUM_BATTLER_SLOTS
	assert $ab + 7 * 7 == $dc && $dc + 6 * 6 == $100 ; E2 and P2 end vTiles4
	assert $7f + ($ab - $80) >= DOUBLES_MAX_PIC_TILES ; the frames end below E2 (GetAnimatedEnemyFrontpic)
	assert $55 + 6 + 6 + 8 + 8 == DOUBLES_PP_TILE
	assert DOUBLES_PP_TILE + 4 == DOUBLES_POWER_TILE && DOUBLES_POWER_TILE + 4 == DOUBLES_JUNCTION_TILE
	assert DOUBLES_JUNCTION_TILE + 2 <= ' ' ; $7f

TriplesSlotGeometry:
; Cells in VRAM bank 0 from $00; HP boxes in bank 1 from $ab.
	table_width DSG_LENGTH
	; BATTLER_SLOT_P1
	db  0,  9, SMALL_PIC_SIZE, $00, PAL_BATTLE_BG_PLAYER
	db 12,  7, 8, $ab, VRAM_BANK_1
	; BATTLER_SLOT_P2
	db  4,  9, SMALL_PIC_SIZE, $10, PAL_BATTLE_BG_ENEMY_HP
	db 12,  9, 8, $b3, VRAM_BANK_1
	; BATTLER_SLOT_P3
	db  8,  9, SMALL_PIC_SIZE, $20, PAL_BATTLE_BG_PLAYER_HP
	db 12, 11, 8, $bb, VRAM_BANK_1
	; slot 3
	ds DSG_LENGTH, 0
	; BATTLER_SLOT_E1
	db  8,  1, SMALL_PIC_SIZE, $30, PAL_BATTLE_BG_ENEMY
	db  0,  0, 8, $c3, VRAM_BANK_1
	; BATTLER_SLOT_E2
	db 12,  1, SMALL_PIC_SIZE, $40, PAL_BATTLE_BG_EXP
	db  0,  2, 8, $cb, VRAM_BANK_1
	; BATTLER_SLOT_E3
	db 16,  1, SMALL_PIC_SIZE, $50, PAL_BATTLE_BG_5
	db  0,  4, 8, $d3, VRAM_BANK_1
	assert_table_length NUM_BATTLER_SLOTS
	assert $50 + SMALL_PIC_SIZE * SMALL_PIC_SIZE <= DOUBLES_PP_TILE
	assert $d3 + 8 <= $100

RaidSlotGeometry:
; The boss's pic where singles has the enemy's (VRAM bank 0 from $00), the player's cells
; after it; HP boxes in bank 1 from $b5, then the cells of the boss's reinforcements. The
; boss's panel has its bar in bank 0 from $61 and its state row in bank 1 from $f5.
	table_width DSG_LENGTH
	; BATTLER_SLOT_P1
	db  0,  9, SMALL_PIC_SIZE, $31, PAL_BATTLE_BG_PLAYER
	db 12,  7, 8, $b5, VRAM_BANK_1
	; BATTLER_SLOT_P2
	db  4,  9, SMALL_PIC_SIZE, $41, PAL_BATTLE_BG_ENEMY_HP
	db 12,  9, 8, $bd, VRAM_BANK_1
	; BATTLER_SLOT_P3
	db  8,  9, SMALL_PIC_SIZE, $51, PAL_BATTLE_BG_PLAYER_HP
	db 12, 11, 8, $c5, VRAM_BANK_1
	; slot 3
	ds DSG_LENGTH, 0
	; BATTLER_SLOT_E1: a reinforcement
	db  4,  3, SMALL_PIC_SIZE, $d5, PAL_BATTLE_BG_EXP | VRAM_BANK_1
	db  4,  7, 4, $cd, VRAM_BANK_1 | DSG_HUD_BAR_ONLY
	; BATTLER_SLOT_E2: the boss
	db 13,  0, 7, $00, PAL_BATTLE_BG_ENEMY
	db  0,  1, RAID_BAR_TILES, RAID_BAR_TILE, DSG_HUD_BAR_ONLY | (1 << DSG_HUD_PANEL_F)
	; BATTLER_SLOT_E3: a reinforcement
	db  8,  3, SMALL_PIC_SIZE, $e5, PAL_BATTLE_BG_5 | VRAM_BANK_1
	db  8,  7, 4, $d1, VRAM_BANK_1 | DSG_HUD_BAR_ONLY
	assert_table_length NUM_BATTLER_SLOTS
	assert RAID_BOSS_SLOT == BATTLER_SLOT_E2
	assert $51 + SMALL_PIC_SIZE * SMALL_PIC_SIZE <= DOUBLES_PP_TILE
	assert $b5 + 3 * 8 + 2 * 4 == $d5
	assert $e5 + SMALL_PIC_SIZE * SMALL_PIC_SIZE <= RAID_STATE_TILE
	assert RAID_STATE_TILE + RAID_STATE_TILES == $100
	assert $51 + SMALL_PIC_SIZE * SMALL_PIC_SIZE <= RAID_BAR_TILE
	assert RAID_BAR_TILE + RAID_BAR_TILES <= DOUBLES_PP_TILE
	assert RAID_BAR_TILES <= DOUBLES_HUD_MAX_TILES && RAID_STATE_TILES <= DOUBLES_HUD_MAX_TILES
	assert $7f + ($b5 - $80) >= DOUBLES_MAX_PIC_TILES ; the boss's frames end below the HP boxes

; ---------------------------------------------------------------- entering and leaving

DoublesEnterScreen:
; Double battles, before the leads are sent out: both trainers slide out and the double
; battle screen starts (empty field, 5-row text box).
	hlcoord 18, 0
	ld a, 8
	farcall SlideBattlePicOut
	hlcoord 1, 5
	ld a, 9
	farcall SlideBattlePicOut
	; a triple battle and a raid have their own layouts
	ld a, [wDoubleBattle]
	cp BATTLE_TRIPLES
	ld b, DOUBLES_LAYOUT_DOUBLES
	jr nz, .got_layout
	ld b, DOUBLES_LAYOUT_TRIPLES
	ld a, [wRaidFlags]
	and a
	jr z, .got_layout
	ld b, DOUBLES_LAYOUT_RAID
.got_layout
	ldh a, [hDoublesScreen]
	and ~DOUBLES_LAYOUT_MASK
	or b
	set DOUBLES_SCREEN_F, a
	ldh [hDoublesScreen], a
	xor a
	ld [wDoublesShown], a
	ld [wDoublesChooser], a
	call DoublesInitCaches
	call DoublesBlankBank1Space
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 0
	ld bc, (TEXTBOX_Y + 1) * SCREEN_WIDTH
	ld a, ' '
	rst ByteFill
	farcall EmptyBattleTextbox
	farcall FinishBattleAnim
	call CopyTilemapAtOnce
	call LoadTilemapToTempTilemap
	ld a, 1
	ldh [hBGMapMode], a
	ret

DoublesLeaveScreen:
; Back to the singles layout (for the trainer's pic at the end of a double battle).
; Blank the field on screen first, still with the double battle attributes: the singles
; layout (FinishBattleAnim) shows a frame, and E2's and P2's pic tiles would show as
; VRAM bank 0 tiles (the font) in it.
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	ret nc
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 0
	ld bc, (TEXTBOX_Y + 1) * SCREEN_WIDTH
	ld a, ' '
	rst ByteFill
	call CopyTilemapAtOnce
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	ldh [hDoublesScreen], a
	xor a
	ld [wDoublesShown], a
	farcall FinishBattleAnim
	call CopyTilemapAtOnce
	ld a, 1
	ldh [hBGMapMode], a
	ret

DoublesInitCaches:
; No pic or HP box is in VRAM yet; white pic palettes, green HP boxes.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDoublesPicKeys)
	ldh [rSVBK], a
	ld hl, wDoublesPicKeys
	ld bc, NUM_BATTLER_SLOTS * (2 + DOUBLES_HUD_KEY_SIZE)
	xor a
	rst ByteFill
	ld hl, wDoublesSlotPals
	ld b, NUM_BATTLER_SLOTS
.pal
	ld c, 3
.color
	ld a, LOW(PALRGB_WHITE)
	ld [hli], a
	ld a, HIGH(PALRGB_WHITE)
	ld [hli], a
	dec c
	jr nz, .color
	xor a
	ld [hli], a
	ld [hli], a
	dec b
	jr nz, .pal
	ld hl, wDoublesHPPals
	ld c, NUM_BATTLER_SLOTS
	ld a, HP_GREEN
.hp
	ld [hli], a
	dec c
	jr nz, .hp
	xor a
	ld [wRaidStateKey + RAID_STATE_KEY_SIZE - 1], a ; not valid
	pop af
	ldh [rSVBK], a
	ret

DoublesInvalidateKeys:
; Every pic and HP box has to be loaded again (a menu used their tiles).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDoublesPicKeys)
	ldh [rSVBK], a
	ld hl, wDoublesPicKeys
	ld bc, NUM_BATTLER_SLOTS * (2 + DOUBLES_HUD_KEY_SIZE)
	xor a
	rst ByteFill
	ld [wRaidStateKey + RAID_STATE_KEY_SIZE - 1], a
	pop af
	ldh [rSVBK], a
	ret

DoublesBlankBank1Space:
; Tile " " in VRAM bank 1 is blank too, so the bank 1 pics' empty cells can keep their
; attributes. (A front pic's frames never use tile $7f.)
	xor a
	ldh [hBGMapMode], a
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles2 tile ' '
	ld de, DoublesBlankTile
	lb bc, BANK(DoublesBlankTile), 1
	call Get2bpp
	xor a
	ldh [rVBK], a
	ret

DoublesRestoreScreenGfx:
; After a menu (the party menu, the Pack, the stats screen) overwrote the screen's tiles:
; load every pic and HP box again. Only VRAM tiles; the menu's exit restores the tilemap.
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	ret nc
	call DoublesBlankBank1Space
	call DoublesInvalidateKeys
	ld c, 0
.loop
	ld a, c
	call DoublesSlotOnScreen
	jr z, .next
	push bc
	call DoublesLoadSlotPic
	pop bc
	push bc
	ld a, c
	call DoublesGatherHUD
	pop bc
	push bc
	ld a, c
	call DoublesRenderHUD
	pop bc
.next
	inc c
	ld a, c
	cp NUM_BATTLER_SLOTS
	jr nz, .loop
	ret

; ---------------------------------------------------------------- slot helpers

DoublesGetGeometry:
; hl = slot a's entry in the geometry table of the layout shown. Preserves bc and de.
	push bc
	slot_bits
	ld c, a
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	ld hl, DoublesSlotGeometry
	jr z, .got_table
	ld hl, TriplesSlotGeometry
	cp DOUBLES_LAYOUT_TRIPLES
	jr z, .got_table
	ld hl, RaidSlotGeometry
.got_table
	ld a, c
	ld bc, DSG_LENGTH
	rst AddNTimes
	pop bc
	ret

DoublesSlotPicPal::
; a = the BG palette of slot a's pic. Preserves bc, de and hl.
	push hl
	push bc
	call DoublesGetGeometry
	ld bc, DSG_PIC_ATTR
	add hl, bc
	ld a, [hl]
	and PALETTE_MASK
	pop bc
	pop hl
	ret

DoublesSlotPicSize:
; a = the size of slot a's pic in tiles (SMALL_PIC_SIZE: a half-size pic). Preserves bc, de
; and hl.
	push hl
	push bc
	call DoublesGetGeometry
	ld bc, DSG_PIC_SIZE
	add hl, bc
	ld a, [hl]
	pop bc
	pop hl
	ret

DoublesSlotHPPal:
; a = HP_* of slot a's HP box (wDoublesHPPals). Preserves bc, de and hl.
	push hl
	slot_bits
	add LOW(wDoublesHPPals)
	ld l, a
	adc HIGH(wDoublesHPPals)
	sub l
	ld h, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDoublesHPPals)
	ldh [rSVBK], a
	ld l, [hl]
	pop af
	ldh [rSVBK], a
	ld a, l
	pop hl
	ret

DoublesHUDAttr:
; a = the attributes of slot a's HP box: its own palette on the doubles layout; elsewhere
; PAL_BATTLE_BG_HUD_2 if its bar is red, else _HUD_1. Preserves bc and de.
	push de
	ld e, a
	call DoublesGetGeometry
	push bc
	ld bc, DSG_HUD_ATTR
	add hl, bc
	pop bc
	ld a, [hl]
	and VRAM_BANK_1 | PALETTE_MASK
	ld d, a
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	ld a, d
	jr z, .done
	ld a, e
	call DoublesSlotHPPal
	cp HP_RED
	ld a, PAL_BATTLE_BG_HUD_1
	jr nz, .got_pal
	ld a, PAL_BATTLE_BG_HUD_2
.got_pal
	or d
.done
	pop de
	ret

DoublesTilemapAddr:
; hl = wTilemap at (c, b). Preserves bc and de.
	push de
	ld hl, wTilemap
	ld de, SCREEN_WIDTH
	ld a, b
	and a
	jr z, .got_row
.row
	add hl, de
	dec a
	jr nz, .row
.got_row
	ld e, c
	ld d, 0
	add hl, de
	pop de
	ret

DoublesTileAddress:
; hl = the VRAM address of BG tile a ($8800 addressing). Preserves bc and de.
	push de
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, vTiles2
	cp $80
	jr c, .got_base
	ld de, vTiles0
.got_base
	add hl, de
	pop de
	ret

DoublesScrSlotMask:
; a = 1 << slot a. Preserves bc, de and hl.
	push bc
	slot_bits
	ld b, a
	inc b
	ld a, 1
.loop
	dec b
	jr z, .done
	add a
	jr .loop
.done
	pop bc
	ret

DoublesSlotOnScreen:
; nz if slot a's pic is on the screen (shown, not empty). Preserves a, bc, de and hl.
	push bc
	ld c, a
	call DoublesScrSlotMask
	ld b, a
	ld a, [wEmptyBattlerSlots]
	and b
	jr nz, .no
	ld a, [wDoublesShown]
	and b
	ld a, c
	pop bc
	ret

.no
	xor a
	ld a, c
	pop bc
	ret

DoublesSlotOffField:
; nz if slot a's battler is flying or underground (Fly, Dig: its pic stays hidden).
; Preserves a, bc, de and hl.
	push hl
	push bc
	ld c, a
	call DoublesScrIsLoaded
	jr nz, .stored
	ld a, [wPlayerSubStatus3]
	jr nc, .got
	ld a, [wEnemySubStatus3]
	jr .got

.stored
	ld a, c
	ld hl, BSLOT_SUBSTATUS + 2 ; substatus 3
	farcall ReadBattlerSlotByte
.got
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ld a, c
	pop bc
	pop hl
	ret

DoublesSetShown:
; Slot a's pic is on the screen (c != 0) or not (c = 0). Preserves bc, de and hl.
	push hl
	call DoublesScrSlotMask
	ld hl, wDoublesShown
	inc c
	dec c
	jr z, .clear
	or [hl]
	ld [hl], a
	pop hl
	ret

.clear
	cpl
	and [hl]
	ld [hl], a
	pop hl
	ret

DoublesAreaSlot:
; a = the slot loaded in area a (0: the player's, 1: the enemy's). Preserves bc, de and hl.
	push hl
	ld hl, wAreaSlots
	and 1
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	pop hl
	ret

DoublesScrIsLoaded:
; z if slot a's battler is loaded; then carry if it's in the enemy's area (an ally loaded as a
; target is in the other side's). Preserves a, bc, de and hl.
	push hl
	ld hl, wAreaSlots
	cp [hl]
	jr z, .done
	inc hl
	cp [hl]
	jr nz, .done
	scf
.done
	pop hl
	ret

DoublesAnimPicWriteOK:
; z if a battle animation may write the pic tiles of the battler in area a (0: the player's,
; 1: the enemy's) where singles has them: always in singles; on the double battle screen only
; for a full-size pic in those tiles (P1 and E1 in a double battle, a raid's boss; the other
; pics are elsewhere or half-size; DoublesRefreshScreen reloads them).
	push hl
	ld l, a
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	jr nc, .ok
	ld a, l
	call DoublesAreaSlot
	; only a full-size pic with the tiles singles has it in
	push bc
	ld b, a
	call DoublesGetGeometry
	inc hl
	inc hl
	ld a, [hli]
	cp SMALL_PIC_SIZE
	jr z, .no
	ld a, [hli]
	bit BATTLER_SLOT_ENEMY_F, b
	jr nz, .got_tile
	sub $31
.got_tile
	and a
	jr nz, .no
	ld a, [hl]
	and VRAM_BANK_1
	jr .done
.no
	or 1
.done
	pop bc
	pop hl
	ret

.ok
	xor a
	pop hl
	ret

; ---------------------------------------------------------------- pics

DoublesCurrentPicKey:
; d = the species, e = the DOUBLES_PIC_* flags of the pic slot a's battler should show.
; Clobbers bc and hl.
	ld c, a
	call DoublesScrIsLoaded
	jr nz, .stored
	jr c, .enemy
	ld a, [wBattleMonSpecies]
	ld d, a
	ld a, [wPlayerSubStatus4]
	ld b, a
	ld a, [wPlayerMinimized]
	jr .flags

.enemy
	ld a, [wEnemyMonSpecies]
	ld d, a
	ld a, [wEnemySubStatus4]
	ld b, a
	ld a, [wEnemyMinimized]
	jr .flags

.stored
	ld a, c
	ld hl, BSLOT_MON + BATTLEMON_SPECIES
	farcall ReadBattlerSlotByte
	ld d, a
	ld a, c
	ld hl, BSLOT_SUBSTATUS + 3 ; substatus 4
	farcall ReadBattlerSlotByte
	ld b, a
	ld a, c
	ld hl, BSLOT_MINIMIZED
	farcall ReadBattlerSlotByte
.flags
	ld e, 1 << DOUBLES_PIC_VALID_F
	and a
	jr z, .not_minimized
	set DOUBLES_PIC_MIN_F, e
.not_minimized
	bit SUBSTATUS_SUBSTITUTE, b
	ret z
	set DOUBLES_PIC_SUB_F, e
	ret

DoublesPicKeyAddr:
; hl = slot a's wDoublesPicKeys entry. Preserves bc and de.
	slot_bits
	add a
	add LOW(wDoublesPicKeys)
	ld l, a
	adc HIGH(wDoublesPicKeys)
	sub l
	ld h, a
	ret

DoublesPicKeyChanged:
; nz if slot a's pic in VRAM isn't the one its battler should show.
	push af
	call DoublesCurrentPicKey
	pop af
	call DoublesPicKeyAddr
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDoublesPicKeys)
	ldh [rSVBK], a
	ld a, [hli]
	cp d
	jr nz, .done
	ld a, [hl]
	cp e
.done
	pop bc
	ld a, b
	ldh [rSVBK], a
	ret

DoublesLoadSlotPic:
; Load slot a's pic into its tiles (swapping its battler in if it isn't loaded).
	call DoublesScrIsLoaded
	jr nz, .stored
	ld a, 0
	rla ; the area it's loaded in
	jr DoublesLoadAreaPic

.stored
	farcall SwapInBattlerSlot
	push af ; the slot that was loaded before
	slot_side
	call DoublesLoadAreaPic
	pop af
	farjp SwapInBattlerSlot

DoublesLoadAreaPic:
; The pic of the battler loaded in area a (0: the player's, 1: the enemy's) goes into its
; slot's tiles: its substitute, minimized or normal pic (as GetBattleMonBackpic and
; GetEnemyMonFrontpic choose). Also its palette and wDoublesPicKeys entry.
	ld c, FALSE
	; fallthrough

DoublesLoadAreaPicTo:
; c = TRUE: the tiles go to vTiles0 instead.
	ld [DSCR_AREA], a
	ld a, c
	ld [DSCR_STAGED], a
	ld a, [DSCR_AREA]
	call DoublesAreaSlot
	ld [DSCR_SLOT], a
	call DoublesGetGeometry
	ld bc, DSG_PIC_TILE
	add hl, bc
	ld a, [hli]
	ld c, a
	ld a, [hl]
	and VRAM_BANK_1
	ld [DSCR_VBANK], a
	ld a, c
	call DoublesTileAddress
	ld a, [DSCR_STAGED]
	and a
	jr z, .got_dest
	xor a
	ld [DSCR_VBANK], a
	ld hl, vTiles0
.got_dest
	ld a, l
	ld [DSCR_DEST], a
	ld a, h
	ld [DSCR_DEST + 1], a
	; the key
	ld a, [DSCR_SLOT]
	call DoublesCurrentPicKey
	ld a, [DSCR_SLOT]
	call DoublesPicKeyAddr
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDoublesPicKeys)
	ldh [rSVBK], a
	ld [hl], d
	inc hl
	ld [hl], e
	pop af
	ldh [rSVBK], a
	; the pic
	xor a
	ldh [hBGMapMode], a
	ld a, e
	and 1 << DOUBLES_PIC_SUB_F | 1 << DOUBLES_PIC_MIN_F
	jr z, .normal
	call DoublesSpecialPic
	jr .palette

.normal
	ld a, [wCurPartySpecies]
	push af
	; the battler's data from its area; a back or front pic by its slot's side
	ld a, [DSCR_AREA]
	and a
	ld a, [wBattleMonSpecies]
	ld hl, wBattleMonDVs
	jr z, .got_mon
	ld a, [wEnemyMonSpecies]
	ld hl, wEnemyMonDVs
.got_mon
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	ld a, [DSCR_SLOT]
	call DoublesSlotPicSize
	cp SMALL_PIC_SIZE
	jr nz, .full_size
	; a half-size pic: the back pic for the player's side, the front pic for the enemy's
	predef GetUnownLetter
	call DoublesPicVBank
	call .dest
	ld a, [DSCR_SLOT]
	slot_side
	ld c, a
	farcall GetSmallMonPic
	jr .loaded

.full_size
	ld a, [DSCR_SLOT]
	bit BATTLER_SLOT_ENEMY_F, a
	jr nz, .enemy
	predef GetUnownLetter
	call DoublesPicVBank
	call .dest
	predef GetMonBackpic
	jr .loaded

.enemy
	push hl
	call GetBaseData
	pop hl
	predef GetUnownLetter
	call DoublesPicVBank
	call .dest
	predef GetMonFrontpic
.loaded
	xor a
	ldh [rVBK], a
	pop af
	ld [wCurPartySpecies], a

.palette
	ld a, [DSCR_SLOT]
	ld hl, wDoublesSlotPals
	ld bc, 1 palettes
	rst AddNTimes
	ld d, h
	ld e, l
	ld a, [DSCR_AREA]
	farjp DoublesGetPicPalette

.dest
	ld a, [DSCR_DEST]
	ld e, a
	ld a, [DSCR_DEST + 1]
	ld d, a
	ret

DoublesStageAreaPic:
; Battle animations, before a per-line effect: the pic the battler in area a should show now,
; if it's a half-size one, goes to sScratch, for DoublesPlaceStagedPic.
	ld [DSCR_AREA], a
	call DoublesAreaSlot
	call DoublesSlotPicSize
	cp SMALL_PIC_SIZE
	ret nz
	ld a, [DSCR_AREA]
	ld c, TRUE
	call DoublesLoadAreaPicTo
	xor a ; BANK(sScratch)
	call OpenSRAM
	ldh a, [rSVBK]
	push af
	ld a, BANK(wSmallPic)
	ldh [rSVBK], a
	ld hl, wSmallPic
	ld de, sScratch
	ld bc, SMALL_PIC_SIZE * SMALL_PIC_SIZE tiles
	rst CopyBytes
	pop af
	ldh [rSVBK], a
	jmp CloseSRAM

DoublesPlaceStagedPic:
; The pic DoublesStageAreaPic prepared for area a goes into its slot's tiles. Any WRAM bank:
; a per-line effect may be running (the LCD interrupt reads wLYOverrides).
	ld [DSCR_AREA], a
	call DoublesAreaSlot
	call DoublesGetGeometry
	ld bc, DSG_PIC_SIZE
	add hl, bc
	ld a, [hli]
	cp SMALL_PIC_SIZE
	ret nz
	assert DSG_PIC_TILE == DSG_PIC_SIZE + 1
	ld a, [hli]
	ld c, a
	ld a, [hl]
	and VRAM_BANK_1
	ld [DSCR_VBANK], a
	ld a, c
	call DoublesTileAddress
	xor a ; BANK(sScratch)
	call OpenSRAM
	call DoublesPicVBank
	ld de, sScratch
	lb bc, BANK(@), SMALL_PIC_SIZE * SMALL_PIC_SIZE
	call Request2bpp
	xor a
	ldh [rVBK], a
	jmp CloseSRAM

DoublesPicVBank:
; Select the VRAM bank of the pic being loaded (DSCR_VBANK).
	xor a
	ldh [hBGMapMode], a
	ld a, [DSCR_VBANK]
	and a
	ret z
	ld a, 1
	ldh [rVBK], a
	ret

DoublesSpecialPic:
; The substitute's pic (e has DOUBLES_PIC_SUB_F) or the minimized pic, built in sScratch as
; BattleAnimCmd_RaiseSub and GetMinimizePic do, then loaded.
	push de
	xor a ; BANK(sScratch)
	call OpenSRAM
	ld hl, sScratch
	ld bc, 7 * 7 tiles
	xor a
	rst ByteFill
	pop de
	ld a, [DSCR_AREA]
	and a
	ld hl, .EnemyTiles
	jr nz, .got_side
	ld hl, .PlayerTiles
.got_side
	bit DOUBLES_PIC_SUB_F, e
	jr z, .minimized
	ld c, 4
.sub_loop
	push bc
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
	push hl
	ld h, [hl]
	ld l, a
	ld bc, 1 tiles
	ld a, BANK(MonsterSpriteGFX)
	call FarCopyBytes
	pop hl
	inc hl
	pop bc
	dec c
	jr nz, .sub_loop
	jr .load

.minimized
	ld bc, 4 * 4 ; past the substitute's tiles
	add hl, bc
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld hl, MinimizePic
	ld bc, 1 tiles
	ld a, BANK(MinimizePic)
	call FarCopyBytes

.load
	ld a, [DSCR_SLOT]
	call DoublesSlotPicSize
	cp SMALL_PIC_SIZE
	jr z, .small
	call DoublesPicVBank
	ld a, [DSCR_DEST]
	ld l, a
	ld a, [DSCR_DEST + 1]
	ld h, a
	ld de, sScratch
	ld c, 7 * 7
	ld a, [DSCR_AREA]
	and a
	jr nz, .got_size
	ld c, 6 * 6
.got_size
	ld b, BANK(@)
	call Get2bpp
	xor a
	ldh [rVBK], a
	jmp CloseSRAM

.small
; halved like a Pokémon's pic (the player's side's is 6 tiles a side, the enemy's 7)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wSmallPic)
	ldh [rSVBK], a
	ld b, 7
	ld a, [DSCR_AREA]
	and a
	jr nz, .got_side_size
	dec b
.got_side_size
	ld hl, sScratch
	farcall ShrinkPic
	call CloseSRAM
	call DoublesPicVBank
	ld a, [DSCR_DEST]
	ld l, a
	ld a, [DSCR_DEST + 1]
	ld h, a
	ld de, wSmallPic
	lb bc, BANK(@), SMALL_PIC_SIZE * SMALL_PIC_SIZE
	call Get2bpp
	xor a
	ldh [rVBK], a
	pop af
	ldh [rSVBK], a
	ret

.PlayerTiles:
	dw sScratch + (2 * 6 + 4) tiles, MonsterSpriteGFX + 4 tiles
	dw sScratch + (3 * 6 + 4) tiles, MonsterSpriteGFX + 5 tiles
	dw sScratch + (2 * 6 + 5) tiles, MonsterSpriteGFX + 6 tiles
	dw sScratch + (3 * 6 + 5) tiles, MonsterSpriteGFX + 7 tiles
	dw sScratch + (3 * 6 + 4) tiles ; minimized

.EnemyTiles:
	dw sScratch + (2 * 7 + 5) tiles, MonsterSpriteGFX + 0 tiles
	dw sScratch + (3 * 7 + 5) tiles, MonsterSpriteGFX + 1 tiles
	dw sScratch + (2 * 7 + 6) tiles, MonsterSpriteGFX + 2 tiles
	dw sScratch + (3 * 7 + 6) tiles, MonsterSpriteGFX + 3 tiles
	dw sScratch + (3 * 7 + 5) tiles ; minimized

DoublesPlacePic:
; Place slot a's pic in the tilemap with only its top c rows showing, at the bottom of its
; box (c = its size: the whole pic; 0: blank). The send-out and faint effects step c.
	call DoublesGetGeometry
	push bc
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld [DSCR_COLUMNS], a
	ld a, [hl]
	push af ; the first column's first tile
	call DoublesTilemapAddr
	pop af
	ld d, a
	pop bc
	ld a, [DSCR_COLUMNS]
	ld b, a ; size
	sub c
	ld e, a ; blank rows at the top
	ld a, b
	cp SMALL_PIC_SIZE
	jr z, .cell
.column
	push hl
	ld c, 0
.row
	ld a, c
	cp e
	ld a, ' '
	jr c, .put
	ld a, c
	sub e
	add d
.put
	ld [hl], a
	ld a, l
	add SCREEN_WIDTH
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	inc c
	ld a, c
	cp b
	jr nz, .row
	pop hl
	inc hl
	ld a, d
	add b
	ld d, a
	ld a, [DSCR_COLUMNS]
	dec a
	ld [DSCR_COLUMNS], a
	jr nz, .column
	ret

.cell
; a half-size pic's tiles run along its rows
	ld b, 0
.cell_row
	push hl
	ld c, SMALL_PIC_SIZE
.cell_col
	ld a, b
	cp e
	ld a, ' '
	jr c, .cell_put
	ld a, d
	inc d
.cell_put
	ld [hli], a
	dec c
	jr nz, .cell_col
	pop hl
	ld a, l
	add SCREEN_WIDTH
	ld l, a
	adc h
	sub l
	ld h, a
	inc b
	ld a, b
	cp SMALL_PIC_SIZE
	jr nz, .cell_row
	ret

DoublesHideAreaPic:
; DisappearUser on the double battle screen: blank the pic box of the battler in area a.
	call DoublesAreaSlot
	call DoublesGetGeometry
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld a, [hl] ; size
	push af
	call DoublesTilemapAddr
	pop af
	ld b, a
	ld c, a
	jmp ClearBox

DoublesShowAreaPic:
; AppearUser on the double battle screen: place the pic of the battler in area a (its tiles
; already hold the right pic: GetBattleMonBackpic, DropPlayerSub...).
	call DoublesAreaSlot
	call DoublesSlotOnScreen
	ret z
	push af
	call DoublesGetGeometry
	ld de, DSG_PIC_SIZE
	add hl, de
	ld c, [hl]
	pop af
	jmp DoublesPlacePic

DoublesDrawSmallPic::
; Battle animations: if the pic of the battler in area a is a half-size one, draw it with
; only its top c rows showing, at the bottom of its cell, and return carry. Preserves bc, de
; and hl.
	push hl
	push de
	push bc
	ld b, a
	ldh a, [hDoublesScreen]
	and 1 << DOUBLES_SCREEN_F | DOUBLES_LAYOUT_MASK
	cp 1 << DOUBLES_SCREEN_F | DOUBLES_LAYOUT_DOUBLES
	jr z, .no
	bit DOUBLES_SCREEN_F, a
	jr z, .no
	ld a, b
	call DoublesAreaSlot
	ld b, a
	call DoublesGetGeometry
	ld de, DSG_PIC_SIZE
	add hl, de
	ld a, [hl]
	cp SMALL_PIC_SIZE
	jr nz, .no
	ld a, b
	call DoublesPlacePic
	pop bc
	pop de
	pop hl
	scf
	ret

.no
	pop bc
	pop de
	pop hl
	and a
	ret

DoublesPlaceField:
; Rows 0-12: blank, then the pics on the screen.
	hlcoord 0, 0
	ld bc, (TEXTBOX_Y + 1) * SCREEN_WIDTH
	ld a, ' '
	rst ByteFill
	ld c, 0
.loop
	ld a, c
	call DoublesSlotOnScreen
	jr z, .next
	call DoublesSlotOffField
	jr nz, .next
	push bc
	call DoublesGetGeometry
	ld de, DSG_PIC_SIZE
	add hl, de
	ld a, c
	ld c, [hl]
	call DoublesPlacePic
	pop bc
.next
	inc c
	ld a, c
	cp NUM_BATTLER_SLOTS
	jr nz, .loop
	ret

DoublesBuildAttrmap:
; The double battle screen's attributes: each pic's palette (and VRAM bank), each HP box's
; palette (on its row); elsewhere the E1 HP box's
; palette on the field (as in singles, so screen-wide palette flashes include the empty field;
; palette 7 isn't flashed) and the text palette on the text box.
	hlcoord 0, 0, wAttrmap
	ld bc, (TEXTBOX_Y + 1) * SCREEN_WIDTH ; rows 0-12 (the text box is a row lower)
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	ld a, PAL_BATTLE_BG_ENEMY_HP
	jr z, .got_field
	ld a, PAL_BATTLE_BG_HUD_1
.got_field
	rst ByteFill
	ld bc, (SCREEN_HEIGHT - TEXTBOX_Y - 1) * SCREEN_WIDTH
	ld a, PAL_BATTLE_BG_TEXT
	rst ByteFill
	ld a, NUM_BATTLER_SLOTS - 1
.loop
	push af
	call DoublesGetGeometry
	; the pic
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld a, [hli]
	and a
	jr z, .next ; a slot that isn't on this screen
	ld d, a ; size
	inc hl
	ld a, [hli]
	ld e, a ; attributes
	push hl
	call DoublesTilemapAddr
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld b, d
	ld c, d
	ld a, e
	call .FillBox
	pop hl
	; the HP box
	pop af
	push af
	call DoublesHUDAttrRow
.next
	pop af
	dec a
	cp -1
	jr nz, .loop
	farjp AbilityPopupAttrs

.FillBox:
; Fill c x b at hl with a.
	push bc
	push hl
.col
	ld [hli], a
	dec c
	jr nz, .col
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .FillBox
	ret

DoublesHUDAttrRow:
; Slot a's HP box's attributes (DoublesHUDAttr) in wAttrmap.
	push af
	call DoublesGetGeometry
	ld bc, DSG_HUD_X
	add hl, bc
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld d, [hl] ; width
	call DoublesTilemapAddr
	ld bc, wAttrmap - wTilemap
	add hl, bc
	pop af
	push af
	push hl
	call DoublesHUDAttr
	pop hl
.col
	ld [hli], a
	dec d
	jr nz, .col
	pop af
	call DoublesSlotHasPanel
	ret z
	; the raid boss's state row
	hlcoord 0, 2, wAttrmap
	ld bc, RAID_STATE_TILES
	ld a, PAL_BATTLE_BG_HUD_2 | VRAM_BANK_1
	rst ByteFill
	ret

DoublesRefreshScreen:
; Redraw the screen: reload the pics that changed (a new battler, a substitute, Transform),
; place all four pics and HP boxes, palettes and attributes. Move animations still draw where
; singles has its pics (phase 5), so this cleans up after them too.
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	ret nc
	xor a
	ldh [hBGMapMode], a
	ld c, 0
.pics
	ld a, c
	call DoublesSlotOnScreen
	jr z, .next_pic
	push bc
	call DoublesPicKeyChanged
	pop bc
	jr z, .next_pic
	push bc
	ld a, c
	call DoublesLoadSlotPic
	pop bc
.next_pic
	inc c
	ld a, c
	cp NUM_BATTLER_SLOTS
	jr nz, .pics
	call DoublesPlaceField
	ld c, 0
.huds
	ld a, c
	call DoublesSlotOnScreen
	jr z, .next_hud
	push bc
	call DoublesDrawSlotHUD
	pop bc
.next_hud
	inc c
	ld a, c
	cp NUM_BATTLER_SLOTS
	jr nz, .huds
	; the palettes and attributes, shown with the tilemap
	ldh a, [hDoublesScreen]
	set DOUBLES_NO_WAIT_F, a
	ldh [hDoublesScreen], a
	farcall FinishBattleAnim
	ldh a, [hDoublesScreen]
	res DOUBLES_NO_WAIT_F, a
	ldh [hDoublesScreen], a
	call CopyTilemapAtOnce
	call LoadTilemapToTempTilemap ; (BattleMenu and others restore it)
	ld a, 1
	ldh [hBGMapMode], a
	ret

DoublesRevealAreaPic:
; The send-out of the battler loaded in area a: its pic (already loaded) rises into its box
; from the bottom, with the ball's sound (and the shiny sound).
	ld [DSCR_AREA], a
	call DoublesAreaSlot
	ld [DSCR_ANIMSLOT], a
	ld c, 1
	call DoublesSetShown
	ld a, [DSCR_ANIMSLOT]
	call DoublesInvalidateHUDKey ; a new battler: draw its name
	farcall FinishBattleAnim ; its palette
	ld de, SFX_BALL_POOF
	call PlaySFX
	xor a
	ldh [hBGMapMode], a
	ld a, 1
.step
	ld [DSCR_STEP], a
	ld c, a
	ld a, [DSCR_ANIMSLOT]
	call DoublesPlacePic
	call CopyTilemapAtOnce
	call DelayFrame
	ld a, [DSCR_ANIMSLOT]
	call DoublesGetGeometry
	ld bc, DSG_PIC_SIZE
	add hl, bc
	ld a, [DSCR_STEP]
	cp [hl]
	jr nc, .risen
	add 2 ; two rows a step
	cp [hl]
	jr c, .step
	ld a, [hl] ; the last step shows it whole
	jr .step
.risen
	ld a, [DSCR_AREA]
	and a
	jr nz, .enemy
	farcall BattleCheckPlayerShininess
	jr .checked
.enemy
	farcall BattleCheckEnemyShininess
.checked
	ret nc
	ld de, SFX_SHINE
	call PlaySFX
	jmp WaitSFX

DoublesDropAreaPic:
; The battler loaded in area a faints or is withdrawn: its pic sinks out of its box.
	call DoublesAreaSlot
	call DoublesSlotOnScreen
	ret z
	ld [DSCR_ANIMSLOT], a
	xor a
	ldh [hBGMapMode], a
	ld a, [DSCR_ANIMSLOT]
	call DoublesGetGeometry
	ld bc, DSG_PIC_SIZE
	add hl, bc
	ld a, [hl]
.step
	dec a
	ld [DSCR_STEP], a
	ld c, a
	ld a, [DSCR_ANIMSLOT]
	call DoublesPlacePic
	call CopyTilemapAtOnce
	ld c, 2
	call DelayFrames
	ld a, [DSCR_STEP]
	and a
	jr nz, .step
	ld a, [DSCR_ANIMSLOT]
	ld c, 0
	jmp DoublesSetShown

DoublesEnemyEntranceAnim:
; The send-out animation of the enemy battler just revealed (DoublesRevealAreaPic), at its
; slot. Its frames go into VRAM bank 1 only, below E2's and P2's pics. Carry if its pic is too
; big for that room (the caller plays its cry instead).
	ld a, 1 ; the enemy's area
	call DoublesAreaSlot
	ld [DSCR_ANIMSLOT], a
	call DoublesSlotPicSize
	cp SMALL_PIC_SIZE
	scf
	ret z ; a half-size pic has no animation
	ld b, DOUBLES_MAX_PIC_TILES
	farcall GetAnimatedFrontpicFrames
	ret c
	ld a, [DSCR_ANIMSLOT]
	call DoublesGetGeometry
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	inc hl
	inc hl
	ld a, [hl]
	push af
	call DoublesTilemapAddr
	pop af
	and VRAM_BANK_1
	jr z, .animate
	ldh a, [hDoublesScreen]
	set DOUBLES_PIC_ANIM_BANK1_F, a ; it ends on the copy of its pic in VRAM bank 1
	ldh [hDoublesScreen], a
.animate
	lb de, $0, ANIM_MON_NORMAL
	predef AnimateFrontpic
	ldh a, [hDoublesScreen]
	res DOUBLES_PIC_ANIM_BANK1_F, a
	ldh [hDoublesScreen], a
	; back on its own tiles
	xor a
	ldh [hBGMapMode], a
	ld a, [DSCR_ANIMSLOT]
	ld c, 7
	call DoublesPlacePic
	call CopyTilemapAtOnce
	ld a, 1
	ldh [hBGMapMode], a
	and a
	ret

; ---------------------------------------------------------------- HP boxes

DoublesGatherHUD:
; wDoublesHUD*: the nickname, level, status, HP and max HP of slot a's battler.
	ld c, a
	call DoublesScrIsLoaded
	jr nz, .stored
	ld hl, wBattleMonNickname
	ld de, wBattleMonLevel
	jr nc, .live
	ld hl, wEnemyMonNickname
	ld de, wEnemyMonLevel
.live
	push de
	ld de, wDoublesHUDName
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
	pop hl
	ld de, wDoublesHUDLevel
	ld bc, 7
	rst CopyBytes
	ret

.stored
	push bc
	ld a, c
	ld hl, BSLOT_NICKNAME
	ld de, wDoublesHUDName
	ld c, MON_NAME_LENGTH
	farcall CopyFromBattlerSlot
	pop bc
	ld a, c
	ld hl, BSLOT_MON + BATTLEMON_LEVEL
	ld de, wDoublesHUDLevel
	ld c, 7
	farjp CopyFromBattlerSlot

DoublesHUDKeyAddr:
; hl = slot a's wDoublesHUDKeys entry. Preserves bc and de.
	push bc
	slot_bits
	ld hl, wDoublesHUDKeys
	ld bc, DOUBLES_HUD_KEY_SIZE
	rst AddNTimes
	pop bc
	ret

DoublesInvalidateHUDKey:
; Slot a's HP box has to be drawn again. Preserves a, bc and de.
	push af
	call DoublesHUDKeyAddr
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDoublesHUDKeys)
	ldh [rSVBK], a
	ld bc, DOUBLES_HUD_KEY_SIZE - 1
	add hl, bc
	ld [hl], 0 ; not valid
	pop af
	ldh [rSVBK], a
	pop af
	ret

DoublesHUDKeyMatches:
; z if slot a's HP box in VRAM shows wDoublesHUD* (and its marker and boss pips); else the new
; key is stored.
	push af
	call DoublesSlotBossPips
	add a
	ld b, a
	pop af
	push af
	push bc
	call DoublesMarkerFlag
	pop bc
	or b
	ld b, a
	pop af
	call DoublesHUDKeyAddr
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDoublesHUDKeys)
	ldh [rSVBK], a
	ld c, 0 ; differences
	ld a, [wDoublesHUDHP]
	call .check
	ld a, [wDoublesHUDHP + 1]
	call .check
	ld a, [wDoublesHUDStatus]
	call .check
	ld a, [wDoublesHUDLevel]
	call .check
	ld a, b
	call .check
	ld a, 1 ; valid
	call .check
	pop af
	ldh [rSVBK], a
	ld a, c
	and a
	ret

.check
	cp [hl]
	jr z, .same
	inc c
.same
	ld [hli], a
	ret

DoublesSlotBossPips:
; a = the extra bars slot a's battler has left if it's the trainer's boss, else 0.
; Preserves de.
	bit BATTLER_SLOT_ENEMY_F, a
	jr z, .none
	ld c, a
	ld a, [wBossID]
	and a
	ret z
	ld a, c
	call DoublesScrIsLoaded
	jr z, .loaded
	push de
	ld hl, BSLOT_PARTY_INDEX
	farcall ReadBattlerSlotByte
	pop de
	jr .got_index
.loaded
	ld a, [wCurOTMon]
	jr c, .got_index
	ld a, [wCurBattleMon] ; loaded in the player's area, as its ally's target
.got_index
	ld c, a
	ld a, [wBossSlot]
	cp c
	jr nz, .none
	ld a, [wBossBarsLeft]
	ret

.none
	xor a
	ret

DoublesMarkerFlag:
; a = 1 if slot a is the player's battler choosing (wDoublesChooser), else 0. Clobbers b.
	inc a
	ld b, a
	ld a, [wDoublesChooser]
	cp b
	ld a, 0
	ret nz
	inc a
	ret

DoublesDrawAreaHUD:
; DrawPlayerHUD / DrawEnemyHUD on the double battle screen: the HP box of the battler loaded
; in area a (0: the player's, 1: the enemy's). e = its HP bar's length out of
; HP_BAR_LENGTH_PX, for SetHPPal.
	call DoublesAreaSlot
	call DoublesSlotOnScreen
	jr nz, DoublesDrawSlotHUD
	call DoublesClearSlotHUD
	ld e, HP_BAR_LENGTH_PX
	ret

DoublesClearAreaHUD:
; Clear the HP box of the battler loaded in area a.
	call DoublesAreaSlot
	; fallthrough

DoublesClearSlotHUD:
; Blank slot a's HP box in the tilemap.
	ld [DSCR_HUDSLOT], a
	call DoublesInvalidateHUDKey
	call DoublesGetGeometry
	ld bc, DSG_HUD_X
	add hl, bc
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld e, [hl] ; width
	call DoublesTilemapAddr
	ld a, ' '
.blank
	ld [hli], a
	dec e
	jr nz, .blank
	ld a, [DSCR_HUDSLOT]
	call DoublesSlotHasPanel
	ret z
	hlcoord 0, 0
	lb bc, 3, RAID_PANEL_WIDTH
	jmp ClearBox

DoublesDrawSlotHUD:
; Slot a's HP box: its tiles if what they show changed, then its place in the tilemap.
; e = its HP bar's length out of HP_BAR_LENGTH_PX.
	ld [DSCR_HUDSLOT], a
	call DoublesGatherHUD
DoublesDrawGatheredHUD:
; The same, for wDoublesHUD* as they are (DoublesAnimateAreaHPBar sets the HP).
	ld a, [DSCR_HUDSLOT]
	call DoublesHUDKeyMatches
	ld a, [DSCR_HUDSLOT]
	call nz, DoublesRenderHUD
	ld a, [DSCR_HUDSLOT]
	call DoublesSlotHasPanel
	call nz, RaidDrawBossState
	call DoublesPlaceHUD
	ld a, HP_BAR_LENGTH_PX
	call DoublesHPPixels
	ld e, a
	ret

DoublesPlaceHUD:
; Slot [DSCR_HUDSLOT]'s HP box tiles in the tilemap.
	ld a, [DSCR_HUDSLOT]
	call DoublesGetGeometry
	ld bc, DSG_HUD_X
	add hl, bc
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld e, a ; width
	ld d, [hl] ; first tile
	call DoublesTilemapAddr
.tiles
	ld a, d
	ld [hli], a
	inc d
	dec e
	jr nz, .tiles
	ld a, [DSCR_HUDSLOT]
	call DoublesSlotHasPanel
	ret z
	; fallthrough

DoublesPlaceBossPanel:
; The rest of the raid boss's panel: row 0 its name and level (or status) in the normal font,
; row 2 its state (RaidDrawBossState). Its bar (row 1) is its HP box.
	hlcoord 0, 0
	lb bc, 1, RAID_PANEL_WIDTH
	call ClearBox
	ld de, wDoublesHUDName
	hlcoord 0, 0
	ld c, RAID_PANEL_WIDTH - 3
	call .Text
	ld hl, DSCR_TEXT
	call DoublesRightText
	ld d, h
	ld e, l
	hlcoord RAID_PANEL_WIDTH - 3, 0
	ld a, [wDoublesHUDStatus]
	and a
	jr nz, .got_right
	ld a, [wDoublesHUDLevel]
	cp 100
	jr nc, .got_right
	ld a, 'L'
	ld [hli], a
.got_right
	ld c, 3
	call .Text
	hlcoord 0, 2
	ld a, RAID_STATE_TILE
	ld c, RAID_STATE_TILES
.state
	ld [hli], a
	inc a
	dec c
	jr nz, .state
	ret

.Text:
; The string at de at hl, at most c letters.
	ld a, [de]
	cp '@'
	ret z
	ld [hli], a
	inc de
	dec c
	jr nz, .Text
	ret

DoublesSlotHasPanel:
; nz if slot a's HP box is the raid boss's panel. Preserves bc, de and hl.
	push hl
	push bc
	call DoublesGetGeometry
	ld bc, DSG_HUD_ATTR
	add hl, bc
	bit DSG_HUD_PANEL_F, [hl]
	pop bc
	pop hl
	ret

DoublesRenderHUD:
; Draw slot a's HP box (wDoublesHUD*) into its tiles: the marker if it's choosing, the name,
; the level (or status) on the right, and the HP bar under them. Also its HP palette.
	ld [DSCR_HUDSLOT], a
	call DoublesGetGeometry
	ld bc, DSG_HUD_TILES
	add hl, bc
	ld a, [hl]
	add a
	add a
	add a
	ld [DSCR_WIDTH], a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDoublesTileBuf)
	ldh [rSVBK], a
	call DoublesClearTileBuf
	; the bar's color
	ld a, HP_BAR_LENGTH_PX
	call DoublesHPPixels
	ld e, a
	call GetHPPal
	ld a, d
	ld [DSCR_HPPAL], a
	ld a, [DSCR_HUDSLOT]
	call DoublesGetGeometry
	ld bc, DSG_HUD_ATTR
	add hl, bc
	bit 7, [hl] ; DSG_HUD_BAR_ONLY
	jmp nz, .bar
	; the right side: the status, else the level
	ld hl, DSCR_TEXT
	call DoublesRightText ; hl = its string, a = its width
	ld b, a
	ld a, [DSCR_WIDTH]
	dec a
	sub b
	ld [DSCR_RIGHTX], a
	ld d, a
	ld e, 0
	ld c, -1
	call DoublesTinyString
	; the marker and the name; the name loses letters until it ends 3 pixels before the level
	ld a, [DSCR_HUDSLOT]
	call DoublesMarkerFlag
	and a
	ld d, 1
	jr z, .name
	ld e, 0
	ld a, '▶'
	call DoublesTinyChar ; d = 1 + 4
	inc d
.name
	; a trainer's boss: a pip per extra bar it has left (before its name in a double battle,
	; before its level on the other layouts)
	ld a, [DSCR_HUDSLOT]
	call DoublesSlotBossPips
	ld b, a
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	ld a, b
	jr z, .pips
	and a
	jr z, .pips_done
	push de
	ld e, a
	add a
	add a
	add 2
	ld b, a
	ld a, [DSCR_RIGHTX]
	sub b
	ld [DSCR_RIGHTX], a
	ld d, a
	ld a, e
.right_pips
	push af
	ld e, 0
	ld a, '■'
	call DoublesTinyChar
	pop af
	dec a
	jr nz, .right_pips
	pop de
	jr .pips_done
.pips
	and a
	jr z, .pips_done
	push af
	ld e, 0
	ld a, '■'
	call DoublesTinyChar
	pop af
	dec a
	jr .pips
.pips_done
	push de
	ld a, [DSCR_RIGHTX]
	sub 5
	ld [DSCR_RIGHTX], a
	ld d, a
	ld e, 0
	ld a, '▼'
	call DoublesTinyChar
	pop de
.guard_done
	ld a, [DSCR_RIGHTX]
	sub 3
	sub d ; pixels for the name
	jr nc, .room
	xor a
.room
	inc a
	srl a
	srl a
	ld c, a ; letters
	ld e, 0
	ld hl, wDoublesHUDName
	call DoublesTinyString
.bar
	ld a, [DSCR_WIDTH]
	sub 2
	call DoublesHPPixels
	ld [DSCR_BARPX], a
	ld a, [DSCR_HUDSLOT]
	call DoublesSlotHasPanel
	push af
	call z, DoublesDrawBar
	pop af
	call nz, RaidDrawBossBar
	; into VRAM (no tilemap update meanwhile if it's bank 1)
	ld a, [DSCR_HUDSLOT]
	call DoublesGetGeometry
	ld bc, DSG_HUD_TILES
	add hl, bc
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld a, [hl]
	and VRAM_BANK_1
	ld a, b
	jr z, .bank0
	call DoublesTileAddress
	ldh a, [hBGMapMode]
	push af
	xor a
	ldh [hBGMapMode], a
	inc a
	ldh [rVBK], a
	ld de, wDoublesTileBuf
	ld b, BANK(@)
	call Request2bpp
	xor a
	ldh [rVBK], a
	pop af
	ldh [hBGMapMode], a
	jr .in_vram
.bank0
	call DoublesTileAddress
	ld de, wDoublesTileBuf
	ld b, BANK(@)
	call Request2bpp
.in_vram
	pop af
	ldh [rSVBK], a
	; the HP palette
	ld a, [DSCR_HUDSLOT]
	call DoublesHUDAttr
	ld e, a ; the box's attributes before
	ld a, [DSCR_HPPAL]
	ld d, a
	ld a, [DSCR_HUDSLOT]
	slot_bits
	add LOW(wDoublesHPPals)
	ld l, a
	adc HIGH(wDoublesHPPals)
	sub l
	ld h, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDoublesHPPals)
	ldh [rSVBK], a
	ld a, [hl]
	cp d
	ld [hl], d
	pop bc
	ld a, b
	ldh [rSVBK], a
	ret z
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	jr nz, .shared
	ld a, [DSCR_HUDSLOT]
	call DoublesGetGeometry
	ld bc, DSG_HUD_ATTR
	add hl, bc
	ld a, [hl]
	and PALETTE_MASK
	ld c, a
	ld a, d
	farjp DoublesSetHPPalette

.shared
; the boxes share their palettes: this one's attributes change if it turned red or stopped
; being red (shown at once if the screen is being shown)
	ld a, [DSCR_HUDSLOT]
	call DoublesHUDAttr
	cp e
	ret z
	ld a, [DSCR_HUDSLOT]
	call DoublesHUDAttrRow
	ldh a, [hBGMapMode]
	and a
	ret z
	call DoublesPlaceHUD
	jmp CopyTilemapAtOnce

DoublesHPPixels:
; a = wDoublesHUDHP out of wDoublesHUDMaxHP as a bar of a pixels (at least 1 if HP isn't 0).
	push bc
	push de
	push hl
	ld l, a
	ld a, [wDoublesHUDHP]
	ld b, a
	ld a, [wDoublesHUDHP + 1]
	ld c, a
	ld a, [wDoublesHUDMaxHP]
	ld d, a
	ld a, [wDoublesHUDMaxHP + 1]
	ld e, a
	ld a, l
	call DoublesBarPixels
	pop hl
	pop de
	pop bc
	ret

DoublesBarPixels:
; a = bc * a / de, at least 1 if bc isn't 0, at most a.
	push hl
	ld l, a
	ld a, b
	or c
	jr z, .zero
	ld a, d
	or e
	jr z, .zero
	xor a
	ldh [hMultiplicand + 0], a
	ld a, b
	ldh [hMultiplicand + 1], a
	ld a, c
	ldh [hMultiplicand + 2], a
	ld a, l
	ldh [hMultiplier], a
	call Multiply
	ld a, d
	and a
	jr z, .divide
	; the divisor has to fit in a byte: divide both by 4
	srl d
	rr e
	srl d
	rr e
	ldh a, [hProduct + 2]
	ld b, a
	ldh a, [hProduct + 3]
	srl b
	rra
	srl b
	rra
	ldh [hDividend + 3], a
	ld a, b
	ldh [hDividend + 2], a
.divide
	ld a, e
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 3]
	and a
	jr nz, .not_zero
	inc a
.not_zero
	cp l
	jr c, .done
	ld a, l
.done
	pop hl
	ret

.zero
	xor a
	pop hl
	ret

DoublesRightText:
; The right side of an HP box: the status (PSN, BRN, FRZ, PAR, SLP), else the level, which
; is written at hl. Returns hl = its string, a = its width in pixels.
	ld a, [wDoublesHUDStatus]
	ld de, .Psn
	bit PSN, a
	jr nz, .status
	ld de, .Brn
	bit BRN, a
	jr nz, .status
	ld de, .Frz
	bit FRZ, a
	jr nz, .status
	ld de, .Par
	bit PAR, a
	jr nz, .status
	ld de, .Slp
	and SLP_MASK
	jr nz, .status
	; the level
	push hl
	ld a, [wDoublesHUDLevel]
	call DoublesNumberString
	ld [hl], '@'
	pop hl
	jr DoublesStringWidth

.status
	ld h, d
	ld l, e
	jr DoublesStringWidth

.Psn: db "PSN@"
.Brn: db "BRN@"
.Frz: db "FRZ@"
.Par: db "PAR@"
.Slp: db "SLP@"

DoublesStringWidth:
; a = the width of the tiny-font string at hl (4 pixels a letter, minus the last gap).
; Preserves hl.
	push hl
	ld c, -1
.loop
	ld a, [hli]
	cp '@'
	jr z, .done
	ld a, c
	add 4
	ld c, a
	jr .loop
.done
	ld a, c
	pop hl
	ret

DoublesNumberString:
; Write number a (0-255) at hl in decimal, without leading zeros. hl ends after it.
	ld c, 0 ; digits written
	ld b, 100
	call .digit
	ld b, 10
	call .digit
	add '0'
	ld [hli], a
	ret

.digit
	ld d, '0' - 1
.loop
	inc d
	sub b
	jr nc, .loop
	add b
	ld e, a ; the rest
	ld a, d
	cp '0'
	jr nz, .write
	inc c
	dec c
	jr z, .skip ; a leading zero
.write
	ld [hli], a
	inc c
.skip
	ld a, e
	ret

DoublesClearTileBuf:
	ld hl, wDoublesTileBuf
	ld bc, DOUBLES_HUD_MAX_TILES tiles
	xor a
	rst ByteFill
	ret

DoublesDrawBar:
; The HP bar on pixel rows 6-7 (end caps from row 5): DSCR_BARPX pixels of the bar color,
; the rest beige, black ends. DSCR_WIDTH pixels wide.
; On the triples and raid layouts (shared palettes): the bar in color 1 if it's green
; ([DSCR_HPPAL]), else color 2; the rest white with a black line on row 7.
	ld d, 0
.loop
	ld a, d
	and a
	jr z, .cap
	inc a
	ld hl, DSCR_WIDTH
	cp [hl]
	jr z, .cap
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	jr nz, .shared
	; color 2 (the bar color) up to DSCR_BARPX, else 1 (beige)
	ld a, [DSCR_BARPX]
	cp d
	ld c, 2
	jr nc, .got_color
	dec c
.got_color
	ld e, 6
	ld a, d
	call DoublesSetPixel
	inc e
	ld a, d
	call DoublesSetPixel
	jr .next

.shared
	ld a, [DSCR_BARPX]
	cp d
	jr c, .empty
	ld a, [DSCR_HPPAL]
	assert HP_GREEN == 0
	and a
	ld c, 1
	jr z, .got_color
	inc c
	jr .got_color
.empty
	ld c, 3
	ld e, 7
	ld a, d
	call DoublesSetPixel
	jr .next

.cap
	ld c, 3
	ld e, 5
.cap_rows
	ld a, d
	call DoublesSetPixel
	inc e
	ld a, e
	cp 8
	jr nz, .cap_rows
.next
	inc d
	ld a, [DSCR_WIDTH]
	cp d
	jr nz, .loop
	ret

RaidDrawBossBar:
; The raid boss's HP bar: a black frame on pixel rows 1 and 6, DSCR_BARPX pixels of the bar
; color between them (color 1 if it's green ([DSCR_HPPAL]), else color 2).
	ld a, [DSCR_BARPX]
	inc a ; (the left end)
	ld d, a ; pixels to go
	ld hl, wDoublesTileBuf
	ld b, RAID_BAR_TILES
.tile
	; e = this tile's bar pixels
	ld e, $ff
	ld a, d
	sub 8
	jr nc, .got_rest
	ld c, d
	inc c
	ld e, 0
	jr .next_pixel
.pixel
	scf
	rr e
.next_pixel
	dec c
	jr nz, .pixel
	xor a
.got_rest
	ld d, a
	; c = the frame's ends
	ld c, %10000000
	ld a, b
	cp RAID_BAR_TILES
	jr z, .got_end
	ld c, %00000001
	dec a
	jr z, .got_end
	ld c, 0
.got_end
	push de
	ld d, 0
	ld a, [DSCR_HPPAL]
	assert HP_GREEN == 0
	and a
	jr nz, .got_color
	ld d, e
	ld e, 0
.got_color
	ld a, d
	or c
	ld d, a
	ld a, e
	or c
	ld e, a
	xor a
	ld [hli], a
	ld [hli], a
	dec a
	ld [hli], a
	ld [hli], a
rept 4
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
endr
	ld a, $ff
	ld [hli], a
	ld [hli], a
	xor a
	ld [hli], a
	ld [hli], a
	pop de
	dec b
	jr nz, .tile
	ret

RaidDrawBossState:
; The tiles of the raid boss's state row, if what they show changed: a block per bar (red: left),
; an arrow per action a turn if it has more than one, and a shield with the percentage of damage it
; blocks (broken: the percentage it takes on top).
	; (a broken bar's block goes with RaidBarBreakAnim, which comes after wBossBarsLeft changes)
	ld a, [wBossBarsLeft]
	inc a
	ld b, a
	dec a
	jr nz, .got_left
	; the last one: gone at 0 HP, unless the bar before it just broke and it has yet to fill
	ld hl, wDoublesHUDHP
	ld a, [hli]
	or [hl]
	jr nz, .got_left
	ld a, [wRaidFlags]
	bit RAID_BAR_LOST_F, a
	jr nz, .got_left
	dec b
.got_left
	ld a, [wBossBarsTotal]
	inc a
	swap a
	or b
	ld b, a
	ld a, [wBossGuard]
	ld c, a
	push bc
	farcall RaidBossActions
	pop bc
	ld d, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wRaidStateKey)
	ldh [rSVBK], a
	ld hl, wRaidStateKey
	ld a, b
	cp [hl]
	jr nz, .changed
	inc hl
	ld a, c
	cp [hl]
	jr nz, .changed
	inc hl
	ld a, d
	cp [hl]
	jr nz, .changed
	inc hl
	ld a, [hl]
	and a
	jmp nz, .done
.changed
	ld hl, wRaidStateKey
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, d
	ld [hli], a
	ld [hl], 1 ; valid
	push bc
	push de
	call DoublesClearTileBuf
	pop de
	pop bc
	push de
	; the bars
	ld a, b
	and $f
	ld h, a ; left
	ld a, b
	swap a
	and $f
	ld l, a
	ld d, 1
.bar
	call .Block
	ld a, d
	add 8
	ld d, a
	dec l
	jr nz, .bar
	inc d
	inc d
	pop hl ; h = actions
	; the actions
	ld a, h
	cp 2
	jr c, .actions_done
	push bc
	ld c, a
	ld e, 1
.action
	push bc
	ld a, '▶'
	call DoublesTinyChar
	pop bc
	inc d
	dec c
	jr nz, .action
	pop bc
	inc d
	inc d
	inc d
.actions_done
	; the guard
	ld a, BOSS_NO_GUARD
	sub c
	jr z, .guard_done
	ld hl, .ShieldIcon
	jr nc, .got_shield
	cpl
	inc a
	ld hl, .BrokenShieldIcon
.got_shield
	push af
	call .Icon
	pop af
	ld hl, DSCR_TEXT
	push de
	call DoublesNumberString
	ld [hl], '@'
	pop de
	ld hl, DSCR_TEXT
	ld c, 3
	ld e, 1
	call DoublesTinyString
.guard_done
	ldh a, [hBGMapMode]
	push af
	xor a
	ldh [hBGMapMode], a
	inc a
	ldh [rVBK], a
	ld a, RAID_STATE_TILE
	call DoublesTileAddress
	ld de, wDoublesTileBuf
	lb bc, BANK(@), RAID_STATE_TILES
	call Request2bpp
	xor a
	ldh [rVBK], a
	pop af
	ldh [hBGMapMode], a
.done
	pop af
	ldh [rSVBK], a
	ret

.Block:
; A bar's block, 7x5 pixels from (d, 1): a black frame, red inside for the first h of them
; (h counts down). Preserves bc, d and l.
	push bc
	ld b, 0
	ld a, h
	and a
	jr z, .got_fill
	dec h
	inc b
.got_fill
	ld e, 1
.block_row
	push de
	ld c, 7
.block_col
	push bc
	; the frame: the first and last row and column
	ld a, e
	cp 1
	jr z, .frame
	cp 5
	jr z, .frame
	ld a, c
	cp 7
	jr z, .frame
	dec a
	jr z, .frame
	ld c, b ; color 1 (red) or nothing
	inc b
	dec b
	jr z, .no_pixel
	jr .pixel
.frame
	ld c, 3
.pixel
	ld a, d
	call DoublesSetPixel
.no_pixel
	pop bc
	inc d
	dec c
	jr nz, .block_col
	pop de
	inc e
	ld a, e
	cp 6
	jr nz, .block_row
	pop bc
	ret

.Icon:
; The icon at hl (RAID_ICON_ROWS rows of 7 pixels) at (d, 1). d += 9. Preserves bc.
	push bc
	ld b, RAID_ICON_ROWS
	ld e, 1
	ld c, 3
.icon_row
	ld a, [hli]
	push hl
	push de
	ld l, a
.icon_col
	sla l
	ld a, d
	call c, DoublesSetPixel
	inc d
	ld a, l
	and a
	jr nz, .icon_col
	pop de
	pop hl
	inc e
	dec b
	jr nz, .icon_row
	ld a, d
	add 9
	ld d, a
	pop bc
	ret

.ShieldIcon:
	db %11111110, %11111110, %11111110, %01111100, %00111000, %00010000
.BrokenShieldIcon:
	db %11101110, %11011110, %11101110, %01011100, %00101000, %00010000

DoublesSetPixel:
; Color c (1-3) at pixel (a, e) of wDoublesTileBuf (rows of 2bpp tiles side by side).
; Preserves bc, de and hl.
	push hl
	push bc
	ld b, a ; x
	; hl = wDoublesTileBuf + (x / 8) tiles + y * 2
	and $f8
	ld l, a
	ld h, 0
	add hl, hl
	ld a, e
	add a
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	push de
	ld de, wDoublesTileBuf
	add hl, de
	pop de
	; the bit: $80 >> (x & 7)
	ld a, b
	and 7
	ld b, a
	inc b
	ld a, 1 ; (the first rotation makes it $80)
.shift
	rrca
	dec b
	jr nz, .shift
	ld b, a
	bit 0, c
	jr z, .high
	or [hl]
	ld [hl], a
.high
	inc hl
	bit 1, c
	jr z, .done
	ld a, b
	or [hl]
	ld [hl], a
.done
	pop bc
	pop hl
	ret

DoublesTinyString:
; Draw the string at hl in the 3x5 font with its top at pixel row e, from pixel x d, at most
; c letters. d ends after it.
.loop
	ld a, c
	and a
	ret z
	ld a, [hli]
	cp '@'
	ret z
	push bc
	push hl
	call DoublesTinyChar
	pop hl
	pop bc
	dec c
	jr .loop

DoublesTinyChar:
; Draw character a in the 3x5 font at pixel (d, e) (nothing for a space or a character it
; doesn't have). d += 4. Preserves e.
	call DoublesTinyGlyph
	jr c, .advance
	push de
	ld b, 5
.row
	ld a, [hli]
	push hl
	ld l, a ; the row's bits
	ld h, d ; x
	ld c, 3
.col
	sla l
	jr nc, .skip
	push bc
	ld a, h
	ld c, 3
	call DoublesSetPixel
	pop bc
.skip
	inc h
	dec c
	jr nz, .col
	pop hl
	inc e
	dec b
	jr nz, .row
	pop de
.advance
	ld a, d
	add 4
	ld d, a
	ret

DoublesTinyGlyph:
; hl = the 3x5 glyph of character a; carry if there's none. Preserves bc and de.
	cp 'A'
	jr c, .none
	cp 'Z' + 1
	jr c, .upper
	cp 'a'
	jr c, .special
	cp 'z' + 1
	jr c, .lower
	cp '0'
	jr nc, .digit
.special
	push bc
	ld b, a
	ld hl, .Specials
.find
	ld a, [hli]
	cp -1
	jr z, .not_found
	cp b
	ld a, [hli]
	jr nz, .find
	pop bc
	jr .got_index

.not_found
	pop bc
.none
	scf
	ret

.upper
	sub 'A'
	jr .got_index

.lower
	sub 'a'
	jr .got_index

.digit
	sub '0' - 26
.got_index
	push bc
	ld c, a
	ld b, 0
	ld h, b
	ld l, c
	add hl, hl
	add hl, hl
	add hl, bc ; * 5
	ld bc, DoublesTinyFont
	add hl, bc
	pop bc
	and a
	ret

.Specials:
	db "/", 36
	db "▶", 37
	db ".", 38
	db "-", 39
	db "'", 40
	db "?", 41
	db "!", 42
	db "♂", 43
	db "♀", 44
	db ":", 45
	db "■", 46
	db "é", 4 ; E
	db -1

DoublesAnimateAreaHPBar:
; AnimateAreaHPBar on the double battle screen: the HP box of the battler loaded in area a
; goes from wHPBuffer2 to wHPBuffer3 (max HP wHPBuffer1), a pixel a frame, two on a bar longer
; than singles' (the raid boss's). Preserves bc.
	push bc
	call DoublesAreaSlot
	call DoublesSlotOnScreen
	jmp z, .done
	ld [DSCR_HUDSLOT], a
	call DoublesGatherHUD
	; (the buffers are little-endian)
	ld a, [wHPBuffer1]
	ld [wDoublesHUDMaxHP + 1], a
	ld a, [wHPBuffer1 + 1]
	ld [wDoublesHUDMaxHP], a
	ld a, [wHPBuffer3]
	ld [wDoublesHUDHP + 1], a
	ld a, [wHPBuffer3 + 1]
	ld [wDoublesHUDHP], a
	ld a, [DSCR_HUDSLOT]
	call DoublesGetGeometry
	ld bc, DSG_HUD_TILES
	add hl, bc
	ld a, [hl]
	add a
	add a
	add a
	sub 2
	ld [DSCR_LEN], a
	call DoublesHPPixels
	ld [DSCR_TARGETPX], a
	ld a, [wHPBuffer2]
	ld [wDoublesHUDHP + 1], a
	ld a, [wHPBuffer2 + 1]
	ld [wDoublesHUDHP], a
	ld a, [DSCR_LEN]
	call DoublesHPPixels
	ld [DSCR_CURPX], a
	ld a, 1
	ldh [hBGMapMode], a
.loop
	ld a, [DSCR_TARGETPX]
	ld b, a
	ld a, [DSCR_CURPX]
	cp b
	jr z, .last
	ld a, [DSCR_LEN]
	cp HP_BAR_LENGTH_PX + 1
	ld c, 1
	jr c, .got_step
	inc c
.got_step
	ld a, [DSCR_CURPX]
	cp b
	jr c, .up
	sub c
	jr c, .to_target
	cp b
	jr nc, .step
.to_target
	ld a, b
	jr .step
.up
	add c
	cp b
	jr c, .step
	ld a, b
.step
	ld [DSCR_CURPX], a
	cp b
	jr z, .last
	; HP = pixels * max HP / bar length
	ldh [hMultiplier], a
	xor a
	ldh [hMultiplicand + 0], a
	ld a, [wDoublesHUDMaxHP]
	ldh [hMultiplicand + 1], a
	ld a, [wDoublesHUDMaxHP + 1]
	ldh [hMultiplicand + 2], a
	call Multiply
	ld a, [DSCR_LEN]
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	ld [wDoublesHUDHP], a
	ldh a, [hQuotient + 3]
	ld [wDoublesHUDHP + 1], a
	; a frame a step: drawing the box takes one when its tiles change
	ldh a, [hVBlankCounter]
	push af
	call DoublesDrawGatheredHUD
	pop bc
	ldh a, [hVBlankCounter]
	cp b
	call z, DelayFrame
	jr .loop

.last
	ld a, [wHPBuffer3]
	ld [wDoublesHUDHP + 1], a
	ld a, [wHPBuffer3 + 1]
	ld [wDoublesHUDHP], a
	call DoublesDrawGatheredHUD
	call DelayFrame
.done
	pop bc
	ret

; ---------------------------------------------------------------- menus

DoublesTargetMenu:
; The player's battler chose a move with one target and more than one battler it can aim at
; is out: which one? "<move> on" / "▶<name>", and an arrow bobbing over that battler's pic.
; Left and right switch between the foes, down goes to the battler's ally and up back to a
; foe, A chooses, B goes back. a = the default slot; returns a = the chosen slot, carry if B
; was pressed. The cursor is wMenuCursorY (1: E1, 2: E2, 3: the ally), which the battle test
; writes. With wCurPlayerMove 0 it's a ball's target (wild double battles): "<ball> on",
; foes only.
	ld b, a
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	ld a, b
	jmp nz, TriplesTargetMenu
	cp BATTLER_SLOT_E1
	jr c, .ally_default
	sub BATTLER_SLOT_E1 - 1
	jr .got_cursor
.ally_default
	ld a, 3
.got_cursor
	ld [wMenuCursorY], a
	ld a, 1
	ld [DSCR_LEN], a ; the foe that up goes back to
	call DoublesTargetMenuText
	xor a
	ld [DSCR_FRAME], a
	dec a
	ld [DSCR_STEP], a ; the battler whose name is shown
.loop
	ld a, [wMenuCursorY]
	ld hl, DSCR_STEP
	cp [hl]
	call nz, .ShowName
	; the arrow bobs every 16 frames
	ld hl, DSCR_FRAME
	inc [hl]
	ld a, [hl]
	and %10000
	rrca
	rrca
	rrca ; 0 or 2
	ld b, a
	call .CursorSlot
	call DoublesGetGeometry
	; x: the middle of the pic; y: at the top of it
	ld a, [hli] ; DSG_PIC_X
	add a
	add a
	add a
	ld c, a
	ld a, [hli] ; DSG_PIC_Y
	and a
	ld a, 1 + 16 ; (OAM's y is 16 more)
	ld e, 3 * TILE_WIDTH + 8 ; (OAM's x is 8 more)
	jr z, .got_offsets
	ld a, 7 * TILE_WIDTH + 16
	ld e, 2 * TILE_WIDTH + 4 + 8
.got_offsets
	add b
	ld hl, wShadowOAMSprite04YCoord
	ld [hli], a
	ld a, c
	add e
	ld [hli], a
	ld a, DOUBLES_ARROW_TILE
	ld [hli], a
	ld [hl], DOUBLES_TARGET_ARROW_PAL | VRAM_BANK_1
	ld a, 1
	ldh [hBGMapMode], a
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	bit A_BUTTON_F, a
	jr nz, .chosen
	bit B_BUTTON_F, a
	jr nz, .cancel
	ld b, a
	ld a, [wMenuCursorY]
	cp 3
	jr z, .on_ally
	bit D_DOWN_F, b
	jr nz, .to_ally
	ld a, b
	and D_LEFT | D_RIGHT
	jr z, .loop
	; the other foe, if it's out
	ld a, [wMenuCursorY]
	xor %11
	ld c, a
	call .Available
	jr nz, .loop
	ld a, c
.set_cursor
	ld [wMenuCursorY], a
	jr .loop

.to_ally
	ld a, [wCurPlayerMove]
	and a
	jr z, .loop ; (a ball: foes only)
	ld c, 3
	call .Available
	jr nz, .loop
	ld a, [wMenuCursorY]
	ld [DSCR_LEN], a ; the foe to go back to
	ld a, 3
	jr .set_cursor

.on_ally
	bit D_UP_F, b
	jp z, .loop
	ld a, [DSCR_LEN]
	ld c, a
	call .Available
	ld a, c
	jr z, .set_cursor
	xor %11
	ld c, a
	call .Available
	ld a, c
	jr z, .set_cursor
	jmp .loop

.chosen
	call .HideArrow
	call PlayClickSFX
	call .CursorSlot
	and a
	ret

.cancel
	call .HideArrow
	scf
	ret

.HideArrow:
	xor a
	ld [wShadowOAMSprite04YCoord], a
	ret

.CursorSlot:
; a = the slot the cursor is on. Preserves bc, de and hl.
	ld a, [wMenuCursorY]
	cp 3
	jr z, .ally_slot
	add BATTLER_SLOT_E1 - 1
	ret

.ally_slot
	ld a, [wAreaSlots]
	slot_partner
	ret

.Available:
; z if the battler of cursor position c (1-3) is out. Preserves bc, de and hl.
	push bc
	ld a, [wMenuCursorY]
	ld b, a
	ld a, c
	ld [wMenuCursorY], a
	call .CursorSlot
	ld c, a
	ld a, b
	ld [wMenuCursorY], a
	ld a, c
	call DoublesScrSlotMask
	ld c, a
	ld a, [wEmptyBattlerSlots]
	and c
	pop bc
	ret

.ShowName:
	ld [hl], a
	call .CursorSlot
	; fallthrough

DoublesTargetMenuName:
; "▶<name>" of slot a's battler on the text box's second line.
	push af
	hlcoord 1, 16
	ld bc, SCREEN_WIDTH - 2
	ld a, ' '
	rst ByteFill
	ld a, '▶'
	ldcoord_a 1, 16
	pop af
	call DoublesGatherHUD
	hlcoord 2, 16
	ld de, wDoublesHUDName
	rst PlaceString
	ret

DoublesTargetMenuText:
; The target arrow's tile, and "<move> on" (or "<ball> on" with wCurPlayerMove 0) on the text
; box's first line.
	call DoublesLoadArrowGFX
	farcall EmptyBattleTextbox
	ld a, [wCurPlayerMove]
	and a
	jr z, .ball
	ld [wNamedObjectIndex], a
	call GetMoveName
	jr .got_name
.ball
	ld a, [wCurItem]
	ld [wNamedObjectIndex], a
	call GetItemName
.got_name
	hlcoord 1, 14
	rst PlaceString
	ld h, b
	ld l, c
	ld de, .On
	rst PlaceString
	ret

.On:
	db " on@"

TriplesTargetMenu:
; DoublesTargetMenu on the triples and raid layouts. Left and right go to the nearest battler
; out on the cursor's side whose pic is further that way; down goes from the foes to the
; chooser's allies (not for a ball) and up back to the foe it left, or another foe if that one
; is gone. a = the default slot; returns a = the chosen slot, carry if B was pressed.
; wMenuCursorY is the cursor's slot + 1. With bit 7 of a set the cursor stays on the allies
; (TARGET_MENU_ALLIES_F; a move that helps an ally).
	ld b, a
	and 1 << TARGET_MENU_ALLIES_F
	ld [DSCR_HPPAL], a ; (no HP box is drawn meanwhile)
	ld a, b
	and ~(1 << TARGET_MENU_ALLIES_F)
	inc a
	ld [wMenuCursorY], a
	dec a
	bit BATTLER_SLOT_ENEMY_F, a
	jr nz, .got_foe
	ld a, BATTLER_SLOT_E2
.got_foe
	inc a
	ld [DSCR_LEN], a ; the foe that up goes back to
	call DoublesTargetMenuText
	xor a
	ld [DSCR_FRAME], a
	ld [DSCR_STEP], a ; the battler whose name is shown (none)
.loop
	ld a, [wMenuCursorY]
	ld hl, DSCR_STEP
	cp [hl]
	jr z, .named
	ld [hl], a
	dec a
	call DoublesTargetMenuName
.named
	; the arrow bobs every 16 frames
	ld hl, DSCR_FRAME
	inc [hl]
	ld a, [hl]
	and %10000
	rrca
	rrca
	rrca ; 0 or 2
	ld b, a
	ld a, [wMenuCursorY]
	dec a
	call DoublesGetGeometry
	ld a, [hli] ; DSG_PIC_X
	add a
	add a
	add a
	ld c, a
	ld a, [hli] ; DSG_PIC_Y
	add a
	add a
	add a
	ld d, a
	ld a, [hl] ; DSG_PIC_SIZE
	cp SMALL_PIC_SIZE
	jr nz, .full_size
	; a half-size pic: in the row above the middle of its cell
	ld a, d
	add 16 - TILE_WIDTH ; (OAM's y is 16 more)
	ld e, (SMALL_PIC_SIZE * TILE_WIDTH - TILE_WIDTH) / 2 + 8 ; (OAM's x is 8 more)
	jr .got_offsets
.full_size
	; a full-size pic: over the middle of its top edge
	add a
	add a ; half its width
	add 8 - TILE_WIDTH / 2
	ld e, a
	ld a, d
	add 1 + 16
.got_offsets
	add b
	ld hl, wShadowOAMSprite04YCoord
	ld [hli], a
	ld a, c
	add e
	ld [hli], a
	ld a, DOUBLES_ARROW_TILE
	ld [hli], a
	ld [hl], DOUBLES_TARGET_ARROW_PAL | VRAM_BANK_1
	ld a, 1
	ldh [hBGMapMode], a
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	bit A_BUTTON_F, a
	jmp nz, .chosen
	bit B_BUTTON_F, a
	jmp nz, .cancel
	ld b, a
	and D_LEFT | D_RIGHT
	jr nz, .sideways
	ld a, [wMenuCursorY]
	dec a
	bit BATTLER_SLOT_ENEMY_F, a
	jr z, .on_ally
	bit D_DOWN_F, b
	jr z, .loop
	ld a, [wCurPlayerMove]
	and a
	jr z, .loop ; (a ball: foes only)
	; the first ally out
	ld c, BATTLER_SLOT_P1
.find_ally
	ld a, c
	call .Available
	jr z, .to_ally
	inc c
	ld a, c
	cp BATTLER_SLOT_P1 + BATTLER_SIDE_SLOTS
	jr nz, .find_ally
	jmp .loop

.to_ally
	ld a, [wMenuCursorY]
	ld [DSCR_LEN], a
	jr .set_cursor

.on_ally
	bit D_UP_F, b
	jmp z, .loop
	ld a, [DSCR_HPPAL]
	and a
	jmp nz, .loop
	ld a, [DSCR_LEN]
	dec a
	ld c, a
	call .Available
	jr z, .set_cursor
	ld c, BATTLER_SLOT_E1
.find_foe
	ld a, c
	call .Available
	jr z, .set_cursor
	inc c
	ld a, c
	cp BATTLER_SLOT_E1 + BATTLER_SIDE_SLOTS
	jr nz, .find_foe
	jmp .loop

.set_cursor
	ld a, c
	inc a
	ld [wMenuCursorY], a
	jmp .loop

.sideways
; d = the cursor's pic's x (inverted for left, so "further" is always "greater");
; h = the best slot so far ($ff: none), l = its x
	ld a, [wMenuCursorY]
	dec a
	ld e, a
	call DoublesGetGeometry
	ld a, [hl]
	call .Direction
	ld d, a
	ld a, e
	slot_side_first
	ld c, a
	lb hl, $ff, 0
.candidate
	ld a, c
	cp e
	jr z, .next
	call .Available
	jr nz, .next
	push hl
	ld a, c
	call DoublesGetGeometry
	ld a, [hl]
	pop hl
	call .Direction
	cp d
	jr c, .next
	jr z, .next
	ld [DSCR_TARGETPX], a
	ld a, h
	inc a
	jr z, .take
	ld a, [DSCR_TARGETPX]
	cp l
	jr nc, .next
.take
	ld h, c
	ld a, [DSCR_TARGETPX]
	ld l, a
.next
	inc c
	ld a, c
	and BATTLER_SLOT_ENEMY - 1
	cp BATTLER_SIDE_SLOTS
	jr nz, .candidate
	ld a, h
	inc a
	jmp z, .loop
	ld [wMenuCursorY], a
	jmp .loop

.Direction:
; a = a for right (b has D_RIGHT), its complement for left. Preserves bc, de and hl.
	bit D_RIGHT_F, b
	ret nz
	cpl
	ret

.chosen
	call .HideArrow
	call PlayClickSFX
	ld a, [wMenuCursorY]
	dec a
	and a
	ret

.cancel
	call .HideArrow
	scf
	ret

.HideArrow:
	xor a
	ld [wShadowOAMSprite04YCoord], a
	ret

.Available:
; z if slot a's battler is out and isn't the one choosing. Preserves bc, de and hl.
	push bc
	ld b, a
	ld a, [wAreaSlots]
	cp b
	jr z, .not_available
	ld a, b
	call DoublesScrSlotMask
	ld b, a
	ld a, [wEmptyBattlerSlots]
	and b
	pop bc
	ret

.not_available
	or 1
	pop bc
	ret

DoublesLoadArrowGFX:
; The target arrow's tile, in VRAM bank 1 after the type icons.
	xor a
	ldh [hBGMapMode], a
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles0 tile DOUBLES_ARROW_TILE
	ld de, DoublesArrowGFX
	lb bc, BANK(DoublesArrowGFX), 1
	call Get2bpp
	xor a
	ldh [rVBK], a
	ret

; ---------------------------------------------------------------- the move menu (singles and doubles)
; _MoveSelectionScreen's battle layout (not the Ether/Elixer menu's): one full-width box,
; rows 12-17, with the move info on the left (x 1-4: MoveInfoBox's category and type icons on
; rows 13-14, the power and PP in the 3x5 font on rows 15-16), a divider in column 5 and the
; moves from x 7. With weather, a box above the info holds GetWeatherImage's icon.
; The 3x5 text's 8 tiles (PP, then power): VRAM bank 0 $71-$78 in double battles; VRAM bank 1
; $ab-$b2 in singles, whose HUD uses bank 0's (bank 1 has E2's and P2's pics there in doubles).

DEF SINGLES_MOVE_INFO_TILE EQU $ab ; VRAM bank 1; 8 tiles
	assert SINGLES_MOVE_INFO_TILE >= $80 && SINGLES_MOVE_INFO_TILE + 8 <= $100

MoveMenuDivider:
; After the move menu's box is drawn: the vertical line between the move info and the moves,
; joining the box's top and bottom borders with junction tiles made from the current frame's
; "─" and "│" (the frame is an option); the info's text tiles, blank; and the weather box.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDoublesTileBuf)
	ldh [rSVBK], a
	; the frame's "─", "┐" and "│" (1bpp) after the two junction tiles (2bpp)
	ld a, [wTextboxFrame]
	maskbits NUM_FRAMES
	ld bc, TEXTBOX_FRAME_TILES * LEN_1BPP_TILE
	ld hl, Frames + 1 * LEN_1BPP_TILE ; "─"
	rst AddNTimes
	ld de, DIVIDER_FRAME_BUF
	ld bc, 3 * LEN_1BPP_TILE
	ld a, BANK(Frames)
	call FarCopyBytes
	; "┬": "─", plus "│" from the horizontal line's first row down
	ld hl, DIVIDER_FRAME_BUF
	ld de, wDoublesTileBuf
	lb bc, LEN_1BPP_TILE, 0
.top
	call MoveMenuDividerRow
	ld [de], a
	inc de
	ld [de], a
	inc de
	inc hl
	dec b
	jr nz, .top
	; "┴": "─", plus "│" from the horizontal line's last row up
	ld hl, DIVIDER_FRAME_BUF + LEN_1BPP_TILE - 1
	ld de, wDoublesTileBuf + 2 tiles - 1
	lb bc, LEN_1BPP_TILE, 0
.bottom
	call MoveMenuDividerRow
	ld [de], a
	dec de
	ld [de], a
	dec de
	dec hl
	dec b
	jr nz, .bottom
	ld hl, vTiles2 tile DOUBLES_JUNCTION_TILE
	ld de, wDoublesTileBuf
	lb bc, BANK(@), 2
	call Request2bpp
	; the info's 8 text tiles, blank
	call DoublesClearTileBuf
	call MoveMenuInfoVBank
	ld c, 16 ; the PP's, then the power's
	call MoveMenuInfoTile
	call DoublesTileAddress
	ld de, wDoublesTileBuf
	lb bc, BANK(@), 8
	call Request2bpp
	xor a
	ldh [rVBK], a
	pop af
	ldh [rSVBK], a
	; the line
	hlcoord 5, 12
	ld [hl], DOUBLES_JUNCTION_TILE ; "┬"
	ld de, SCREEN_WIDTH
	add hl, de
	ld b, NUM_MOVES
.loop
	ld [hl], '│'
	add hl, de
	dec b
	jr nz, .loop
	ld [hl], DOUBLES_JUNCTION_TILE + 1 ; "┴"
	; singles: the info's text cells take their tiles from VRAM bank 1
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	jr c, MoveMenuWeatherBox
	hlcoord 1, 15, wAttrmap
	call MoveMenuBank1Cells
	hlcoord 1, 16, wAttrmap
	call MoveMenuBank1Cells
	; fallthrough

MoveMenuWeatherBox:
; With weather or a terrain: a box for GetWeatherImage's pictures, like the old singles move
; info box (see MoveMenuWeatherRow and MoveMenuWeatherColumn for its place). MoveMenuClosed
; removes it.
	ld a, [wBattleWeather]
	ld hl, wBattleTerrain
	or [hl]
	ret z
	call MoveMenuWeatherRow
	ld hl, wTilemap
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	call MoveMenuWeatherColumn
	ld c, a
	ld b, 0
	add hl, bc
	lb bc, 2, 4
	jmp Textbox

MoveMenuWeatherRow:
; a = the weather box's first row: 8 (over a back pic); on the triples and raid layouts,
; where the field is free at the left: 5 and 4.
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	cp DOUBLES_LAYOUT_TRIPLES
	ld a, 5
	ret z
	ld a, 8
	ret c
	ld a, 4
	ret

MoveMenuWeatherY::
; a = the OAM y of the first row of the pictures in the weather box. Preserves bc, de and hl.
	call MoveMenuWeatherRow
	add a
	add a
	add a
	add TILE_WIDTH + 16
	ret

MoveMenuWeatherColumn:
; a = the weather box's first column: 0 (above the move info, over the player's pic) in
; singles; in doubles over the back pic of the battler that isn't choosing, so the chooser
; stays in view: P2's (column 6) while P1 chooses, P1's (column 0) while P2 does. 0 on the
; triples and raid layouts (see MoveMenuWeatherRow).
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	ld a, 0
	ret nc
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	ld a, 0
	ret nz
	ld a, [wDoublesChooser]
	cp BATTLER_SLOT_P1 + 1
	ld a, 0
	ret nz
	ld a, 6
	ret

MoveMenuBank1Cells:
; Set VRAM_BANK_1 in 4 attributes at hl.
	ld b, 4
.cell
	set OAM_TILE_BANK, [hl]
	inc hl
	dec b
	jr nz, .cell
	ret

MoveMenuDividerRow:
; a = the "─" row at hl, ORed with the "│" row (2 tiles on) once a row of "─" had pixels
; (c = $ff from then on).
	ld a, [hl]
	and a
	jr z, .no_line
	ld c, $ff
.no_line
	push hl
	push de
	ld de, 2 * LEN_1BPP_TILE
	add hl, de
	ld a, [hl]
	pop de
	pop hl
	and c
	or [hl]
	ret

MoveMenuInfoPP:
; MoveInfoBox's PP: "PP 10/15" in the 3x5 font at (1, 16), under the power, from
; wStringBuffer1 (PP left) and wNamedObjectIndex (max PP).
	ld hl, wDoublesHUDName ; (free while the move menu is open)
	ld a, 'P'
	ld [hli], a
	ld [hli], a
	ld a, ' '
	ld [hli], a
	ld a, [wStringBuffer1]
	call DoublesNumberString
	ld a, '/'
	ld [hli], a
	ld a, [wNamedObjectIndex]
	call DoublesNumberString
	ld [hl], '@'
	ld hl, wDoublesHUDName
	ld c, 16
	jr MoveMenuInfoText

MoveMenuInfoPower:
; MoveInfoBox's power: "POW 90" in the 3x5 font at (1, 15), under the type icon, from
; wPlayerMoveStruct (after UpdateMoveData). "POW -" for power 0 (status moves, Splash),
; "POW ?" for 1 (worked out in battle: Return, Flail, Seismic Toss, Counter, the OHKO moves...).
	ld hl, wDoublesHUDName
	ld a, 'P'
	ld [hli], a
	ld a, 'O'
	ld [hli], a
	ld a, 'W'
	ld [hli], a
	ld a, ' '
	ld [hli], a
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	cp 2
	jr nc, .number
	and a
	ld a, '-'
	jr z, .symbol
	ld a, '?'
.symbol
	ld [hli], a
	jr .done
.number
	call DoublesNumberString
.done
	ld [hl], '@'
	ld hl, wDoublesHUDName
	ld c, 15
	jr MoveMenuInfoText

MoveMenuInfoDisabled:
; MoveInfoBox's "Disabled!": at (1, 15) where the power goes, and no PP.
	ld hl, .Empty
	ld c, 16
	call MoveMenuInfoText
	ld hl, .Disabled
	ld c, 15
	jr MoveMenuInfoText

.Disabled:
	db "DISABLED"
.Empty:
	db "@"

MoveMenuInfoText:
; The 3x5-font text at hl in row c's 4 info tiles (c = 15: the power, 16: the PP), placed at
; (1, c).
	push bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDoublesTileBuf)
	ldh [rSVBK], a
	push hl
	call DoublesClearTileBuf
	pop hl
	ld d, 0
	ld e, 2
	ld c, -1
	call DoublesTinyString
	pop af
	pop bc ; c = the row
	push af ; rSVBK to restore
	push bc
	call MoveMenuInfoVBank
	call MoveMenuInfoTile
	call DoublesTileAddress
	ld de, wDoublesTileBuf
	lb bc, BANK(@), 4
	call Request2bpp
	xor a
	ldh [rVBK], a
	pop bc
	pop af
	ldh [rSVBK], a
	call MoveMenuInfoTile
	push af
	ld b, c
	ld c, 1
	call DoublesTilemapAddr
	pop af
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	ret

MoveMenuInfoTile:
; a = the first of row c's 4 info tiles (c = 15: the power, 16: the PP). Preserves bc and de.
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	ld a, DOUBLES_PP_TILE
	jr c, .got_base
	ld a, SINGLES_MOVE_INFO_TILE
.got_base
	bit 0, c
	ret z ; the PP (row 16)
	add DOUBLES_POWER_TILE - DOUBLES_PP_TILE
	ret

MoveMenuInfoVBank:
; The info's text tiles' VRAM bank: 0 in double battles, 1 in singles.
	ldh a, [hDoublesScreen]
	cpl
	and 1 << DOUBLES_SCREEN_F
	ldh [rVBK], a
	ret

MoveMenuClosed:
; After the move menu (MoveSelectionScreen): back to the screen as BattleMenu saved it
; (wTempTilemap), and the attributes the menu changed (its box over row 12 and the weather box
; over the player's pic; in singles, the info's bank 1 cells).
	xor a
	ldh [hBGMapMode], a
	call LoadTempTilemapToTilemap
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	jr c, .doubles
	; singles: as _CGB_FinishBattleScreenLayout sets them
	hlcoord 0, 8, wAttrmap
	ld de, SCREEN_WIDTH
	ld b, 4
.row
	push hl
	ld c, 6
	ld a, PAL_BATTLE_BG_PLAYER
.col
	ld [hli], a
	dec c
	jr nz, .col
	pop hl
	add hl, de
	dec b
	jr nz, .row
	hlcoord 0, 12, wAttrmap
	ld bc, 6 * SCREEN_WIDTH
	ld a, PAL_BATTLE_BG_TEXT
	rst ByteFill
	jmp CopyTilemapAtOnce

.doubles
	call DoublesBuildAttrmap
	jmp CopyTilemapAtOnce

DoublesRestoreAttrs:
; A box over the double battle screen is gone: back to the screen's attributes.
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	ret nc
	call DoublesBuildAttrmap
	jmp CopyTilemapAtOnce

DoublesPushScreen:
; A box was drawn over the double battle screen (with Textbox, which only sets wAttrmap):
; show it with its attributes, or its tiles over E2's and P2's pics would come from VRAM bank 1.
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	ret nc
	jmp CopyTilemapAtOnce

DoublesTinyFont:
; The 3x5 font of the HP boxes: A-Z, 0-9, / ▶ . - ' ? ! ♂ ♀ : ■. Each row is the top 3 bits.
	db %01000000, %10100000, %11100000, %10100000, %10100000 ; A
	db %11000000, %10100000, %11000000, %10100000, %11000000 ; B
	db %01100000, %10000000, %10000000, %10000000, %01100000 ; C
	db %11000000, %10100000, %10100000, %10100000, %11000000 ; D
	db %11100000, %10000000, %11000000, %10000000, %11100000 ; E
	db %11100000, %10000000, %11000000, %10000000, %10000000 ; F
	db %01100000, %10000000, %10100000, %10100000, %01100000 ; G
	db %10100000, %10100000, %11100000, %10100000, %10100000 ; H
	db %11100000, %01000000, %01000000, %01000000, %11100000 ; I
	db %00100000, %00100000, %00100000, %10100000, %01000000 ; J
	db %10100000, %10100000, %11000000, %10100000, %10100000 ; K
	db %10000000, %10000000, %10000000, %10000000, %11100000 ; L
	db %10100000, %11100000, %11100000, %10100000, %10100000 ; M
	db %11000000, %10100000, %10100000, %10100000, %10100000 ; N
	db %01000000, %10100000, %10100000, %10100000, %01000000 ; O
	db %11000000, %10100000, %11000000, %10000000, %10000000 ; P
	db %01000000, %10100000, %10100000, %11000000, %01100000 ; Q
	db %11000000, %10100000, %11000000, %10100000, %10100000 ; R
	db %01100000, %10000000, %01000000, %00100000, %11000000 ; S
	db %11100000, %01000000, %01000000, %01000000, %01000000 ; T
	db %10100000, %10100000, %10100000, %10100000, %11100000 ; U
	db %10100000, %10100000, %10100000, %10100000, %01000000 ; V
	db %10100000, %10100000, %11100000, %11100000, %10100000 ; W
	db %10100000, %10100000, %01000000, %10100000, %10100000 ; X
	db %10100000, %10100000, %01000000, %01000000, %01000000 ; Y
	db %11100000, %00100000, %01000000, %10000000, %11100000 ; Z
	db %11100000, %10100000, %10100000, %10100000, %11100000 ; 0
	db %01000000, %11000000, %01000000, %01000000, %11100000 ; 1
	db %11000000, %00100000, %01000000, %10000000, %11100000 ; 2
	db %11000000, %00100000, %01000000, %00100000, %11000000 ; 3
	db %10100000, %10100000, %11100000, %00100000, %00100000 ; 4
	db %11100000, %10000000, %11000000, %00100000, %11000000 ; 5
	db %01100000, %10000000, %11100000, %10100000, %11100000 ; 6
	db %11100000, %00100000, %01000000, %01000000, %01000000 ; 7
	db %11100000, %10100000, %11100000, %10100000, %11100000 ; 8
	db %11100000, %10100000, %11100000, %00100000, %11000000 ; 9
	db %00100000, %00100000, %01000000, %10000000, %10000000 ; /
	db %10000000, %11000000, %11100000, %11000000, %10000000 ; ▶
	db %00000000, %00000000, %00000000, %00000000, %01000000 ; .
	db %00000000, %00000000, %11100000, %00000000, %00000000 ; -
	db %01000000, %01000000, %00000000, %00000000, %00000000 ; '
	db %11000000, %00100000, %01000000, %00000000, %01000000 ; ?
	db %01000000, %01000000, %01000000, %00000000, %01000000 ; !
	db %01100000, %00100000, %11100000, %10100000, %11100000 ; ♂
	db %11100000, %10100000, %11100000, %01000000, %11100000 ; ♀
	db %00000000, %01000000, %00000000, %01000000, %00000000 ; :
	db %00000000, %01000000, %11100000, %01000000, %00000000 ; ■ (a boss's extra bar)
	assert @ - DoublesTinyFont == 47 * 5
