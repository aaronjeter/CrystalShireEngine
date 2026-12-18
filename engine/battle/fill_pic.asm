; Pokémon pics scaled to fill a 4x4-tile cell, for the battle screens with three battlers a side.
; The pic is cropped to its content and its rows and columns are kept or merged in pairs, as
; its hints say (tools/small_pic_hints.py). Black touching the outside of the pic is its
; outline and always survives; a line inside the pic survives a merge only where the same
; colour lies on both of its sides.

DEF FILL_HINT_SIZE EQU 12 ; a pic's hints (data/pokemon/small_pic_hints.asm)
DEF FILL_PAD EQU 4 ; a byte of wFillOut outside the pic
DEF FILL_PLANES_F EQU 2 ; in the high byte: from a byte of the pic to its byte of wFillPlanes

	assert LOW(FillPairTable) == 0
	assert FillQuadTable == FillPairTable + $100
	assert LOW(wDecompressScratch) == 0
	assert wFillPlanes == wDecompressScratch + (1 << (FILL_PLANES_F + 8))
	assert !(HIGH(wDecompressScratch) & (1 << FILL_PLANES_F))
	assert LOW(wFillOut) == 0
	assert wFillRowA == wFillSourcePattern + $100
	assert wFillRowB == wFillRowA + $100
	assert HIGH(wFillRowA) == HIGH(wFillRowA + 63)
	assert HIGH(wFillLinesA) == HIGH(wFillLinesB + 31)
	assert wFillLinePtr == wFillLineBase + 1
	assert wFillPrevLineBase == wFillLineBase + 2
	assert wFillPrevLineEnd == wFillLineBase + 3

FillPic::
; Scale the square pic at wDecompressScratch (b tiles a side, 5 to 7, its tiles running down
; each column) into wSmallPic: 16 tiles, row by row, the pic bottom-centre in the cell.
; wFillHints holds the pic's hints. rSVBK must be BANK(wSmallPic).
	ld a, b
	ld [wFillSize], a
	add a
	add a
	add a
	ld [wFillRows], a
	; a column of tiles is 16 bytes a tile
	add a
	ld [wFillStride], a
	call .Outside
	call .Outline
	call .Merge
	jmp .Pack

.Outside:
; wFillPlanes, odd bytes: the white pixels in a straight run of white from one of the pic's
; four sides
	ld hl, wDecompressScratch
	ld a, [wFillSize]
.down_strip
	push af
	ld a, [wFillRows]
	ld c, a
	ld b, $ff
.down
	ld a, [hli]
	or [hl]
	cpl
	and b
	ld b, a
	set FILL_PLANES_F, h
	ld [hl], a
	res FILL_PLANES_F, h
	inc hl
	dec c
	jr nz, .down
	push hl
	ld a, [wFillRows]
	ld c, a
	ld b, $ff
.up
	dec hl
	ld a, [hld]
	or [hl]
	cpl
	and b
	ld b, a
	inc l
	set FILL_PLANES_F, h
	or [hl]
	ld [hl], a
	res FILL_PLANES_F, h
	dec l
	dec c
	jr nz, .up
	pop hl
	pop af
	dec a
	jr nz, .down_strip
	ld a, l
	ld [wFillPicEnd], a
	ld a, h
	ld [wFillPicEnd + 1], a
	xor a
.across
	ld [wFillRow], a
	; from the left
	add a
	ld l, a
	ld h, HIGH(wDecompressScratch)
	ld a, [wFillSize]
	ld c, a
.left
	ld a, [hli]
	or [hl]
	cpl
	ld b, a
	inc a
	jr nz, .left_ends
	set FILL_PLANES_F, h
	ld [hl], $ff
	res FILL_PLANES_F, h
	dec c
	jr z, .next_row ; a white row
	ld a, [wFillStride]
	dec a
	add l
	ld l, a
	jr nc, .left
	inc h
	jr .left

.left_ends
	xor a
.left_run
	sla b
	jr nc, .left_done
	rra
	jr .left_run
.left_done
	set FILL_PLANES_F, h
	or [hl]
	ld [hl], a
	; from the right
	ld a, [wFillRow]
	add a
	ld c, a
	ld hl, wFillPicEnd
	ld a, [hli]
	ld h, [hl]
	ld l, a
.right
; hl = the end of a strip: this row's bytes in it
	ld a, [wFillStride]
	cpl
	inc a
	add c
	add l
	ld l, a
	jr c, .right_same_page
	dec h
.right_same_page
	ld a, [hli]
	or [hl]
	cpl
	ld b, a
	inc a
	jr nz, .right_ends
	set FILL_PLANES_F, h
	ld [hl], $ff
	res FILL_PLANES_F, h
	; the strip's start is the end of the one before
	ld a, l
	sub c
	ld l, a
	jr nc, .right_back
	dec h
.right_back
	dec hl
	jr .right

.right_ends
	xor a
.right_run
	srl b
	jr nc, .right_done
	rla
	jr .right_run
.right_done
	set FILL_PLANES_F, h
	or [hl]
	ld [hl], a
.next_row
	ld a, [wFillRows]
	ld b, a
	ld a, [wFillRow]
	inc a
	cp b
	jp nz, .across
	ret

.Outline:
; wFillPlanes, odd bytes: the pixels beside the outside or the pic's edge, diagonals included
	ld hl, wFillPlanes
	ld a, [wFillSize]
.spread_strip
	push af
	ld a, [wFillRows]
	ld c, a
	ld b, $ff
.spread
	; the outside of this row, the row above and the row below
	inc l
	ld a, [hl]
	ld d, a
	or b
	ld b, d
	dec c
	jr z, .spread_last
	inc hl
	inc l
	or [hl]
	dec l
	dec hl
	jr .spread_have
.spread_last
	ld a, $ff
.spread_have
	; spread left and right inside the byte; the even byte keeps it as it was
	ld d, a
	add a
	ld e, a
	ld a, d
	srl a
	or e
	or d
	ld [hld], a
	ld a, d
	ld [hli], a
	inc hl
	ld a, c
	and a
	jr nz, .spread
	pop af
	dec a
	jr nz, .spread_strip
	; and into the next strip's byte
	ld de, wFillPlanes
	ld a, [wFillStride]
	ld l, a
	ld h, d
	ld a, [wFillSize]
	dec a
.carry_strip
	push af
	ld a, [wFillRows]
	ld c, a
.carry
	ld a, [de]
	rrca
	and $80
	ld b, a
	inc l
	ld a, [hl]
	or b
	ld [hld], a
	ld a, [hl]
	rlca
	and 1
	ld b, a
	inc e
	ld a, [de]
	or b
	ld [de], a
	inc de
	inc l
	inc hl
	dec c
	jr nz, .carry
	pop af
	dec a
	jr nz, .carry_strip
	; the pic's left and right edges are beside the outside too
	ld hl, wFillPlanes + 1
	ld a, [wFillRows]
	ld c, a
.left_edge
	set 7, [hl]
	inc hl
	inc hl
	dec c
	jr nz, .left_edge
	ld hl, wFillPicEnd
	ld a, [hli]
	ld h, [hl]
	ld l, a
	set FILL_PLANES_F, h
	ld a, [wFillRows]
	ld c, a
.right_edge
	dec hl
	set 0, [hl]
	dec hl
	dec c
	jr nz, .right_edge
	ret

.Merge:
; wFillOut: a byte for each pixel of the scaled pic, 32 a row, centred, the first row left
; empty. Bit 7: a line merged with a colour (the colour in bits 0-1).
	ld hl, wFillOut
	ld a, FILL_PAD
	ld c, 34 * 32 / 8
.clear
rept 8
	ld [hli], a
endr
	dec c
	jr nz, .clear
	ld a, [wFillOutW]
	cpl
	add 32 + 1
	srl a
	add LOW(wFillOut + 32)
	ld [wFillDest], a
	ld a, HIGH(wFillOut + 32)
	ld [wFillDest + 1], a
	; wFillSourcePattern, by column of the row buffers: 1 where two columns merge
	ld a, [wFillX0]
	and 7
	add LOW(wFillSourcePattern)
	ld e, a
	ld d, HIGH(wFillSourcePattern)
	ld hl, wFillColBits
	ld a, [wFillOutW]
	ld c, a
.col_byte
	ld a, [hli]
	ld b, a
	ld a, 8
.col_bit
	push af
	xor a
	sla b
	rla
	ld [de], a
	inc e
	and a
	jr z, .col_single
	inc e
.col_single
	pop af
	dec c
	jr z, .cols_done
	dec a
	jr nz, .col_bit
	jr .col_byte

.cols_done
	ld a, $ff
	ld [de], a
	; the strips that hold content, from the first
	ld a, e
	sub LOW(wFillSourcePattern) - 7
	rrca
	rrca
	rrca
	and %11111
	ld [wFillStrips], a
	ld hl, wDecompressScratch
	ld a, [wFillX0]
	rrca
	rrca
	rrca
	and %11111
	jr z, .got_strip
	ld c, a
	ld a, [wFillStride]
	ld e, a
	ld d, 0
.first_strip
	add hl, de
	dec c
	jr nz, .first_strip
.got_strip
	ld a, [wFillY0]
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, l
	ld [wFillPicRow], a
	ld a, h
	ld [wFillPicRow + 1], a
	ld hl, wFillLineBase
	ld a, LOW(wFillLinesA)
	ld [hli], a
	ld [hli], a
	ld a, LOW(wFillLinesB)
	ld [hli], a
	ld [hl], a
	ld a, [wFillOutH]
.row
	push af
	ld hl, wFillRowBits + 3
	sla [hl]
	dec hl
	rl [hl]
	dec hl
	rl [hl]
	dec hl
	rl [hl]
	push af
	ld hl, wFillRowA
	call .UnpackRow
	pop af
	jr nc, .one_row
	ld hl, wFillRowB
	call .UnpackRow
	call .RowPointers
	jr .two_next

.one_row
	call .RowPointers
.one_next
	dec h
	ld a, [hl]
	inc h
	and a
	jr nz, .one_two
	ld a, [hli]
	bit 2, a
	jr z, .one_plain
	ld a, 3
.one_plain
	ld [bc], a
	inc c
	jr .one_next

.one_two
	inc a
	jr z, .row_done
	; two pixels side by side
	ld a, [hli]
	ld e, a
	ld a, [hli]
	add a
	add a
	add a
	or e
	ld e, a
	ld d, HIGH(FillPairTable)
	ld a, [de]
	or $40
	ld e, a
	ld a, [de]
	ld [bc], a
	add a
	call c, .NoteLine
	inc c
	jr .one_next

.row_done
	; the lines of the row before have the rows around them now
	call .ResolveLines
	ld hl, wFillLineBase
	ld a, [hli]
	ld b, [hl]
	inc hl
	ld c, [hl]
	ld [hli], a
	ld [hl], b
	ld hl, wFillLineBase
	ld a, c
	ld [hli], a
	ld [hl], a
	ld hl, wFillDest
	ld a, [hli]
	ld c, a
	ld a, [hl]
	ld [wFillPrevHigh], a
	ld a, c
	add 32
	ld [wFillDest], a
	jr nc, .same_page
	inc [hl]
.same_page
	pop af
	dec a
	jp nz, .row
	; fallthrough: the last row's lines

.ResolveLines:
	ld hl, wFillPrevLineBase
	ld a, [hli]
	ld b, [hl]
.resolve
	cp b
	ret z
	push af
	push bc
	ld l, a
	ld h, HIGH(wFillLinesA)
	ld l, [hl]
	ld a, [wFillPrevHigh]
	ld h, a
	call .CheckLine
	pop bc
	pop af
	inc a
	jr .resolve

.two_next
	dec h
	ld a, [hl]
	inc h
	and a
	jr z, .two_one
	inc a
	jr z, .row_done
	; four pixels
	ld a, [hli]
	ld e, a
	ld a, [hld]
	add a
	add a
	add a
	or e
	ld e, a
	ld d, HIGH(FillPairTable)
	ld a, [de]
	ld [bc], a
	inc h
	ld a, [hli]
	ld e, a
	ld a, [hli]
	dec h
	add a
	add a
	add a
	or e
	or $80
	ld e, a
	ld a, [de]
	ld e, a
	ld a, [bc]
	or e
	ld e, a
	inc d
	ld a, [de]
	ld [bc], a
	add a
	call c, .NoteLine
	inc c
	jr .two_next

.two_one
	; one pixel above the other
	ld e, [hl]
	inc h
	ld a, [hl]
	dec h
	inc l
	add a
	add a
	add a
	or e
	ld e, a
	ld d, HIGH(FillPairTable)
	ld a, [de]
	or $40
	ld e, a
	ld a, [de]
	ld [bc], a
	add a
	call c, .NoteLine
	inc c
	jr .two_next

.RowPointers:
; hl = the row's first pixel with content in wFillRowA, bc = its place in wFillOut
	ld a, [wFillX0]
	and 7
	add LOW(wFillRowA)
	ld l, a
	ld h, HIGH(wFillRowA)
	ld a, [wFillDest]
	ld c, a
	ld a, [wFillDest + 1]
	ld b, a
	ret

.NoteLine:
; the pixel at bc is a line: its place joins this row's list
	push hl
	ld hl, wFillLinePtr
	ld a, [hl]
	inc [hl]
	ld l, a
	ld h, HIGH(wFillLinesA)
	ld [hl], c
	pop hl
	ret

.UnpackRow:
; The pic's next row from its first strip with content on, a byte a pixel at hl:
; its colour, and bit 2 set if it is outline.
	ld a, [wFillPicRow]
	ld e, a
	ld a, [wFillPicRow + 1]
	ld d, a
	push de
	ld a, [wFillStrips]
.unpack_strip
	push af
	; b, c: the row's eight pixels in this strip; a: the black ones beside the outside
	ld a, [de]
	ld b, a
	inc e
	ld a, [de]
	ld c, a
	set FILL_PLANES_F, d
	ld a, [de]
	res FILL_PLANES_F, d
	dec e
	and b
	and c
	jr z, .unpack_plain
	push de
	ld d, a
rept 8
	xor a
	sla d
	rla
	sla c
	rla
	sla b
	rla
	ld [hli], a
endr
	pop de
	jr .unpacked
.unpack_plain
rept 8
	xor a
	sla c
	rla
	sla b
	rla
	ld [hli], a
endr
.unpacked
	ld a, [wFillStride]
	add e
	ld e, a
	jr nc, .unpack_same_page
	inc d
.unpack_same_page
	pop af
	dec a
	jp nz, .unpack_strip
	pop de
	inc de
	inc de
	ld a, e
	ld [wFillPicRow], a
	ld a, d
	ld [wFillPicRow + 1], a
	ret

.CheckLine:
; The line pixel at hl turns black unless different colours lie on its two sides (left and
; right, above and below, or diagonally) wherever it has colours on both. Black, line
; pixels and the cell outside the pic are not colours.
	push hl
	ld b, 0
	dec l
	ld a, [hl]
	inc l
	inc l
	cp 3
	jr nc, .above
	ld c, a
	ld a, [hl]
	cp 3
	jr nc, .above
	cp c
	jr z, .is_line
	inc b
.above
	; e, d, c: the three pixels above it, from the right
	ld de, -32
	add hl, de
	ld e, [hl]
	dec l
	ld d, [hl]
	dec l
	ld c, [hl]
	ld a, l
	add 64
	ld l, a
	jr nc, .below
	inc h
.below
	; against the three below it, from the left
	ld a, e
	call .Sides
	jr z, .is_line
	inc l
	ld a, d
	call .Sides
	jr z, .is_line
	inc l
	ld a, c
	call .Sides
	jr z, .is_line
	pop hl
	dec b
	inc b
	ret nz
	push hl
.is_line
	pop hl
	ld a, [hl]
	or 3
	ld [hl], a
	ret

.Sides:
; z if a and the pixel at hl are the same colour; b is not 0 after two different colours
	cp 3
	jr nc, .no_sides
	cp [hl]
	ret z
	ld a, [hl]
	cp 3
	jr nc, .no_sides
	inc b
	ret
.no_sides
	or 1
	ret

.Pack:
; wFillOut's rows become the cell's bottom rows of pixels in wSmallPic
	ld hl, wSmallPic
	ld bc, 4 * 4 tiles
	xor a
	rst ByteFill
	ld a, [wFillOutH]
	ld [wFillRow], a
	cpl
	add 32 + 1
	ld c, a
	ld hl, wFillOut + 32
.pack_row
	; the row's first two bytes in wSmallPic
	ld a, c
	and 7
	add a
	ld b, a
	ld a, c
	and %111000
	add a
	add a
	add a
	or b
	ld [wFillCell], a
	inc c
	push bc
	ld c, 4
.pack_byte
rept 8
	ld a, [hli]
	rra
	rl d
	rra
	rl e
endr
	push hl
	ld h, HIGH(wSmallPic)
	ld a, [wFillCell]
	ld l, a
	ld [hl], d
	inc l
	ld [hl], e
	add 1 tiles
	ld [wFillCell], a
	pop hl
	dec c
	jr nz, .pack_byte
	pop bc
	ld a, [wFillRow]
	dec a
	ld [wFillRow], a
	jr nz, .pack_row
	ret
