INCLUDE "data/abilities/names.asm"
INCLUDE "data/abilities/descriptions.asm"

PrintAbility:
; Print the name (row 9, left of the ball's picture) and description (rows 11-12) of
; ability [wTempAbility].
	ld a, [wTempAbility]
	push af
	ld hl, AbilityNames
	call .GetPointer
	hlcoord 2, 9
	call PlaceString
	pop af
	ld hl, AbilityDescriptions
	call .GetPointer
	hlcoord 1, 11
	call PlaceString
	; "next" skips a row: move the second line up from row 13 to row 12
	hlcoord 0, 13
	decoord 0, 12
	ld bc, SCREEN_WIDTH
	rst CopyBytes
	hlcoord 0, 13
	ld bc, SCREEN_WIDTH
	ld a, ' '
	rst ByteFill
	ret

.GetPointer:
; de = entry a of the pointer table at hl
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ret

PlaceAbilityDescription::
; Place the description of ability a at hl (two lines, a row apart).
	push hl
	ld hl, AbilityDescriptions
	call PrintAbility.GetPointer
	pop hl
	jmp PlaceString

GetAbilityName::
; Copy the name of ability a to wStringBuffer2.
; Preserves bc and de.
	push de
	push bc
	ld hl, AbilityNames
	call PrintAbility.GetPointer
	ld hl, wStringBuffer2
.loop
	ld a, [de]
	ld [hli], a
	inc de
	cp '@'
	jr nz, .loop
	pop bc
	pop de
	ret
