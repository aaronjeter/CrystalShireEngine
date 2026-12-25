; The battle screen's background: a gradient down the screen in place of plain white.
; Color 0 of the eight BG palettes is white on the battle screen, and a terrain's tint
; (wFieldTint, shown by ForceUpdateCGBPals) takes its place. The gradient goes one step
; further: wFieldGradientTable points at a color per band of FIELD_GRADIENT_LINES lines, and
; LCDFieldGradient (home/lcd.asm), an LYC interrupt on the line above each band with a color
; of its own, writes that color to the tinted palettes. wFieldTint is the top band's color, so
; a palette update (in VBlank) shows the top of the screen right.
; A palette whose color 0 is not the tint (a move darkens the screen, a fade) is left alone:
; FieldTintPass keeps the list of the tinted ones.
; A per-line effect (LCDGeneric on every HBlank) runs beside it: FieldGradientEffectOn and
; FieldGradientEffectOff, called where such an effect turns the LCD interrupt on and off.
; FadeFieldGradient changes it to another gradient's colors (or to white) over a few frames.

	assert BANK(wFieldGradientState) == BANK(wFieldTint) && BANK(wFieldGradientState) == BANK(wBGPals2)

LoadFieldGradient::
; a = FIELD_SCENE_*: its gradient and tint, shown from the next palette update, and the
; interrupt running.
	ld hl, FieldGradients
	ld bc, FIELD_GRADIENT_BANDS * FIELD_GRADIENT_ENTRY_SIZE
	rst AddNTimes
	ld d, h
	ld e, l
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldGradientState)
	ldh [rSVBK], a
	ld hl, wFieldTint + 1
	ld [hl], 0 ; (off while it changes)
	ld a, e
	ld [wFieldGradientTable], a
	ld a, d
	ld [wFieldGradientTable + 1], a
	ld a, [de]
	ld [wFieldTint], a
	inc de
	ld a, [de]
	ld [hl], a
	ld hl, wFieldGradientState
	ld a, [hl]
	and a
	jr nz, .running
	ld [hl], FIELD_GRADIENT_RUNNING
	call FieldGradient_TakeLCD
	jr .done
.running
	; (the interrupts go on in the new table)
	ld hl, wFieldGradientTable
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call FieldGradient_SetTable
.done
	pop af
	ldh [rSVBK], a
	ret

FieldGradientOff::
; The gradient ends (wFieldTint is the caller's to clear). Preserves bc and de.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldGradientState)
	ldh [rSVBK], a
	ld hl, wFieldGradientState
	ld a, [hl]
	ld [hl], FIELD_GRADIENT_OFF
	cp FIELD_GRADIENT_RUNNING
	jr z, .running
	cp FIELD_GRADIENT_EFFECT
	jr nz, .done
	; a per-line effect goes on alone
	di
	ld a, LOW(LCDGeneric)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDGeneric)
	ldh [hFunctionTargetHi], a
	ld a, 1 << rSTAT_INT_DEFAULT
	ldh [rSTAT], a
	ei
	jr .done
.running
	; (another screen may have taken the interrupt for itself)
	ldh a, [hFunctionTargetLo]
	cp LOW(LCDFieldGradient)
	jr nz, .done
	ldh a, [hFunctionTargetHi]
	cp HIGH(LCDFieldGradient)
	call z, FieldGradient_ReleaseLCD
.done
	pop af
	ldh [rSVBK], a
	ret

FieldGradientEffectOn::
; A per-line effect is about to turn the LCD interrupt on (LCDGeneric on every HBlank). If the
; gradient is running, both go on together from here (LCDFieldGradientEffect).
; Preserves bc and de.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldGradientState)
	ldh [rSVBK], a
	ld hl, wFieldGradientState
	ld a, [hl]
	dec a
	assert FIELD_GRADIENT_RUNNING == 1
	jr nz, .done
	ld [hl], FIELD_GRADIENT_EFFECT
	di
	ld a, LOW(LCDFieldGradientEffect)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDFieldGradientEffect)
	ldh [hFunctionTargetHi], a
	ld a, 1 << rSTAT_INT_LYC | 1 << rSTAT_INT_MODE_0
	ldh [rSTAT], a
	ei
.done
	pop af
	ldh [rSVBK], a
	ret

FieldGradientEffectWX::
; The per-line effect moves the double battle screen's window: LCDDoublesWX takes LCDGeneric's
; place, beside the gradient if that is running. Preserves bc and de.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldGradientState)
	ldh [rSVBK], a
	ld a, [wFieldGradientState]
	cp FIELD_GRADIENT_EFFECT
	ld hl, LCDDoublesWX
	jr nz, .got_handler
	ld hl, LCDFieldGradientEffectWX
.got_handler
	di
	ld a, l
	ldh [hFunctionTargetLo], a
	ld a, h
	ldh [hFunctionTargetHi], a
	ei
	pop af
	ldh [rSVBK], a
	ret

FieldGradientEffectOff::
; The effect has turned the LCD interrupt off: the gradient has it for itself again.
; Preserves bc and de.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldGradientState)
	ldh [rSVBK], a
	ld hl, wFieldGradientState
	ld a, [hl]
	and a
	jr z, .done
	; (also if the gradient had the interrupt to itself: the caller has turned it off)
	ld [hl], FIELD_GRADIENT_RUNNING
	call FieldGradient_TakeLCD
.done
	pop af
	ldh [rSVBK], a
	ret

FieldGradient_TakeLCD:
; (in wFieldGradientState's WRAM bank)
	ld hl, rIE
	res LCD_STAT, [hl]
	ld a, LOW(LCDFieldGradient)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDFieldGradient)
	ldh [hFunctionTargetHi], a
	ld a, 1 << rSTAT_INT_LYC
	ldh [rSTAT], a
	ld hl, rIF
	res LCD_STAT, [hl]
; the next interrupt: the last line of the band the screen is in, for the band below it
; (after the last band: the first, for the next frame)
	ldh a, [rLY]
	cp SCREEN_HEIGHT_PX
	jr c, .visible
	xor a
.visible
	or FIELD_GRADIENT_LINES - 1
	ldh [rLYC], a
	inc a
	cp SCREEN_HEIGHT_PX
	jr c, .got_band
	xor a
.got_band
	push de
	call FieldGradient_LoadEntry
	pop de
; if that line has begun (or the screen is past it by now), its interrupt may not come by
; itself: it is asked for (late, if the line is over)
	ldh a, [rLY]
	cp SCREEN_HEIGHT_PX
	jr nc, .wait_for_it
	ld hl, rLYC
	cp [hl]
	jr c, .wait_for_it
	ld hl, rIF
	set LCD_STAT, [hl]
.wait_for_it
	ld hl, rIE
	set LCD_STAT, [hl]
	ret

FieldGradient_Color:
; hl = where the color is of the band that starts on line a: in its entry of the gradient's
; table, or in wFieldGradientFade (a color per band) while that is the table.
; Preserves bc and de.
	ld hl, wFieldGradientTable + 1
	bit 7, [hl]
	jr nz, .fade
	dec hl
	push de
	ld e, a
	ld d, 0
	ld a, [hli]
	ld h, [hl]
	ld l, a
	assert FIELD_GRADIENT_ENTRY_SIZE == FIELD_GRADIENT_LINES * 2
	add hl, de
	add hl, de
	pop de
	ret

.fade
	assert FIELD_GRADIENT_LINES == 2 * 2
	rrca
	add LOW(wFieldGradientFade)
	ld l, a
	ld h, HIGH(wFieldGradientFade)
	ret nc
	inc h
	ret

FieldGradient_LoadEntry:
; wFieldGradientEntry = the entry of the band that starts on line a: the next interrupt's.
; Preserves bc.
	ld d, a
	call FieldGradient_Color
	bit 7, h
	jr z, FieldGradient_CopyEntry
; wFieldGradientFade has the colors only: every band's interrupt is followed by the next
; band's, on the band's last line (after the last band: the first, for the next frame)
	ld a, [hli]
	ld [wFieldGradientEntry + FIELD_GRADIENT_ENTRY_COLOR], a
	ld a, [hli]
	ld [wFieldGradientEntry + FIELD_GRADIENT_ENTRY_COLOR + 1], a
	ld a, d
	add FIELD_GRADIENT_LINES - 1
	ld [wFieldGradientEntry + FIELD_GRADIENT_ENTRY_LINE], a
	ld a, l
	cp LOW(wFieldGradientFadeEnd)
	jr nz, .got_next
	ld hl, wFieldGradientFade
.got_next
	ld a, l
	ld [wFieldGradientEntry + FIELD_GRADIENT_ENTRY_NEXT], a
	ld a, h
	ld [wFieldGradientEntry + FIELD_GRADIENT_ENTRY_NEXT + 1], a
	ret

FieldGradient_CopyEntry:
; wFieldGradientEntry = the entry at hl (in a table of entries). Preserves bc.
	ld de, wFieldGradientEntry
	assert HIGH(wFieldGradientEntry) == HIGH(wFieldGradientEntry + FIELD_GRADIENT_ENTRY_NEXT + 1)
rept FIELD_GRADIENT_ENTRY_NEXT + 1
	ld a, [hli]
	ld [de], a
	inc e
endr
	ld a, [hl]
	ld [de], a
	ret

FieldGradient_ReleaseLCD:
	ld hl, rIE
	res LCD_STAT, [hl]
	ld a, 1 << rSTAT_INT_DEFAULT
	ldh [rSTAT], a
	ld a, LOW(LCDGeneric)
	ldh [hFunctionTargetLo], a
	ld a, HIGH(LCDGeneric)
	ldh [hFunctionTargetHi], a
	ldh a, [rIF]
	res LCD_STAT, a
	ldh [rIF], a
	ret

FadeFieldGradient::
; a = FIELD_SCENE_* or FIELD_GRADIENT_WHITE: the gradient's colors fade to that one's (to
; white: it stays on, white, for the caller to turn off), in FIELD_GRADIENT_FADE_STEPS steps of
; FIELD_GRADIENT_FADE_FRAMES frames. The bands' colors of each step are in wFieldGradientFade,
; which is the gradient's table while it fades.
; Without the fade if the gradient is off or no palette shows it: the new one is loaded (white:
; nothing).
	call .Start
	ret c
	call DelayFrame
	ld a, 1
.step
	push af
	call .Step
	ld c, FIELD_GRADIENT_FADE_FRAMES
	call DelayFrames
	pop af
	inc a
	cp FIELD_GRADIENT_FADE_STEPS + 1
	jr nz, .step
	; the new gradient's own table
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldGradientState)
	ldh [rSVBK], a
	ld hl, wFieldGradientFadeTo
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, h
	and a
	call nz, FieldGradient_SetTable
	pop af
	ldh [rSVBK], a
	ret

.Start:
; wFieldGradientFadeFrom and wFieldGradientFadeTo = the tables (0: white), wFieldGradientFade =
; the gradient's colors now, and the gradient's table. Carry if there is no fade.
	ld e, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldGradientState)
	ldh [rSVBK], a
	ld a, [wFieldGradientState]
	and a
	jr z, .no_fade
	ld a, [wFieldGradientShow]
	and a
	jr z, .no_fade
	ld hl, 0
	ld a, e
	cp FIELD_GRADIENT_WHITE
	jr z, .got_to
	ld hl, FieldGradients
	ld bc, FIELD_GRADIENT_BANDS * FIELD_GRADIENT_ENTRY_SIZE
	rst AddNTimes
.got_to
	ld a, l
	ld [wFieldGradientFadeTo], a
	ld a, h
	ld [wFieldGradientFadeTo + 1], a
	ld d, h
	ld hl, wFieldGradientTable
	ld a, [hli]
	ld [wFieldGradientFadeFrom], a
	ld c, a
	ld a, [hl]
	ld [wFieldGradientFadeFrom + 1], a
	; the same table: nothing to do
	cp d
	jr nz, .fade
	ld a, [wFieldGradientFadeTo]
	cp c
	jr z, .same
.fade
	xor a
	call .Step
	ld hl, wFieldGradientFade
	call FieldGradient_SetTable
	pop af
	ldh [rSVBK], a
	and a
	ret

.no_fade
	pop af
	ldh [rSVBK], a
	ld a, e
	cp FIELD_GRADIENT_WHITE
	call nz, LoadFieldGradient
	scf
	ret

.same
	pop af
	ldh [rSVBK], a
	scf
	ret

.Step:
; a = the step (0: the old gradient's colors, FIELD_GRADIENT_FADE_STEPS: the new one's): its
; color for each band in wFieldGradientFade (FIELD_GRADIENT_SAME_F: the color of the band above),
; and the first band's as the tint, in wFieldTint and the tinted palettes of wBGPals2.
	ld e, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldGradientState)
	ldh [rSVBK], a
	ld hl, wFieldGradientFadeStep
	ld [hl], e
	assert wFieldGradientFadeFrom + 4 == wFieldGradientFadeFromBand
	ld hl, wFieldGradientFadeFrom
	ld de, wFieldGradientFadeFromBand
rept 4
	ld a, [hli]
	ld [de], a
	inc de
endr
	ld hl, wFieldGradientFadeAbove
	ld a, $ff ; (no color)
	ld [hli], a
	ld [hl], a
	ld hl, wFieldGradientFade
.band
	push hl
	ld hl, wFieldGradientFadeFromBand
	call .BandColor
	ld hl, wFieldGradientFadeChannels
	call .Channels
	push hl
	ld hl, wFieldGradientFadeToBand
	call .BandColor
	pop hl
	call .Channels
	ld hl, wFieldGradientFadeChannels
	ld de, wFieldGradientFadeChannels + 3
rept 3
	call .Blend
endr
; de = the color of the three channels
	ld hl, wFieldGradientFadeChannels
	ld a, [hli]
	ld e, a
	ld a, [hli]
	rrca
	rrca
	rrca
	ld d, a
	and %11100000
	or e
	ld e, a
	ld a, d
	and %00000011
	ld d, a
	ld a, [hl]
	add a
	add a
	or d
	ld d, a
	ld hl, wFieldGradientFadeAbove
	ld a, [hl]
	cp e
	ld [hl], e
	inc hl
	jr nz, .own_color
	ld a, [hl]
	cp d
	jr nz, .own_color
	set FIELD_GRADIENT_SAME_F, d
	jr .got_color
.own_color
	ld [hl], d
.got_color
	pop hl
	; (the interrupt must not read half of it)
	di
	ld a, e
	ld [hli], a
	ld [hl], d
	ei
	ld a, l
	cp LOW(wFieldGradientFade + 1)
	call z, .Tint
	inc hl
	ld a, l
	cp LOW(wFieldGradientFadeEnd)
	jr nz, .band
	pop af
	ldh [rSVBK], a
	ret

.Tint:
; The tint = de, the first band's color. Preserves hl.
	push hl
	ld hl, wFieldTint
	ld a, e
	ld [hli], a
	ld [hl], d
	call FieldGradient_SetBufferColor
	pop hl
	ret

.BandColor:
; de = the band's color in the table hl points to (0: white). The pointer moves on to the next
; band's entry.
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld a, d
	and a
	jr z, .white
	ld a, [de]
	ld c, a
	inc de
	ld a, [de]
	and $7f ; (not FIELD_GRADIENT_SAME_F)
	ld b, a
	ld a, e
	add FIELD_GRADIENT_ENTRY_SIZE - 1
	ld e, a
	adc d
	sub e
	ld [hld], a
	ld [hl], e
	ld d, b
	ld e, c
	ret

.white
	ld de, PALRGB_WHITE
	ret

.Channels:
; [hl] = the color de's red, green and blue. hl moves past them.
	ld a, e
	and %00011111
	ld [hli], a
	ld a, e
	rlca
	rlca
	rlca
	and %00000111
	ld b, a
	ld a, d
	and %00000011
	add a
	add a
	add a
	or b
	ld [hli], a
	ld a, d
	rrca
	rrca
	and %00011111
	ld [hli], a
	ret

.Blend:
; [hl] = the step's blend of the old color's channel at hl and the new one's at de:
; (old * (FIELD_GRADIENT_FADE_STEPS - step) + new * step) / FIELD_GRADIENT_FADE_STEPS, rounded.
; hl and de move on to the next channel.
	assert 31 * FIELD_GRADIENT_FADE_STEPS + FIELD_GRADIENT_FADE_STEPS / 2 < $100
	assert FIELD_GRADIENT_FADE_STEPS == 8
	ld a, [de]
	inc de
	ld c, a
	ld a, [wFieldGradientFadeStep]
	ld b, a
	push de
	ld d, [hl]
	ld a, FIELD_GRADIENT_FADE_STEPS
	sub b
	ld e, a
	ld a, FIELD_GRADIENT_FADE_STEPS / 2
	inc b
	jr .new_next
.new
	add c
.new_next
	dec b
	jr nz, .new
	inc e
	jr .old_next
.old
	add d
.old_next
	dec e
	jr nz, .old
	rrca
	rrca
	rrca
	and %00011111
	ld [hli], a
	pop de
	ret

FieldGradient_SetTable:
; hl = the gradient's table from here on (in wFieldGradientState's WRAM bank). The next
; interrupt's entry is the new table's, for the band below that interrupt's line.
	di
	ld a, l
	ld [wFieldGradientTable], a
	ld a, h
	ld [wFieldGradientTable + 1], a
	ldh a, [rLYC]
	inc a
	cp SCREEN_HEIGHT_PX
	jr c, .visible
	xor a
.visible
	and LOW(-FIELD_GRADIENT_LINES)
	call FieldGradient_LoadEntry
	ei
	ret

MACRO field_gradient_write
; The color de to color 0 of the palettes in wFieldGradientPals. hl = rBGPI. The stack pointer
; reads the list (interrupts are off); 76 cycles.
	ld sp, wFieldGradientPals
rept 4
	pop bc
	ld [hl], c
	inc l
	ld [hl], e
	ld [hl], d
	dec l
	ld [hl], b
	inc l
	ld [hl], e
	ld [hl], d
	dec l
endr
	assert LOW(rBGPD) == LOW(rBGPI) + 1
ENDM

_LCDFieldGradient::
; The LYC interrupt (LCDFieldGradient, which preserves af), on the line above a band with a
; color of its own: that color (wFieldGradientEntry) goes to color 0 of the tinted BG palettes
; (wFieldGradientPals) in this line's HBlank. Then rLYC and wFieldGradientEntry are set for the
; entry's next one.
; While a per-line effect runs, this line's HBlank has no interrupt of its own: LCDGeneric's
; write for the line below is made here.
; It returns early in the line below (code that waits for one line of the screen must see it).
; If rLY is not rLYC, the interrupt is late (interrupts were off): .late.
	push bc
	push de
	push hl
	ldh a, [rHDMA5]
	rla
	jmp nc, .hdma
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldGradientState)
	ldh [rSVBK], a
	assert BANK(wFieldGradientState) == BANK(wLYOverrides)
	ldh a, [rLY]
	ld l, a
	ldh a, [rLYC]
	cp l
	jmp nz, .late
; c = the register a per-line effect writes (0: none), b = its value for the line below
; (LCDGeneric's; LCDDoublesWX's: rWX = hWX - the line's override)
	ldh a, [hLCDCPointer]
	ld c, a
	ld h, HIGH(wLYOverrides)
	ld b, [hl]
	and a
	jr z, .got_effect
	ldh a, [hFunctionTargetLo]
	cp LOW(LCDFieldGradientEffectWX)
	jr nz, .got_effect
	ldh a, [hWX]
	sub b
	ld b, a
	ld c, LOW(rWX)
.got_effect
	ld hl, wFieldGradientEntry
	assert FIELD_GRADIENT_ENTRY_COLOR == 0
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld [wFieldGradientSP], sp
	ld hl, rBGPI
	bit FIELD_GRADIENT_SAME_F, d
	jmp nz, .no_color
	ld a, [wFieldGradientShow]
	and a
	jmp z, .no_color
	or c
	dec a
	jmp nz, .wait_hblank_effect ; (a was TRUE | c)
.wait_hblank
	ldh a, [rSTAT]
	and %11
	jr nz, .wait_hblank
	field_gradient_write
.wrote
	ld hl, wFieldGradientSP
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld sp, hl
; if the next line is being drawn by now (many sprites on this one make its HBlank short, or
; the interrupt came late in the line), the last writes may have been lost: once more, a line
; late
	bit FIELD_GRADIENT_SAME_F, d
	jr nz, .done
	ldh a, [rSTAT]
	and %11
	cp %11
	jr nz, .done
	set FIELD_GRADIENT_SAME_F, d ; (the color's unused bit)
	ld hl, rBGPI
	jr .wait_hblank
.done
; rLYC and wFieldGradientEntry for the entry's next one
	ld hl, wFieldGradientEntry + FIELD_GRADIENT_ENTRY_LINE
	ld a, [hli]
	ldh [rLYC], a
	assert FIELD_GRADIENT_ENTRY_NEXT == FIELD_GRADIENT_ENTRY_LINE + 1
	ld a, [hli]
	ld h, [hl]
	ld l, a
	bit 7, h
	jr nz, .fade_next
	ld de, wFieldGradientEntry
rept FIELD_GRADIENT_ENTRY_NEXT + 1
	ld a, [hli]
	ld [de], a
	inc e
endr
	ld a, [hl]
	ld [de], a
.return
	pop af
	ldh [rSVBK], a
	pop hl
	pop de
	pop bc
	ret

.wait_hblank_effect
	ldh a, [rSTAT]
	and %11
	jr nz, .wait_hblank_effect
	ld a, b
	ldh [c], a
	field_gradient_write
	jr .wrote

.no_color
; nothing but the effect's write, if one runs
	ld a, c
	and a
	jr z, .done
.wait_hblank_effect_only
	ldh a, [rSTAT]
	and %11
	jr nz, .wait_hblank_effect_only
	ld a, b
	ldh [c], a
	jr .done

.fade_next
; hl = the next band's color in wFieldGradientFade (FieldGradient_LoadEntry): its interrupt is
; FIELD_GRADIENT_LINES lines after this one
	ld de, wFieldGradientEntry
	ld a, [hli]
	ld [de], a
	inc e
	ld a, [hli]
	ld [de], a
	inc e
	ldh a, [rLYC]
	add FIELD_GRADIENT_LINES
	cp SCREEN_HEIGHT_PX
	jr c, .got_fade_line
	ld a, FIELD_GRADIENT_LINES - 1
.got_fade_line
	ld [de], a
	inc e
	ld a, l
	cp LOW(wFieldGradientFadeEnd)
	jr nz, .got_fade_next
	ld hl, wFieldGradientFade
.got_fade_next
	ld a, l
	ld [de], a
	inc e
	ld a, h
	ld [de], a
	jr .return

.late
; The next line a write can color: the line below rLY, or the one after it once this line's
; HBlank has begun. It gets its band's color, a line late at most, and the interrupts go on
; from that band's entry.
	ldh a, [rSTAT]
	and %11
	ld a, l
	jr nz, .got_late_line
	inc a
.got_late_line
	inc a
	cp SCREEN_HEIGHT_PX
	jr c, .visible
	xor a ; the first band, for the next frame
.visible
	and LOW(-FIELD_GRADIENT_LINES)
	call FieldGradient_LoadEntry
	ld hl, wFieldGradientEntry
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld a, [wFieldGradientShow]
	and a
	jr z, .late_done
	ld [wFieldGradientSP], sp
	ld hl, rBGPI
.wait_draw
	ldh a, [rSTAT]
	and %11
	dec a
	jr z, .late_write ; VBlank
	cp %11 - 1
	jr nz, .wait_draw
.late_wait_hblank
	ldh a, [rSTAT]
	and %11
	jr nz, .late_wait_hblank
.late_write
	field_gradient_write
	ld hl, wFieldGradientSP
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld sp, hl
.late_done
; if the screen is at the next interrupt's line already, or past it, that interrupt will not
; come by itself: it is asked for, and comes late again. (A line above the one that was
; missed is in the next frame.)
	ldh a, [rLYC]
	ld b, a
	ld a, [wFieldGradientEntry + FIELD_GRADIENT_ENTRY_LINE]
	ld c, a
	cp b
	jmp c, .done
	ldh a, [rLY]
	cp SCREEN_HEIGHT_PX
	jmp nc, .done
	cp c
	jmp c, .done
	ld hl, rIF
	set LCD_STAT, [hl]
	jmp .done

.hdma
; An HBlank DMA is running (_continue_HDMATransfer lets this interrupt in). Its source may be
; in WRAMX, and it reads through the WRAM bank selected when each HBlank starts: that must be
; the interrupted code's bank, not this routine's. So this routine's bank is selected only
; just after an HBlank has started: to read the color, and after the write for the entry's
; next one. The color is written in the next HBlank (a line late), to all eight palettes
; without their list, and only if all eight are tinted. A per-line effect's write is left
; out.
.hdma_hblank
	ldh a, [rSTAT]
	and %11
	cp %10
	jr nc, .hdma_hblank
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldGradientState)
	ldh [rSVBK], a
	ld hl, wFieldGradientEntry
	ld a, [hli]
	ld e, a
	ld d, [hl]
	bit FIELD_GRADIENT_SAME_F, d
	jmp nz, .done
	ld a, [wFieldGradientShow]
	and a
	jmp z, .done
	ld a, [wFieldGradientPals + 7]
	cp 7 * PALETTE_SIZE | 1 << rBGPI_AUTO_INCREMENT
	jmp nz, .done
	pop af
	ldh [rSVBK], a
	ld hl, rBGPI
.hdma_draw
	ldh a, [rSTAT]
	and %11
	dec a
	jr z, .hdma_write ; VBlank
	cp %11 - 1
	jr nz, .hdma_draw
.hdma_wait
	ldh a, [rSTAT]
	and %11
	jr nz, .hdma_wait
.hdma_write
for pal, 8
	ld [hl], pal * PALETTE_SIZE | 1 << rBGPI_AUTO_INCREMENT
	inc l
	ld [hl], e
	ld [hl], d
	dec l
endr
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFieldGradientState)
	ldh [rSVBK], a
	jmp .done

FieldTintPass::
; ForceUpdateCGBPals, with wFieldTint set and its WRAM bank: the tint takes the place of white
; as color 0 of the BG palettes in wBGPals2. Not while every color of every palette is white
; (a blank screen).
; For the gradient: wFieldGradientPals = the tinted palettes (their rBGPI values; the first one
; again in the unused entries), wFieldGradientShow = TRUE if there is one.
	ld hl, wBGPals2
	ld b, 8 * NUM_PAL_COLORS
.blank
	ld a, [hli]
	inc a ; PALRGB_WHITE is $7fff
	jr nz, .not_blank
	ld a, [hli]
	or $80 ; (the unused top bit may be set)
	inc a
	jr nz, .not_blank
	dec b
	jr nz, .blank
	xor a
	ld [wFieldGradientShow], a
	ret

.not_blank
	ld hl, wFieldTint
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld hl, wBGPals2
	ld bc, wFieldGradientPals
	assert HIGH(wBGPals2) == HIGH(wBGPals2 + 8 palettes - 1)
	assert HIGH(wFieldGradientPals) == HIGH(wFieldGradientPals + 8)
.pal
	ld a, [hli]
	cp e
	jr nz, .not_tint
	ld a, [hl]
	cp d
	jr z, .tinted
	ld a, e
.not_tint
	inc a
	jr nz, .next
	ld a, [hl]
	or $80
	inc a
	jr nz, .next
	ld a, d
	ld [hld], a
	ld a, e
	ld [hli], a
.tinted
	; hl = the palette's second byte
	ld a, l
	sub LOW(wBGPals2) + 1
	or 1 << rBGPI_AUTO_INCREMENT
	ld [bc], a
	inc c
.next
	ld a, l
	add PALETTE_SIZE - 1
	ld l, a
	cp LOW(wBGPals2 + 8 palettes)
	jr nz, .pal
	ld hl, wFieldGradientPals
	ld a, c
	sub l
	ld [wFieldGradientShow], a
	ret z
	assert TRUE == 1 ; (any count but 0 would do, except where _LCDFieldGradient takes it for TRUE)
	ld a, TRUE
	ld [wFieldGradientShow], a
	ld d, [hl]
	ld h, b
	ld l, c
.pad
	ld a, l
	cp LOW(wFieldGradientPals + 8)
	jr z, .padded
	ld [hl], d
	inc l
	jr .pad

.padded
; A palette update in the middle of a frame (CopyTilemapAtOnce holds VBlank up until line 127):
; the screen gets the color of the band it is in, and FieldTintRestore puts the tint back in
; wBGPals2 after the update.
	ld a, [wFieldGradientState]
	and a
	ret z
	ldh a, [rLY]
	cp SCREEN_HEIGHT_PX
	ret nc
	and LOW(-FIELD_GRADIENT_LINES)
	call FieldGradient_Color
	ld a, [hli]
	ld e, a
	ld d, [hl]
	res FIELD_GRADIENT_SAME_F, d
	ld a, TRUE
	ld [wFieldGradientMidFrame], a
	; fallthrough
FieldGradient_SetBufferColor:
; Color 0 of the palettes in wFieldGradientPals = de, in wBGPals2.
	ld bc, wFieldGradientPals
.set
	ld a, [bc]
	and PALETTE_SIZE * 7
	add LOW(wBGPals2)
	ld l, a
	ld h, HIGH(wBGPals2)
	ld a, e
	ld [hli], a
	ld [hl], d
	inc c
	ld a, c
	cp LOW(wFieldGradientPals + 8)
	jr nz, .set
	ret

FieldTintRestore::
; ForceUpdateCGBPals, after an update in the middle of a frame (wFieldGradientMidFrame).
	xor a
	ld [wFieldGradientMidFrame], a
	ld hl, wFieldTint
	ld a, [hli]
	ld e, a
	ld d, [hl]
	jr FieldGradient_SetBufferColor

MACRO field_scene
; The text box's r, g, b, then stops from the top down: line, r, g, b, ...
; The field's bands (lines 0 to 95) blend from each stop's color to the next one's; above the
; first stop and below the last, that stop's color. Two stops on neighbouring bands make an
; edge (a horizon). The bands of the first 16 lines all have line 0's color (VBlank can run on
; into the first lines of the frame, so the first change is at line 15).
; An entry per band (FIELD_GRADIENT_ENTRY_SIZE bytes): its color (FIELD_GRADIENT_SAME_F in the
; high byte: the color of the band above), then for the interrupt that writes it, the line of
; the next interrupt and that one's entry: the next band with a color of its own, or the first
; band (on the last line of the frame, for the next frame).
	DEF text_r = \1
	DEF text_g = \2
	DEF text_b = \3
	shift 3
	assert _NARG % 4 == 0 && _NARG > 0
	DEF stops = 0
	rept _NARG / 4
		assert (\1) % FIELD_GRADIENT_LINES == 0
		DEF stop_line_{d:stops} = \1
		DEF stop_r_{d:stops} = \2
		DEF stop_g_{d:stops} = \3
		DEF stop_b_{d:stops} = \4
		DEF stops += 1
		shift 4
	endr
	for band, FIELD_GRADIENT_BANDS
		if band >= FIELD_GRADIENT_FIELD_BANDS
			DEF band_r = text_r
			DEF band_g = text_g
			DEF band_b = text_b
		else
			DEF band_line = 0
			if band >= FIELD_GRADIENT_TOP_BANDS
				DEF band_line = band * FIELD_GRADIENT_LINES
			endc
			DEF stop_a = 0
			for st, stops
				if stop_line_{d:st} <= band_line
					DEF stop_a = st
				endc
			endr
			DEF stop_b = stop_a + 1
			if stop_b == stops || band_line <= stop_line_{d:stop_a}
				DEF band_r = stop_r_{d:stop_a}
				DEF band_g = stop_g_{d:stop_a}
				DEF band_b = stop_b_{d:stop_a}
			else
				DEF blend_n = stop_line_{d:stop_b} - stop_line_{d:stop_a}
				DEF blend_b = band_line - stop_line_{d:stop_a}
				DEF blend_a = blend_n - blend_b
				DEF band_r = (stop_r_{d:stop_a} * blend_a + stop_r_{d:stop_b} * blend_b + blend_n / 2) / blend_n
				DEF band_g = (stop_g_{d:stop_a} * blend_a + stop_g_{d:stop_b} * blend_b + blend_n / 2) / blend_n
				DEF band_b = (stop_b_{d:stop_a} * blend_a + stop_b_{d:stop_b} * blend_b + blend_n / 2) / blend_n
			endc
		endc
		DEF band_color_{d:band} = palred band_r + palgreen band_g + palblue band_b
	endr
	assert HIGH(band_color_0) != 0, "wFieldTint's high byte must not be 0"
	REDEF gradient_start EQUS ".gradient\@"
{gradient_start}:
	DEF band_above = 0
	for band, FIELD_GRADIENT_BANDS
		if band > 0 && band_color_{d:band} == band_color_{d:band_above}
			dw band_color_{d:band} | (1 << (FIELD_GRADIENT_SAME_F + 8))
		else
			dw band_color_{d:band}
		endc
		DEF band_above = band
		DEF next_band = 0
		for other, FIELD_GRADIENT_BANDS - 1, band, -1
			DEF other_above = other - 1
			if band_color_{d:other} != band_color_{d:other_above}
				DEF next_band = other
			endc
		endr
		if next_band == 0
			db SCREEN_HEIGHT_PX - 1
		else
			db next_band * FIELD_GRADIENT_LINES - 1
		endc
		dw {gradient_start} + next_band * FIELD_GRADIENT_ENTRY_SIZE
		ds FIELD_GRADIENT_ENTRY_SIZE - 5, 0
	endr
ENDM


FieldGradients:
; entries correspond to FIELD_SCENE_* constants
	table_width FIELD_GRADIENT_BANDS * FIELD_GRADIENT_ENTRY_SIZE
	; a sky down to a horizon at line 48, the ground below it
	field_scene 31, 31, 29,  12, 23, 26, 31,  44, 31, 28, 25,  48, 22, 27, 18,  92, 28, 30, 23 ; FIELD_SCENE_MORN
	field_scene 31, 31, 29,  12, 19, 26, 31,  44, 26, 30, 31,  48, 21, 27, 17,  92, 27, 31, 22 ; FIELD_SCENE_DAY
	field_scene 28, 29, 31,  12,  7,  9, 17,  40, 12, 14, 22,  44, 15, 17, 24,  48,  9, 12, 13,  92, 12, 15, 15 ; FIELD_SCENE_NITE
	field_scene 31, 30, 27,  12, 15, 15, 24,  28, 22, 17, 22,  32, 24, 18, 21,  44, 30, 23, 16,  48, 18, 16, 14,  92, 23, 20, 16 ; FIELD_SCENE_EVE
	; a wall and a floor
	field_scene 31, 31, 29,  12, 29, 28, 25,  56, 31, 30, 27,  60, 24, 22, 19,  92, 28, 26, 23 ; FIELD_SCENE_BUILDING
	field_scene 30, 30, 29,  12, 14, 13, 15,  52, 20, 19, 20,  56, 17, 15, 14,  92, 23, 21, 19 ; FIELD_SCENE_CAVE
	field_scene 30, 31, 28,  12, 13, 20, 14,  44, 20, 26, 18,  48, 16, 22, 12,  92, 24, 29, 19 ; FIELD_SCENE_FOREST
	; a sky, then water in stripes of two bands
	field_scene 31, 31, 31,  12, 20, 27, 31,  44, 27, 31, 31,  48, 12, 20, 29,  52, 12, 20, 29, \
		56, 14, 22, 30,  60, 14, 22, 30,  64, 13, 21, 29,  68, 13, 21, 29,  72, 15, 23, 30,  76, 15, 23, 30, \
		80, 14, 22, 30,  84, 14, 22, 30,  88, 17, 25, 31,  92, 17, 25, 31 ; FIELD_SCENE_WATER
	field_scene 29, 30, 31,  12, 14, 16, 21,  44, 20, 22, 26,  48, 15, 19, 17,  92, 21, 24, 22 ; FIELD_SCENE_RAIN
	field_scene 31, 31, 28,  12, 22, 28, 31,  40, 31, 30, 22,  44, 31, 31, 25,  48, 25, 28, 15,  92, 30, 31, 22 ; FIELD_SCENE_SUN
	field_scene 31, 30, 27,  12, 24, 20, 14,  44, 29, 25, 18,  48, 22, 18, 12,  92, 28, 24, 17 ; FIELD_SCENE_SANDSTORM
	field_scene 31, 31, 31,  12, 22, 25, 30,  44, 28, 30, 31,  48, 26, 28, 30,  92, 31, 31, 31 ; FIELD_SCENE_SNOW
	; one blend down the field
	field_scene 31, 31, 29,  12, 31, 31, 23,  92, 31, 31, 29 ; FIELD_SCENE_ELECTRIC
	field_scene 30, 31, 29,  12, 26, 31, 25,  92, 30, 31, 29 ; FIELD_SCENE_GRASSY
	field_scene 31, 30, 31,  12, 31, 27, 30,  92, 31, 30, 31 ; FIELD_SCENE_MISTY
	field_scene 30, 30, 31,  12, 28, 26, 31,  92, 30, 30, 31 ; FIELD_SCENE_PSYCHIC
	assert_table_length NUM_FIELD_SCENES
.end
