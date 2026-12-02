CheckPartyFullAfterContest:
	ld a, [wContestMonSpecies]
	and a
	jmp z, .DidntCatchAnything
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	call GetBaseData
	ld hl, wPartyCount
	ld a, [hl]
	cp PARTY_LENGTH
	jmp nc, .TryAddToBox
	inc a
	ld [hl], a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [wContestMonSpecies]
	ld [hli], a
	ld [wCurSpecies], a
	ld [hl], -1
	ld hl, wPartyMon1Species
	ld a, [wPartyCount]
	dec a
	ld bc, PARTYMON_STRUCT_LENGTH
	rst AddNTimes
	ld d, h
	ld e, l
	ld hl, wContestMon
	ld bc, PARTYMON_STRUCT_LENGTH
	rst CopyBytes
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMonOTs
	call SkipNames
	ld d, h
	ld e, l
	ld hl, wPlayerName
	rst CopyBytes
	ld a, [wCurPartySpecies]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	ld hl, wStringBuffer1
	ld de, wMonOrItemNameBuffer
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
	call GiveANickname_YesNo
	jr c, .Party_SkipNickname
	ld a, [wPartyCount]
	dec a
	ld [wCurPartyMon], a
	xor a
	ld [wMonType], a
	ld de, wMonOrItemNameBuffer
	farcall InitNickname

.Party_SkipNickname:
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMonNicknames
	call SkipNames
	ld d, h
	ld e, l
	ld hl, wMonOrItemNameBuffer
	rst CopyBytes
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMon1Level
	call GetPartyLocation
	ld a, [hl]
	ld [wCurPartyLevel], a
	call SetCaughtData
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMon1CaughtTime
	call GetPartyLocation
	ld a, CAUGHT_BALL_PARK
	call SetCaughtBall
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMon1CaughtLocation
	call GetPartyLocation
	ld [hl], LANDMARK_NATIONAL_PARK
	xor a
	ld [wContestMonSpecies], a
	and a ; BUGCONTEST_CAUGHT_MON
	ld [wScriptVar], a
	ret

.TryAddToBox:
	farcall NewStorageBoxPointer
	jr c, .BoxFull
	push bc
	xor a
	ld [wCurPartyMon], a
	ld hl, wContestMon
	ld de, wBufferMon
	ld bc, PARTYMON_STRUCT_LENGTH
	rst CopyBytes
	ld hl, wPlayerName
	ld de, wBufferMonOT
	ld bc, NAME_LENGTH
	rst CopyBytes
	ld a, [wCurPartySpecies]
	ld [wBufferMonAltSpecies], a
	ld [wNamedObjectIndex], a
	call GetPokemonName
	pop bc
	ld a, b
	ld [wBufferMonBox], a
	ld a, c
	ld [wBufferMonSlot], a
	farcall UpdateStorageBoxMonFromTemp
	call GiveANickname_YesNo
	ld hl, wStringBuffer1
	jr c, .Box_SkipNickname
	ld a, BUFFERMON
	ld [wMonType], a
	ld de, wMonOrItemNameBuffer
	farcall InitNickname
	ld hl, wMonOrItemNameBuffer

.Box_SkipNickname:
	ld de, wBufferMonNickname
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
	farcall UpdateStorageBoxMonFromTemp

.BoxFull:
	ld a, [wBufferMonLevel]
	ld [wCurPartyLevel], a
	call SetBoxMonCaughtData
	ld hl, wBufferMonCaughtTime
	ld a, CAUGHT_BALL_PARK
	call SetCaughtBall
	ld hl, wBufferMonCaughtLocation
	ld [hl], LANDMARK_NATIONAL_PARK
	farcall UpdateStorageBoxMonFromTemp
	xor a
	ld [wContestMon], a
	ld a, BUGCONTEST_BOXED_MON
	ld [wScriptVar], a
	ret

.DidntCatchAnything:
	ld a, BUGCONTEST_NO_CATCH
	ld [wScriptVar], a
	ret

GiveANickname_YesNo:
	ld hl, CaughtAskNicknameText
	call PrintText
	jmp YesNoBox

CaughtAskNicknameText:
	text_far _CaughtAskNicknameText
	text_end

SetCaughtData:
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMon1CaughtLevel
	call GetPartyLocation
SetBoxmonOrEggmonCaughtData:
; hl = the Pokémon's caught level byte. The ball is the Poké Ball
; (SetCaughtBall changes it).
	push hl
	ld bc, CAUGHT_TIME_OFFSET
	add hl, bc
	ld a, [wTimeOfDay]
	inc a
	or CAUGHT_BALL_DEFAULT
	ld [hl], a
	pop hl
	ld a, [wPlayerGender]
	rrca ; shift bit 0 (PLAYERGENDER_FEMALE_F) to bit 7 (CAUGHT_GENDER_MASK)
	and CAUGHT_GENDER_MASK
	ld b, a
	ld a, [wCurPartyLevel]
	and CAUGHT_LEVEL_MASK
	or b
	ld [hli], a
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	ld [hl], a
	ret

SetCaughtDataWithBall::
; SetCaughtData for a Pokémon just caught with the ball [wCurItem]
	call SetCaughtData
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMon1CaughtTime
	call GetPartyLocation
	call CurItemBallBits
	jr SetCaughtBall

SetBoxMonCaughtDataWithBall::
; SetBoxMonCaughtData for a Pokémon just caught with the ball [wCurItem]
	ld hl, wBufferMonCaughtData
	call SetBoxmonOrEggmonCaughtData
	ld hl, wBufferMonCaughtTime
	call CurItemBallBits
	call SetCaughtBall
	farjp UpdateStorageBoxMonFromTemp

CurItemBallBits:
; a = the CAUGHT_BALL_MASK bits for the ball [wCurItem] (the Poké Ball's if it
; isn't a ball). Preserves bc, de, hl.
	push hl
	ld a, [wCurItem]
	call GetItemIndexFromID
	ld a, h
	cp HIGH(FIRST_BALL_ITEM)
	ld a, l
	pop hl
	jr nz, .default
	cp NUM_BALL_ITEM_POCKET
	jr nc, .default
	inc a
rept CAUGHT_BALL_SHIFT
	add a
endr
	ret
.default
	ld a, CAUGHT_BALL_DEFAULT
	ret

SetCaughtBall:
; hl = a MON_CAUGHTTIME byte, a = CAUGHT_BALL_MASK bits: store the ball, keep the time
	push bc
	ld b, a
	ld a, [hl]
	and CAUGHT_TIME_MASK
	or b
	ld [hl], a
	pop bc
	ret

GetCaughtBallItem::
; a = a MON_CAUGHTTIME byte -> a = the item ID of its ball (the Poké Ball if
; none is stored). Preserves bc, de, hl.
	and CAUGHT_BALL_MASK
	jr nz, .got_ball
	ld a, CAUGHT_BALL_DEFAULT
.got_ball
rept CAUGHT_BALL_SHIFT
	rrca
endr
	dec a
	push hl
	ld l, a
	ld h, HIGH(FIRST_BALL_ITEM)
	call GetItemIDFromIndex
	pop hl
	ret

SetSendOutBallItem::
; [wCurItem] = the ball of the Pokémon being sent out (a = 0: the player's
; wCurBattleMon; else the enemy's wCurOTMon), for the send-out animation's colors.
	and a
	ld hl, wPartyMon1CaughtTime
	ld a, [wCurBattleMon]
	jr z, .got_mon
	ld hl, wOTPartyMon1CaughtTime
	ld a, [wCurOTMon]
.got_mon
	call GetPartyLocation
	ld a, [hl]
	call GetCaughtBallItem
	ld [wCurItem], a
	ret

SetBoxMonCaughtData:
	ld hl, wBufferMonCaughtData
	call SetBoxmonOrEggmonCaughtData
	farjp UpdateStorageBoxMonFromTemp

SetGiftBoxMonCaughtData:
	ld hl, wBufferMonCaughtLevel
	call SetGiftMonCaughtData
	farjp UpdateStorageBoxMonFromTemp

SetGiftPartyMonCaughtData:
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMon1CaughtLevel
	push bc
	call GetPartyLocation
	pop bc
SetGiftMonCaughtData:
; hl = the Pokémon's caught level byte; b bit 0 = the OT's gender
	push hl
	ld de, CAUGHT_TIME_OFFSET
	add hl, de
	ld [hl], CAUGHT_BALL_DEFAULT ; no time
	pop hl
	ld a, b
	rrca
	and CAUGHT_GENDER_MASK
	ld [hli], a ; no level
	ld [hl], LANDMARK_GIFT
	ret

SetEggMonCaughtData:
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1CaughtLevel
	call GetPartyLocation
	ld a, [wCurPartyLevel]
	push af
	ld a, CAUGHT_EGG_LEVEL
	ld [wCurPartyLevel], a
	call SetBoxmonOrEggmonCaughtData
	pop af
	ld [wCurPartyLevel], a
	ret
