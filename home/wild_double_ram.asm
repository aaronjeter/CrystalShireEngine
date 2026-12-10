; The "Wild Double RAM" section (WRAMX bank 5) from any bank.

GetWildDoubleByte::
; a = [hl] in the Wild Double RAM bank. Preserves bc, de and hl.
	push bc
	ldh a, [rSVBK]
	ld c, a
	ld a, BANK("Wild Double RAM")
	ldh [rSVBK], a
	ld b, [hl]
	ld a, c
	ldh [rSVBK], a
	ld a, b
	pop bc
	ret

SetWildDoubleByte::
; [hl] = a in the Wild Double RAM bank. Preserves a, bc, de and hl.
	push bc
	ld b, a
	ldh a, [rSVBK]
	ld c, a
	ld a, BANK("Wild Double RAM")
	ldh [rSVBK], a
	ld [hl], b
	ld a, c
	ldh [rSVBK], a
	ld a, b
	pop bc
	ret
