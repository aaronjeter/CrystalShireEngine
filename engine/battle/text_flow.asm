BattleTextbox_Show::
; Show the tilemap for BattleTextbox. The text box's third of the screen goes first and the
; rest follows while the text is printed. Text that takes no time waits for all of it.
	ld a, [wOptions]
	bit NO_TEXT_SCROLL, a
	jmp nz, ApplyTilemap
	and %111 ; text speed
	jmp z, ApplyTilemap
	ld a, 2
	ldh [hBGMapThird], a
	dec a
	ldh [hBGMapMode], a
	jmp DelayFrame

BattleMessagePause::
; PromptButton for a standard battle message (AUTO_PROMPT_F): it goes on by itself after
; BATTLE_MESSAGE_FRAMES, sooner with A or B. Preserves bc, de and hl.
	push bc
	ldh a, [hOAMUpdate]
	push af
	ld a, 1
	ldh [hOAMUpdate], a
	ld c, BATTLE_MESSAGE_FRAMES
.loop
	push bc
	call JoyTextDelay
	pop bc
	ldh a, [hJoyPressed]
	and A_BUTTON | B_BUTTON
	jr nz, .done
	call DelayFrame
	dec c
	jr nz, .loop
.done
	pop af
	ldh [hOAMUpdate], a
	pop bc
	ret
