; Battle animations on the double battle screen (double battles phase 5; see
; claude/double-battles-phase5.md).
;
; Animation objects are placed and moved in singles coordinates, as before. When an object
; is drawn, DoublesRemapAnimObj moves it to the real slots: it's shifted by the user's
; offset (singles user position -> its slot's position) blended into the target's offset,
; by how far along the singles player -> enemy path it is (its x position). Objects on the
; user or the target just move with it; paths between them land between the real slots.
; Objects without RELATIVE_X (screen-wide ones: Surf, Haze...) aren't moved, except in the
; ball throw (wild double battles: the ball goes to the foe it's thrown at).

; wDoublesAnimMap
rsreset
DEF DANIM_ON        rb ; nonzero: shift the objects
DEF DANIM_PLAYER_DX rb ; the player's side's offset
DEF DANIM_PLAYER_DY rb
DEF DANIM_BLEND_DX  rb ; the enemy's side's offset minus the player's
DEF DANIM_BLEND_DY  rb
DEF DANIM_LENGTH EQU _RS

DEF SINGLES_ANIM_PLAYER_X EQU 48 ; OAM position of the middle of each singles pic
DEF SINGLES_ANIM_PLAYER_Y EQU 88
DEF SINGLES_ANIM_ENEMY_X  EQU 132 ; = $b4 - SINGLES_ANIM_PLAYER_X (the enemy-turn mirror)
DEF SINGLES_ANIM_ENEMY_Y  EQU 44
DEF DOUBLES_BLEND_SPAN EQU SINGLES_ANIM_ENEMY_X - SINGLES_ANIM_PLAYER_X
	assert SINGLES_ANIM_ENEMY_X == $b4 - SINGLES_ANIM_PLAYER_X

DoublesAnimSlotCenters:
; (OAM x is the screen x + 8, OAM y the screen y + 16)
; OAM x, y of the middle of each slot's pic (see DoublesSlotGeometry)
	table_width 2
	db  3 * TILE_WIDTH + 8, 10 * TILE_WIDTH + 16 ; BATTLER_SLOT_P1: 6x6 at (0, 7)
	db  9 * TILE_WIDTH + 8, 10 * TILE_WIDTH + 16 ; BATTLER_SLOT_P2: 6x6 at (6, 7)
	ds 2 * 2, 0 ; BATTLER_SLOT_P3, slot 3
	db 19 * TILE_WIDTH / 2 + 8, 7 * TILE_WIDTH / 2 + 16 ; BATTLER_SLOT_E1: 7x7 at (6, 0)
	db 33 * TILE_WIDTH / 2 + 8, 7 * TILE_WIDTH / 2 + 16 ; BATTLER_SLOT_E2: 7x7 at (13, 0)
	ds 2, 0 ; BATTLER_SLOT_E3
	assert_table_length NUM_BATTLER_SLOTS

; A half-size pic stands on the bottom of its 4x4 cell: its middle is taken 13 pixels above it.
DEF SMALL_PIC_CENTER_Y EQU SMALL_PIC_SIZE * TILE_WIDTH - 13

TriplesAnimSlotCenters:
; (TriplesSlotGeometry)
	table_width 2
	db  2 * TILE_WIDTH + 8, 9 * TILE_WIDTH + SMALL_PIC_CENTER_Y + 16 ; BATTLER_SLOT_P1: a cell at (0, 9)
	db  6 * TILE_WIDTH + 8, 9 * TILE_WIDTH + SMALL_PIC_CENTER_Y + 16 ; BATTLER_SLOT_P2: (4, 9)
	db 10 * TILE_WIDTH + 8, 9 * TILE_WIDTH + SMALL_PIC_CENTER_Y + 16 ; BATTLER_SLOT_P3: (8, 9)
	ds 2, 0 ; slot 3
	db 10 * TILE_WIDTH + 8, 1 * TILE_WIDTH + SMALL_PIC_CENTER_Y + 16 ; BATTLER_SLOT_E1: (8, 1)
	db 14 * TILE_WIDTH + 8, 1 * TILE_WIDTH + SMALL_PIC_CENTER_Y + 16 ; BATTLER_SLOT_E2: (12, 1)
	db 18 * TILE_WIDTH + 8, 1 * TILE_WIDTH + SMALL_PIC_CENTER_Y + 16 ; BATTLER_SLOT_E3: (16, 1)
	assert_table_length NUM_BATTLER_SLOTS

RaidAnimSlotCenters:
; (RaidSlotGeometry)
	table_width 2
	db  2 * TILE_WIDTH + 8, 9 * TILE_WIDTH + SMALL_PIC_CENTER_Y + 16 ; BATTLER_SLOT_P1: a cell at (0, 9)
	db  6 * TILE_WIDTH + 8, 9 * TILE_WIDTH + SMALL_PIC_CENTER_Y + 16 ; BATTLER_SLOT_P2: (4, 9)
	db 10 * TILE_WIDTH + 8, 9 * TILE_WIDTH + SMALL_PIC_CENTER_Y + 16 ; BATTLER_SLOT_P3: (8, 9)
	ds 2, 0 ; slot 3
	db  6 * TILE_WIDTH + 8, 3 * TILE_WIDTH + SMALL_PIC_CENTER_Y + 16 ; BATTLER_SLOT_E1: (4, 3)
	db 33 * TILE_WIDTH / 2 + 8, 7 * TILE_WIDTH / 2 + 16 ; BATTLER_SLOT_E2: the boss, 7x7 at (13, 0)
	db 10 * TILE_WIDTH + 8, 3 * TILE_WIDTH + SMALL_PIC_CENTER_Y + 16 ; BATTLER_SLOT_E3: (8, 3)
	assert_table_length NUM_BATTLER_SLOTS

DoublesBlendTable:
; x - SINGLES_ANIM_PLAYER_X (0 to DOUBLES_BLEND_SPAN) -> the target's share in 256ths
for x, DOUBLES_BLEND_SPAN + 1
	db (x * 255 + DOUBLES_BLEND_SPAN / 2) / DOUBLES_BLEND_SPAN
endr

DoublesInitAnimMap:
; At the start of each battle animation: the offsets the objects are shifted by
; (wDoublesAnimMap), or none outside the double battle screen.
	xor a
	ld [wDoublesAnimMap], a
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	ret nc
	xor a
	call DoublesAnimSidePoint
	ld a, d
	sub SINGLES_ANIM_PLAYER_X
	ld [wDoublesAnimMap + DANIM_PLAYER_DX], a
	ld a, e
	sub SINGLES_ANIM_PLAYER_Y
	ld [wDoublesAnimMap + DANIM_PLAYER_DY], a
	ld a, 1
	call DoublesAnimSidePoint
	ld hl, wDoublesAnimMap + DANIM_PLAYER_DX
	ld a, d
	sub SINGLES_ANIM_ENEMY_X
	sub [hl]
	ld [wDoublesAnimMap + DANIM_BLEND_DX], a
	inc hl
	ld a, e
	sub SINGLES_ANIM_ENEMY_Y
	sub [hl]
	ld [wDoublesAnimMap + DANIM_BLEND_DY], a
	ld a, 1
	ld [wDoublesAnimMap + DANIM_ON], a
	ret

DoublesAnimSidePoint:
; d, e = OAM x, y of the battler loaded in area a (0: the player's, 1: the enemy's), or
; for the targets of a spread move hitting more than one foe, the point in their middle: the
; second of three from the left, or the point between two.
	ld c, a
	ld a, [wDoublesSpread]
	bit DOUBLES_SPREAD_ACTIVE_F, a
	jr z, .one
	ldh a, [hBattleTurn]
	xor c
	jr z, .one ; the user's side
	; (a spread move can also be hitting one foe and the user's ally)
	ld a, [wEmptyBattlerSlots]
	cpl
	bit 0, c
	jr z, .got_side
rept BATTLER_SLOT_E1
	rrca
endr
.got_side
	and %111 ; the side's slots that are out
	cp %111
	jr nz, .got_out
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	cp DOUBLES_LAYOUT_RAID
	ld a, %111
	jr nz, .got_out
	bit 0, c
	jr z, .got_out
	inc a ; .Points' last entry
.got_out
	ld e, a
	ld d, 0
	ld hl, .Points
	add hl, de
	ld a, [hl]
	and a
	jr z, .one
	ld e, a
	ld a, c
rept BATTLER_SLOT_ENEMY_F
	add a ; the side's first slot
endr
	ld d, a
	ld a, e
	and %11
	add d
	push de
	call DoublesAnimSlotCenter
	pop bc
	push de
	ld a, c
	swap a
	and %11
	add b
	call DoublesAnimSlotCenter
	pop hl
	ld a, d
	add h
	rra
	ld d, a
	ld a, e
	add l
	rra
	ld e, a
	ret

.Points:
; per mask of the side's slots out: the two slots to take the middle of (the same one twice:
; that slot), 0: only one is out
	db 0, 0, 0
	dn 1, 0 ; %011
	db 0
	dn 2, 0 ; %101
	dn 2, 1 ; %110
	dn 1, 1 ; %111: the middle one
	dn 2, 2 ; all of a raid boss's side: the one between its other ally and the boss

.one
	ld hl, wAreaSlots
	ld b, 0
	add hl, bc
	ld a, [hl]
	; fallthrough

DoublesAnimSlotCenter:
; d, e = OAM x, y of the middle of slot a's pic on the layout shown.
	add a
	ld d, a
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	ld hl, DoublesAnimSlotCenters
	jr z, .got_table
	ld hl, TriplesAnimSlotCenters
	cp DOUBLES_LAYOUT_TRIPLES
	jr z, .got_table
	ld hl, RaidAnimSlotCenters
.got_table
	ld a, d
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ret

DoublesRemapAnimObj:
; bc = the animation object being drawn, after InitBattleAnimBuffer: shift its drawn
; position (wBattleAnimTempX/YCoord) to the real slots. Preserves bc.
	ld a, [wDoublesAnimMap + DANIM_ON]
	and a
	ret z
	ld hl, BATTLEANIMSTRUCT_OAMFLAGS
	add hl, bc
	bit BATTLEANIMSTRUCT_OAMFLAGS_FIX_COORDS_F, [hl] ; RELATIVE_X
	jr nz, .remap
	; a thrown ball goes to its target too (wild double battles), and a boss's
	; bounced ball
	ld a, [wFXAnimID + 1]
	cp HIGH(ANIM_THROW_POKE_BALL)
	jr nz, .not_throw
	ld a, [wFXAnimID]
	cp LOW(ANIM_THROW_POKE_BALL)
	jr z, .remap
.not_throw
	ld a, [wFXAnimID + 1]
	cp HIGH(ANIM_BOSS_BALL_BOUNCE)
	ret nz
	ld a, [wFXAnimID]
	cp LOW(ANIM_BOSS_BALL_BOUNCE)
	ret nz
.remap
	push bc
	ld a, [wBattleAnimTempXOffset]
	ld b, a
	ld a, [wBattleAnimTempXCoord]
	add b
	sub SINGLES_ANIM_PLAYER_X
	jr nc, .not_left
	xor a
.not_left
	cp DOUBLES_BLEND_SPAN
	jr c, .got_x
	ld a, DOUBLES_BLEND_SPAN
.got_x
	ld hl, DoublesBlendTable
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld c, [hl]
	ld a, [wDoublesAnimMap + DANIM_BLEND_DX]
	call .Scale
	ld hl, wDoublesAnimMap + DANIM_PLAYER_DX
	add [hl]
	ld hl, wBattleAnimTempXCoord
	add [hl]
	ld [hl], a
	ld a, [wDoublesAnimMap + DANIM_BLEND_DY]
	call .Scale
	ld hl, wDoublesAnimMap + DANIM_PLAYER_DY
	add [hl]
	ld hl, wBattleAnimTempYCoord
	add [hl]
	ld [hl], a
	pop bc
	ret

.Scale:
; a = a (signed) * c / 256, rounded. Preserves c.
	bit 7, a
	jr z, .Multiply
	cpl
	inc a
	call .Multiply
	cpl
	inc a
	ret

.Multiply:
; a = (a * c + 128) / 256
	ld e, a
	ld d, 0
	ld hl, $80
	ld a, c
.loop
	srl a
	jr nc, .skip
	add hl, de
.skip
	sla e
	rl d
	and a
	jr nz, .loop
	ld a, h
	ret

DoublesAnimAreaPal::
; a = the BG palette of the pic of the battler in area a (0: the player's, 1: the enemy's):
; PAL_BATTLE_BG_PLAYER or _ENEMY in singles, its slot's palette on the double battle screen.
; Preserves bc, de and hl.
	assert PAL_BATTLE_BG_PLAYER == 0 && PAL_BATTLE_BG_ENEMY == 1
	and 1
	push hl
	ld l, a
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	ld a, l
	jr nc, .done
	ld hl, wAreaSlots
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	farcall DoublesSlotPicPal
.done
	pop hl
	ret
