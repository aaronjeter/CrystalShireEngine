; Enumerate constants

MACRO const_def
	if _NARG >= 1
		DEF const_value = \1
	else
		DEF const_value = 0
	endc
	if _NARG >= 2
		DEF const_inc = \2
	else
		DEF const_inc = 1
	endc
ENDM

MACRO const
	DEF \1 EQU const_value
	DEF const_value += const_inc
ENDM

MACRO shift_const
	DEF \1 EQU 1 << const_value
	const \1_F
ENDM

MACRO const_skip
	if _NARG >= 1
		DEF const_value += const_inc * (\1)
	else
		DEF const_value += const_inc
	endc
ENDM

MACRO const_next
	if (const_value > 0 && \1 < const_value) || (const_value < 0 && \1 > const_value)
		fail "const_next cannot go backwards from {const_value} to \1"
	else
		DEF const_value = \1
	endc
ENDM

MACRO const_align
	DEF align_mask = (1 << (\1)) - 1
	DEF const_value += (align_mask + 1 - (const_value & align_mask)) & align_mask
	assert !(const_value & align_mask)
ENDM

MACRO rb_skip
	if _NARG == 1
		rsset _RS + \1
	else
		rsset _RS + 1
	endc
ENDM

; no_engine_flag NAME: gives an event flag name that engine code uses, but this
; game doesn't, its own bit in the game's scratch range
; (EVENT_SCRATCH_FIRST to EVENT_SCRATCH_END - 1).
MACRO no_engine_flag
	if !DEF(scratch_event_value)
		DEF scratch_event_value = EVENT_SCRATCH_FIRST
	endc
	assert scratch_event_value < EVENT_SCRATCH_END, "no_engine_flag \1: the scratch range is full"
	DEF \1 EQU scratch_event_value
	DEF scratch_event_value += 1
ENDM

; engine_flag_name NAME: fails the build when the game defines no engine flag NAME.
MACRO engine_flag_name
	if !DEF(\1)
		fail "\1 is used by engine code: define it in game/engine_flags.asm with a row in game/engine_flags_table.asm"
	endc
ENDM

; engine_ram LABEL: fails the build when the game's saved RAM has no LABEL.
MACRO engine_ram
	if !DEF(\1)
		fail "\1 is used by engine code: define it in the game's saved RAM (game/save_wram.asm, save_wram_2.asm or save_sram.asm)"
	endc
ENDM

; engine_event NAME: fails the build when the game defines no event flag NAME.
MACRO engine_event
	if !DEF(\1)
		fail "\1 is used by engine code: define it in game/event_flags.asm or no_engine_flag it"
	endc
ENDM
