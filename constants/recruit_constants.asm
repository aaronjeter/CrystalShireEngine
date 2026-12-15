; Recruits (the recruit macro; engine/events/recruit.asm): Pokemon met in the
; overworld that join the player once their need is met.

; recruit's need
	const_def
	const RECRUIT_ASK    ; nothing: it joins when asked
	const RECRUIT_ITEM   ; an item, taken when it joins (parameter: the item)
	const RECRUIT_TYPE   ; a party Pokemon of a type (parameter: the type)
	const RECRUIT_LINE   ; a party Pokemon of its evolution line (parameter: any species of the line)
	const RECRUIT_BATTLE ; beaten in a battle first (parameter: unused, 0)
	const RECRUIT_BADGES ; at least this many badges, from any region (parameter: the count)
	const RECRUIT_EVENT  ; an event flag set (parameter: the flag)
DEF NUM_RECRUIT_NEEDS EQU const_value
DEF RECRUIT_PORTRAIT EQU $80 ; or'd with the need: it talks, with its portrait (openmondialog)

; A gift at level 0 (givepoke, monshop_mon, recruit) comes this many levels under
; the level cap (GetWorldLevelCap), at least level 2
DEF GIFT_CAP_GAP EQU 3
