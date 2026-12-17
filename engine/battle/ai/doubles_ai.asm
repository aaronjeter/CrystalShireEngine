; The doubles AI (double battles phase 6; three foes and two allies since Dec 16, 2026), in
; Battle Core 2 (bank $7e). "Choices" are move + 4 * foe, foe A, B, C being the foes out.
; Each enemy battler scores its moves against each foe with the trainer class's usual
; scoring layers (AIScoreMoves), then a small doubles layer adjusts the move/target pairs:
; - spread moves (BOTH_FOES, ALL_OTHERS) get the average of the foes' scores, -1 for each
;   foe after the first that they would damage;
; - a single-target move that should knock its target out gets -2;
; - a single-target move aimed at a foe that the earlier enemies' moves should knock out this
;   turn gets +DOUBLES_AI_OVERKILL (no overkill; above AI_PLAN's knockout bonus);
; - a damaging move that would do no damage to a foe gets +10 for that foe;
; - a move that also hits this battler's allies (ALL_OTHERS) gets +DOUBLES_AI_ALLY_HIT for
;   each one it would damage, unless it should knock a foe out and leave that ally standing;
; - focus fire: a single-target move that should knock out a foe the earlier enemies' attacks
;   aim at, with those attacks' damage, gets -DOUBLES_AI_FOCUS_BONUS;
; - a single-target move aimed at a foe that may use Protect (seen using Protect or Detect,
;   and didn't use it last turn) gets +DOUBLES_AI_PROTECT_RISK while another foe is out;
; - Protect, Detect and Endure right after this battler used one get +DOUBLES_AI_PROTECT_AGAIN
;   (they would likely fail); Protect and Detect get -DOUBLES_AI_PROTECT_BONUS when a foe
;   should knock this battler out in one hit and an ally is out to act.
; The lowest score wins, with random ties, as in singles.

DEF DOUBLES_AI_SPREAD_BONUS  EQU 1
DEF DOUBLES_AI_KO_BONUS      EQU 2
DEF DOUBLES_AI_OVERKILL      EQU 30 ; above AI_PLAN's knockout bonus (move_plan.asm)
DEF DOUBLES_AI_NO_EFFECT     EQU 10
DEF DOUBLES_AI_ALLY_HIT      EQU 20
DEF DOUBLES_AI_FOCUS_BONUS   EQU 5
DEF DOUBLES_AI_PROTECT_RISK  EQU 2
DEF DOUBLES_AI_PROTECT_AGAIN EQU 30
DEF DOUBLES_AI_PROTECT_BONUS EQU 8
DEF DOUBLES_AI_FAKE_OUT      EQU 5 ; the support moves (DoublesAISupport)
DEF DOUBLES_AI_HELP          EQU 4
DEF DOUBLES_AI_HEAL          EQU 8
DEF DOUBLES_AI_SUPPORT_GOOD  EQU 6
DEF DOUBLES_AI_SUPPORT_BAD   EQU 6

DoublesAIChooseMove:
; The enemy battler in slot c (loaded) chooses its move and target: wCurEnemyMove,
; wCurEnemyMoveNum and BATTLER_LINK_TARGET. A battler locked into a move keeps both.
; Clobbers everything.
	ld a, c
	ld [wDoublesAISelf], a
	farcall CheckEnemyLockedIn
	ret nz

	ld hl, wDoublesAIScores
	ld bc, wDoublesAIFoesEnd - wDoublesAIScores
	ld a, $ff
	ld [wDoublesAIThreat], a
	rst ByteFill
	ld hl, wDoublesAIDamage
	ld bc, wDoublesAIDamageEnd - wDoublesAIDamage
	xor a
	rst ByteFill

; foe A: the opposite slot, or another foe; foes B and C: the others out
	ld a, [wDoublesAISelf]
	slot_opposite
	call DoublesAIIsSlotEmpty
	jr z, .got_foe_a
	farcall FirstOtherSlot
	ret c ; no foe out
.got_foe_a
	ld hl, wDoublesAIFoes
	ld [hli], a
	farcall OtherSideSlots
	ld a, b
	call DoublesAIIsSlotEmpty
	jr nz, .no_next_foe
	ld [hli], a
.no_next_foe
	ld a, c
	call DoublesAIIsSlotEmpty
	jr nz, .got_foes
	ld [hl], a
.got_foes

; score against each foe
	xor a
.foe_loop
	ld [wDoublesAIBase], a
	call DoublesAIChoiceFoe
	cp $ff
	jr z, .scored
	call DoublesAIScoreFoe
	ld a, [wDoublesAIBase]
	add NUM_MOVES
	cp NUM_DOUBLES_AI_CHOICES
	jr nz, .foe_loop
.scored
	call DoublesAINoEffect
	call DoublesAITargetTypes
	call DoublesAIAllyHits
	call DoublesAIOwnProtect
	call DoublesAISupport
	call DoublesAIPick

; set the choice: wCurEnemyMove(Num) and the target
	ld a, c
	and NUM_MOVES - 1
	ld [wCurEnemyMoveNum], a
	ld e, a
	ld d, 0
	ld hl, wEnemyMonMoves
	add hl, de
	ld a, [hl]
	ld [wCurEnemyMove], a
	ld a, c
	call DoublesAIChoiceFoe
	ld b, a ; the foe's slot
	call DoublesAISlotMask
	ld [wEnemyBattlerLinks + BATTLER_LINK_TARGET], a

; a move that helps an ally (Heal Pulse, Coaching...) is for that ally
	push bc
	call AISupportMoveAlly
	ld a, c
	pop bc
	jr c, .not_ally
	call DoublesAISlotMask
	ld [wEnemyBattlerLinks + BATTLER_LINK_TARGET], a
	ret
.not_ally

; a single-target move that should knock its target out, by itself or with the earlier
; enemies' attacks: the next enemies leave that foe be
	ld a, c
	and NUM_MOVES - 1
	call DoublesAIMoveBit
	ld hl, wDoublesAIUntargeted
	and [hl]
	ret nz
	ld hl, wDoublesAIKOs
	call DoublesAITestChoice
	jr nz, .doomed
	ld hl, wDoublesAIFocus
	call DoublesAITestChoice
	jr z, .plan
.doomed
	ld a, b
	call DoublesAISlotMask
	ld hl, wDoublesAIDoomed
	or [hl]
	ld [hl], a
	ret

.plan
; a single-target attack that won't: its damage is added to the planned damage on its target
	push bc
	ld hl, wDoublesAIDamage
	ld b, 0
	add hl, bc
	ld a, [hl]
	pop bc
	ld c, b
	ld b, 0
	ld hl, wDoublesAIPlan
	add hl, bc
	add [hl]
	jr nc, .plan_ok
	ld a, $ff
.plan_ok
	ld [hl], a
	ret

DoublesAIChoiceFoe:
; a = choice -> a = its foe's slot ($ff: none). Preserves bc, de and hl.
	push hl
	rrca
	rrca
	assert NUM_MOVES == 4
	and %11
	add LOW(wDoublesAIFoes)
	ld l, a
	adc HIGH(wDoublesAIFoes)
	sub l
	ld h, a
	ld a, [hl]
	pop hl
	ret

DoublesAITestChoice:
; nz if choice c's bit is set in the flags at hl (wDoublesAIHits, KOs, Focus). Preserves bc
; and de.
	ld a, c
	call DoublesAIChoiceBit
	and [hl]
	ret

DoublesAIChoiceBit:
; a = choice, hl = flags -> hl = the byte, a = the bit. Preserves bc and de.
	cp 8
	jr c, DoublesAIMoveBit
	inc hl
	sub 8
	; fallthrough

DoublesAIMoveBit:
; a = 1 << a (0-7). Preserves bc, de and hl.
	push bc
	inc a
	ld b, a
	xor a
	scf
.bit_loop
	rla
	dec b
	jr nz, .bit_loop
	pop bc
	ret

DoublesAISlotMask:
; a = 1 << slot a. Preserves bc, de and hl.
	slot_bits
	jr DoublesAIMoveBit

DoublesAIIsSlotEmpty:
; nz if slot a has no battler. Preserves a, bc, de and hl.
	push bc
	ld c, a
	call DoublesAISlotMask
	ld b, a
	ld a, [wEmptyBattlerSlots]
	and b
	ld a, c
	pop bc
	ret

DoublesAICountFoes:
; a = how many foes' bits are set for move c in the flags at hl (z if none). Preserves bc
; and de.
	push bc
	ld a, c
	call DoublesAIMoveBit
	ld b, a ; foe A, foe C
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld c, 0
	and b
	jr z, .not_a
	inc c
.not_a
	ld a, h
	and b
	jr z, .not_c
	inc c
.not_c
	swap b
	ld a, l
	and b
	jr z, .not_b
	inc c
.not_b
	ld a, c
	and a
	pop bc
	ret

DoublesAIScoreAddr:
; hl = choice a's score. Preserves bc and de.
	add LOW(wDoublesAIScores)
	ld l, a
	adc HIGH(wDoublesAIScores)
	sub l
	ld h, a
	ret

DoublesAIAdjust:
; [hl] += d (signed), within 0..$fe; $ff (not a choice) stays. Preserves bc, de and hl.
	ld a, [hl]
	cp $ff
	ret z
	bit 7, d
	jr nz, .minus
	add d
	jr c, .cap
	cp $ff
	jr c, .store
.cap
	ld a, $fe
	jr .store
.minus
	add d
	jr c, .store ; no borrow
	xor a
.store
	ld [hl], a
	ret

DoublesAIMoveDamage:
; wCurDamage = the damage of wEnemyMoveStruct's move on the battler in the player's area (a
; triple battle's spread moves do less); z if none. Clobbers everything.
; (0 against an ability that makes the target immune or absorbs it: AIDamageCalc)
	farcall AIDamageCalc
	farcall AISpreadDamage
	ld hl, wCurDamage
	ld a, [hli]
	or [hl]
	ret

DoublesAIScoreFoe:
; Load the player's battler in slot a and score the loaded enemy's moves against it into
; wDoublesAIScores + [wDoublesAIBase] ($fe at most), with its bits in wDoublesAIHits,
; wDoublesAIKOs and wDoublesAIFocus, each move's damage in wDoublesAIDamage, its threat in
; wDoublesAIThreat and whether it may Protect in wDoublesAIGuarded. wDoublesAIDamaging gets
; the damaging moves.
	farcall SwapInBattlerSlot
	farcall AIScoreMoves
	ld a, [wDoublesAIBase]
	call DoublesAIScoreAddr
	ld d, h
	ld e, l
	ld hl, wEnemyAIMoveScores
	ld c, NUM_MOVES
.copy
	ld a, [hli]
	cp $ff
	jr nz, .copy_ok
	dec a
.copy_ok
	ld [de], a
	inc de
	dec c
	jr nz, .copy

; the fewest hits a foe needs to knock this enemy out
	xor a
	ld [wSAIPredicted], a
	call SAI_PrepareLearnset
	call SAI_ScoreActive
	ld a, [wSAIHitsTaken]
	ld hl, wDoublesAIThreat
	cp [hl]
	jr nc, .threat_done
	ld [hl], a
.threat_done

; a foe that may Protect: seen using Protect or Detect, and didn't use it last turn
	ld a, [wPlayerProtectCount]
	and a
	jr nz, .guard_done
	ld hl, wPlayerUsedMoves
	ld b, NUM_MOVES
.guard_loop
	ld a, [hli]
	and a
	jr z, .guard_done
	push hl
	ld l, a
	ld a, MOVE_EFFECT
	call GetMoveAttribute
	pop hl
	cp EFFECT_PROTECT
	jr z, .guarded
	dec b
	jr nz, .guard_loop
	jr .guard_done

.guarded
	ld a, [wDoublesAIBase]
	rrca
	rrca
	call DoublesAIMoveBit
	ld hl, wDoublesAIGuarded
	or [hl]
	ld [hl], a
.guard_done

; damage of each move against this foe
	ld c, 0
.damage_loop
	push bc
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	jr z, .next
	ld de, wEnemyMoveStruct
	call GetMoveData
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jr z, .next
	ld hl, sp + 0 ; c of the pushed bc: the move
	ld a, [hl]
	call DoublesAIMoveBit
	ld hl, wDoublesAIDamaging
	or [hl]
	ld [hl], a
	; drawn away by the foe's ally (Lightning Rod, Storm Drain)
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	ld e, a
	ld a, [wAreaSlots]
	ld d, a
	farcall RedirectTargetSlot
	cp d
	jr nz, .next
	call DoublesAIMoveDamage
	jr z, .next
	; its damage, halved and capped, for the next enemies' focus fire
	ld hl, sp + 0 ; c of the pushed bc: the move
	ld a, [wDoublesAIBase]
	add [hl]
	ld e, a
	ld d, 0
	ld hl, wDoublesAIDamage
	add hl, de
	ld a, [wCurDamage]
	ld d, a
	ld a, [wCurDamage + 1]
	srl d
	rra
	inc d
	dec d
	jr z, .halved
	ld a, $ff
.halved
	ld [hl], a
	ld de, wDoublesAIHits
	call .SetBit
	; knocks it out: damage >= HP
	ld a, [wCurDamage]
	ld b, a
	ld a, [wBattleMonHP]
	cp b
	jr c, .ko
	jr nz, .not_ko
	ld a, [wCurDamage + 1]
	ld b, a
	ld a, [wBattleMonHP + 1]
	cp b
	jr z, .ko
	jr nc, .not_ko
.ko
	ld de, wDoublesAIKOs
	call .SetBit
	jr .next

.not_ko
	; with the earlier enemies' planned attacks on this foe, it should knock it out
	call .FocusKO
	jr nc, .next
	ld de, wDoublesAIFocus
	call .SetBit
.next
	pop bc
	inc c
	ld a, c
	cp NUM_MOVES
	jmp nz, .damage_loop
	ret

.FocusKO:
; Carry if earlier enemies' attacks aim at this foe and wCurDamage plus their damage
; (wDoublesAIPlan) is at least its HP.
	ld a, [wDoublesAIBase]
	call DoublesAIChoiceFoe
	ld c, a
	ld b, 0
	ld hl, wDoublesAIPlan
	add hl, bc
	ld a, [hl]
	and a
	ret z ; no carry
	ld l, a
	ld h, 0
	add hl, hl
	ld a, [wCurDamage]
	ld d, a
	ld a, [wCurDamage + 1]
	ld e, a
	add hl, de
	; HP - the combined damage
	ld a, [wBattleMonHP + 1]
	sub l
	ld e, a
	ld a, [wBattleMonHP]
	sbc h
	ret c ; HP < the combined damage
	or e
	ret nz ; no carry: HP > the combined damage
	scf
	ret

.SetBit:
; Set the bit of the move being checked (c of the bc pushed by the loop) against this foe in
; the flags at de. Clobbers a and hl.
	ld hl, sp + 2
	ld a, [wDoublesAIBase]
	add [hl]
	ld h, d
	ld l, e
	call DoublesAIChoiceBit
	or [hl]
	ld [hl], a
	ret

DoublesAINoEffect:
; A damaging move that would do no damage to a foe (type immunity, Levitate...): +10 for
; that choice, as AI_Basic dismisses a move.
	lb bc, 0, 0
.loop
	ld a, c
	and NUM_MOVES - 1
	call DoublesAIMoveBit
	ld hl, wDoublesAIDamaging
	and [hl]
	jr z, .next
	ld hl, wDoublesAIHits
	call DoublesAITestChoice
	jr nz, .next
	ld a, c
	call DoublesAIScoreAddr
	ld d, DOUBLES_AI_NO_EFFECT
	call DoublesAIAdjust
.next
	inc c
	ld a, c
	cp NUM_DOUBLES_AI_CHOICES
	jr nz, .loop
	ret

DoublesAIAllyHits:
; The moves that hit everyone else (ALL_OTHERS) hit this battler's allies too: one gets
; +DOUBLES_AI_ALLY_HIT for each ally it would damage, unless it should knock a foe out and
; leave that ally standing. No damage: its type or ability (AIDamageCalc), Telepathy, or the
; Protect or Detect it has already chosen this turn (an enemy knows the earlier ones' moves).
	ld a, [wDoublesAISelf]
	farcall OtherSideSlots
	push bc
	ld a, b
	call .Ally
	pop bc
	ld a, c
	; fallthrough

.Ally:
; the ally in slot a
	call DoublesAIIsSlotEmpty
	ret nz
	farcall CrossLoadAlly ; it's in the player's area
	ld c, 0
.loop
	push bc
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	jr z, .next
	ld b, a
	farcall GetMoveTarget
	cp MOVE_TARGET_ALL_OTHERS
	jr nz, .next
	ld a, b
	ld de, wEnemyMoveStruct
	call GetMoveData
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jr z, .next
	ld a, ABILITY_MOLD_BREAKER
	ld hl, wEnemyMonAbility
	call HasAbilityAt
	jr z, .no_telepathy
	ld a, ABILITY_TELEPATHY
	ld hl, wBattleMonAbility
	call HasAbilityAt
	jr z, .next
.no_telepathy
	ld a, [wAreaSlots] ; the ally: has it chosen already?
	ld hl, wDoublesAISelf
	cp [hl]
	jr nc, .no_protect
	ld a, [wCurPlayerMove] ; (the ally's variables are the player area's)
	and a
	jr z, .no_protect
	ld l, a
	ld a, MOVE_EFFECT
	call GetMoveAttribute
	cp EFFECT_PROTECT
	jr z, .next
.no_protect
	call DoublesAIMoveDamage
	jr z, .next
	; it knocks a foe out
	pop bc
	push bc
	ld hl, wDoublesAIKOs
	call DoublesAICountFoes
	jr z, .penalty
	; and the ally has more HP than the damage
	ld hl, wCurDamage + 1
	ld a, [wBattleMonHP + 1]
	sub [hl]
	ld e, a
	dec hl
	ld a, [wBattleMonHP]
	sbc [hl]
	jr c, .penalty
	or e
	jr nz, .next
.penalty
	ld d, DOUBLES_AI_ALLY_HIT
	ld a, c
	call DoublesAIScoreAddr
	call DoublesAIAdjust
.next
	pop bc
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .loop
	farjp EndCrossLoad

DoublesAITargetTypes:
; Fold each move's scores by its target type (spread, single target or none), then apply the
; KO and overkill adjustments.
	ld c, 0
.loop
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	jr z, .no_move
	farcall GetMoveTarget
	and a ; MOVE_TARGET_SELECTED
	jr z, .single
	cp MOVE_TARGET_BOTH_FOES
	jr z, .spread
	cp MOVE_TARGET_ALL_OTHERS
	jr z, .spread
	cp MOVE_TARGET_RANDOM_FOE
; not aimed at a foe: one choice, scored against foe A
	jr nz, .one_choice
; Thrash and the like: the target is random, so the average, as one choice
	call .Average
.one_choice
	call .Untargeted
	jr .next

.no_move
	ld a, c
	call DoublesAIScoreAddr
	ld [hl], $ff
	call .Untargeted
	jr .next

.spread
	call .Average
	jr nz, .single ; only foe A is out: it's a single-target move against it
	; a bonus for each foe after the first that it damages
	ld hl, wDoublesAIHits
	call DoublesAICountFoes
	jr z, .no_bonus
	cpl
	add 2 ; 1 - a
	assert DOUBLES_AI_SPREAD_BONUS == 1
	ld d, a
	ld a, c
	call DoublesAIScoreAddr
	call DoublesAIAdjust
.no_bonus
	call .Untargeted
	jr .next

.single
	push bc
	ld b, BATTLER_SIDE_SLOTS
.adjust_loop
	call .AdjustChoice
	ld a, c
	add NUM_MOVES
	ld c, a
	dec b
	jr nz, .adjust_loop
	pop bc
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .loop
	ret

.Untargeted:
; Move c is one choice: the scores against foes B and C are dropped. Preserves bc.
	ld a, c
	add NUM_MOVES
	call DoublesAIScoreAddr
	ld [hl], $ff
	ld de, NUM_MOVES
	add hl, de
	ld [hl], $ff
	ld a, c
	call DoublesAIMoveBit
	ld hl, wDoublesAIUntargeted
	or [hl]
	ld [hl], a
	ret

.Average:
; Move c's score against foe A = the average of the foes' scores. nz if only foe A is out.
; Preserves bc.
	ld a, [wDoublesAIFoes + 1]
	cp $ff
	jr nz, .more_foes
	and a ; nz
	ret

.more_foes
	ld a, c
	call DoublesAIScoreAddr
	push hl
	ld a, [hl]
	ld de, NUM_MOVES
	add hl, de
	add [hl]
	ld e, a
	ld a, [wDoublesAIFoes + 2]
	inc a
	ld a, e
	jr nz, .three
	rra ; carry in, so no overflow
	; (inc doesn't change the carry)
	jr .got_average

.three
	push bc
	ld b, 0
	jr nc, .no_carry_1
	inc b
.no_carry_1
	ld de, NUM_MOVES
	add hl, de
	add [hl]
	jr nc, .no_carry_2
	inc b
.no_carry_2
	; ba / 3
	ld e, -1
.divide
	inc e
	sub 3
	jr nc, .divide
	dec b
	bit 7, b
	jr z, .divide
	ld a, e
	pop bc
.got_average
	pop hl
	ld [hl], a
	xor a ; z
	ret

.AdjustChoice:
; Single-target choice c: the KO and focus bonuses, the Protect risk and the overkill
; penalty. Preserves bc.
	ld hl, wDoublesAIKOs
	call DoublesAITestChoice
	ld d, -DOUBLES_AI_KO_BONUS
	jr nz, .got_bonus
	; focus fire: with the earlier enemies' attacks, it should knock the foe out
	ld hl, wDoublesAIFocus
	call DoublesAITestChoice
	ld d, -DOUBLES_AI_FOCUS_BONUS
	jr nz, .got_bonus
	ld d, 0
.got_bonus
	ld a, c
	call DoublesAIScoreAddr
	call DoublesAIAdjust
	; a foe that may Protect, while another foe is out: the attack may be blocked
	ld a, [wDoublesAIFoes + 1]
	cp $ff
	jr z, .no_guard
	ld a, c
	rrca
	rrca
	and %11
	call DoublesAIMoveBit
	ld d, a
	ld a, [wDoublesAIGuarded]
	and d
	ld d, DOUBLES_AI_PROTECT_RISK
	call nz, DoublesAIAdjust
.no_guard
	; aimed at a doomed foe?
	ld a, c
	call DoublesAIChoiceFoe
	cp $ff
	ret z
	call DoublesAISlotMask
	ld d, a
	ld a, [wDoublesAIDoomed]
	and d
	ret z
	ld d, DOUBLES_AI_OVERKILL
	jmp DoublesAIAdjust

DoublesAIOwnProtect:
; Protect, Detect and Endure: +DOUBLES_AI_PROTECT_AGAIN right after this battler used one.
; Protect and Detect otherwise: -DOUBLES_AI_PROTECT_BONUS when a foe should knock this
; battler out in one hit (wDoublesAIThreat) and an ally is out to act.
	ld c, 0
.loop
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	ret z
	ld l, a
	ld a, MOVE_EFFECT
	call GetMoveAttribute
	ld e, a ; the effect
	ld hl, wDoublesAIScores
	add hl, bc
	ld a, e
	cp EFFECT_ENDURE
	jr z, .protect
	cp EFFECT_PROTECT
	jr nz, .next
.protect
	ld a, [wEnemyProtectCount]
	and a
	jr z, .fresh
	ld d, DOUBLES_AI_PROTECT_AGAIN
	jr .adjust

.fresh
	ld a, e
	cp EFFECT_PROTECT
	jr nz, .next
	ld a, [wDoublesAIThreat]
	cp 2
	jr nc, .next
	ld a, [wDoublesAISelf]
	farcall FirstOtherSlot
	jr c, .next
	ld d, -DOUBLES_AI_PROTECT_BONUS
.adjust
	call DoublesAIAdjust
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .loop
	ret

DoublesAISupport:
; The support moves (move_effects/support_moves.asm), on top of the singles layers
; (AI_Redundant, AI_Smart_FakeOut). Each adjusts its move's scores against every foe. "The
; partner": any ally it fits; Heal Pulse and Follow Me look at the one lowest on HP:
; - Fake Out on this battler's first move since it came in: -DOUBLES_AI_FAKE_OUT;
; - Helping Hand: +DOUBLES_AI_SUPPORT_BAD if this battler has a move that should knock a foe
;   out, else -DOUBLES_AI_HELP if the partner knows a damaging move;
; - Follow Me, Rage Powder: -DOUBLES_AI_SUPPORT_GOOD if the partner is below half HP and
;   this battler isn't, else +DOUBLES_AI_SUPPORT_BAD;
; - Wide Guard: -DOUBLES_AI_SUPPORT_GOOD if a foe on the field was seen using a spread move,
;   else +DOUBLES_AI_NO_EFFECT;
; - Heal Pulse: -DOUBLES_AI_HEAL if the partner is below half HP, else +DOUBLES_AI_SUPPORT_BAD.
	ld c, 0
.loop
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	ret z
	ld l, a
	ld a, MOVE_EFFECT
	call GetMoveAttribute
	push bc
	call .Delta ; d = the change (signed), 0: none
	pop bc
	ld a, d
	and a
	jr z, .next
	ld a, c
	call DoublesAIScoreAddr
	ld b, BATTLER_SIDE_SLOTS
.foe_loop
	call DoublesAIAdjust
	ld a, l
	add NUM_MOVES
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	dec b
	jr nz, .foe_loop
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .loop
	ret

.Delta:
; a = the move's effect -> d = its score change
	ld d, 0
	cp EFFECT_FAKE_OUT
	jr z, .fake_out
	cp EFFECT_HELPING_HAND
	jr z, .helping_hand
	cp EFFECT_FOLLOW_ME
	jr z, .follow_me
	cp EFFECT_WIDE_GUARD
	jr z, .wide_guard
	cp EFFECT_COACHING
	jr z, .coaching
	cp EFFECT_AROMATIC_MIST
	jr z, .aromatic_mist
	cp EFFECT_HEAL_PULSE
	ret nz
; Heal Pulse
	call AISupportPartnerHP
	jr c, .bad
	cp 2
	jr nz, .bad
	ld d, -DOUBLES_AI_HEAL
	ret

.coaching
; for an ally that attacks
	call AISupportPartnerAttacks
	jr z, .bad
	ld d, -DOUBLES_AI_HELP
	ret

.aromatic_mist
; for an ally that is out
	call AISupportPartner
	jr c, .bad
	dec d
	ret

.fake_out
	ld a, [wEnemyTurnsTaken]
	and a
	ret nz
	ld d, -DOUBLES_AI_FAKE_OUT
	ret

.helping_hand
	ld hl, wDoublesAIKOs
	ld a, [hli]
	or [hl]
	jr nz, .bad
	call AISupportPartnerAttacks
	ret z
	ld d, -DOUBLES_AI_HELP
	ret

.follow_me
	call AISupportPartnerHP
	jr c, .bad
	cp 2
	jr nz, .bad
	; this battler: at least half HP
	ld hl, wEnemyMonHP
	ld a, [hli]
	ld b, a
	ld c, [hl]
	sla c
	rl b ; HP * 2
	ld hl, wEnemyMonMaxHP
	ld a, b
	cp [hl]
	jr c, .bad
	jr nz, .good
	inc hl
	ld a, c
	cp [hl]
	jr c, .bad
.good
	ld d, -DOUBLES_AI_SUPPORT_GOOD
	ret

.wide_guard
	call AISupportSeenSpread
	ld d, DOUBLES_AI_NO_EFFECT
	ret z
	ld d, -DOUBLES_AI_SUPPORT_GOOD
	ret

.bad
	ld d, DOUBLES_AI_SUPPORT_BAD
	ret

DoublesAIPick:
; c = the choice with the lowest score, random among ties.
	ld hl, wDoublesAIScores
	lb bc, NUM_DOUBLES_AI_CHOICES, $ff
.min_loop
	ld a, [hli]
	cp c
	jr nc, .not_lower
	ld c, a
.not_lower
	dec b
	jr nz, .min_loop
	ld b, c ; the lowest score
	; d = the random number's mask: 8 choices against one or two foes
	ld d, 2 * NUM_MOVES - 1
	ld a, [wDoublesAIFoes + 2]
	inc a
	jr z, .random
	ld d, 4 * NUM_MOVES - 1
.random
	call Random
	and d
	cp NUM_DOUBLES_AI_CHOICES
	jr nc, .random
	ld c, a
	call DoublesAIScoreAddr
	ld a, [hl]
	cp b
	jr nz, .random
	ret
