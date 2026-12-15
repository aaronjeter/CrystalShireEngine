; Recruits: Pokemon met in the overworld that join the player once their need is
; met (constants/recruit_constants.asm). Scripts use the recruit macro, which
; expands to the whole script with these specials.

GetGiftLevel::
; a = a gift's level; level 0: GIFT_CAP_GAP under the level cap (GetWorldLevelCap,
; which also covers level caps being off), at least 2
	and a
	ret nz
	push bc
	push de
	push hl
	farcall GetWorldLevelCap
	pop hl
	pop de
	pop bc
	sub GIFT_CAP_GAP
	jr c, .lowest
	cp 2
	ret nc
.lowest
	ld a, 2
	ret

ScriptMonPortrait::
; special (openmondialog; inline dw species): the Pokemon's portrait (MonPortrait)
	rst GetScriptByte
	ld l, a
	rst GetScriptByte
	ld h, a
	call GetPokemonIDFromIndex
	ld [wCurPartySpecies], a
	farjp MonPortrait

RecruitPartyHasType::
; special: wScriptVar = a type -> TRUE if a party Pokemon (not an egg) has it
	ld a, [wScriptVar]
	ld e, a
	ld hl, wPartySpecies
.loop
	ld a, [hli]
	cp -1
	jr z, RecruitNo
	cp EGG
	jr z, .loop
	push hl
	push de
	ld [wCurSpecies], a
	call GetBaseData
	pop de
	pop hl
	ld a, [wBaseType1]
	cp e
	jr z, RecruitYes
	ld a, [wBaseType2]
	cp e
	jr z, RecruitYes
	jr .loop

RecruitYes:
	ld a, TRUE
	ld [wScriptVar], a
	ret

RecruitNo:
	xor a ; FALSE
	ld [wScriptVar], a
	ret

RecruitPartyHasLine::
; special (inline dw species): TRUE if a party Pokemon (not an egg) is of the
; species' evolution line (the same first stage)
	rst GetScriptByte
	ld l, a
	rst GetScriptByte
	ld h, a
	call .FirstStage
	ld d, h
	ld e, l
	ld hl, wPartySpecies
.loop
	ld a, [hli]
	cp -1
	jr z, RecruitNo
	cp EGG
	jr z, .loop
	push hl
	push de
	call GetPokemonIndexFromID
	call .FirstStage
	pop de
	ld a, h
	cp d
	jr nz, .next
	ld a, l
	cp e
.next
	pop hl
	jr z, RecruitYes
	jr .loop

.FirstStage:
; hl = a species index -> hl = its first stage's index
	add hl, hl
	ld bc, FirstEvoStages - 2
	add hl, bc
	ld a, BANK(FirstEvoStages)
	jmp GetFarWord

RecruitCheckRoom::
; special: TRUE if a new Pokemon has room, in the party or the PC
	ld a, [wPartyCount]
	cp PARTY_LENGTH
	jr c, RecruitYes
	farcall NewStorageBoxPointer ; c and z: the PC is full too
	jr nc, RecruitYes
	jr nz, RecruitYes
	jr RecruitNo

RecruitLoadBattle::
; special (inline dw species, db level): a wild battle with the recruit, as
; loadwildmon does, at its join level (GetGiftLevel), BATTLETYPE_RECRUIT
	ld a, 1 << 7
	ld [wBattleScriptFlags], a
	rst GetScriptByte
	ld l, a
	rst GetScriptByte
	ld h, a
	call GetPokemonIDFromIndex
	ld [wTempWildMonSpecies], a
	rst GetScriptByte
	call GetGiftLevel
	ld [wCurPartyLevel], a
	ld a, BATTLETYPE_RECRUIT
	ld [wBattleType], a
	ret

_RecruitNoRoomText::
	text "There's no room"
	line "for more #mon."
	done

_RecruitBallRefusedText::
	text "It won't go into"
	line "a BALL!"
	prompt
