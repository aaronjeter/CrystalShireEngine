; The pick-one screen (engine/menus/pick_one.asm): the player chooses one of up to
; MAX_PICK_OPTIONS Pokemon or items.

; pickone options' mode byte
	const_def
	const PICK_MONS  ; a big picture of the highlighted one, a row of menu icons
	const PICK_ITEMS ; item pictures side by side (cards, or a row past PICK_MAX_CARDS)

; pickone options' flags byte
	const_def
	const PICK_NO_CANCEL_F ; B doesn't cancel
	const PICK_RETURN_ID_F ; wScriptVar = the chosen option's 8-bit ID, not its number
DEF PICK_NO_CANCEL EQU 1 << PICK_NO_CANCEL_F
DEF PICK_RETURN_ID EQU 1 << PICK_RETURN_ID_F

DEF MAX_PICK_OPTIONS EQU 6 ; BG palettes: text, the big picture and one per option
DEF PICK_MAX_CARDS   EQU 4 ; item cards 5 tiles wide; more items go in a row of pictures
