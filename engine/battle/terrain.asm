; Terrains (claude/terrains.md): Electric, Grassy, Misty and Psychic Terrain, set by the four
; Terrain moves and the four Surge abilities for TERRAIN_TURNS turns. They only affect
; battlers on the ground (UserGrounded).
;   wBattleTerrain = TERRAIN_* (0: none), wTerrainCount = the turns it has left.

TerrainTypes:
; entries correspond to TERRAIN_* constants: the type a terrain boosts (Misty boosts none),
; of its Terrain move, and of Nature Power on it
	table_width 1
	db ELECTRIC     ; TERRAIN_ELECTRIC
	db GRASS        ; TERRAIN_GRASSY
	db FAIRY        ; TERRAIN_MISTY
	db PSYCHIC_TYPE ; TERRAIN_PSYCHIC
	assert_table_length NUM_TERRAINS

_BattleCommand_Terrain:
; The user's Terrain move: the terrain of the move's type starts. Fails if it is up already.
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	and TYPE_MASK
	ld hl, TerrainTypes
	ld b, 0
.find
	inc b
	cp [hl]
	jr z, .found
	inc hl
	ld c, a
	ld a, b
	cp NUM_TERRAINS
	ld a, c
	jr c, .find
	jp SupportFail
.found
	ld a, [wBattleTerrain]
	cp b
	jp z, SupportFail
	push bc
	farcall AnimateCurrentMove
	pop bc
	ld a, b
	; fallthrough

StartTerrain::
; a = TERRAIN_*: it starts (replacing another), with its text.
	ld [wBattleTerrain], a
	ld a, TERRAIN_TURNS
	ld [wTerrainCount], a
	ld hl, TerrainStartTexts
	; fallthrough

TerrainText:
; Print the text of the terrain that is up, from the table of NUM_TERRAINS pointers at hl.
	ld a, [wBattleTerrain]
	dec a
	add a
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jmp StdBattleTextbox

TerrainStartTexts:
	dw ElectricTerrainText
	dw GrassyTerrainText
	dw MistyTerrainText
	dw PsychicTerrainText

SurgeAbility::
; Entrance abilities, a = TERRAIN_*: carry if that terrain is up already (the Surge does
; nothing). Else it starts, after the animation of its move.
	ld hl, wBattleTerrain
	cp [hl]
	scf
	ret z
	push af
	dec a
	add a
	ld e, a
	ld d, 0
	ld hl, .Moves
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	farcall Call_PlayBattleAnim
	pop af
	call StartTerrain
	and a
	ret

.Moves:
	dw ELECTRIC_TERRAIN
	dw GRASSY_TERRAIN
	dw MISTY_TERRAIN
	dw PSYCHIC_TERRAIN

HandleTerrainCount:
; The end of the turn (HandleFieldMoves): count the terrain down; it ends with a text.
	ld hl, wTerrainCount
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ret nz
	ld hl, .EndTexts
	call TerrainText
	xor a
	ld [wBattleTerrain], a
	ret

.EndTexts:
	dw ElectricTerrainEndText
	dw GrassyTerrainEndText
	dw MistyTerrainEndText
	dw PsychicTerrainEndText

OpponentGrounded::
; Carry if hBattleTurn's opponent is on the ground (see UserGrounded). Preserves bc, de, hl.
	call .switch
	call UserGrounded
	; fallthrough
.switch
; Preserves the flags.
	push af
	ldh a, [hBattleTurn]
	xor 1
	ldh [hBattleTurn], a
	pop af
	ret

UserGrounded::
; Carry if the battler whose turn it is is on the ground: it has Ingrain's roots, or it isn't
; a Flying type, has no Levitate and holds no Air Balloon. Preserves bc, de and hl.
	push hl
	push de
	push bc
	ld a, BATTLE_VARS_SUBSTATUS2
	call GetBattleVar
	bit SUBSTATUS_INGRAIN, a
	jr nz, .yes
	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .got_types
	ld hl, wEnemyMonType1
.got_types
	ld a, [hli]
	cp FLYING
	jr z, .no
	ld a, [hl]
	cp FLYING
	jr z, .no
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp ABILITY_LEVITATE
	jr z, .no
	farcall GetUserItem
	ld a, b
	cp HELD_AIR_BALLOON
	jr z, .no
.yes
	scf
	jr .done
.no
	and a
.done
	jmp PopBCDEHL

TerrainBlocksStatusOpp::
; Carry if the terrain keeps hBattleTurn's opponent from getting the status in b (1 << PSN
; etc., SLP_MASK for sleep, 0 for confusion): Misty Terrain every one, Electric Terrain
; sleep; on the ground only. Preserves bc, de and hl.
	call TerrainBlocksStatus
	ret nc
	jr OpponentGrounded

TerrainBlocksStatusUser::
; The same for the battler whose turn it is.
	call TerrainBlocksStatus
	ret nc
	jr UserGrounded

TerrainBlocksStatus:
; Carry if the terrain that is up stops status b on the ground.
	ld a, [wBattleTerrain]
	cp TERRAIN_MISTY
	jr z, .yes
	cp TERRAIN_ELECTRIC
	jr nz, .no
	ld a, b
	and SLP_MASK
	jr z, .no
.yes
	scf
	ret
.no
	and a
	ret

AITerrainBlocksStatus::
; The AI: carry if the terrain keeps the player's battler from getting status b.
; Preserves bc and hl.
	call TerrainBlocksStatus
	ret nc
	ldh a, [hBattleTurn]
	ld e, a
	xor a
	ldh [hBattleTurn], a
	call UserGrounded
	ld a, e
	ldh [hBattleTurn], a
	ret

AIMoveTerrain:
; a = the terrain of the type of the move in wEnemyMoveStruct (0: none).
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld hl, TerrainTypes
	ld b, NUM_TERRAINS
	ld c, 0
.loop
	inc c
	cp [hl]
	jr z, .found
	inc hl
	dec b
	jr nz, .loop
	xor a
	ret
.found
	ld a, c
	ret

AITerrainRedundant::
; AI_Redundant: nz if the enemy's Terrain move would fail (its terrain is up).
	call AIMoveTerrain
	ld hl, wBattleTerrain
	cp [hl]
	jr z, .redundant
	xor a
	ret
.redundant
	or 1
	ret

AITerrainHelps::
; AI_Smart_Terrain: carry if the enemy's Terrain move helps its user: it has the type the
; terrain boosts (Electric, Grassy, Psychic), or the player's battler is a Dragon type (Misty).
	call AIMoveTerrain
	cp TERRAIN_MISTY
	jr z, .misty
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld hl, wEnemyMonType1
	jr .check
.misty
	ld a, DRAGON
	ld hl, wBattleMonType1
.check
	cp [hl]
	jr z, .yes
	inc hl
	cp [hl]
	jr z, .yes
	and a
	ret
.yes
	scf
	ret

FailStatusMoveTerrain::
; A status move was stopped by the terrain: "<TARGET> is protected by the terrain!"
	farcall AnimateFailedMove
	ld hl, TerrainProtectsText
	jmp StdBattleTextbox

TerrainBlocksPriority:
; QuickGuardBlocks: nz if Psychic Terrain is up and the target is on the ground.
	ld a, [wBattleTerrain]
	cp TERRAIN_PSYCHIC
	jr nz, .no
	call OpponentGrounded
	jr nc, .no
	or 1
	ret
.no
	xor a
	ret

GrassyTerrainHeals::
; The end of the turn: carry if Grassy Terrain heals the battler whose turn it is.
	ld a, [wBattleTerrain]
	cp TERRAIN_GRASSY
	jp z, UserGrounded
	and a
	ret

DoTerrainModifiers::
; BattleCommand_Stab, after the weather's: the terrain's changes to wCurDamage for a move of
; type wCurType. x1.3 for a move of the terrain's type from a user on the ground (Electric,
; Grassy, Psychic); x0.5 against a target on the ground for Dragon moves on Misty Terrain and
; for Earthquake, Magnitude and Bulldoze on Grassy Terrain.
	ld a, [wBattleTerrain]
	and a
	ret z
	ld c, a
	cp TERRAIN_MISTY
	jr z, .misty
	ld b, 0
	ld hl, TerrainTypes - 1
	add hl, bc
	ld a, [wCurType]
	cp [hl]
	jr nz, .not_boosted
	call UserGrounded
	ret nc
	ld a, 13
	jr .apply

.not_boosted
	ld a, c
	cp TERRAIN_GRASSY
	ret nz
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_EARTHQUAKE
	jr z, .halve
	cp EFFECT_MAGNITUDE
	jr z, .halve
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	ld bc, BULLDOZE
	farcall CompareMove
	ret nz
	jr .halve

.misty
	ld a, [wCurType]
	cp DRAGON
	ret nz
.halve
	call OpponentGrounded
	ret nc
	ld a, 5
.apply
; wCurDamage * a / 10, at least 1
	ldh [hMultiplier], a
	xor a
	ldh [hMultiplicand + 0], a
	ld hl, wCurDamage
	ld a, [hli]
	ldh [hMultiplicand + 1], a
	ld a, [hl]
	ldh [hMultiplicand + 2], a
	call Multiply
	ld a, 10
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 1]
	and a
	ld bc, -1
	jr nz, .update
	ldh a, [hQuotient + 2]
	ld b, a
	ldh a, [hQuotient + 3]
	ld c, a
	or b
	jr nz, .update
	ld bc, 1
.update
	ld a, b
	ld [wCurDamage], a
	ld a, c
	ld [wCurDamage + 1], a
	ret

_BattleCommand_NaturePower:
; Nature Power takes the type of the terrain that is up (TerrainTypes) and keeps its
; category. Runs before damagestats, like Weather Ball's change.
	ld a, [wBattleTerrain]
	and a
	ret z
	ld c, a
	ld b, 0
	ld hl, TerrainTypes - 1
	add hl, bc
	ld b, [hl]
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVarAddr
	ld a, [hl]
	and ~TYPE_MASK
	or b
	ld [hl], a
	ret

FieldImages::
; The move menu: the weather's picture (sprites 0-3, tiles 0-3) and the terrain's (sprites
; 16-19, tiles 4-7; sprite 4 is the double battles' target arrow, 8-15 the move icons) in
; the box above the move info (MoveMenuWeatherBox): side by side, or the only one in the middle.
	ld a, [wBattleWeather]
	cp WEATHER_SNOW + 1
	jr c, .got_weather
	xor a
.got_weather
	ld d, a
	ld a, [wBattleTerrain]
	ld e, a
	or d
	ret z

	ld a, d
	and a
	jr z, .hide_weather
	ld c, $18
	ld a, e
	and a
	jr z, .got_weather_x
	ld c, $10
.got_weather_x
	push de
	ld a, d
	ld de, WeatherImages
	call .Index
	pop hl
	push hl
	ld a, h
	ld hl, .WeatherPals - 1
	call .Lookup
	ld hl, wShadowOAMSprite00
	ld b, 0
	call .Draw
	pop de
	jr .terrain

.hide_weather
	ld hl, wShadowOAMSprite00
	call .Hide
.terrain
	ld a, e
	and a
	jr nz, .show_terrain
	ld hl, wShadowOAMSprite16
	call .Hide
	jr .done

.show_terrain
	ld c, $18
	ld a, d
	and a
	jr z, .got_terrain_x
	ld c, $20
.got_terrain_x
	push de
	ld a, e
	ld de, TerrainImages
	call .Index
	pop hl
	ld a, l
	ld hl, .TerrainPals - 1
	call .Lookup
	ld hl, wShadowOAMSprite16
	ld b, 4
	call .Draw
.done
	farjp MoveMenuWeatherIconX ; (doubles: the box can be further right)

.Index:
; de = picture a (from 1) of the set at de. Preserves bc.
	dec a
	ret z
	ld hl, 4 tiles
	add hl, de
	ld d, h
	ld e, l
	jr .Index

.Lookup:
; a = [hl + a]
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ret

.Hide:
; Hide the 4 sprites at hl. Preserves de.
	ld bc, SPRITEOAMSTRUCT_LENGTH
	ld a, 4
.hide
	ld [hl], 0
	add hl, bc
	dec a
	jr nz, .hide
	ret

.Draw:
; The picture at de: its 4 tiles to tile b (0 or 4) of vTiles0, shown by the 4 sprites at hl
; with palette a, its left edge at OAM x c.
	push af
	push hl
	push bc
	ld hl, vTiles0
	ld a, b
	and a
	jr z, .got_tiles
	ld hl, vTiles0 tile 4
.got_tiles
	lb bc, BANK(WeatherImages), 4
	call Request2bpp
	pop bc
	pop hl
	pop af
	ld d, a
	ld e, $58
	call .Row
	ld e, $60
.Row:
	call .Sprite
	ld a, c
	add TILE_WIDTH
	ld c, a
	call .Sprite
	ld a, c
	sub TILE_WIDTH
	ld c, a
	ret

.Sprite:
	ld a, e
	ld [hli], a ; y
	ld a, c
	ld [hli], a ; x
	ld a, b
	ld [hli], a ; tile
	inc b
	ld a, d
	ld [hli], a ; palette
	ret

.WeatherPals:
	db PAL_BATTLE_OB_BLUE   ; WEATHER_RAIN
	db PAL_BATTLE_OB_YELLOW ; WEATHER_SUN
	db PAL_BATTLE_OB_BROWN  ; WEATHER_SANDSTORM
	db PAL_BATTLE_OB_BLUE   ; WEATHER_SNOW

.TerrainPals:
	db PAL_BATTLE_OB_YELLOW ; TERRAIN_ELECTRIC
	db PAL_BATTLE_OB_GREEN  ; TERRAIN_GRASSY
	db PAL_BATTLE_OB_RED    ; TERRAIN_MISTY
	db PAL_BATTLE_OB_BLUE   ; TERRAIN_PSYCHIC
