; The stats screen's Pokemon on the gradient (engine/gfx/menu_gradient.asm): white inside the
; pic's outline stays white.
; A pic's white is color 0, inside and outside, and the gradient takes color 0's place. So
; once the pic is loaded, StatsPicWhite finds the white that the pic's edge can reach (the
; outside) and sorts the 49 tiles:
; - no white inside the outline: nothing to do;
; - white only inside: the tile takes PAL_STATS_PIC_WHITE, the pic's palette with white kept;
; - both: a sprite behind the tile, white over everything but the outside pixels. It shows
;   only where the tile has color 0.
; The sprites' tiles go to VRAM bank 1 after the type icons'; their places and the tiles of
; the white palette are kept for the page changes.
; The pic's animation changes tiles: StatsPicWhite_Frame works the changed ones out again,
; from the outside pixels of the tiles around them, before the new tiles are shown.

DEF PAL_STATS_PIC       EQU 1
DEF PAL_STATS_PIC_WHITE EQU 5 ; (the blue page square shares the green one's palette)
DEF STATS_PIC_WHITE_READY_F EQU 0 ; wStatsPicWhiteState: StatsPicWhite has run for the pic that is up
DEF STATS_PIC_WHITE_SPRITES_F EQU 2 ; the sprites are in wShadowOAM
DEF STATS_PIC_WHITE_HIDDEN_F EQU 3 ; the moves sub-page has the pic's place
DEF STATS_PIC_WHITE_ATTRS_F EQU 1 ; wAttrmap's pic box has changed since it was sent
DEF PIC_WHITE_OB_PAL EQU 7 ; (color 3: white in every type icon palette too)
DEF PIC_WHITE_FIRST_TILE EQU NUM_TYPE_ICONS * TYPE_ICON_WIDTH
DEF PIC_WHITE_MAX_SPRITES EQU 32
DEF PIC_WHITE_SIDE EQU 7 ; tiles

; The lines below the pic on which sending a new one may start (the interrupt that changes the
; moves page's sprites is over), and the last one for it.
DEF PIC_WHITE_SEND_LINE  EQU 67
DEF PIC_WHITE_SEND_LINES EQU 5
DEF PIC_WHITE_SEND_LAST  EQU SCREEN_HEIGHT_PX - 2
; The moves page has more sprites than there are: the pic's white has wShadowOAM, the move
; icons wMenuGradientOAM, from the line of this band on, between the two.
DEF PIC_WHITE_SPLIT_BAND EQU 33
	assert PIC_WHITE_SPLIT_BAND > STATS_GRADIENT_TOP_BANDS
	assert PIC_WHITE_SPLIT_BAND * MENU_GRADIENT_LINES < PIC_WHITE_SEND_LINE
DEF PIC_WHITE_BLANK EQU ' ' ; the pic's box before the pic is placed

; the work area in wDecompressScratch: a row of 16 bytes per pic line, with a row above and
; below. In a row, a pair of bytes per pic tile column (the white pixels, then those of them
; found outside so far) and a last pair that stands for the pic's side. The rows above and
; below and that pair are all outside.
DEF wPicWhiteMap EQUS "wDecompressScratch"
DEF PIC_WHITE_ROW EQU 16
DEF PIC_WHITE_LINES EQU PIC_WHITE_SIDE * TILE_WIDTH
DEF wPicWhiteChanged  EQUS "(wPicWhiteMap + 0)" ; (the first row's "white" bytes are free)
DEF wPicWhiteTilesPtr EQUS "(wPicWhiteMap + 4)" ; low byte; the high byte is two on
DEF wPicWhiteResult EQUS "(wDecompressScratch + $400)" ; as kept: 7 bytes, the count, the sprites
DEF wPicWhiteTiles  EQUS "(wDecompressScratch + $480)"
DEF wPicWhiteChangedTiles EQUS "(wDecompressScratch + $700)" ; by tile row, a bit per column: not the still pic's tile
; the pic's rows of wTilemap and of wAttrmap, as wide as the BG map (in the map's place, done with by then)
DEF wPicWhiteBoxTiles EQUS "(wDecompressScratch + 0)"
DEF wPicWhiteBoxAttrs EQUS "(wDecompressScratch + PIC_WHITE_SIDE * BG_MAP_WIDTH)"
; The white of the still pic's tiles and the animation's, 8 bytes each, at the end of the bank,
; while the pic is up (the screen's other work there is all below).
DEF PIC_WHITE_BASE_TILES EQU PIC_WHITE_SIDE * PIC_WHITE_SIDE
DEF PIC_WHITE_FRAME_TILES EQU $ff - PIC_WHITE_BASE_TILES - 1
DEF wPicWhiteFrameTiles EQUS "(wDecompressScratch + $1000 - PIC_WHITE_FRAME_TILES * TILE_WIDTH)"
DEF wPicWhiteCache EQUS "(wPicWhiteFrameTiles - PIC_WHITE_BASE_TILES * TILE_WIDTH)"
DEF wPicWhiteClasses EQUS "(wDecompressScratch + $708)" ; as wPicWhiteBaseTwin and wPicWhiteBaseSprite

	assert LOW(wDecompressScratch) == 0
	assert PIC_WHITE_FIRST_TILE + PIC_WHITE_MAX_SPRITES <= $80
	assert BANK(wStatsPicWhiteState) == BANK(wPicWhiteTwin)
	assert BANK(wPicWhiteSprites) == BANK(wPicWhiteBase)
	assert BANK(wStatsPicWhiteState) == BANK(wMenuGradientOAM) && LOW(wMenuGradientOAM) == 0

StatsPicWhite::
; The pic of wCurPartySpecies has been loaded (its padded tiles are in sPaddedEnemyFrontPic).
; Nothing with Field Colors off in the Options.
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	ret nz
	; the stats screen shows a pic mirrored, Unown's as it is
	ld a, [wCurPartySpecies]
	call GetPokemonIndexFromID
	ld b, TRUE
	ld a, l
	cp LOW(UNOWN)
	jr nz, .got_side
	ld a, h
	cp HIGH(UNOWN)
	jr nz, .got_side
	ld b, FALSE
.got_side
	ldh a, [rSVBK]
	push af
	ld a, BANK(sPaddedEnemyFrontPic)
	call OpenSRAM
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	push bc
	call .CacheFrameTiles
	pop bc
	push bc
	call .Sort
	pop bc
	call .SaveBase
	call .Keep
	call .SendTiles
	xor a
	ldh [hJoypadSum], a ; (StatsPicWhite_GetJoypad: nothing pressed so far)
	ld a, BANK(wStatsPicWhiteState)
	ldh [rSVBK], a
	ld a, 1 << STATS_PIC_WHITE_READY_F
	ld [wStatsPicWhiteState], a
	pop af
	ldh [rSVBK], a
	call StatsPicWhite_Apply
	jmp StatsPicWhite_SendAttrs

.Sort:
; wPicWhiteResult and the sprites' tiles for the pic in SRAM (open; closed after); b as for .Build
	call .Build
	call CloseSRAM
	call .Flood
	; every tile is sorted by its own white
	ld hl, wPicWhiteChangedTiles
	ld c, PIC_WHITE_SIDE
	ld a, $ff
.all_changed
	ld [hli], a
	dec c
	jr nz, .all_changed
	jmp .Emit

.SaveBase:
; What StatsPicWhite_Frame needs of the still pic; b = TRUE: a mirrored one.
	push bc
	ld hl, wPicWhiteMap + PIC_WHITE_ROW + 1
	ld de, wPicWhiteBase
	ld b, PIC_WHITE_LINES
.save_line
	ld c, PIC_WHITE_SIDE
.save_byte
	call .CopyOut
	inc hl
	dec c
	jr nz, .save_byte
	inc hl
	inc hl
	dec b
	jr nz, .save_line
	ld hl, wPicWhiteClasses
	ld c, PIC_WHITE_SIDE * 2
.save_class
	call .CopyOut
	dec c
	jr nz, .save_class
	pop bc
	; the still pic's tiles go down the columns
	assert wPicWhiteBaseIDs == wPicWhiteBaseSprite + PIC_WHITE_SIDE
	ld a, BANK(wPicWhiteBaseIDs)
	ldh [rSVBK], a
	ld h, d
	ld l, e
	ld a, b
	and a
	lb de, 0, PIC_WHITE_SIDE
	jr z, .got_first
	lb de, (PIC_WHITE_SIDE - 1) * PIC_WHITE_SIDE, LOW(-PIC_WHITE_SIDE)
.got_first
	ld b, PIC_WHITE_SIDE
.id_row
	ld a, d
	ld c, PIC_WHITE_SIDE
.id
	ld [hli], a
	add e
	dec c
	jr nz, .id
	inc d
	dec b
	jr nz, .id_row
	; none seen yet
	assert wPicWhiteSeenIDs == wPicWhiteBaseIDs + PIC_WHITE_SIDE * PIC_WHITE_SIDE
	ld c, PIC_WHITE_SIDE * PIC_WHITE_SIDE
	ld a, PIC_WHITE_BLANK
.unseen
	ld [hli], a
	dec c
	jr nz, .unseen
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ret

.CopyOut:
; A byte from hl to de in bank 2; both move on.
	ld a, [hli]
	push af
	ld a, BANK(wPicWhiteBase)
	ldh [rSVBK], a
	pop af
	ld [de], a
	inc de
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ret

.LoadBase:
; The work area for a frame of the animation: the still pic's outside, and no white to find.
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld hl, wPicWhiteMap
	call .OutsideRow
	ld hl, wPicWhiteMap + (PIC_WHITE_LINES + 1) * PIC_WHITE_ROW
	call .OutsideRow
	ld de, wPicWhiteBase
	ld hl, wPicWhiteMap + PIC_WHITE_ROW
	ld c, PIC_WHITE_LINES
.load_line
	push bc
	push hl
	ld b, PIC_WHITE_SIDE
.load_byte
	ld a, BANK(wPicWhiteBase)
	ldh [rSVBK], a
	ld a, [de]
	inc de
	ld c, a
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	xor a
	ld [hli], a
	ld [hl], c
	inc hl
	dec b
	jr nz, .load_byte
	xor a
	ld [hli], a
	ld [hl], $ff
	pop hl
	ld bc, PIC_WHITE_ROW
	add hl, bc
	pop bc
	dec c
	jr nz, .load_line
	ld de, wPicWhiteBaseTwin
	ld hl, wPicWhiteClasses
	ld c, PIC_WHITE_SIDE * 2
.load_class
	ld a, BANK(wPicWhiteBase)
	ldh [rSVBK], a
	ld a, [de]
	inc de
	ld b, a
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld a, b
	ld [hli], a
	dec c
	jr nz, .load_class
	ret

.ChangedTiles:
; The tiles that are not the still pic's: their white, nothing of it outside yet.
	ld b, 0 ; tile row
	ld de, wPicWhiteBaseIDs
.changed_row
	lb hl, 0, 1 ; h = the row's changed tiles, l = the column's bit
	ld c, 0 ; tile column
.changed_tile
	ld a, BANK(wPicWhiteBaseIDs)
	ldh [rSVBK], a
	ld a, [de]
	push hl
	ld hl, wPicWhiteSeenIDs - wPicWhiteBaseIDs
	add hl, de
	inc de
	cp [hl]
	ld a, [hl]
	pop hl
	jr z, .unchanged
	push hl
	push de
	push bc
	call .ReadTile
	pop bc
	pop de
	pop hl
	ld a, h
	or l
	ld h, a
.unchanged
	sla l
	inc c
	ld a, c
	cp PIC_WHITE_SIDE
	jr c, .changed_tile
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	push bc
	ld a, h
	ld c, b
	ld b, 0
	ld hl, wPicWhiteChangedTiles
	add hl, bc
	ld [hl], a
	pop bc
	inc b
	ld a, b
	cp PIC_WHITE_SIDE
	jr c, .changed_row
	ret

.ReadTile:
; Tile a (the animation can also use the still pic's in other places) to tile row b, column c of the work area.
	ld e, a
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	call .FirstPair
	; its place in the cache, which has no tile $7f
	bit 7, e
	jr z, .got_index
	dec e
.got_index
	ld d, 0
	push hl
	ld h, d
	ld l, e
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, wPicWhiteCache
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld b, TILE_WIDTH
.read_line
	ld a, [de]
	inc de
	ld [hli], a
	ld [hl], 0
	ld a, l
	add PIC_WHITE_ROW - 1
	ld l, a
	jr nc, .read_next
	inc h
.read_next
	dec b
	jr nz, .read_line
	ret

.CacheFrameTiles:
; GetAnimatedFrontpic has left the animation's tiles at the start of wDecompressScratch: their
; white to wPicWhiteFrameTiles, from the last one down (the two overlap). For a pic without
; an animation this is of something else, and not used.
	ld hl, wDecompressScratch + PIC_WHITE_FRAME_TILES tiles - 1
	ld de, wDecompressScratch + $1000 - 1
	ld b, PIC_WHITE_FRAME_TILES
.cache_tile
rept TILE_WIDTH
	ld a, [hld]
	or [hl]
	dec hl
	cpl
	ld [de], a
	dec de
endr
	dec b
	jr nz, .cache_tile
	; the still pic's (SRAM is open)
	ld hl, sPaddedEnemyFrontPic
	ld de, wPicWhiteCache
	ld b, PIC_WHITE_BASE_TILES
.cache_base
rept TILE_WIDTH
	ld a, [hli]
	or [hl]
	inc hl
	cpl
	ld [de], a
	inc de
endr
	dec b
	jr nz, .cache_base
	ret

.FirstPair:
; hl = the first pair of tile row b, column c.
	ld a, b
	srl a
	ld h, a
	ld a, 0
	rra
	ld l, a ; hl = row * 8 lines * 16
	ld a, c
	add a
	add PIC_WHITE_ROW
	add l
	ld l, a
	ld a, h
	add HIGH(wPicWhiteMap)
	ld h, a
	ret

.Keep:
; The result where it lasts.
	ld hl, wPicWhiteResult
	ld de, wPicWhiteTwin
	ld b, PIC_WHITE_SIDE + 1
.keep
	ld a, [hli]
	ld c, a
	ld a, BANK(wPicWhiteTwin)
	ldh [rSVBK], a
	ld a, c
	ld [de], a
	inc de
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	dec b
	jr nz, .keep
	ld de, wPicWhiteSprites
	ld b, PIC_WHITE_MAX_SPRITES * 2
.keep_sprites
	call .CopyOut
	dec b
	jr nz, .keep_sprites
	ld a, BANK(wStatsPicWhiteCount)
	ldh [rSVBK], a
	ld a, [wPicWhiteTwin + PIC_WHITE_SIDE]
	ld [wStatsPicWhiteCount], a
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ret

.SendTiles:
; The sprites' tiles to VRAM, a line each from here on.
	ld a, [wPicWhiteResult + PIC_WHITE_SIDE]
	and a
	ret z
	ld c, a
	ld a, BANK(vTiles3)
	ldh [rVBK], a
	ld hl, wPicWhiteTiles
	ld de, vTiles3 tile PIC_WHITE_FIRST_TILE
	ld b, PIC_WHITE_SEND_LAST
	farcall _continue_HDMATransfer
	xor a
	ldh [rVBK], a
	ret

.Build:
; The work area from the pic's tiles (column by column, as they are stored); b = TRUE: the
; screen has the columns in the reverse order.
	ld hl, wPicWhiteMap
	call .OutsideRow
	ld hl, wPicWhiteMap + (PIC_WHITE_LINES + 1) * PIC_WHITE_ROW
	call .OutsideRow
	ld hl, wPicWhiteMap + PIC_WHITE_ROW + PIC_WHITE_SIDE * 2
	ld de, PIC_WHITE_ROW - 1
	ld c, PIC_WHITE_LINES
.side
	xor a
	ld [hli], a
	ld [hl], $ff
	add hl, de
	dec c
	jr nz, .side
	ld de, sPaddedEnemyFrontPic
	ld c, 0
.column
	ld a, b
	and a
	ld a, c
	jr z, .got_column
	ld a, PIC_WHITE_SIDE - 1
	sub c
.got_column
	add a
	add PIC_WHITE_ROW
	ld l, a
	ld h, HIGH(wPicWhiteMap)
	push bc
	ld b, PIC_WHITE_LINES
.line
	ld a, [de]
	inc de
	ld c, a
	ld a, [de]
	inc de
	or c
	cpl
	ld [hli], a
	xor a
	ld [hld], a
	ld a, l
	add PIC_WHITE_ROW
	ld l, a
	jr nc, .next_line
	inc h
.next_line
	dec b
	jr nz, .line
	pop bc
	inc c
	ld a, c
	cp PIC_WHITE_SIDE
	jr c, .column
	ret

.OutsideRow:
	ld c, PIC_WHITE_ROW / 2
.outside
	xor a
	ld [hli], a
	ld a, $ff
	ld [hli], a
	dec c
	jr nz, .outside
	ret

.Flood:
; The outside spreads over the white it touches, down the map and back up, until a pass
; changes nothing.
.round
	xor a
	ld [wPicWhiteChanged], a
	ld hl, wPicWhiteMap + PIC_WHITE_ROW
.down
rept PIC_WHITE_SIDE
	ld a, [hli]
	and a
	jr z, .down_next\@
	cp [hl]
	call nz, .Pair
.down_next\@
	inc hl
endr
	inc hl
	inc hl
	ld a, l
	cp LOW(wPicWhiteMap + (PIC_WHITE_LINES + 1) * PIC_WHITE_ROW)
	jr nz, .down
	ld a, h
	cp HIGH(wPicWhiteMap + (PIC_WHITE_LINES + 1) * PIC_WHITE_ROW)
	jr nz, .down
	ld a, [wPicWhiteChanged]
	and a
	ret z
	xor a
	ld [wPicWhiteChanged], a
	ld hl, wPicWhiteMap + PIC_WHITE_LINES * PIC_WHITE_ROW + (PIC_WHITE_SIDE - 1) * 2
.up
rept PIC_WHITE_SIDE
	ld a, [hli]
	and a
	jr z, .up_next\@
	cp [hl]
	call nz, .Pair
.up_next\@
	dec hl
	dec hl
	dec hl
endr
	dec hl
	dec hl
	ld a, l
	cp LOW(wPicWhiteMap + (PIC_WHITE_SIDE - 1) * 2)
	jr nz, .up
	ld a, h
	cp HIGH(wPicWhiteMap + (PIC_WHITE_SIDE - 1) * 2)
	jr nz, .up
	ld a, [wPicWhiteChanged]
	and a
	ret z
	jmp .round

.Pair:
; hl = the second byte of a pair (8 pixels) with white that is not outside yet, a = its
; white: its outside pixels grow by the white ones that touch an outside pixel in the pairs
; around it, and by those next to them in the byte. Preserves hl.
	ld c, a
	ld b, [hl]
	dec hl
	dec hl
	ld a, [hl] ; the pair on the left: its last pixel is beside our first
	rrca
	and %10000000
	ld e, a
	inc hl
	inc hl
	inc hl
	inc hl
	ld a, [hl] ; the pair on the right
	rlca
	and %00000001
	or e
	ld e, a
	dec hl
	dec hl
	push hl
	ld a, l
	sub PIC_WHITE_ROW
	ld l, a
	jr nc, .above
	dec h
.above
	ld a, [hl]
	or e
	ld e, a
	ld a, l
	add PIC_WHITE_ROW * 2
	ld l, a
	jr nc, .below
	inc h
.below
	ld a, [hl]
	or e
	pop hl
	and c
	ld e, a
	ld a, b
	cpl
	and e
	ret z ; nothing new from around it
	ld a, e
	or b
.spread
	ld e, a
	add a
	ld d, a
	ld a, e
	srl a
	or d
	and c
	or e
	cp e
	jr nz, .spread
	ld [hl], a
	ld a, TRUE
	ld [wPicWhiteChanged], a
	ret

.Emit:
; The tiles sorted: wPicWhiteResult and the sprites' tiles. A changed tile (all of them for
; the still pic) by its white; the others stay as they are in wPicWhiteClasses.
	ld hl, wPicWhiteResult
	ld bc, PIC_WHITE_SIDE + 1
	xor a
	rst ByteFill
	ld a, LOW(wPicWhiteTiles)
	ld [wPicWhiteTilesPtr], a
	ld a, HIGH(wPicWhiteTiles)
	ld [wPicWhiteTilesPtr + 2], a
	ld b, 0 ; tile row
.tile_row
	lb de, 1, 0 ; d = the column's bit
	ld c, 0 ; tile column
.tile
	push de
	push bc
	ld a, LOW(wPicWhiteChangedTiles)
	call .RowByte
	and d
	jr z, .classed
	call .Classify
	pop bc
	pop de
	push de
	push bc
.classed
	ld a, LOW(wPicWhiteClasses)
	call .RowByte
	and d
	jr nz, .twin
	ld a, LOW(wPicWhiteClasses + PIC_WHITE_SIDE)
	call .RowByte
	and d
	jr z, .next
	call .FirstPair
	call .Sprite
	jr .next
.twin
	ld a, b
	add LOW(wPicWhiteResult)
	ld l, a
	ld h, HIGH(wPicWhiteResult)
	ld a, [hl]
	or d
	ld [hl], a
.next
	pop bc
	pop de
	sla d
	inc c
	ld a, c
	cp PIC_WHITE_SIDE
	jr c, .tile
	inc b
	ld a, b
	cp PIC_WHITE_SIDE
	jr c, .tile_row
	ret

.RowByte:
; a, hl = the byte for tile row b of the list at low byte a, on wPicWhiteChangedTiles's page
	add b
	ld l, a
	ld h, HIGH(wPicWhiteChangedTiles)
	ld a, [hl]
	ret

.Classify:
; Tile row b, column c (bit d): its bits in wPicWhiteClasses by its white.
	push de
	push bc
	call .FirstPair
	lb de, 0, 0 ; d = white inside the outline, e = white outside
	ld b, TILE_WIDTH
.scan
	ld a, [hli]
	ld c, a
	ld a, [hl]
	push af
	or e
	ld e, a
	pop af
	cpl
	and c
	or d
	ld d, a
	ld a, l
	add PIC_WHITE_ROW - 1
	ld l, a
	jr nc, .scan_next
	inc h
.scan_next
	dec b
	jr nz, .scan
	ld h, d
	ld l, e
	pop bc
	pop de
	push hl
	; neither
	ld a, d
	cpl
	ld e, a
	ld a, LOW(wPicWhiteClasses)
	call .RowByte
	and e
	ld [hl], a
	ld a, LOW(wPicWhiteClasses + PIC_WHITE_SIDE)
	call .RowByte
	and e
	ld [hl], a
	pop hl
	ld a, h
	and a
	ret z
	ld a, l
	and a
	ld a, LOW(wPicWhiteClasses)
	jr z, .set_class
	ld a, LOW(wPicWhiteClasses + PIC_WHITE_SIDE)
.set_class
	call .RowByte
	or d
	ld [hl], a
	ret

.Sprite:
; A sprite for tile row b, column c, whose first pair is at hl: its place, and its tile, with
; color 3 on every pixel that isn't outside.
	ld a, [wPicWhiteResult + PIC_WHITE_SIDE]
	cp PIC_WHITE_MAX_SPRITES
	ret nc
	push hl
	ld e, a
	inc a
	ld [wPicWhiteResult + PIC_WHITE_SIDE], a
	ld a, e
	add a
	add LOW(wPicWhiteResult + PIC_WHITE_SIDE + 1)
	ld l, a
	ld h, HIGH(wPicWhiteResult + PIC_WHITE_SIDE + 1)
	ld a, b
	add a
	add a
	add a
	add 16
	ld [hli], a
	ld a, c
	add a
	add a
	add a
	add 8
	ld [hl], a
	pop hl
	inc hl
	ld a, [wPicWhiteTilesPtr]
	ld e, a
	ld a, [wPicWhiteTilesPtr + 2]
	ld d, a
	ld b, TILE_WIDTH
.sprite_line
	ld a, [hl]
	cpl
	ld [de], a
	inc de
	ld [de], a
	inc de
	ld a, l
	add PIC_WHITE_ROW
	ld l, a
	jr nc, .sprite_next
	inc h
.sprite_next
	dec b
	jr nz, .sprite_line
	ld a, e
	ld [wPicWhiteTilesPtr], a
	ld a, d
	ld [wPicWhiteTilesPtr + 2], a
	ret

StatsPicWhite_Frame::
; Before the tilemap is sent, each frame: if the pic's tiles have changed (its animation, or
; the pic has just been placed), the white inside its outline again.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStatsPicWhiteState)
	ldh [rSVBK], a
	ld a, [wStatsPicWhiteState]
	bit STATS_PIC_WHITE_READY_F, a
	jmp z, .done
	ld a, BANK(wPicWhiteSeenIDs)
	ldh [rSVBK], a
	hlcoord 0, 0
	ld de, wPicWhiteSeenIDs
	ld c, 0
	ld b, PIC_WHITE_SIDE
.seen_row
	push bc
	ld b, PIC_WHITE_SIDE
.seen_tile
	ld a, [de]
	xor [hl]
	or c
	ld c, a
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .seen_tile
	ld a, c
	pop bc
	or c
	ld c, a
	ld a, l
	add SCREEN_WIDTH - PIC_WHITE_SIDE
	ld l, a
	jr nc, .seen_next
	inc h
.seen_next
	dec b
	jr nz, .seen_row
	ld a, c
	and a
	jr z, .done
	ld a, [wPicWhiteSeenIDs]
	cp PIC_WHITE_BLANK
	jr z, .done
	ldh a, [hVBlankCounter]
	push af
	call StatsPicWhite.LoadBase
	call StatsPicWhite.ChangedTiles
	call StatsPicWhite.Flood
	call StatsPicWhite.Emit
	call StatsPicWhite.Keep
	call StatsPicWhite_ApplyAttrs
	call .PadBox
	; the pic is drawn above line PIC_WHITE_LINES: its tiles, attributes and sprites all
	; change while the lines below are, so that the next frame shows them together
.wait_below
	ldh a, [rLY]
	sub PIC_WHITE_SEND_LINE
	cp PIC_WHITE_SEND_LINES
	jr nc, .wait_below
	ld a, BANK(wStatsPicWhiteState)
	ldh [rSVBK], a
	call StatsPicWhite_Sprites.place
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	call StatsPicWhite.SendTiles
	ld hl, wPicWhiteBoxTiles
	xor a
	call .SendBox
	ld hl, wPicWhiteBoxAttrs
	ld a, 1
	call .SendBox
	xor a
	ldh [rVBK], a
	ld a, BANK(wStatsPicWhiteState)
	ldh [rSVBK], a
	ld hl, wStatsPicWhiteState
	res STATS_PIC_WHITE_ATTRS_F, [hl]
	; this takes a few frames: what was pressed meanwhile is for StatsPicWhite_GetJoypad
	ld hl, wStatsPicWhiteJoy
	ldh a, [hJoypadSum]
	or [hl]
	ld [hl], a
	; the animation's wait is shorter by the frames this took
	ld a, BANK(wPokeAnimWaitCounter)
	ldh [rSVBK], a
	pop bc
	ldh a, [hVBlankCounter]
	sub b
	ld b, a
	ld a, [wPokeAnimJumptableIndex]
	dec a ; (waiting)
	jr nz, .done
	ld a, [wPokeAnimWaitCounter]
	sub b
	jr c, .late
	jr nz, .got_wait
.late
	ld a, 1
.got_wait
	ld [wPokeAnimWaitCounter], a

.done
	pop af
	ldh [rSVBK], a
	ret

.PadBox:
; wPicWhiteBoxTiles and wPicWhiteBoxAttrs.
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	hlcoord 0, 0
	ld de, wPicWhiteBoxTiles
	call .PadRows
	hlcoord 0, 0, wAttrmap
	ld de, wPicWhiteBoxAttrs
.PadRows:
	ld b, PIC_WHITE_SIDE
.pad_row
	ld c, SCREEN_WIDTH
.pad_tile
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .pad_tile
	ld a, e
	add BG_MAP_WIDTH - SCREEN_WIDTH ; (off the screen: whatever is there)
	ld e, a
	jr nc, .pad_next
	inc d
.pad_next
	dec b
	jr nz, .pad_row
	ret

.SendBox:
; The rows at hl to the BG map in VRAM bank a.
	ldh [rVBK], a
	ldh a, [hBGMapAddress + 1]
	ld d, a
	ld e, 0
	lb bc, PIC_WHITE_SEND_LAST, PIC_WHITE_SIDE * BG_MAP_WIDTH / 16
	farjp _continue_HDMATransfer

StatsPicWhite_GetJoypad::
; GetJoypad, and a = the buttons pressed since the last time, as the VBlanks saw them
; (hJoypadSum): also during StatsPicWhite_Frame, which takes a few frames, or any other wait.
; Code of the screen that reads the buttons itself clears hJoypadSum. z: none.
	call GetJoypad
	di
	ldh a, [hJoypadSum]
	ld c, a
	xor a
	ldh [hJoypadSum], a
	ei
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStatsPicWhiteJoy)
	ldh [rSVBK], a
	ld hl, wStatsPicWhiteJoy
	ld b, [hl]
	ld [hl], 0
	pop af
	ldh [rSVBK], a
	ld a, b
	or c
	ret

StatsPicWhite_SendAttrs::
; The pic's attributes to the screen, if StatsPicWhite_Apply changed them.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStatsPicWhiteState)
	ldh [rSVBK], a
	ld hl, wStatsPicWhiteState
	bit STATS_PIC_WHITE_ATTRS_F, [hl]
	res STATS_PIC_WHITE_ATTRS_F, [hl]
	jr z, .sent
	pop af
	ldh [rSVBK], a
	farjp HDMATransferAttrmapToWRAMBank3
.sent
	pop af
	ldh [rSVBK], a
	ret

StatsPicWhite_Apply::
; The pic's palettes in wAttrmap and its sprites, for the page that is up.
	call StatsPicWhite_Sprites
	; fallthrough
StatsPicWhite_ApplyAttrs:
; The pic's palettes in wAttrmap: all PAL_STATS_PIC for the moves sub-page. Nothing before
; StatsPicWhite has run for this Pokemon.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStatsPicWhiteState)
	ldh [rSVBK], a
	ld a, [wStatsPicWhiteState]
	bit STATS_PIC_WHITE_READY_F, a
	jr z, .done
	ld de, .NoTwin
	call StatsPicWhite_Shown
	jr z, .got_twin
	ld de, wPicWhiteTwin
.got_twin
	hlcoord 0, 0, wAttrmap
	call .Rows
.done
	pop af
	ldh [rSVBK], a
	ret

.NoTwin:
	ds PIC_WHITE_SIDE, 0

.Rows:
; The pic's box at hl in wAttrmap: PAL_STATS_PIC_WHITE for the tiles in the rows of bits at de.
	ld b, PIC_WHITE_SIDE
.row
	ld a, [de]
	inc de
	ld c, a
	push bc
	ld b, PIC_WHITE_SIDE
.tile
	srl c
	ld a, PAL_STATS_PIC
	jr nc, .got_pal
	ld a, PAL_STATS_PIC_WHITE
.got_pal
	xor [hl]
	and PALETTE_MASK
	jr z, .same
	xor [hl]
	ld [hl], a
	push hl
	ld hl, wStatsPicWhiteState
	set STATS_PIC_WHITE_ATTRS_F, [hl]
	pop hl
.same
	inc hl
	dec b
	jr nz, .tile
	pop bc
	ld a, l
	add SCREEN_WIDTH - PIC_WHITE_SIDE
	ld l, a
	jr nc, .next_row
	inc h
.next_row
	dec b
	jr nz, .row
	ret

StatsPicWhite_Sprites::
; The pic's sprites, in OAM entries 0-7 and 16-39 (the page's type icons have 8-15), again:
; HideTypeIcons has cleared its entries. Nothing if StatsPicWhite hasn't run.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStatsPicWhiteState)
	ldh [rSVBK], a
	ld a, [wStatsPicWhiteState]
	bit STATS_PIC_WHITE_READY_F, a
	call nz, .place
	pop af
	ldh [rSVBK], a
	ret

.place
	; (only its own are cleared: the moves page's icons use the same entries)
	ld hl, wStatsPicWhiteState
	bit STATS_PIC_WHITE_SPRITES_F, [hl]
	jr z, .cleared
	res STATS_PIC_WHITE_SPRITES_F, [hl]
	ld hl, wShadowOAMSprite00
	ld bc, 8 * SPRITEOAMSTRUCT_LENGTH
	xor a
	rst ByteFill
	ld hl, wShadowOAMSprite00 + 16 * SPRITEOAMSTRUCT_LENGTH
	ld bc, (NUM_SPRITE_OAM_STRUCTS - 16) * SPRITEOAMSTRUCT_LENGTH
	xor a
	rst ByteFill
.cleared
	call StatsPicWhite_Shown
	ret z
.fill
	ld a, [wStatsPicWhiteCount]
	and a
	ret z
	ld hl, wStatsPicWhiteState
	set STATS_PIC_WHITE_SPRITES_F, [hl]
	ld b, a
	ld a, BANK(wPicWhiteSprites)
	ldh [rSVBK], a
	ld de, wPicWhiteSprites
	ld hl, wShadowOAMSprite00
	ld c, PIC_WHITE_FIRST_TILE
.sprite
	ld a, [de]
	inc de
	ld [hli], a
	ld a, [de]
	inc de
	ld [hli], a
	ld a, c
	ld [hli], a
	inc c
	ld a, PRIORITY | VRAM_BANK_1 | PIC_WHITE_OB_PAL
	ld [hli], a
	ld a, l
	cp LOW(wShadowOAMSprite00 + 8 * SPRITEOAMSTRUCT_LENGTH)
	jr nz, .next
	ld hl, wShadowOAMSprite00 + 16 * SPRITEOAMSTRUCT_LENGTH
.next
	dec b
	jr nz, .sprite
	ld a, BANK(wStatsPicWhiteState)
	ldh [rSVBK], a
	ret

StatsPicWhite_Shown:
; z: no white overlay: the moves sub-page is up, or the pic isn't in wTilemap yet. WRAM bank:
; wStatsPicWhiteState's.
	ld a, [wStatsPicWhiteState]
	cpl
	and 1 << STATS_PIC_WHITE_HIDDEN_F
	ret z
	ld a, [wTilemap]
	cp PIC_WHITE_BLANK
	ret

StatsPicWhite_Hide::
; The moves sub-page opens: no white overlay until the page is loaded again.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStatsPicWhiteState)
	ldh [rSVBK], a
	ld hl, wStatsPicWhiteState
	set STATS_PIC_WHITE_HIDDEN_F, [hl]
	pop af
	ldh [rSVBK], a
	call StatsPicWhite_Apply
	jmp StatsPicWhite_SendAttrs ; (before the text, which would be on white)

StatsPicWhite_StartIcons::
; Before the move icons are placed in wShadowOAM's entries 8-39, where the pic's sprites are:
; these stay on the screen, as wShadowOAM isn't sent until StatsPicWhite_SplitIcons.
	call StatsPicWhite_Running
	ret z
	ld a, TRUE
	ldh [hOAMUpdate], a
	ld hl, wShadowOAM
	ld bc, NUM_SPRITE_OAM_STRUCTS * SPRITEOAMSTRUCT_LENGTH
	xor a
	rst ByteFill
	ret

StatsPicWhite_SplitIcons::
; The move icons are placed: to wMenuGradientOAM, which the gradient's interrupt puts on the
; screen below the pic, and the pic's sprites to wShadowOAM again.
	call StatsPicWhite_Running
	ret z
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMenuGradientOAM)
	ldh [rSVBK], a
	ld hl, wShadowOAM
	ld de, wMenuGradientOAM
	ld bc, NUM_SPRITE_OAM_STRUCTS * SPRITEOAMSTRUCT_LENGTH
	push bc
	push hl
	rst CopyBytes
	pop hl
	pop bc
	xor a
	rst ByteFill
	ld hl, wLYOverrides + PIC_WHITE_SPLIT_BAND * 2
	ld a, LOW(MENU_GRADIENT_SPRITES)
	di
	ld [hli], a
	ld [hl], HIGH(MENU_GRADIENT_SPRITES)
	ei
	pop af
	ldh [rSVBK], a
	call StatsPicWhite_Sprites
	xor a
	ldh [hOAMUpdate], a
	ret

StatsPicWhite_IconsHidden::
; HideTypeIcons has cleared wShadowOAM's entries 8-39: no icons in wMenuGradientOAM either,
; and the pic's sprites in wShadowOAM again.
	call StatsPicWhite_Running
	ret z
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMenuGradientOAM)
	ldh [rSVBK], a
	ld hl, wMenuGradientOAM
	ld bc, NUM_SPRITE_OAM_STRUCTS * SPRITEOAMSTRUCT_LENGTH
	xor a
	rst ByteFill
	pop af
	ldh [rSVBK], a
	jmp StatsPicWhite_Sprites

StatsPicWhite_Running:
; nz: the stats screen's pic has its white overlay (the gradient is on).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStatsPicWhiteState)
	ldh [rSVBK], a
	ld a, [wStatsPicWhiteState]
	ld b, a
	pop af
	ldh [rSVBK], a
	bit STATS_PIC_WHITE_READY_F, b
	ret

PicWhite_Still::
; The same for a pic without an animation, anywhere on a screen, for a screen that uses no
; other part of this file: the pic of wCurPartySpecies has been loaded by GetMonFrontpic.
; PicWhite_StillAttrs and PicWhite_StillSprites then show its white. Nothing with Field
; Colors off in the Options.
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	ret nz
	ld a, [wBoxAlignment]
	ld b, a ; (PlaceGraphic: whether it is mirrored)
	ldh a, [rSVBK]
	push af
	ld a, BANK(sPaddedEnemyFrontPic)
	call OpenSRAM
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	call StatsPicWhite.Sort
	call StatsPicWhite.Keep
	call StatsPicWhite.SendTiles
	pop af
	ldh [rSVBK], a
	ret

PicWhite_StillAttrs:
; The palettes of the pic's box at hl in wAttrmap.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPicWhiteTwin)
	ldh [rSVBK], a
	ld de, wPicWhiteTwin
	call StatsPicWhite_ApplyAttrs.Rows
	xor a
	ld [wStatsPicWhiteState], a ; (the stats screen's)
	pop af
	ldh [rSVBK], a
	ret

PicWhite_StillSprites::
; The sprites of a pic whose top is at screen line b, in the entries that the type icons
; don't have (0-7 and 16-39), and white in their palette.
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	ret nz
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStatsPicWhiteCount)
	ldh [rSVBK], a
	push bc
	call StatsPicWhite_Sprites.fill
	pop bc
	ld a, BANK(wStatsPicWhiteState)
	ldh [rSVBK], a
	xor a
	ld [wStatsPicWhiteState], a ; (the stats screen's)
	ld a, LOW(PALRGB_WHITE)
	ld [wOBPals1 palette PIC_WHITE_OB_PAL + PAL_COLOR_SIZE * 3], a
	ld [wOBPals2 palette PIC_WHITE_OB_PAL + PAL_COLOR_SIZE * 3], a
	ld a, HIGH(PALRGB_WHITE)
	ld [wOBPals1 palette PIC_WHITE_OB_PAL + PAL_COLOR_SIZE * 3 + 1], a
	ld [wOBPals2 palette PIC_WHITE_OB_PAL + PAL_COLOR_SIZE * 3 + 1], a
	pop af
	ldh [rSVBK], a
	; they are placed for a pic at the top of the screen
	ld hl, wShadowOAMSprite00Attributes
	ld de, SPRITEOAMSTRUCT_LENGTH
	ld c, NUM_SPRITE_OAM_STRUCTS
.move
	ld a, [hl]
	cp PRIORITY | VRAM_BANK_1 | PIC_WHITE_OB_PAL
	jr nz, .next
	dec hl
	dec hl
	dec hl
	ld a, [hl]
	add b
	ld [hli], a
	inc hl
	inc hl
.next
	add hl, de
	dec c
	jr nz, .move
	ret

StatsPicWhite_Off::
; No white overlay: its sprites are gone (the screen is cleared, or loads another Pokemon).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStatsPicWhiteState)
	ldh [rSVBK], a
	ld hl, wStatsPicWhiteState
	bit STATS_PIC_WHITE_READY_F, [hl]
	jr z, .off
	xor a
	ld [wStatsPicWhiteCount], a
	call StatsPicWhite_Sprites.place
.off
	xor a
	ld [wStatsPicWhiteState], a
	ld [wStatsPicWhiteCount], a
	ld [wStatsPicWhiteJoy], a
	pop af
	ldh [rSVBK], a
	ret
