; Small Pokémon pics for the battle screens with three battlers a side.

INCLUDE "data/battle/shrink_table.asm"
INCLUDE "data/battle/fill_tables.asm"

	assert LOW(ShrinkTable) == 0
	assert LOW(wSmallPic) == 0
	assert BANK(wSmallPic) == BANK(wDecompressScratch)

GetSmallMonPic::
; The small pic of wCurPartySpecies (wUnownLetter for an Unown) goes into the 16 tiles
; at de, row by row. c = 0: its back pic, 1: its front pic. Carry if it isn't a Pokémon.
	push de
	call LoadSmallMonPic
	pop hl
	ret c
	ldh a, [rSVBK]
	push af
	ld a, BANK(wSmallPic)
	ldh [rSVBK], a
	ld de, wSmallPic
	lb bc, BANK(@), 4 * 4
	call Get2bpp
	pop af
	ldh [rSVBK], a
	and a
	ret

LoadSmallMonPic::
; The small pic of wCurPartySpecies (wUnownLetter for an Unown) goes to wSmallPic: its
; hand-made one if SmallFrontPics or SmallBackPics lists it, otherwise its pic scaled to
; fill the cell (FillPic). c = 0: its back pic, 1: its front pic. Carry if it isn't a Pokémon.
	ld a, [wCurPartySpecies]
	call IsAPokemon
	ret c
	push bc
	call SmallPicHintsAddress
	pop bc
	push hl
	push bc
	call FindSmallPic
	pop de
	ld d, 0
	jr c, .decompress
	ld a, e
	and a
	jr z, .back
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld a, [wBasePicSize]
	and $f
	push af
	farcall GetFrontpicPointer
	pop af
	ld d, a
	jr .decompress

.back
	farcall GetPicIndirectPointer
	inc hl
	inc hl
	inc hl
	ld a, d
	call GetFarByte
	ld b, a
	inc hl
	ld a, d
	call GetFarWord
	ld d, 6

.decompress
; b:hl = the compressed tiles; d = the pic's size in tiles, 0 for a hand-made small pic.
; The address of the pic's hints is on the stack.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wSmallPic)
	ldh [rSVBK], a
	ld a, d
	and a
	jr z, .small
	push de
	ld a, b
	ld de, wDecompressScratch
	call FarDecompress
	pop bc
	pop af
	pop hl
	push af
	push bc
	ld de, wFillHints
	ld bc, FILL_HINT_SIZE
	ld a, BANK(SmallPicHints)
	call FarCopyBytes
	pop bc
	call FillPic
	jr .done

.small
	pop af
	pop de
	push af
	ld a, b
	ld de, wSmallPic
	call FarDecompress
.done
	pop af
	ldh [rSVBK], a
	and a
	ret

SmallPicHintsAddress:
; hl = the hints of wCurPartySpecies's pic (wUnownLetter for an Unown) in SmallPicHints's
; bank. c = 0: its back pic, 1: its front pic.
	push bc
	ld a, [wCurPartySpecies]
	call GetPokemonIndexFromID
	ld de, SmallPicHints
	ld a, l
	cp LOW(UNOWN)
	jr nz, .entry
	ld a, h
	cp HIGH(UNOWN)
	jr nz, .entry
	ld a, [wUnownLetter]
	ld l, a
	ld h, 0
	ld de, UnownSmallPicHints - 2 * FILL_HINT_SIZE
.entry
	; two pics a species
	ld b, h
	ld c, l
	add hl, hl
	add hl, bc
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, de
	pop bc
	dec c
	ret z
	ld de, FILL_HINT_SIZE
	add hl, de
	ret

ShrinkPic::
; Halve the square pic at hl (b tiles a side, 5 to 7, its tiles running down each column)
; into wSmallPic: 16 tiles, row by row, the pic bottom-centre in the 4x4-tile cell.
; Each 2x2 block of pixels becomes the pixel ShrinkTable gives for it.
; rSVBK must be BANK(wSmallPic).
	push hl
	push bc
	ld hl, wSmallPic
	ld bc, 4 * 4 tiles
	xor a
	rst ByteFill
	pop bc
	; from a column's four bytes to the next column's
	ld a, b
	swap a
	sub 4
	ld [wShrinkStride], a
	ld a, b
	ld [wShrinkWidth], a
	; one row of the small pic for every four of a tile
	add a
	add a
	ld [wShrinkRows], a
	; the pixels in a row's first byte, after the left margin
	ld a, b
	add a
	sub 8
	ld [wShrinkFirst], a
	ld a, b
	sub 5
	ld e, a
	ld d, 0
	ld hl, .TopRows
	add hl, de
	ld a, [hl]
	ld [wShrinkRowDest], a
	pop hl
.row
	push hl
	ld a, [wShrinkRowDest]
	ld [wShrinkDest], a
	ld a, [wShrinkFirst]
	ld [wShrinkCount], a
	xor a
	ld [wShrinkLow], a
	ld [wShrinkHigh], a
	ld a, [wShrinkWidth]
	ld [wShrinkColumns], a
.column
	; two rows of pixels: low and high bitplane of each
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	push hl
	call .FourPixels
	pop hl
	ld a, [wShrinkStride]
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [wShrinkColumns]
	dec a
	ld [wShrinkColumns], a
	jr nz, .column
	; the right margin fills the last byte
	ld a, [wShrinkCount]
.margin
	ld hl, wShrinkLow
	sla [hl]
	inc hl
	sla [hl]
	dec a
	jr nz, .margin
	inc hl
	call .Store
	; the next row of the cell
	ld a, [wShrinkRowDest]
	add 2
	ld b, a
	and $f
	ld a, b
	jr nz, .same_tiles
	add 3 tiles
.same_tiles
	ld [wShrinkRowDest], a
	pop hl
	ld bc, 4
	add hl, bc
	ld a, [wShrinkRows]
	dec a
	ld [wShrinkRows], a
	jr nz, .row
	ret

.TopRows:
; the cell's first row with pixels, as an offset into wSmallPic, by the pic's size
	db 1 * 4 tiles + 4 * 2 ; 5x5 tiles: row 12
	db 1 * 4 tiles         ; 6x6 tiles: row 8
	db 4 * 2               ; 7x7 tiles: row 4

.FourPixels:
; Four pixels from the two rows in b, c (upper) and d, e (lower), two columns each.
	ld a, 4
.pixel
	push af
	xor a
rept 2
	sla b
	rla
endr
rept 2
	sla c
	rla
endr
rept 2
	sla d
	rla
endr
rept 2
	sla e
	rla
endr
	ld l, a
	ld h, HIGH(ShrinkTable)
	ld a, [hl]
	ld hl, wShrinkLow
	rra
	rl [hl]
	inc hl
	rra
	rl [hl]
	inc hl
	dec [hl]
	call z, .Store
	pop af
	dec a
	jr nz, .pixel
	ret

.Store:
; hl = wShrinkCount. The finished byte of each bitplane goes to the cell; the next byte
; belongs to the tile on the right.
	ld [hl], 8
	inc hl
	ld a, [hl]
	add 1 tiles
	ld [hl], a
	sub 1 tiles
	push de
	ld e, a
	ld d, HIGH(wSmallPic)
	ld hl, wShrinkLow
	ld a, [hli]
	ld [de], a
	inc e
	ld a, [hl]
	ld [de], a
	pop de
	ret
