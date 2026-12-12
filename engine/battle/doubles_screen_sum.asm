DoublesScreenSum::
; de = a 16-bit sum of wTilemap and wAttrmap: it changes when anything is drawn on screen.
	ld de, 0
	ld hl, wTilemap
	call .Add
	ld hl, wAttrmap
.Add:
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
.loop
	ld a, [hli]
	add e
	ld e, a
	jr nc, .no_carry
	inc d
.no_carry
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret
