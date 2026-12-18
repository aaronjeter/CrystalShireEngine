MoveTutor:
	call FadeToMenu
	call ClearBGPalettes
	call ClearScreen
	call DelayFrame
	ld b, SCGB_PACKPALS
	call GetSGBLayout
	xor a
	ld [wItemAttributeValue], a
	call .GetMoveTutorMove
	ld [wNamedObjectIndex], a
	ld [wPutativeTMHMMove], a
	call GetMoveName
	call CopyName1
	farcall ChooseMonToLearnTMHM
	jr c, .cancel
	jr .enter_loop

.loop
	farcall ChooseMonToLearnTMHM_NoRefresh
	jr c, .cancel
.enter_loop
	call CheckCanLearnMoveTutorMove
	jr nc, .loop
	xor a ; FALSE
	ld [wScriptVar], a
	jr .quit

.cancel
	ld a, -1
	ld [wScriptVar], a
.quit
	jmp CloseSubmenu

.GetMoveTutorMove:
	ld a, [wScriptVar]
	dec a
	add a
	ld e, a
	ld d, 0
	ld hl, .Moves
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jmp GetMoveIDFromIndex

.Moves:
; indexed by MOVETUTOR_* - 1
	dw FLAMETHROWER
	dw THUNDERBOLT
	dw ICE_BEAM
	dw KNOCK_OFF
	dw U_TURN
	dw VOLT_SWITCH
	dw AQUA_TAIL
	dw AQUA_RING
	dw HEAL_BELL
	dw SAFEGUARD
	dw ELECTRO_WEB
	dw SNARL
	dw THUNDER_WAVE
	dw ENCORE
	dw HELPING_HAND
	dw TRICK_ROOM
	dw TAILWIND
	dw COACHING

CheckCanLearnMoveTutorMove:
	ld hl, .MenuHeader
	call LoadMenuHeader

	predef CanLearnTMHMMove

	push bc
	ld a, [wCurPartyMon]
	ld hl, wPartyMonNicknames
	call GetNickname
	pop bc

	ld a, c
	and a
	jr nz, .can_learn
	push de
	ld de, SFX_WRONG
	call PlaySFX
	pop de
	ld a, BANK(TMHMNotCompatibleText)
	ld hl, TMHMNotCompatibleText
	call FarPrintText
	jr .didnt_learn

.can_learn
	farcall KnowsMove
	jr c, .didnt_learn

	predef LearnMove
	ld a, b
	and a
	jr z, .didnt_learn

	ld c, HAPPINESS_LEARNMOVE
	farcall ChangeHappiness
	jr .learned

.didnt_learn
	call ExitMenu
	and a
	ret

.learned
	call ExitMenu
	scf
	ret

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 12, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
