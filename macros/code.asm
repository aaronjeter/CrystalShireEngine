; Syntactic sugar macros

MACRO lb ; r, hi, lo
	ld \1, ((\2) & $ff) << 8 | ((\3) & $ff)
ENDM

MACRO ln ; r, hi, lo
	ld \1, ((\2) & $f) << 4 | ((\3) & $f)
ENDM

; Design patterns

MACRO jumptable
	ld a, [\2]
	ld e, a
	ld d, 0
	ld hl, \1
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl
ENDM

MACRO maskbits
; masks just enough bits to cover values 0 to \1 - 1
; \2 is an optional shift amount
; e.g. "maskbits 26" becomes "and %00011111" (since 26 - 1 = %00011001)
; and "maskbits 3, 2" becomes "and %00001100" (since "maskbits 3" becomes %00000011)
; example usage in rejection sampling:
; .loop
; 	call Random
; 	maskbits 26
; 	cp 26
; 	jr nc, .loop
	assert 0 < (\1) && (\1) <= $100, "bitmask must be 8-bit"
	DEF x = (1 << BITWIDTH((\1) - 1)) - 1
	if _NARG == 2
		DEF x <<= \2
	endc
	and x
ENDM

MACRO smartcp
	IF \1 == 0
		and a
	ELSE
		cp \1
	ENDC
ENDM
	
MACRO cphl16
; arg1: 16 bit register
; arg2: value to compare to
	IF \1 == 0
		ld a, h
		or l
		jp z, .done\@
	ELSE
		ld a, h
		smartcp HIGH(\1)
		jr c, .done\@
		jr nz, .done\@
		ld a, l
		smartcp LOW(\1)
	ENDC
.done\@
ENDM

; Battler slot arithmetic (BATTLER_SLOT_*). Each works on the slot in a.

MACRO slot_partner
; the other slot on its side, in a double battle
	xor 1
ENDM

MACRO slot_opposite
; the slot facing it on the other side
	xor BATTLER_SLOT_ENEMY
ENDM

MACRO slot_side_first
; the first slot of its side
	and BATTLER_SLOT_ENEMY
ENDM

MACRO slot_side
; its side: 0 the player's, 1 the enemy's
	and BATTLER_SLOT_ENEMY
rept BATTLER_SLOT_ENEMY_F
	rrca
endr
ENDM

MACRO slot_bits
; the slot alone, where flags are packed above it
	and BATTLER_SLOT_MASK
ENDM

MACRO slot_same_side_c
; z if it is on the side of the slot in c (a is lost)
	xor c
	and BATTLER_SLOT_ENEMY
ENDM

MACRO vram_wait_di
; Wait until the LCD isn't reading VRAM (modes 0 and 1), with interrupts on while it is; then
; interrupts are off. For a write of a few bytes, followed by ei: a wait with interrupts off
; could hold an LCD interrupt for a whole line. Returns a = 0, z.
.wait\@
	ldh a, [rSTAT]
	and rSTAT_MODE_2 ; set in modes 2 and 3
	jr nz, .wait\@
	di
	ldh a, [rSTAT]
	and rSTAT_MODE_2
	jr z, .ok\@
	ei
	jr .wait\@
.ok\@
ENDM
