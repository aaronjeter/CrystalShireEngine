; Dialogue choices and standing values (constants/dialog_constants.asm).
; Scripts use the dialogchoice macro after writetext:
;	dialogchoice .Answers ; wScriptVar = the answer picked (1 to the count)
; .Answers:
;	choices 0, "Sure!", "No way.", "Never mind."
; and addstanding, setstanding, getstanding, checkstanding for the standing values.

DialogChoice::
; special (the dialogchoice macro): the answers' pointer follows the special
; command. The answers go in a box above the text box, at the right, sized to the
; longest one. B picks the last answer unless CHOICE_NO_CANCEL.
	rst GetScriptByte
	ld l, a
	rst GetScriptByte
	ld h, a
	call DialogChoice_Byte ; flags
	push af
	push hl ; the menu data: flags, count, answers
	inc hl
	call DialogChoice_Byte
	ld c, a ; the count
	ld b, a
	ld d, 0 ; the longest answer, in tiles
.answer
	ld e, 0
.char
	call DialogChoice_Byte
	cp '@'
	jr z, .answer_done
	inc e
	cp '#' ; "POKe": 4 tiles
	jr nz, .char
	inc e
	inc e
	inc e
	jr .char
.answer_done
	ld a, e
	cp d
	jr c, .shorter
	ld d, a
.shorter
	dec b
	jr nz, .answer

	; the box: right-aligned, its bottom just above the text box, two rows per answer
	ld a, d
	cp MAX_CHOICE_LENGTH + 1
	jr c, .fits
	ld a, MAX_CHOICE_LENGTH
.fits
	cpl
	add SCREEN_WIDTH - 2 ; SCREEN_WIDTH - 3 - the longest: borders and the cursor
	ld [wMenuBorderLeftCoord], a
	ld a, SCREEN_WIDTH - 1
	ld [wMenuBorderRightCoord], a
	ld a, TEXTBOX_Y - 1
	ld [wMenuBorderBottomCoord], a
	ld a, c
	add a
	cpl
	add TEXTBOX_Y ; TEXTBOX_Y - 1 - 2 * the count
	ld [wMenuBorderTopCoord], a
	ld a, MENU_BACKUP_TILES
	ld [wMenuFlags], a
	pop hl
	ld a, l
	ld [wMenuDataPointer], a
	ld a, h
	ld [wMenuDataPointer + 1], a
	ld a, 1
	ld [wMenuCursorPosition], a
	ld a, [wScriptBank]
	ld [wMenuDataBank], a
	call PushWindow
.menu
	; the menu engine reads the answers from the mapped bank: the script's
	ld a, [wScriptBank]
	ld hl, VerticalMenu
	call FarCall_hl
	jr nc, .picked
	pop af
	push af
	bit CHOICE_NO_CANCEL_F, a
	jr z, .last
	; B is ignored: show the menu again with the cursor where it was
	ld a, [wMenuCursorY]
	ld [wMenuCursorPosition], a
	jr .menu

.last
	ld a, [wMenuDataItems]
	jr .done

.picked
	ld a, [wMenuCursorY]
.done
	ld [wScriptVar], a
	pop af
	jmp CloseWindow

DialogChoice_Byte:
; a = the byte at wScriptBank:hl, hl + 1
	ld a, [wScriptBank]
	call GetFarByte
	inc hl
	ret

StandingCommand::
; special (the standing macros): the operation, the STANDING_* and a value follow
; the special command.
;	STANDINGOP_ADD: add a signed value (-128 to 127), staying within 0-255
;	STANDINGOP_SET: set it to the value
;	STANDINGOP_GET: wScriptVar = the standing value
;	STANDINGOP_CHECK: wScriptVar = TRUE if it is at least the value, else FALSE
	rst GetScriptByte
	ld b, a ; the operation
	rst GetScriptByte
	ld e, a
	ld d, 0
	rst GetScriptByte
	ld c, a ; the value
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStandings)
	ldh [rSVBK], a
	ld hl, wStandings
	add hl, de
	ld a, b
	assert STANDINGOP_ADD == 0
	and a
	jr z, .add
	dec a
	assert STANDINGOP_SET == 1
	jr z, .set
	dec a
	assert STANDINGOP_GET == 2
	jr z, .get
	assert STANDINGOP_CHECK == 3
	ld a, [hl]
	cp c
	ld a, TRUE
	jr nc, .result
	xor a ; FALSE
	jr .result

.get
	ld a, [hl]
	jr .result

.add
	ld a, c
	bit 7, a
	jr nz, .subtract
	add [hl]
	jr nc, .set_a
	ld a, $ff
	jr .set_a

.subtract
	; a = the value as a signed byte: add it, keeping at least 0
	add [hl]
	jr c, .set_a ; a negative value added without going below 0 carries
	xor a
.set_a
	ld c, a
.set
	ld [hl], c
	jr .restore

.result
	ld [wScriptVar], a
.restore
	pop af
	ldh [rSVBK], a
	ret
