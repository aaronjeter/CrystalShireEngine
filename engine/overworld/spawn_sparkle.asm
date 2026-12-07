; A shiny overworld spawn shows a sparkle, with a chime, the first time it is
; visible on screen after it appears.

; how far from the player a spawn can be for its sparkle: the screen around
; the player, one row less at the top for the sparkle above it
DEF SPARKLE_SCREEN_LEFT  EQU 4 ; columns left of the player
DEF SPARKLE_SCREEN_RIGHT EQU 5 ; columns right of the player
DEF SPARKLE_SCREEN_ABOVE EQU 3 ; rows above the player
DEF SPARKLE_SCREEN_BELOW EQU 4 ; rows below the player

WildSpawnEmoteRequest:
; With no spawn emote shown: show the sparkle of a shiny spawn on screen, or
; the emote a spawn asked for (wSpawnEmoteRequest, wSpawnEmoteKind) over it.
	call WildSpawnSparkle
	ret c
	ld hl, wSpawnEmoteRequest
	ld a, [hl]
	and a
	ret z
	ld [hl], 0
	ld e, a
	push de
	call GetMapObject
	pop de
	ld hl, MAPOBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	and a
	ret z
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	ret z
	ld d, a
	push de
	call GetObjectStruct
	pop de
	ldh a, [hMapObjectIndex]
	push af
	ld a, e
	ld [wSpawnEmoteObject], a
	ld a, d ; the emote tracks this object struct
	ldh [hMapObjectIndex], a
	push bc
	ld a, [wSpawnEmoteKind]
	ld c, a
	farcall LoadEmote
	pop bc
	farcall SpawnEmoteObject
	pop af
	ldh [hMapObjectIndex], a
	ld a, WILD_SPAWN_EMOTE_FRAMES
	ld [wSpawnEmoteTimer], a
	ret

WildSpawnSparkle:
; Show the sparkle (SparkleEmoteGFX in PAL_OW_EMOTE_YELLOW, with SFX_SHINE)
; over the first shiny spawn that is visible on screen and hasn't sparkled
; since it appeared (OW_SPARKLED_F in its MAPOBJECT_SPAWN_MODS). Carry if one
; is shown.
	ld e, FIRST_SPAWN_OBJECT
.loop
	push de
	ld a, e
	call .Check
	pop de
	jr c, .show
	inc e
	ld a, e
	cp LAST_SPAWN_OBJECT + 1
	jr c, .loop
	and a
	ret

.show
; e = map object, d = object struct index, bc = object struct
	ld d, a
	ldh a, [hMapObjectIndex]
	push af
	ld a, e
	ld [wSpawnEmoteObject], a
	ld a, d ; the sparkle tracks this object struct
	ldh [hMapObjectIndex], a
	push bc
	ld de, SparkleEmoteGFX
	lb bc, BANK(SparkleEmoteGFX), 4
	ld hl, vTiles0 tile $f8
	call Get2bpp
	pop bc
	push bc
	ld de, SpawnEmote.EmoteObject
	farcall CopyTempObjectData
	ld a, PAL_OW_EMOTE_YELLOW
	ld [wTempObjectCopyPalette], a
	farcall InitTempObject
	pop bc
	pop af
	ldh [hMapObjectIndex], a
	ld a, WILD_SPAWN_EMOTE_FRAMES
	ld [wSpawnEmoteTimer], a
	ld de, SFX_SHINE
	call PlaySFX
	scf
	ret

.Check:
; Carry if map object a is a shiny spawn to sparkle now: then bc = its object
; struct, a = the struct's index, and OW_SPARKLED_F is set.
	call GetMapObject
	ld hl, MAPOBJECT_TYPE
	add hl, bc
	ld a, [hl]
	cp OBJECTTYPE_WILDSPAWN
	jr nz, .no
	ld hl, MAPOBJECT_SPAWN_MODS
	add hl, bc
	bit OW_SPARKLED_F, [hl]
	jr nz, .no
; the sprite slot's species has bit 15 set for a shiny
	ld hl, MAPOBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	sub SPRITE_MON_1
	jr c, .no
	cp NUM_MON_SPRITE_SLOTS
	jr nc, .no
	add a
	add LOW(wMonSpriteSpecies + 1)
	ld l, a
	adc HIGH(wMonSpriteSpecies + 1)
	sub l
	ld h, a
	bit 7, [hl]
	jr z, .no
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .no
	push bc
	push af
	call GetObjectStruct
; visible, and on screen with room above it for the sparkle
	ld hl, OBJECT_FLAGS1
	add hl, bc
	bit INVISIBLE_F, [hl]
	jr nz, .pop_no
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [wPlayerMapX]
	sub [hl]
	add SPARKLE_SCREEN_RIGHT
	cp SPARKLE_SCREEN_RIGHT + SPARKLE_SCREEN_LEFT + 1
	jr nc, .pop_no
	ld hl, OBJECT_MAP_Y
	add hl, bc
	ld a, [wPlayerMapY]
	sub [hl]
	add SPARKLE_SCREEN_BELOW
	cp SPARKLE_SCREEN_BELOW + SPARKLE_SCREEN_ABOVE + 1
	jr nc, .pop_no
	pop af
	pop hl ; the map object
	push bc
	ld bc, MAPOBJECT_SPAWN_MODS
	add hl, bc
	set OW_SPARKLED_F, [hl]
	pop bc
	scf
	ret

.pop_no
	pop af
	pop bc
.no
	and a
	ret

SparkleEmoteGFX: INCBIN "gfx/emotes/sparkle.2bpp"
