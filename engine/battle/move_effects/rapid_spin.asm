BattleCommand_ClearHazards:
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVarAddr
	bit SUBSTATUS_LEECH_SEED, [hl]
	jr z, .not_leeched
	res SUBSTATUS_LEECH_SEED, [hl]
	ld hl, ShedLeechSeedText
	call StdBattleTextbox
.not_leeched

	ld de, wPlayerWrapCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_wrap
	ld de, wEnemyWrapCount
.got_wrap
	push de
	farcall ClearUserHazards ; with its text
	pop de

	ld a, [de]
	and a
	ret z
	xor a
	ld [de], a
	ld hl, ReleasedByText
	jmp StdBattleTextbox
