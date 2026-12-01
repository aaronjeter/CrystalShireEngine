HiddenPowerDamage:
; Override Hidden Power's type with the user's stored type.

	ldh a, [hBattleTurn]
	and a
	ld a, [wEnemyAbilitySlot]
	jr nz, .got_byte
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1AbilitySlot
	call GetPartyLocation
	ld a, [hl]
.got_byte
	farcall HiddenPowerTypeFromByte

; Overwrite the current move type.
	push af
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVarAddr
	pop af
	or SPECIAL
	ld [hl], a

; Get the rest of the damage formula variables
; based on the new type.
	farjp BattleCommand_DamageStats ; damagestats
