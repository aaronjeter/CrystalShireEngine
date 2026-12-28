; Terrains (terrains.md): Electric, Grassy, Misty and Psychic Terrain, set by the four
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
; a = TERRAIN_*: it starts (replacing another): the field's colors fade to its own, then its
; text.
	ld [wBattleTerrain], a
	ld a, TERRAIN_TURNS
	ld [wTerrainCount], a
	call FadeFieldTint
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

SetFieldTintForLayout::
; LoadSGBLayout, a = SCGB_*: the terrain's tint goes on with the battle screen's palettes and
; off with any other screen's, from the palette update that shows the layout. Preserves all
; registers.
	push af
	push bc
	push de
	push hl
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBattleTerrain) ; (battle animations run with another WRAM bank)
	ldh [rSVBK], a
	ld a, b
	cp SCGB_BATTLE_COLORS + 1
	jr nc, .off
	ld a, [wBattleMode]
	and a
	jr z, .off
	call SetFieldTint
	jr .done
.off
	farcall FieldGradientOff
	ld de, 0
	call WriteFieldTint
.done
	pop af
	ldh [rSVBK], a
	pop hl
	pop de
	pop bc
	pop af
	ret
	assert SCGB_BATTLE_GRAYSCALE == 0 && SCGB_BATTLE_COLORS == 1
	assert BANK(wBattleTerrain) == BANK(wBattleMode)

SetFieldTint:
; The tint and the gradient of the field's look (FieldScene), shown from the next palette
; update. With the gradient turned off in the Options (NO_FIELD_GRADIENT): SetFlatFieldTint.
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	jr nz, SetFlatFieldTint
	call FieldScene
	farjp ShowFieldGradient

FadeFieldTint::
; The field's colors fade to those of its look now (FieldScene); nothing if they are up
; already. Called wherever the look can have changed: a terrain or a weather started or ended.
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	jr nz, SetFlatFieldTint
	call FieldScene
	farjp FadeFieldGradient

FadeFieldTintNoTerrain:
; The same as the terrain that is up ends.
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	jr nz, .flat
	call FieldSceneNoTerrain
	farjp FadeFieldGradient
.flat
	ld de, 0
	jr SetFlatFieldTint.got_tint

SetFlatFieldTint:
; No gradient: wFieldTint = the one color of the terrain that is up (none: 0, white), shown
; from the next palette update if it changed.
	farcall FieldGradientOff
	ld de, 0
	ld a, [wBattleTerrain]
	and a
	jr z, .got_tint
	dec a
	add a
	ld e, a
	ld hl, TerrainTints
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
.got_tint
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldTint)
	ldh [rSVBK], a
	ld hl, wFieldTint
	ld a, [hli]
	cp e
	jr nz, .changed
	ld a, [hl]
	cp d
.changed
	pop bc
	ld a, b
	ldh [rSVBK], a
	ret z
	call WriteFieldTint
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

TerrainTints:
; entries correspond to TERRAIN_* constants
	RGB 31, 31, 23 ; TERRAIN_ELECTRIC
	RGB 26, 31, 25 ; TERRAIN_GRASSY
	RGB 31, 27, 30 ; TERRAIN_MISTY
	RGB 28, 26, 31 ; TERRAIN_PSYCHIC

FieldScene:
; a = the FieldGradients index of the field's look (FIELD_SCENE_*) in the battle screen's
; layout: the terrain's look if one is up, else the weather's, else the place's (water, forest,
; cave, building), else the time of day's.
	call .Scene
	jr FieldSceneLayout

.Scene:
	ld a, [wBattleTerrain]
	and a
	jr z, FieldSceneNoTerrain.Scene
	assert TERRAIN_GRASSY - TERRAIN_ELECTRIC == FIELD_SCENE_GRASSY - FIELD_SCENE_ELECTRIC
	assert TERRAIN_PSYCHIC - TERRAIN_ELECTRIC == FIELD_SCENE_PSYCHIC - FIELD_SCENE_ELECTRIC
	add FIELD_SCENE_ELECTRIC - TERRAIN_ELECTRIC
	ret

FieldSceneNoTerrain:
; The same without the terrain.
	call .Scene
	; fallthrough
FieldSceneLayout:
; a = FIELD_SCENE_* -> its FieldGradients index in the battle screen's layout.
	ld l, a
	ld a, [wDoubleBattle]
	and a
	ld a, l
	assert FIELD_LAYOUT_SINGLES == 0
	ret z
	ld a, [wDoubleBattle]
	cp BATTLE_TRIPLES
	ld a, l
	jr nz, .doubles
	ld a, [wRaidFlags]
	and a
	ld a, l
	jr nz, .raid
	add FIELD_LAYOUT_TRIPLES * NUM_FIELD_TABLES
	ret
.raid
	add FIELD_LAYOUT_RAID * NUM_FIELD_TABLES
	ret
.doubles
	add FIELD_LAYOUT_DOUBLES * NUM_FIELD_TABLES
	ret

FieldSceneNoTerrain.Scene:
	ld a, [wBattleWeather]
	and a
	jr z, .place
	cp WEATHER_SNOW + 1
	jr nc, .place
	assert WEATHER_SUN - WEATHER_RAIN == FIELD_SCENE_SUN - FIELD_SCENE_RAIN
	assert WEATHER_SNOW - WEATHER_RAIN == FIELD_SCENE_SNOW - FIELD_SCENE_RAIN
	add FIELD_SCENE_RAIN - WEATHER_RAIN
	ret

.place
	ld a, [wBattleType]
	cp BATTLETYPE_FISH
	jr z, .water
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr z, .water
	cp PLAYER_SURF_PIKA
	jr z, .water
	ld a, [wMapTileset]
	ld hl, .Tilesets
.tileset
	bit 7, [hl]
	jr nz, .environment
	cp [hl]
	inc hl
	jr z, .got_tileset
	inc hl
	jr .tileset

.got_tileset
	ld a, [hl]
	ret

.environment
	ld a, [wEnvironment]
	cp CAVE
	jr z, .cave
	cp TOWN
	jr z, .time
	cp ROUTE
	jr z, .time
	ld a, FIELD_SCENE_BUILDING
	ret

.cave
	ld a, FIELD_SCENE_CAVE
	ret

.water
	ld a, FIELD_SCENE_WATER
	ret

.time
	ld a, [wTimeOfDay]
	and %11
	assert MORN_F == FIELD_SCENE_MORN && DAY_F == FIELD_SCENE_DAY
	assert NITE_F == FIELD_SCENE_NITE && EVE_F == FIELD_SCENE_EVE
	ret

.Tilesets:
; tileset, FIELD_SCENE_*: these come before the map's environment
	db TILESET_FOREST,       FIELD_SCENE_FOREST
	db TILESET_HOENN_JUNGLE, FIELD_SCENE_FOREST
	db TILESET_CAVE,         FIELD_SCENE_CAVE
	db TILESET_DARK_CAVE,    FIELD_SCENE_CAVE
	db TILESET_ICE_PATH,     FIELD_SCENE_CAVE
	db -1

WriteFieldTint:
; wFieldTint = de, shown from the next palette update.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldTint)
	ldh [rSVBK], a
	ld hl, wFieldTint + 1
	ld [hl], 0 ; (off while it changes)
	dec hl
	ld a, e
	ld [hli], a
	ld [hl], d
	pop af
	ldh [rSVBK], a
	ret

EndFieldTint::
; The battle is over: the field's colors fade to white, then no tint, and no gradient from the
; next frame on (it stops at the top of
; that frame, before its first band, so no frame shows a part of it).
	ld a, FIELD_GRADIENT_WHITE
	farcall FadeFieldGradient
	call ClearFieldTint
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	call DelayFrame
	farjp FieldGradientOff

ClearFieldTint::
; No tint: the BG palettes' tinted color 0 is white again.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldTint)
	ldh [rSVBK], a
	ld hl, wFieldTint
	ld a, [hli]
	ld e, a
	ld d, [hl]
	xor a
	ld [hld], a
	ld [hl], a
	ld a, d
	and a
	jr z, .done
	ld hl, wBGPals2
	ld b, 8
.loop
	ld a, [hli]
	cp e
	jr nz, .next
	ld a, [hl]
	cp d
	jr nz, .next
	ld a, HIGH(PALRGB_WHITE)
	ld [hld], a
	ld a, LOW(PALRGB_WHITE)
	ld [hli], a
.next
	push de
	ld de, 1 palettes - 1
	add hl, de
	pop de
	dec b
	jr nz, .loop
	ld a, TRUE
	ldh [hCGBPalUpdate], a
.done
	pop af
	ldh [rSVBK], a
	ret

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
	jr z, .ended
	; it goes on: a short animation from the player's side (not with battle animations off)
	farcall CheckBattleScene
	ret c
	ld a, [wBattleTerrain]
	dec a
	add a
	ld e, a
	ld d, 0
	ld hl, .Anims
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ldh a, [hBattleTurn]
	push af
	xor a
	ldh [hBattleTurn], a
	ld [wNumHits], a
	farcall Call_PlayBattleAnim
	pop af
	ldh [hBattleTurn], a
	ret

.ended
	; the field's colors fade to those of its look without the terrain, then the text
	call FadeFieldTintNoTerrain
	ld hl, .EndTexts
	call TerrainText
	xor a
	ld [wBattleTerrain], a
	ret

.Anims:
	dw ANIM_IN_ELECTRIC_TERRAIN
	dw ANIM_IN_GRASSY_TERRAIN
	dw ANIM_IN_MISTY_TERRAIN
	dw ANIM_IN_PSYCHIC_TERRAIN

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
	ld a, ABILITY_LEVITATE
	call UserHasAbility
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

AITerrainBlocksPriority::
; AI_Basic: nz if the enemy's move (wEnemyMoveStruct) is a damaging move with priority (with
; Gale Wings) that Psychic Terrain keeps from the player's battler.
	ld a, [wBattleTerrain]
	cp TERRAIN_PSYCHIC
	jr nz, .no
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	ret z
	ldh a, [hBattleTurn]
	push af
	ld a, 1
	ldh [hBattleTurn], a
	call OpponentGrounded
	jr nc, .restore_no
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	ld c, a
	farcall GetMovePriority
	ld b, a
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVarAddr
	ld a, c
	farcall ApplyPrankster
	pop af
	ldh [hBattleTurn], a
	ld a, b
	cp BASE_PRIORITY + 1
	jr c, .no
	or 1
	ret
.restore_no
	pop af
	ldh [hBattleTurn], a
.no
	xor a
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
; MoveInfoBox calls it right after HideTypeIcons, which hides sprites 8-39 (all the type icon
; slots) on every move change: the terrain's sprites are put back first, before any wait for a
; VBlank, so they don't flash; each picture's sprites go up before its tiles (Request2bpp
; waits for VBlanks; while scrolling the tiles are the same ones).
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

	; the pictures' x (doubles: the box can be further right; raids: it can be narrower)
	push de
	farcall MoveMenuWeatherX
	pop de
	push af

	; the terrain
	ld a, e
	and a
	jr nz, .show_terrain
	ld hl, wShadowOAMSprite16
	call .Hide
	jr .weather

.show_terrain
	ld c, $18
	ld a, d
	and a
	jr z, .got_terrain_x
	ld c, $20
.got_terrain_x
	pop af
	push af
	add c
	ld c, a
	push de
	ld a, e
	ld de, TerrainImages
	call .Index
	pop hl
	push hl
	ld a, l
	ld hl, .TerrainPals - 1
	call .Lookup
	ld hl, wShadowOAMSprite16
	ld b, 4
	call .Draw
	pop de

.weather
	ld a, d
	and a
	jr nz, .show_weather
	ld hl, wShadowOAMSprite00
	call .Hide
	jr .done

.show_weather
	ld c, $18
	ld a, e
	and a
	jr z, .got_weather_x
	ld c, $10
.got_weather_x
	pop af
	push af
	add c
	ld c, a
	ld a, d
	push af
	ld de, WeatherImages
	call .Index
	pop af
	ld hl, .WeatherPals - 1
	call .Lookup
	ld hl, wShadowOAMSprite00
	ld b, 0
	call .Draw
.done
	pop af
	ret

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
; The picture at de: shown by the 4 sprites at hl with palette a, its left edge at OAM x c;
; then its 4 tiles to tile b (0 or 4) of vTiles0.
	push de
	push bc
	ld d, a
	farcall MoveMenuWeatherY
	ld e, a
	call .Row
	ld a, e
	add TILE_WIDTH
	ld e, a
	call .Row
	pop bc
	pop de
	ld hl, vTiles0
	ld a, b
	and a
	jr z, .got_tiles
	ld hl, vTiles0 tile 4
.got_tiles
	lb bc, BANK(WeatherImages), 4
	jmp Request2bpp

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
