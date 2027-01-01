SECTION "Free Movement", ROMX

; With FREE_MOVE set in wControlOptions (Options, "Free Move"), the player
; moves by the pixel on plain land, and on plain water when surfing. The player's tile
; ("home") is the one under the centre; wFreeOX/wFreeOY are the centre's
; offset from that tile's centre, -8..7. Everything else (events, objects,
; scripts) still works on tiles; anything that isn't plain land is left to
; the step engine, which only runs with both offsets at 0.

DEF FREE_LEFT_F   EQU 0 ; the BG map strip beyond that screen edge is drawn
DEF FREE_RIGHT_F  EQU 1
DEF FREE_UP_F     EQU 2
DEF FREE_DOWN_F   EQU 3
DEF FREE_MARGINS  EQU %00001111
DEF FREE_STRIP    EQU %01110000 ; the strip to draw this frame
DEF FREE_STALE_F  EQU 7 ; wTilemap is behind the home tile
	const_def 1
	const FREESTRIP_LEFT
	const FREESTRIP_RIGHT
	const FREESTRIP_UP
	const FREESTRIP_DOWN
	const FREESTRIP_TOP_ROW    ; after the home tile moved up
	const FREESTRIP_BOTTOM_ROW ; after the home tile moved down

; wFreeFollow
DEF FREE_FOLLOW_TRAIL_F    EQU 0 ; the following Pokémon walks the player's trail by the pixel
; FREE_GRASS_PLAYER_F, FREE_GRASS_FOLLOWER_F (map_object_constants.asm): three bits each, valid | the lower
; left quarter of the sprite is over grass | the lower right one is

DEF FREE_ASSIST_MIN EQU 4 ; pixels into the next row before a blocked push slides that way

FreeMove::
; Called by DoPlayerMovement. Return a = 1 if free movement handled this
; frame, 2 to leave it to the step engine with Free Move on, 0 with it off.
	ld a, [wControlOptions]
	bit FREE_MOVE, a
	jr nz, .on
	xor a
	ret
.on
	ld a, [wInputType]
	cp AUTO_INPUT
	jp z, .step_engine
	ld a, [wPlayerState]
	cp PLAYER_SKATE
	jp z, .step_engine
	ld a, [wPlayerTileCollision]
	call FreeIsPlainTile
	jp nz, .step_engine

	xor a
	ld [wFreeDX], a
	ld [wFreeDY], a
	ld a, [wCurInput]
	and D_PAD
	jp z, .no_input
	call .InputX
	and a
	call nz, .TryX
	call .InputY
	and a
	call nz, .TryY
	ld a, [wFreeDX]
	ld b, a
	ld a, [wFreeDY]
	or b
	jp nz, .moving

; Nothing moved: every held direction is blocked at offset 0 on its axis.
	call .InputX
	ld b, a
	call .InputY
	ld c, a
	or b
	jp z, .no_input ; only opposite directions held
	ld a, c
	and a
	jr z, .blocked_x
	ld a, b
	and a
	jp nz, .hand_over ; both held: the player is centred

; only up or down held: slide sideways
	ld a, [wFreeOX]
	and a
	jp z, .hand_over
	push bc
	ld b, 0
	call FreeTileBlocked
	pop bc
	jr nc, .y_to_centre
	ld a, [wFreeOX]
	call .Magnitude
	cp FREE_ASSIST_MIN
	jr c, .y_to_centre
	ld a, [wFreeOX]
	call .Sign
	ld b, a
	call FreeTileBlocked
	jr c, .y_to_centre
; the tile ahead in the next column is open: slide over to it
	call .Speed
	bit 7, b
	jr z, .y_slide
	cpl
	inc a
.y_slide
	ld [wFreeDX], a
	jp .moving
.y_to_centre
	ld a, [wFreeOX]
	call .TowardZero
	ld [wFreeDX], a
	jp .moving

.blocked_x
; only left or right held: slide up or down
	ld a, [wFreeOY]
	and a
	jp z, .hand_over
	push bc
	ld c, 0
	call FreeTileBlocked
	pop bc
	jr nc, .x_to_centre
	ld a, [wFreeOY]
	call .Magnitude
	cp FREE_ASSIST_MIN
	jr c, .x_to_centre
	ld a, [wFreeOY]
	call .Sign
	ld c, a
	call FreeTileBlocked
	jr c, .x_to_centre
	call .Speed
	bit 7, c
	jr z, .x_slide
	cpl
	inc a
.x_slide
	ld [wFreeDY], a
	jr .moving
.x_to_centre
	ld a, [wFreeOY]
	call .TowardZero
	ld [wFreeDY], a
	jr .moving

.no_input
	ld a, [wFreeOX]
	ld b, a
	ld a, [wFreeOY]
	or b
	jr z, .hand_over
	call FreeLoadTilemap
	ld a, 1 ; standing between tiles
	ret

.step_engine
; Not a place for free movement. If the player is between tiles anyway,
; slide to the tile first.
	ld a, [wFreeOX]
	ld b, a
	ld a, [wFreeOY]
	or b
	jr z, .hand_over
	xor a
	ld [wCurInput], a
	ld a, [wFreeOX]
	call .TowardZero
	ld [wFreeDX], a
	ld a, [wFreeOY]
	call .TowardZero
	ld [wFreeDY], a
	jr .issue

.hand_over
	ld hl, wFreeFollow
	ld a, [hl]
	and ~(7 << FREE_GRASS_PLAYER_F)
	ld [hl], a
	call FreeFollowerRelease
	call FreeLoadTilemap
	xor a
	ld [wFreeFlags], a
	ld a, 2
	ret

.moving
; face the held direction; with two held, keep the facing if it is one of
; them, else the vertical one
	call .InputX
	ld b, a
	call .InputY
	ld c, a
	ld e, DOWN
	bit 7, c
	jr z, .got_vertical
	ld e, UP
.got_vertical
	ld d, RIGHT
	bit 7, b
	jr z, .got_horizontal
	ld d, LEFT
.got_horizontal
	ld a, c
	and a
	jr z, .face_d
	ld a, b
	and a
	jr z, .face_e
	ld a, [wPlayerDirection]
	rrca
	rrca
	maskbits NUM_DIRECTIONS
	cp d
	jr z, .issue
	cp e
	jr z, .issue
.face_e
	ld d, e
.face_d
	ld a, d
	add a
	add a
	ld [wPlayerDirection], a
.issue
	ld a, movement_free_step
	ld [wMovementAnimation], a
	ld a, 1
	ret

.InputX:
; a = -1 for left, 1 for right, 0 for neither or both
	ld a, [wCurInput]
	and D_LEFT | D_RIGHT
	cp D_LEFT
	jr z, .minus
	cp D_RIGHT
	jr z, .plus
	xor a
	ret

.InputY:
	ld a, [wCurInput]
	and D_UP | D_DOWN
	cp D_UP
	jr z, .minus
	cp D_DOWN
	jr z, .plus
	xor a
	ret
.minus
	ld a, -1
	ret
.plus
	ld a, 1
	ret

.Speed:
; a = pixels a frame. Preserves bc.
	ld a, [wPlayerState]
	cp PLAYER_BIKE
	jr nz, .not_bike
; on a downhill road the bike is fast only straight down
	ld a, [wBikeFlags]
	bit BIKEFLAGS_DOWNHILL_F, a
	ld a, 4
	ret z
	ld a, [wCurInput]
	and D_PAD
	cp D_DOWN
	ld a, 4
	ret z
	ld a, 1
	ret
.not_bike
	call FreeIsSurfing
	ld a, 1
	ret z
	push hl
	ld hl, wControlOptions
	ld a, [wCurInput]
	xor [hl]
	pop hl
	and 1 << AUTO_RUN
	ld a, 2
	ret nz
	dec a
	ret

.Sign:
; a = -1, 0 or 1
	and a
	ret z
	bit 7, a
	jr nz, .minus
	jr .plus

.Magnitude:
	bit 7, a
	ret z
	cpl
	inc a
	ret

.TowardZero:
; a = a step from offset a toward 0, at most the current speed
	and a
	ret z
	push bc
	ld b, a
	call .Magnitude
	ld c, a
	call .Speed
	cp c
	jr c, .got_step
	ld a, c
.got_step
	bit 7, b
	pop bc
	ret nz ; negative offset: step right or down
	cpl
	inc a
	ret

.TryX:
; a = -1 or 1. Set wFreeDX.
	ld b, a
	call .Speed
	bit 7, b
	jr z, .x_got_step
	cpl
	inc a
.x_got_step
	ld c, a
	ld a, [wFreeOX]
	add c
	ld c, a ; the new offset
	and a
	jr z, .x_store
	ld a, [wFreeOX]
	and a
	jr z, .x_test
	xor c
	bit 7, a
	jr z, .x_store ; still on the same side of the centre
.x_test
; the body starts to overlap the next column
	push bc
	ld c, 0
	call FreeTileBlocked
	jr c, .x_blocked
	ld a, [wFreeOY]
	call .Sign
	and a
	jr z, .x_open
	ld c, a
	call FreeTileBlocked
	jr c, .x_blocked
.x_open
	pop bc
.x_store
	ld a, [wFreeOX]
	ld b, a
	ld a, c
	sub b
	ld [wFreeDX], a
	ret
.x_blocked
	pop bc
	ld a, [wFreeOX]
	cpl
	inc a
	ld [wFreeDX], a
	ret

.TryY:
; a = -1 or 1. Set wFreeDY.
	ld c, a
	call .Speed
	bit 7, c
	jr z, .y_got_step
	cpl
	inc a
.y_got_step
	ld b, a
	ld a, [wFreeOY]
	add b
	ld b, a ; the new offset
	and a
	jr z, .y_store
	ld a, [wFreeOY]
	and a
	jr z, .y_test
	xor b
	bit 7, a
	jr z, .y_store
.y_test
	push bc
	ld b, 0
	call FreeTileBlocked
	jr c, .y_blocked
	ld a, [wFreeDX]
	ld b, a
	ld a, [wFreeOX]
	add b
	call .Sign
	and a
	jr z, .y_open
	ld b, a
	call FreeTileBlocked
	jr c, .y_blocked
.y_open
	pop bc
.y_store
	ld a, [wFreeOY]
	ld c, a
	ld a, b
	sub c
	ld [wFreeDY], a
	ret
.y_blocked
	pop bc
	ld a, [wFreeOY]
	cpl
	inc a
	ld [wFreeDY], a
	ret

FreeIsPlainTile:
; z if collision a is plain land, or when surfing plain water (not a
; whirlpool, current, waterfall or buoy)
	push bc
	ld b, a
	call FreeIsSurfing
	ld a, b
	pop bc
	jr z, .water
	cp $20
	jr nc, .no
	call GetTilePermission
	cp LAND_TILE
	ret
.water
	push af
	and $f0
	cp HI_NYBBLE_WATER
	jr nz, .no_water
	pop af
	call GetTilePermission
	cp WATER_TILE
	ret
.no_water
	pop af
.no
	or 1
	ret

FreeIsSurfing:
; z if the player is surfing
	ld a, [wPlayerState]
	cp PLAYER_SURF
	ret z
	cp PLAYER_SURF_PIKA
	ret

FreeTileBlocked:
; Carry if the tile b, c tiles from the home tile can't be entered in free
; movement: off the map, not plain land, or somebody is on it. Preserves bc.
	push bc
	ld a, [wXCoord]
	add b
	ld d, a
	ld a, [wMapWidth]
	add a
	ld e, a
	ld a, d
	cp e
	jr nc, .blocked
	ld a, [wYCoord]
	add c
	ld d, a
	ld a, [wMapHeight]
	add a
	ld e, a
	ld a, d
	cp e
	jr nc, .blocked
	ld a, [wPlayerMapX]
	add b
	ld d, a
	ld a, [wPlayerMapY]
	add c
	ld e, a
	push de
	call GetCoordTileCollision
	pop de
	call FreeIsPlainTile
	jr nz, .blocked
	xor a
	ldh [hMapObjectIndex], a
	farcall IsNPCAtCoord
	jr nc, .open
	ld hl, OBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	cp SPRITE_FOLLOWER
	jr z, .open
.blocked
	pop bc
	scf
	ret
.open
	pop bc
	and a
	ret

FreeStep::
; The player's movement function for a frame of free movement.
; bc = the player's object struct.
	push bc
	ld hl, OBJECT_STEP_DURATION
	add hl, bc
	ld [hl], 1
	ld hl, OBJECT_STEP_TYPE
	add hl, bc
	ld [hl], STEP_TYPE_SLEEP
	ld hl, OBJECT_WALKING
	add hl, bc
	ld [hl], STANDING

; wPlayerStepDirection is still set on the frame after the home tile changed
	ld a, [wPlayerStepDirection]
	cp STANDING
	call z, FreeLoadTilemap

	call FreeChooseStrip

	pop bc
	push bc
	ld a, [wFreeDX]
	ld d, a
	ld a, [wFreeDY]
	ld e, a
	ld hl, OBJECT_SPRITE_X
	add hl, bc
	ld a, [hl]
	add d
	ld [hl], a
	ld hl, OBJECT_SPRITE_Y
	add hl, bc
	ld a, [hl]
	add e
	ld [hl], a
	ld hl, wPlayerStepVectorX
	ld a, [hl]
	add d
	ld [hli], a
	ld a, [hl]
	add e
	ld [hl], a
	ld hl, wFreeOX
	ld a, [hl]
	add d
	ld [hli], a
	ld a, [hl]
	add e
	ld [hl], a

	call FreeIsRunning
	ld a, OBJECT_ACTION_RUN
	jr c, .got_action
	ld a, OBJECT_ACTION_STEP
.got_action
	ld hl, OBJECT_ACTION
	add hl, bc
	ld [hl], a

; Did the centre cross into another tile?
	ld a, STANDING
	ld [wPlayerStepDiagonal], a ; horizontal direction of the change
	ld [wPlayerStepDirection], a ; vertical
	ld a, [wFreeOX]
	add 8
	cp 16
	jr c, .x_same
	bit 7, a
	jr nz, .x_left
	ld a, [wFreeOX]
	sub 16
	ld [wFreeOX], a
	ld hl, OBJECT_MAP_X
	add hl, bc
	inc [hl]
	ld hl, wPlayerBGMapOffsetX
	ld a, [hl]
	sub 16
	ld [hl], a
	ld hl, wFreeFlags
	set FREE_LEFT_F, [hl]
	res FREE_RIGHT_F, [hl]
	push bc
	farcall UpdateOverworldMapForDirection.ScrollOverworldMapRight
	pop bc
	ld a, RIGHT
	ld [wPlayerStepDiagonal], a
	jr .x_same
.x_left
	ld a, [wFreeOX]
	add 16
	ld [wFreeOX], a
	ld hl, OBJECT_MAP_X
	add hl, bc
	dec [hl]
	ld hl, wPlayerBGMapOffsetX
	ld a, [hl]
	add 16
	ld [hl], a
	ld hl, wFreeFlags
	set FREE_RIGHT_F, [hl]
	res FREE_LEFT_F, [hl]
	push bc
	farcall UpdateOverworldMapForDirection.ScrollOverworldMapLeft
	pop bc
	ld a, LEFT
	ld [wPlayerStepDiagonal], a
.x_same
	ld a, [wFreeOY]
	add 8
	cp 16
	jr c, .y_same
	bit 7, a
	jr nz, .y_up
	ld a, [wFreeOY]
	sub 16
	ld [wFreeOY], a
	ld hl, OBJECT_MAP_Y
	add hl, bc
	inc [hl]
	ld hl, wPlayerBGMapOffsetY
	ld a, [hl]
	sub 16
	ld [hl], a
	ld hl, wFreeFlags
	set FREE_UP_F, [hl]
	res FREE_DOWN_F, [hl]
	push bc
	farcall UpdateOverworldMapForDirection.ScrollOverworldMapDown
	pop bc
	xor a ; DOWN
	ld [wPlayerStepDirection], a
	jr .y_same
.y_up
	ld a, [wFreeOY]
	add 16
	ld [wFreeOY], a
	ld hl, OBJECT_MAP_Y
	add hl, bc
	dec [hl]
	ld hl, wPlayerBGMapOffsetY
	ld a, [hl]
	add 16
	ld [hl], a
	ld hl, wFreeFlags
	set FREE_DOWN_F, [hl]
	res FREE_UP_F, [hl]
	push bc
	farcall UpdateOverworldMapForDirection.ScrollOverworldMapUp
	pop bc
	ld a, UP
	ld [wPlayerStepDirection], a
.y_same
	ld a, [wPlayerStepDiagonal]
	ld d, a
	ld a, [wPlayerStepDirection]
	and d
	cp STANDING
	jp z, .strip

; The home tile changed: this frame ends a step as far as the rest of the
; engine is concerned (events, objects coming into view, the step count).
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [hl]
	ld hl, OBJECT_LAST_MAP_X
	add hl, bc
	ld [hl], a
	ld hl, OBJECT_MAP_Y
	add hl, bc
	ld a, [hl]
	ld hl, OBJECT_LAST_MAP_Y
	add hl, bc
	ld [hl], a
; _HandlePlayerStep takes the step vector off the BG map offset on such a
; frame; the offset doesn't include free movement's part.
	ld hl, wPlayerStepVectorX
	ld a, [wPlayerBGMapOffsetX]
	add [hl]
	ld [wPlayerBGMapOffsetX], a
	inc hl
	ld a, [wPlayerBGMapOffsetY]
	add [hl]
	ld [wPlayerBGMapOffsetY], a
; a change on both axes: wPlayerStepDirection is the vertical one
	ld a, [wPlayerStepDirection]
	cp STANDING
	jr nz, .got_directions
	ld a, [wPlayerStepDiagonal]
	ld [wPlayerStepDirection], a
	ld a, STANDING
	ld [wPlayerStepDiagonal], a
.got_directions
	ld hl, wPlayerStepFlags
	set PLAYERSTEP_STOP_F, [hl]
	set PLAYERSTEP_CONTINUE_F, [hl]
; The tilemap is loaded two frames later: this frame and the next one (the
; home tile's events) are the busy ones.
	ld hl, wFreeFlags
	set FREE_STALE_F, [hl]
	call GetMovementPermissions
	call BufferScreen
	pop bc
	push bc
	ld a, [wPlayerTileCollision]
	farcall SetTallGrassFlags
; A following Pokémon that isn't on the player's trail (see FreeFollower)
; gets a step for each axis.
	ld a, [wFreeFollow]
	bit FREE_FOLLOW_TRAIL_F, a
	jr nz, .strip
	ld a, [wPlayerStepDiagonal]
	cp STANDING
	call nz, .FollowerStep
	ld a, [wPlayerStepDirection]
	call .FollowerStep

.strip
	ld a, [wFreeFlags]
	and FREE_STRIP
	swap a
	call nz, FreeDrawStrip
	pop bc
	push bc
	ld a, [wFreeOX]
	ld d, a
	ld a, [wFreeOY]
	ld e, a
	call FreeGrassHalves
	rlca ; to FREE_GRASS_PLAYER_F
	ld b, a
	ld hl, wFreeFollow
	ld a, [hl]
	and ~(7 << FREE_GRASS_PLAYER_F)
	or b
	ld [hl], a
	call FreeFollower
	pop bc
	ret

.FollowerStep:
; a = direction. Queue a step for the following Pokémon; a step across the
; one queued last joins it as one diagonal step, so that it keeps up with
; a player who moves diagonally.
	ld e, a
	ld a, [wObjectFollow_Follower]
	cp -1
	ret z
	ld d, DIAG_BIKE
	ld a, [wPlayerState]
	cp PLAYER_BIKE
	jr z, .got_follower_speed
	dec d ; DIAG_RUN
	call FreeIsRunning
	jr c, .got_follower_speed
	dec d ; DIAG_WALK
.got_follower_speed
	ld a, d
	ld hl, .follower_steps
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld b, [hl] ; this speed's straight step
	ld a, [wFollowerMovementQueueLength]
	cp -1
	jr z, .plain_step
	add LOW(wFollowMovementQueue)
	ld l, a
	adc HIGH(wFollowMovementQueue)
	sub l
	ld h, a
	ld a, [hl]
	sub b
	cp NUM_DIRECTIONS
	jr nc, .plain_step ; not a straight step at this speed
	ld c, a ; its direction
	xor e
	and %10
	jr z, .plain_step ; same axis
; movement_diag_step + speed * 8 + facing * 2 + (the other direction is right or down)
	ld a, d
	add a
	add a
	add e
	add a
	add movement_diag_step
	ld d, a
	ld a, c
	and a ; DOWN
	jr z, .plus
	cp RIGHT
	jr nz, .no_plus
.plus
	inc d
.no_plus
	ld [hl], d
	ret
.plain_step
	ld a, b
	add e
	farjp ApplyMovementToFollower

.follower_steps
	db movement_step, movement_big_step, movement_bike_step

FreeLoadTilemap:
; Bring wTilemap up to the home tile if it is behind. Preserves bc.
	ld hl, wFreeFlags
	bit FREE_STALE_F, [hl]
	ret z
	res FREE_STALE_F, [hl]
	push bc
	farcall _LoadOverworldTilemap
	pop bc
	ret

FreeIsRunning:
; carry if this frame's step is at running speed (not on the bike)
	ld a, [wPlayerState]
	cp PLAYER_BIKE
	jr z, .no
	ld a, [wFreeDX]
	call .magnitude
	cp 2
	jr nc, .yes
	ld a, [wFreeDY]
	call .magnitude
	cp 2
	jr nc, .yes
.no
	and a
	ret
.yes
	scf
	ret
.magnitude
	bit 7, a
	ret z
	cpl
	inc a
	ret

FreeChooseStrip:
; The screen shows up to 8 pixels beyond the home tile's view on the side
; the player has moved to. Pick the BG map strip this frame's step needs
; (one fits in the BG map buffer per frame); cancel the step on an axis
; that needs one that can't be drawn now.
	ld hl, wFreeFlags
	ld a, [hl]
	and FREE_MARGINS | 1 << FREE_STALE_F
	ld [hl], a
	ldh a, [hBGMapUpdate]
	ld d, a ; nonzero: the buffer is taken

	ld a, [wFreeDY]
	and a
	jr z, .y_done
	ld b, a
	ld a, [wFreeOY]
	add b
	ld c, a ; the new offset
	add 8
	cp 16
	jr c, .y_inside
	bit 7, a
	ld e, FREESTRIP_TOP_ROW
	jr nz, .y_need
	ld e, FREESTRIP_BOTTOM_ROW
	jr .y_need
.y_inside
	ld a, c
	and a
	jr z, .y_done
	bit 7, a
	jr nz, .y_above
	bit FREE_DOWN_F, [hl]
	jr nz, .y_done
	ld e, FREESTRIP_DOWN
	jr .y_need
.y_above
	bit FREE_UP_F, [hl]
	jr nz, .y_done
	ld e, FREESTRIP_UP
.y_need
	ld a, d
	and a
	jr z, .y_take
	xor a
	ld [wFreeDY], a
	jr .y_done
.y_take
	call .Take
.y_done

	ld a, [wFreeDX]
	and a
	jr z, .x_done
	ld b, a
	ld a, [wFreeOX]
	add b
	ld c, a
	add 8
	cp 16
	jr c, .x_inside
; into the next tile: its strip was needed to get here. Not on the frame the
; row changes: the home tile changes one axis at a time, so that every tile
; on the way gets its events.
	ld a, [wFreeDY]
	and a
	jr z, .x_done
	ld b, a
	ld a, [wFreeOY]
	add b
	add 8
	cp 16
	jr c, .x_done
	xor a
	ld [wFreeDX], a
	jr .x_done
.x_inside
	ld a, c
	and a
	jr z, .x_done
	bit 7, a
	jr nz, .x_before
	bit FREE_RIGHT_F, [hl]
	jr nz, .x_done
	ld e, FREESTRIP_RIGHT
	jr .x_need
.x_before
	bit FREE_LEFT_F, [hl]
	jr nz, .x_done
	ld e, FREESTRIP_LEFT
.x_need
	ld a, d
	and a
	jr z, .x_take
	xor a
	ld [wFreeDX], a
	jr .x_done
.x_take
	call .Take
.x_done

; Nothing needed now: draw ahead of the movement (from 4 pixels before the
; centre), so that two strips are never needed on the same frame.
	ld a, d
	and a
	ret nz
	ld a, [wFreeDY]
	and a
	jr z, .early_x
	ld b, a
	ld a, [wFreeOY]
	add b
	ld c, a
	add 8
	cp 16
	jr nc, .early_x
	bit 7, b
	jr nz, .early_up
	ld a, c
	add 4
	bit 7, a
	jr nz, .early_x
	bit FREE_DOWN_F, [hl]
	jr nz, .early_x
	ld e, FREESTRIP_DOWN
	jr .Take
.early_up
	ld a, c
	sub 4
	bit 7, a
	jr z, .early_x
	bit FREE_UP_F, [hl]
	jr nz, .early_x
	ld e, FREESTRIP_UP
	jr .Take
.early_x
	ld a, [wFreeDX]
	and a
	ret z
	ld b, a
	ld a, [wFreeOX]
	add b
	ld c, a
	add 8
	cp 16
	ret nc
	bit 7, b
	jr nz, .early_left
	ld a, c
	add 4
	bit 7, a
	ret nz
	bit FREE_RIGHT_F, [hl]
	ret nz
	ld e, FREESTRIP_RIGHT
	jr .Take
.early_left
	ld a, c
	sub 4
	bit 7, a
	ret z
	bit FREE_LEFT_F, [hl]
	ret nz
	ld e, FREESTRIP_LEFT
.Take:
	ld a, e
	swap a
	or [hl]
	ld [hl], a
	ld d, 1
	ret

FreeDrawStrip:
; a = FREESTRIP_*
	ld d, a
	xor a
	ldh [hBGMapTileCount], a
	ld hl, wFreeFlags
	ld a, d
	dec a
	jr z, .left
	dec a
	jr z, .right
	dec a
	jr z, .up
	dec a
	jr z, .down
	dec a
	jr z, .top_row
; the lower half of the view's last row of blocks
	lb bc, -1, 8
	ld e, 1
	jr .row
.top_row
	lb bc, -1, 0
	ld e, 0
	jr .row
.up
	set FREE_UP_F, [hl]
	lb bc, -1, -1
	ld e, 1
	jr .row
.down
	set FREE_DOWN_F, [hl]
	lb bc, -1, 9
	ld e, 0
.row
; 12 pairs: tile columns -2..21
	call FreeEmitPair
	inc b
	ld a, b
	cp 11
	jr nz, .row
	jr .done
.left
	set FREE_LEFT_F, [hl]
	ld b, -1
	jr .column
.right
	set FREE_RIGHT_F, [hl]
	ld b, 10
.column
; 20 pairs: tile rows -1..18
	ld c, -1
	ld e, 1
	call FreeEmitPair
	inc c
.column_loop
	ld e, 0
	call FreeEmitPair
	inc e
	ld a, c
	cp 9
	jr z, .done
	call FreeEmitPair
	inc c
	jr .column_loop
.done
	ld a, 1
	ldh [hBGMapUpdate], a
	ret

FreeEmitPair:
; Add two tiles to the BG map buffer: the half-row e (0 top, 1 bottom) of
; the 16-pixel block b, c blocks from the screen's top left one.
; Preserves bc and e.
	push bc
	push de
; the BG map address
	ld a, c
	add a
	add e
	ld l, a
	ld h, 0
	bit 7, a
	jr z, .positive_row
	dec h
.positive_row
rept 5
	add hl, hl
endr
	ld a, [wBGMapAnchor]
	ld e, a
	ld a, [wBGMapAnchor + 1]
	ld d, a
	add hl, de
	ld a, h
	and %11
	or HIGH(vBGMap0)
	ld h, a
	ld a, b
	add a
	add l
	xor l
	and BG_MAP_WIDTH - 1
	xor l
	ld d, h
	ld e, a
	ldh a, [hBGMapTileCount]
	add a
	add LOW(wBGMapBufferPointers)
	ld l, a
	adc HIGH(wBGMapBufferPointers)
	sub l
	ld h, a
	ld a, e
	ld [hli], a
	ld [hl], d
	pop de
	push de
; the block in the overworld map
	ld a, [wPlayerMetatileX]
	add b
	ld b, a
	ld a, [wPlayerMetatileY]
	add c
	ld c, a
	ld hl, wOverworldMapAnchor
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push de
	ld a, b
	sra a
	ld e, a
	ld d, 0
	bit 7, a
	jr z, .positive_column
	dec d
.positive_column
	add hl, de
	ld a, [wMapWidth]
	add 3 * 2
	ld e, a
	ld d, 0
	ld a, c
	sra a
	jr z, .got_block
	bit 7, a
	jr z, .down_rows
	ld a, l
	sub e
	ld l, a
	jr nc, .got_block
	dec h
	jr .got_block
.down_rows
	add hl, de
	dec a
	jr nz, .down_rows
.got_block
	pop de
	ld a, [hl]
	and a
	jr nz, .not_border
	ld a, [wMapBorderBlock]
.not_border
; the tiles' offset in the block: rows of 4
	ld l, a
	ld h, 0
rept 4
	add hl, hl
endr
	ld a, c
	and 1
	add a
	add e
	add a
	ld d, a
	ld a, b
	and 1
	add d
	add a
	ld e, a
	ld d, HIGH(wDecompressedMetatiles)
	add hl, de
	assert wDecompressedMetatiles == wDecompressedAttributes
	assert LOW(wDecompressedMetatiles) == 0
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressedMetatiles)
	ldh [rSVBK], a
	ld a, [hli]
	ld b, a
	ld a, [hld]
	ld c, a
	ld a, BANK(wDecompressedAttributes)
	ldh [rSVBK], a
	ld a, [hli]
	ld d, a
	ld e, [hl]
	pop af
	ldh [rSVBK], a
	ldh a, [hBGMapTileCount]
	add a
	add LOW(wBGMapBuffer)
	ld l, a
	adc HIGH(wBGMapBuffer)
	sub l
	ld h, a
	ld a, b
	ld [hli], a
	ld [hl], c
	ld bc, wBGMapPalBuffer - wBGMapBuffer - 1
	add hl, bc
	ld a, d
	ld [hli], a
	ld [hl], e
	ld hl, hBGMapTileCount
	inc [hl]
	pop de
	pop bc
	ret

FreeSnapScriptMode::
; A script that starts outside PlayerEvents (a boulder falling through a
; hole): line up first, then as EnableScriptMode.
	call FreeSnap
	ld a, SCRIPT_READ
	ld [wScriptMode], a
	ret

FreeSnap::
; Before a script or menu starts: slide the player to the centre of the
; home tile, so that the screen is aligned with the tilemap again, and the
; following Pokémon to the centre of its tile.
	call FreeFollowerRelease
.loop
	call .Offsets
	jr z, .done
	call .Follower
	ld a, [wFreeOX]
	call .Step
	ld d, a
	ld a, [wFreeOY]
	call .Step
	ld e, a
	ld hl, wFreeOX
	ld a, [hl]
	add d
	ld [hli], a
	ld a, [hl]
	add e
	ld [hl], a
	ld hl, wPlayerSpriteX
	ld a, [hl]
	add d
	ld [hli], a
	assert wPlayerSpriteY == wPlayerSpriteX + 1
	ld a, [hl]
	add e
	ld [hl], a
	ld a, d
	ld [wPlayerStepVectorX], a
	ld a, e
	ld [wPlayerStepVectorY], a
	farcall _UpdateSprites
	farcall ScrollScreen
	call DelayFrame
	jr .loop
.done
	xor a
	ld [wPlayerStepVectorX], a
	ld [wPlayerStepVectorY], a
	ld [wFreeFollow], a
	call FreeLoadTilemap
	xor a
	ld [wFreeFlags], a
	ret

.Offsets:
; z if the player and the following Pokémon are on their tiles' centres
	ld hl, wFreeOX
	ld a, [hli]
	or [hl]
	ld hl, wFreeFollowX
	or [hl]
	inc hl
	or [hl]
	ret

.Follower:
	ld hl, wFreeFollowX
	ld a, [hli]
	or [hl]
	ret z
	ld a, [wObjectFollow_Follower]
	cp -1
	jr z, .no_follower
	call GetObjectStruct
	ld a, [wFreeFollowX]
	call .Step
	ld d, a
	ld a, [wFreeFollowY]
	call .Step
	ld e, a
	call FreeFollowerMove
	farjp HandleObjectAction
.no_follower
	xor a
	ld [wFreeFollowX], a
	ld [wFreeFollowY], a
	ret

.Step:
; a = up to 2 pixels from offset a toward 0
	and a
	ret z
	bit 7, a
	jr nz, .negative
	cp 2
	jr c, .one_back
	ld a, -2
	ret
.one_back
	ld a, -1
	ret
.negative
	cp -1
	jr z, .one_forward
	ld a, 2
	ret
.one_forward
	ld a, 1
	ret

FreeFollower:
; The following Pokémon in free movement: it walks the player's own path,
; FREE_FOLLOW_DISTANCE pixels behind. Called on each frame the player moves.
	ld a, [wObjectFollow_Follower]
	cp -1
	jr z, .none
	call GetObjectStruct
	ld hl, OBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	cp SPRITE_FOLLOWER
	jr nz, .none
	ld a, [wFreeFollow]
	bit FREE_FOLLOW_TRAIL_F, a
	jr nz, .follow

; Take it over once it stands still and is near: the trail starts as the
; line from it to the player.
	ld hl, wFreeFollowX
	ld a, [hli]
	or [hl]
	ret nz ; still sliding to its tile
	ld hl, OBJECT_WALKING
	add hl, bc
	ld a, [hl]
	cp STANDING
	ret nz
	ld hl, OBJECT_SPRITE_X
	add hl, bc
	ld a, [wPlayerSpriteX]
	sub [hl]
	ld d, a
	ld hl, OBJECT_SPRITE_Y
	add hl, bc
	ld a, [wPlayerSpriteY]
	sub [hl]
	ld e, a
	ld a, d
	add FREE_TRAIL_SIZE - 4
	cp 2 * (FREE_TRAIL_SIZE - 4) + 1
	ret nc
	ld a, e
	add FREE_TRAIL_SIZE - 4
	cp 2 * (FREE_TRAIL_SIZE - 4) + 1
	ret nc
	call FreeTrailStart
	ld a, -1
	ld [wFollowerMovementQueueLength], a
	ld hl, wFreeFollow
	set FREE_FOLLOW_TRAIL_F, [hl]
	ret

.none
	ld a, [wFreeFollow]
	and 7 << FREE_GRASS_PLAYER_F
	ld [wFreeFollow], a
	ret

.follow
	ld a, [wFreeDX]
	ld d, a
	ld a, [wFreeDY]
	ld e, a
	call FreeTrailAdvance
; fallthrough
FreeFollowerMove:
; Move the following Pokémon (bc = its object struct) by d, e pixels and
; keep it out of its own movement function for this frame.
	ld hl, OBJECT_STEP_TYPE
	add hl, bc
	ld [hl], STEP_TYPE_SLEEP
	ld hl, OBJECT_STEP_DURATION
	add hl, bc
	ld [hl], 2
	ld hl, OBJECT_WALKING
	add hl, bc
	ld [hl], STANDING
	ld a, d
	or e
	jr nz, .move
	ld hl, OBJECT_ACTION
	add hl, bc
	ld [hl], OBJECT_ACTION_STAND
	ret
.move
	call .Move
; which of its lower quarters are over grass; nothing to say once it is
; back on its tile's centre for the step engine
	ld a, [wFreeFollowX]
	ld d, a
	ld a, [wFreeFollowY]
	ld e, a
	call FreeGrassHalves
	swap a ; to FREE_GRASS_FOLLOWER_F
	ld h, a
	ld a, d
	or e
	jr nz, .store_grass
	ld a, [wFreeFollow]
	bit FREE_FOLLOW_TRAIL_F, a
	jr nz, .store_grass
	ld h, 0
.store_grass
	ld a, [wFreeFollow]
	and ~(7 << FREE_GRASS_FOLLOWER_F)
	or h
	ld [wFreeFollow], a
	ret

.Move:
	ld hl, OBJECT_SPRITE_X
	add hl, bc
	ld a, [hl]
	add d
	ld [hl], a
	ld hl, OBJECT_SPRITE_Y
	add hl, bc
	ld a, [hl]
	add e
	ld [hl], a
; the action: running at 2 pixels or more, but not behind the bike
	push de
	bit 7, d
	jr z, .got_x_size
	ld a, d
	cpl
	inc a
	ld d, a
.got_x_size
	bit 7, e
	jr z, .got_y_size
	ld a, e
	cpl
	inc a
	ld e, a
.got_y_size
	ld a, d
	cp e
	jr nc, .got_size
	ld a, e
.got_size
	cp 2
	ld a, OBJECT_ACTION_STEP
	jr c, .got_action
	ld a, [wPlayerState]
	cp PLAYER_BIKE
	ld a, OBJECT_ACTION_STEP
	jr z, .got_action
	ld a, OBJECT_ACTION_RUN
.got_action
	ld hl, OBJECT_ACTION
	add hl, bc
	ld [hl], a
	pop de
; the facing: the vertical direction, unless it already faces the horizontal one
	ld a, d
	and a
	jr z, .face_vertical
	ld h, OW_RIGHT
	bit 7, a
	jr z, .got_horizontal
	ld h, OW_LEFT
.got_horizontal
	ld a, e
	and a
	ld a, h
	jr z, .face
	ld hl, OBJECT_DIRECTION
	add hl, bc
	ld a, [hl]
	and %1100
	cp OW_LEFT
	jr nc, .faced ; keeps facing left or right through a diagonal
.face_vertical
	ld a, OW_DOWN
	bit 7, e
	jr z, .face
	ld a, OW_UP
.face
	ld hl, OBJECT_DIRECTION
	add hl, bc
	ld [hl], a
.faced
; its tile
	push de
	ld hl, wFreeFollowX
	ld a, [hl]
	add d
	ld [hl], a
	ld d, 0 ; nonzero once the tile changed
	add 8
	cp 16
	jr c, .x_same
	inc d
	bit 7, a
	ld a, 16
	ld e, -1
	jr nz, .x_changed
	ld a, -16
	ld e, 1
.x_changed
	add [hl]
	ld [hl], a
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [hl]
	add e
	ld [hl], a
.x_same
	pop hl ; l = the y move
	ld a, l
	ld hl, wFreeFollowY
	add [hl]
	ld [hl], a
	add 8
	cp 16
	jr c, .y_same
	inc d
	bit 7, a
	ld a, 16
	ld e, -1
	jr nz, .y_changed
	ld a, -16
	ld e, 1
.y_changed
	add [hl]
	ld [hl], a
	ld hl, OBJECT_MAP_Y
	add hl, bc
	ld a, [hl]
	add e
	ld [hl], a
.y_same
	ld a, d
	and a
	ret z
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [hl]
	ld d, a
	ld hl, OBJECT_LAST_MAP_X
	add hl, bc
	ld [hl], a
	ld hl, OBJECT_MAP_Y
	add hl, bc
	ld a, [hl]
	ld e, a
	ld hl, OBJECT_LAST_MAP_Y
	add hl, bc
	ld [hl], a
	push bc
	call GetCoordTileCollision
	pop bc
	ld hl, OBJECT_TILE_COLLISION
	add hl, bc
	ld [hl], a
	farjp SetTallGrassFlags

FreeGrassHalves:
; For the object at bc, d, e pixels from its tile's centre: which of the
; lower two quarters of its sprite are wholly over grass tiles. They go
; behind the grass one by one (see FreeGrassFlags), where the step engine
; has one flag for the whole tile.
; Return a = 1 (these bits are valid) | 2 if the left one is | 4 if the right one is.
; Preserves bc, de.
	ld hl, OBJECT_TILE_COLLISION
	add hl, bc
	ld a, [hl]
	call .IsGrass
	ld a, 1
	ret nz ; with its centre off the grass, neither can be: each reaches into its own tile
	push bc
	push de
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [hli]
	ld b, a
	assert OBJECT_MAP_Y == OBJECT_MAP_X + 1
	ld c, [hl]
; the sprite is drawn 4 pixels up: its lower half reaches the next row past
; 4 pixels down, the row above past 4 pixels up
	ld h, 0 ; the other row
	ld a, e
	add 4
	cp 9
	jr c, .got_row
	inc h
	bit 7, a
	jr z, .got_row
	ld h, -1
.got_row
	ld l, 0 ; the other column
	ld a, d
	and a
	jr z, .got_column
	inc l
	bit 7, a
	jr z, .got_column
	ld l, -1
.got_column
	ld d, %111 ; both
	ld a, h
	and a
	jr z, .side
; the tile above or below takes both
	push hl
	ld l, 0
	call .TileIsGrass
	pop hl
	jr z, .side
	ld d, %001
	jr .done
.side
	ld a, l
	and a
	jr z, .done
	push hl
	ld h, 0
	call .TileIsGrass
	pop hl
	jr nz, .side_off
	ld a, h
	and a
	jr z, .done
	call .TileIsGrass ; the corner tile
	jr z, .done
.side_off
; the left quarter if it reaches left, else the right one
	bit 7, l
	ld a, %101
	jr nz, .mask
	ld a, %011
.mask
	and d
	ld d, a
.done
	ld a, d
	pop de
	pop bc
	ret

.TileIsGrass:
; z if the tile l, h tiles from b, c is grass. Preserves bc, de, hl.
	push bc
	push de
	push hl
	ld a, b
	add l
	ld d, a
	ld a, c
	add h
	ld e, a
	call GetCoordTileCollision
	call .IsGrass
	pop hl
	pop de
	pop bc
	ret

.IsGrass:
; z if collision a hides an object's lower half
	call CheckSuperTallGrassTile
	ret z
	push de
	call CheckGrassTile
	pop de
	jr c, .not_grass
	xor a
	ret
.not_grass
	or 1
	ret

FreeFollowerRelease:
; The step engine takes over: the following Pokémon goes back to copying
; the player's steps, starting with the ones from its tile to the player's.
; (If it is between tiles, FreeFollowerSettle slides it to its tile first.)
	ld hl, wFreeFollow
	bit FREE_FOLLOW_TRAIL_F, [hl]
	ret z
	res FREE_FOLLOW_TRAIL_F, [hl]
	ld a, [wObjectFollow_Follower]
	cp -1
	ret z
	call GetObjectStruct
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [wPlayerMapX]
	sub [hl]
	ld d, a
	ld hl, OBJECT_MAP_Y
	add hl, bc
	ld a, [wPlayerMapY]
	sub [hl]
	ld e, a
	ld hl, wFollowMovementQueue
	ld c, -1 ; the queue's length less 1
.next
	ld a, d
	or e
	jr z, .done
	ld a, c
	cp FOLLOW_QUEUE_SIZE - 1
	jr z, .done
	inc c
	ld a, e
	and a
	jr z, .horizontal
	ld b, DOWN
	bit 7, a
	jr z, .down
	ld b, UP
	inc e
	inc e
.down
	dec e
	ld a, d
	and a
	jr z, .straight
; a diagonal step facing up or down
	ld a, b
	add a
	add movement_diag_step + DIAG_WALK * 8
	bit 7, d
	jr nz, .left
	inc a ; the other direction is right
	dec d
	dec d
.left
	inc d
	jr .store
.horizontal
	ld b, RIGHT
	bit 7, d
	jr z, .right
	ld b, LEFT
	inc d
	inc d
.right
	dec d
.straight
	ld a, b
	add movement_step
.store
	ld [hli], a
	jr .next
.done
	ld a, c
	ld [wFollowerMovementQueueLength], a
	ret

FreeFollowerSettle::
; Called by the following Pokémon's movement function (bc = its object
; struct). Carry if it used this frame to slide toward the centre of its
; tile, after free movement left it between tiles.
	ld hl, wFreeFollowX
	ld a, [hli]
	or [hl]
	ret z
	ld a, [wFreeFollow]
	bit FREE_FOLLOW_TRAIL_F, a
	ret nz ; on the trail: it stands where it is
	ld a, [wFreeFollowX]
	call FreeSnap.Step
	ld d, a
	ld a, [wFreeFollowY]
	call FreeSnap.Step
	ld e, a
	call FreeFollowerMove
; its own movement function runs again next frame
	ld hl, OBJECT_STEP_TYPE
	add hl, bc
	ld [hl], STEP_TYPE_FROM_MOVEMENT
	scf
	ret

FreeTrailStart:
; Start the trail as the line of d, e pixels from the following Pokémon
; to the player, diagonal part first. Preserves bc.
	push bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFreeTrail)
	ldh [rSVBK], a
	ld hl, wFreeTrail
	ld c, 0
.loop
	ld a, d
	or e
	jr z, .done
	ld b, 4 << 4 | 4
	ld a, d
	and a
	jr z, .no_x
	bit 7, a
	jr nz, .minus_x
	dec d
	ld b, 5 << 4 | 4
	jr .no_x
.minus_x
	inc d
	ld b, 3 << 4 | 4
.no_x
	ld a, e
	and a
	jr z, .no_y
	bit 7, a
	jr nz, .minus_y
	dec e
	inc b
	jr .no_y
.minus_y
	inc e
	dec b
.no_y
	ld a, b
	ld [hli], a
	inc c
	jr .loop
.done
	ld a, c
	ld [wFreeTrailCount], a
	ld [wFreeTrailLength], a
	pop af
	ldh [rSVBK], a
	pop bc
	ret

FreeTrailAdvance:
; Add the player's move d, e to the trail and take off its oldest moves
; (at most 2 a frame) while it is longer than FREE_FOLLOW_DISTANCE.
; Return their sum in d, e: the following Pokémon's move. Preserves bc.
	push bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFreeTrail)
	ldh [rSVBK], a
	ld a, d
	or e
	jr z, .pushed
	ld a, [wFreeTrailCount]
	cp FREE_TRAIL_SIZE
	jr nc, .pushed ; full: can't happen while moves leave as they come
	ld c, a
	ld b, 0
	ld hl, wFreeTrail
	add hl, bc
	ld a, d
	add 4
	swap a
	ld b, a
	ld a, e
	add 4
	or b
	ld [hl], a
	ld hl, wFreeTrailCount
	inc [hl]
	call .Size
	ld hl, wFreeTrailLength
	add [hl]
	ld [hl], a
.pushed
	lb de, 0, 0
	ld c, 2
.pop
	ld a, [wFreeTrailLength]
	cp FREE_FOLLOW_DISTANCE + 1
	jr c, .done
	ld a, [wFreeTrailCount]
	and a
	jr z, .done
	push de
	ld a, [wFreeTrail]
	ld b, a
	and $f
	sub 4
	ld e, a
	ld a, b
	swap a
	and $f
	sub 4
	ld d, a
	call .Size
	ld b, a
	ld hl, wFreeTrailLength
	ld a, [hl]
	sub b
	ld [hl], a
	ld h, d
	ld l, e
	pop de
	ld a, d
	add h
	ld d, a
	ld a, e
	add l
	ld e, a
; close the gap
	push de
	push bc
	ld hl, wFreeTrailCount
	dec [hl]
	ld a, [hl]
	and a
	jr z, .closed
	ld c, a
	ld b, 0
	ld hl, wFreeTrail + 1
	ld de, wFreeTrail
	rst CopyBytes
.closed
	pop bc
	pop de
	dec c
	jr nz, .pop
.done
	pop af
	ldh [rSVBK], a
	pop bc
	ret

.Size:
; a = the larger of |d| and |e|
	push de
	bit 7, d
	jr z, .x_ok
	ld a, d
	cpl
	inc a
	ld d, a
.x_ok
	bit 7, e
	jr z, .y_ok
	ld a, e
	cpl
	inc a
	ld e, a
.y_ok
	ld a, d
	cp e
	jr nc, .got
	ld a, e
.got
	pop de
	ret
