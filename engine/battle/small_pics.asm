FindSmallPic:
; The hand-made half-size pic of wCurPartySpecies, if it has one. c = 0: its back pic,
; 1: its front pic. Carry if it has: its compressed tiles are at b:hl.
	ld a, [wCurPartySpecies]
	call GetPokemonIndexFromID
	ld d, h
	ld e, l
	ld hl, SmallBackPics
	ld a, c
	and a
	jr z, .loop
	ld hl, SmallFrontPics
.loop
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	or c
	ret z
	ld a, c
	cp e
	jr nz, .next
	ld a, b
	cp d
	jr z, .found
.next
	inc hl
	inc hl
	inc hl
	jr .loop

.found
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	scf
	ret

INCLUDE "data/pokemon/small_pics.asm"
