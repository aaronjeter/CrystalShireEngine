; A `wildcard` line in a trainer's party (macros/data.asm): the slot is a random
; entry of a random list (data/trainers/random_parties.asm).

DEF WILDCARD_MAX_DRAWS EQU 16

TrainerWildcardPick::
; a = a random list, b = the wildcard's level -> hl = one of the list's entries
; (at its flags byte, in BANK(RandomPartyLists)), drawn at random. For
; ENTRY_LEVEL, wCurPartyLevel is set from the entry (TrainerMonSetLevel).
; An entry whose species is already in the OT party is drawn again (for a scaled
; party: the species it would evolve into at wCurPartyLevel); after
; WILDCARD_MAX_DRAWS draws a repeat is accepted.
	ld c, b
	ld e, a
	ld d, 0
	ld hl, RandomPartyLists
	add hl, de
	add hl, de
	ld a, BANK(RandomPartyLists)
	call GetFarWord
	ld a, WILDCARD_MAX_DRAWS
	ld [wTrainerWildcardDraws], a
.draw
	push bc
	push hl ; the list
	ld a, BANK(RandomPartyLists)
	call GetFarByte ; its number of entries
	inc hl
	call TrainerWildcardRandom
	ld b, a
; each entry starts with its size (after the size byte)
.skip_entries
	ld a, BANK(RandomPartyLists)
	call GetFarByte
	inc hl
	inc b
	dec b
	jr z, .got_entry
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	dec b
	jr .skip_entries

.got_entry
	pop de ; the list
	pop bc ; c = the wildcard's level
	push bc
	push de
	push hl ; the entry
	inc hl
	ld a, c
	cp ENTRY_LEVEL
	jr nz, .got_level
	ld a, BANK(RandomPartyLists)
	call GetFarByte
	ld b, a
	farcall TrainerMonSetLevel
.got_level
	inc hl
	ld a, BANK(RandomPartyLists)
	call GetFarWord
	ld d, h
	ld e, l
	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_SCALED_F, a
	jr z, .got_species
	farcall ScaledTrainerEvolve
.got_species
	ld h, d
	ld l, e
	call GetPokemonIDFromIndex
	ld c, a
	ld hl, wOTPartySpecies
	ld a, [wOTPartyCount]
	ld b, a
	inc b
.compare
	dec b
	jr z, .done
	ld a, [hli]
	cp c
	jr nz, .compare
; already on the team
	ld hl, wTrainerWildcardDraws
	dec [hl]
	jr z, .done
	pop hl
	pop hl
	pop bc
	jr .draw

.done
	pop hl ; the entry
	pop de
	pop bc
	ret

TrainerWildcardRandom:
; a = a number of entries -> a = one of them (0 to a - 1). Every wildcard draw
; comes from here.
	jmp RandomRange
