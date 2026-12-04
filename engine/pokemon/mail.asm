CheckPokeMail::
; Lets the player pick a party Pokémon and hands it over if it matches the
; check data at b:de (dw species index, dw a second species index that is accepted too,
; then the original trainer's name).
; Returns a POKEMAIL_* value in wScriptVar.
	push bc
	push de
	farcall SelectMonFromParty
	pop de
	pop bc
	ld a, POKEMAIL_REFUSED
	jr c, .return

	push de
	ld a, [wCurPartyMon]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	push bc
	call GetPokemonIndexFromID
	pop bc
	ld d, h
	ld e, l
	pop hl
	push hl
	call .CompareSpecies
	jr z, .species_ok
	inc hl
	inc hl
	call .CompareSpecies
	jr nz, .wrong_pop
.species_ok

	ld a, [wCurPartyMon]
	ld hl, wPartyMonOTs
	push bc
	ld bc, NAME_LENGTH
	rst AddNTimes
	pop bc
	ld d, h
	ld e, l
	pop hl
rept 4
	inc hl
endr
.loop
	ld a, b
	call GetFarByte
	ld c, a
	ld a, [de]
	cp c
	jr nz, .wrong
	cp "@"
	jr z, .match
	inc hl
	inc de
	jr .loop

.match
	call CheckCurPartyMonFainted
	ld a, POKEMAIL_LAST_MON
	jr c, .return
	xor a ; REMOVE_PARTY
	ld [wPokemonWithdrawDepositParameter], a
	farcall RemoveMonFromParty
	ld a, POKEMAIL_CORRECT
	jr .return

.wrong_pop
	pop hl
.wrong
	ld a, POKEMAIL_NO_MAIL
.return
	ld [wScriptVar], a
	ret

.CompareSpecies:
; z if the species index at b:hl is de.
	push hl
	push bc
	push de
	ld a, b
	call GetFarWord
	pop de
	pop bc
	ld a, h
	cp d
	jr nz, .compared
	ld a, l
	cp e
.compared
	pop hl
	ret
