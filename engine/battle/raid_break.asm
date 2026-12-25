; The moment a raid boss's bar breaks: the block of the bar in its panel bursts and a ring of
; orbs spreads from the boss, which blinks red, with the screen shaking. The orbs and the pieces
; are drawn as plain sprites, not as a battle animation's objects (there are up to 36 at once).

DEF BREAK_RING_OBJECTS  EQU 20
DEF BREAK_PIECE_OBJECTS EQU 16
DEF BREAK_OBJECTS       EQU BREAK_RING_OBJECTS + BREAK_PIECE_OBJECTS
DEF BREAK_IMPACT_FRAMES EQU 10
DEF BREAK_FRAMES        EQU 56
DEF BREAK_RED_FRAMES    EQU 24 ; the boss blinks red
DEF BREAK_SHAKE_FRAMES  EQU 24
DEF BREAK_KNOCK_START   EQU 18 ; the ring reaches the player's side
DEF BREAK_KNOCK_END     EQU 36
DEF BREAK_KNOCK_PIXELS  EQU 3
DEF BREAK_KNOCK_LINE    EQU 7 * TILE_WIDTH  ; the player's half of the field
DEF BREAK_FIELD_END     EQU 13 * TILE_WIDTH ; the text box
	; (a line's override takes effect on the line after it)
DEF BREAK_GRAVITY       EQU 30 ; / 256 pixels a frame, every frame
DEF BREAK_RING_X        EQU 132 ; the middle of the boss's pic
DEF BREAK_RING_Y        EQU 28
DEF BREAK_PIECE_Y       EQU 19 ; the middle of the panel's blocks
DEF BREAK_RED           EQU 31 ; RGB 31, 0, 0
DEF BREAK_OFF_SCREEN    EQU SCREEN_WIDTH_PX + 8 ; an object with a larger x is gone for good

; sprite tiles (VRAM bank 0)
	const_def
	const BREAK_TILE_ORB
	const BREAK_TILE_PIECE
	const BREAK_TILE_SMALL_PIECE
DEF NUM_BREAK_TILES EQU const_value

; in the battle animations' objects (no battle animation runs meanwhile): x and y of each object,
; in 1/256 pixels
DEF BREAK_POSITIONS EQUS "wActiveAnimObjects"
DEF BREAK_FRAME     EQUS "(wActiveAnimObjects + BREAK_OBJECTS * 4)"
DEF BREAK_FALL_SPEED EQUS "(wActiveAnimObjects + BREAK_OBJECTS * 4 + 1)" ; 2 bytes: how fast gravity pulls the pieces by now
	assert BREAK_OBJECTS * 4 + 3 <= NUM_BATTLE_ANIM_STRUCTS * BATTLEANIMSTRUCT_LENGTH
	assert BANK(wActiveAnimObjects) == BANK(wLYOverrides) && BANK(wActiveAnimObjects) == BANK(wBGPals2)

RaidBarBreakAnim::
; Block c of the boss's panel (0: the first) breaks. Nothing but a sound if battle animations
; are off.
	push bc
	farcall CheckBattleScene
	pop bc
	ld de, SFX_EGG_BOMB
	jmp c, PlaySFX
	ldh a, [rSVBK]
	push af
	ld a, BANK(wLYOverrides) ; (the LCD interrupt reads it: no other bank until it's off again)
	ldh [rSVBK], a
	push bc
	call HideSprites
	ld de, RaidBreakGFX
	ld hl, vTiles0
	lb bc, BANK(RaidBreakGFX), NUM_BREAK_TILES
	call Request2bpp
	call .Impact
	pop bc
	call .InitObjects
	ld de, SFX_EGG_BOMB
	call PlaySFX
	xor a
	ld hl, wLYOverrides
	ld bc, SCREEN_HEIGHT_PX
	rst ByteFill
	ld a, LOW(rSCX)
	ldh [hLCDCPointer], a
	farcall FieldGradientEffectOn
	ld hl, rIE
	set LCD_STAT, [hl]
.loop
	call .DrawObjects
	call .BossColor
	call .Shake
	call DelayFrame
	call .MoveObjects
	ld hl, BREAK_FRAME
	inc [hl]
	ld a, [hl]
	cp BREAK_FRAMES
	jr nz, .loop
	ld hl, rIE
	res LCD_STAT, [hl]
	xor a
	ldh [hLCDCPointer], a
	ldh [hSCX], a
	farcall FieldGradientEffectOff
	call HideSprites
	call DelayFrame
	pop af
	ldh [rSVBK], a
	ret

.Impact:
; A short pause on the hit, then the panel is drawn with the block gone.
	ld de, SFX_MEGA_PUNCH
	call PlaySFX
	ld c, BREAK_IMPACT_FRAMES
	call DelayFrames
	ldh a, [rSVBK]
	push af
	ld a, BANK(wEnemyMon)
	ldh [rSVBK], a
	farcall UpdateEnemyHUD
	pop af
	ldh [rSVBK], a
	ld a, 1
	ldh [hBGMapMode], a
	ret

.BossColor:
; It blinks red for a while.
	ld a, [BREAK_FRAME]
	cp BREAK_RED_FRAMES + 1
	ret nc
	and 7
	jr z, .red
	cp 4
	ret nz
	ld a, %11100100
	jmp DmgToCgbBGPals

.red
	ld a, [BREAK_FRAME]
	cp BREAK_RED_FRAMES
	ret z
	ld hl, wBGPals2 palette PAL_BATTLE_BG_ENEMY color 1
	ld c, 3 * PAL_COLOR_SIZE
	call .FillColors
	dw BREAK_RED
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.FillColors:
; c bytes at hl with the color that follows the call.
	pop de
	ld a, [de]
	inc de
	ld b, a
	ld a, [de]
	inc de
	push de
	ld d, a
.color
	ld a, b
	ld [hli], a
	ld a, d
	ld [hli], a
	dec c
	dec c
	jr nz, .color
	ret

.InitObjects:
	ld a, c
	add a
	add a
	add a
	add 1 + 3
	ld d, a ; the block's middle
	ld hl, BREAK_POSITIONS
	lb bc, BREAK_RING_X, BREAK_RING_Y
	ld e, BREAK_RING_OBJECTS
	call .Place
	ld b, d
	ld c, BREAK_PIECE_Y
	ld e, BREAK_PIECE_OBJECTS
	call .Place
	xor a
	ld [hli], a ; BREAK_FRAME
	ld [hli], a ; BREAK_FALL_SPEED
	ld [hl], a
	ret

.Place:
; The next e objects at (b, c).
	xor a
	ld [hli], a
	ld a, b
	ld [hli], a
	xor a
	ld [hli], a
	ld a, c
	ld [hli], a
	dec e
	jr nz, .Place
	ret

.MoveObjects:
	ld hl, BREAK_POSITIONS
	ld de, RaidBreakSpeeds
	ld b, BREAK_OBJECTS
.move
	inc hl
	ld a, [hld]
	cp BREAK_OFF_SCREEN
	jr nc, .gone
	call .AddSpeed
	call .AddSpeed
	; an orb that left the field by the top or the bottom is gone too
	ld a, b
	cp BREAK_PIECE_OBJECTS + 1
	jr c, .moved
	dec hl
	ld a, [hli]
	cp BREAK_FIELD_END
	jr c, .moved
	push hl
	dec hl
	dec hl
	dec hl
	ld [hl], -1 ; x
	pop hl
	jr .moved

.gone
rept 4
	inc hl
	inc de
endr
.moved
	dec b
	jr nz, .move
	; gravity, on the pieces
	ld hl, BREAK_FALL_SPEED
	ld a, [hl]
	add BREAK_GRAVITY
	ld [hli], a
	ld c, a
	ld a, [hl]
	adc 0
	ld [hl], a
	ld b, a
	ld hl, BREAK_POSITIONS + BREAK_RING_OBJECTS * 4 + 2
	ld e, BREAK_PIECE_OBJECTS
.fall
	ld a, [hl]
	add c
	ld [hli], a
	ld a, [hl]
	adc b
	ld [hli], a
	inc hl
	inc hl
	dec e
	jr nz, .fall
	ret

.AddSpeed:
	ld a, [de]
	inc de
	add [hl]
	ld [hli], a
	ld a, [de]
	inc de
	adc [hl]
	ld [hli], a
	ret

.DrawObjects:
	ld hl, BREAK_POSITIONS
	ld de, wShadowOAM
	ld b, BREAK_OBJECTS
.draw
	inc hl
	ld a, [hli]
	ld c, a ; x
	inc hl
	cp BREAK_OFF_SCREEN
	ld a, [hli] ; y
	jr nc, .hide
	; (above the screen is 256 - y: hidden too)
	cp BREAK_FIELD_END - 4
	jr c, .got_y
.hide
	ld a, OAM_YCOORD_HIDDEN - 12
.got_y
	add 12
	ld [de], a
	inc de
	ld a, c
	add 4
	ld [de], a
	inc de
	; the tile and the palette: an orb, or a piece (one in three small)
	ld a, b
	cp BREAK_PIECE_OBJECTS + 1
	ld c, PAL_BATTLE_OB_YELLOW
	ld a, BREAK_TILE_ORB
	jr nc, .got_tile
	ld c, PAL_BATTLE_OB_RED
	ld a, b
	and 3
	ld a, BREAK_TILE_SMALL_PIECE
	jr z, .got_tile
	ld a, BREAK_TILE_PIECE
.got_tile
	ld [de], a
	inc de
	ld a, c
	ld [de], a
	inc de
	dec b
	jr nz, .draw
	ret

.Shake:
; The field's lines this frame (the text box stays): the shake, and the player's half a little to
; the left while the ring passes.
	ld a, [BREAK_FRAME]
	cp BREAK_SHAKE_FRAMES
	ld c, 0
	jr nc, .got_shake
	srl a
	srl a
	ld hl, .ShakeOffsets
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld c, [hl]
.got_shake
	; not while the field is being drawn
.wait
	ldh a, [rLY]
	cp BREAK_FIELD_END
	jr c, .wait
	ld a, c
	ldh [hSCX], a ; (line 0)
	ld hl, wLYOverrides
	ld b, BREAK_KNOCK_LINE - 1
	call .FillLines
	ld a, [BREAK_FRAME]
	cp BREAK_KNOCK_START
	jr c, .got_knock
	cp BREAK_KNOCK_END
	jr nc, .got_knock
	ld a, c
	add BREAK_KNOCK_PIXELS
	ld c, a
.got_knock
	ld b, BREAK_FIELD_END - BREAK_KNOCK_LINE
.FillLines:
	ld a, c
.line
	ld [hli], a
	dec b
	jr nz, .line
	ret

.ShakeOffsets:
	table_width 1
	db 3, -3, 2, -2, 1, -1
	assert_table_length BREAK_SHAKE_FRAMES / 4

RaidBreakSpeeds:
; x and y, in 1/256 pixels a frame
	table_width 4
	; the ring: 20 directions, 4.2 pixels a frame
	dw 1075, 0
	dw 1023, 332
	dw 870, 632
	dw 632, 870
	dw 332, 1023
	dw 0, 1075
	dw -332, 1023
	dw -632, 870
	dw -870, 632
	dw -1023, 332
	dw -1075, 0
	dw -1023, -332
	dw -870, -632
	dw -632, -870
	dw -332, -1023
	dw 0, -1075
	dw 332, -1023
	dw 632, -870
	dw 870, -632
	dw 1023, -332
	assert_table_length BREAK_RING_OBJECTS
	; the pieces
	dw -298, -444
	dw -75, -450
	dw 75, -442
	dw 233, -447
	dw -284, -319
	dw -143, -355
	dw 41, -318
	dw 274, -373
	dw -255, -200
	dw -97, -225
	dw 46, -268
	dw 261, -265
	dw -320, -144
	dw -149, -128
	dw 69, -101
	dw 260, -115
	assert_table_length BREAK_OBJECTS

RaidBreakGFX:
INCBIN "gfx/battle/raid_break.2bpp"
