CheckBoon::
; nz if boon a (BOON_*) is equipped. Preserves bc, de, hl.
	push hl
	push bc
	inc a
	ld c, a
	ld hl, wBoonSlots
	ld b, MAX_BOON_SLOTS
.loop
	ld a, BANK(wBoonSlots)
	call GetFarWRAMByte
	cp c
	jr z, .found
	inc hl
	dec b
	jr nz, .loop
	xor a
	pop bc
	pop hl
	ret

.found
	or 1
	pop bc
	pop hl
	ret
