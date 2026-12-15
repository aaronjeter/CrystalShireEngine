; Dialogue choices (engine/events/dialog_choice.asm): the dialogchoice script
; command shows up to MAX_DIALOG_CHOICES answers in a box above the text box.

; choices' flags byte
	const_def
	const CHOICE_NO_CANCEL_F ; B doesn't pick the last answer
DEF CHOICE_NO_CANCEL EQU 1 << CHOICE_NO_CANCEL_F

DEF MAX_DIALOG_CHOICES   EQU 4
DEF MAX_CHOICE_LENGTH    EQU SCREEN_WIDTH - 4 ; tiles: the box needs its borders and the cursor

; Standing values: saved bytes (0-255) for how a character or group regards the
; player, moved by addstanding and read by checkstanding/getstanding. Each game
; names its own (game/constants/standing_constants.asm).
DEF NUM_STANDINGS EQU 8

; StandingCommand's operations (the standing macros)
	const_def
	const STANDINGOP_ADD   ; addstanding
	const STANDINGOP_SET   ; setstanding
	const STANDINGOP_GET   ; getstanding
	const STANDINGOP_CHECK ; checkstanding
