; Support moves for double battles (Dec 6, 2026; claude/support-moves.md in the project):
; Helping Hand, Follow Me, Rage Powder, Wide Guard, Heal Pulse, and Fake Out.
; In "Effect Commands 2" (bank $7e), behind the BattleCommand_* stubs in effect_commands.asm.
;
; "The partner" is the other battler on the user's side. Helping Hand and Follow Me set
; per-battler bits (SUBSTATUS_HELPED, SUBSTATUS_CENTER) that DoublesTurnStart clears, Wide
; Guard a per-side bit (SCREENS_WIDE_GUARD) that ClearWideGuard clears at the start of each
; turn, and Heal Pulse heals its target: the ally by default, loaded as the target
; (CrossLoadAlly).

SupportAllySlot:
; c = the ally that a move of hBattleTurn's battler helps: the one it was aimed at
; (BATTLER_LINK_TARGET; a triple battle's target menu) if that's an ally that is out, else
; its first ally out. Carry in a single battle or with no ally out. Preserves de and hl.
	ld a, [wDoubleBattle]
	and a
	scf
	ret z
	push hl
	call SupportUserSlot
	ld b, a
	ld hl, wPlayerBattlerLinks + BATTLER_LINK_TARGET
	ldh a, [hBattleTurn]
	and a
	jr z, .got_links
	ld hl, wEnemyBattlerLinks + BATTLER_LINK_TARGET
.got_links
	ld a, [hl]
	pop hl
	; the slot of the lowest bit set
	and a
	jr z, SupportPartnerSlot
	ld c, -1
.bit
	inc c
	rrca
	jr nc, .bit
	ld a, c
	cp b
	jr z, SupportPartnerSlot
	xor b
	and BATTLER_SLOT_ENEMY
	jr nz, SupportPartnerSlot ; a foe
	call SupportSlotEmpty
	ret nc
	; fallthrough

SupportPartnerSlot:
; c = the slot of the first ally out of hBattleTurn's battler (in a double battle, its
; partner). Carry in a single battle or if no ally is out. Preserves de and hl.
	ld a, [wDoubleBattle]
	and a
	scf
	ret z
	call SupportUserSlot
	farcall FirstOtherSlot
	ld c, a
	ret

SupportUserSlot:
; a = the slot of hBattleTurn's battler. Preserves bc, de and hl.
	push hl
	ld hl, wAreaSlots
	ldh a, [hBattleTurn]
	and a
	jr z, .got_area
	inc hl
.got_area
	ld a, [hl]
	pop hl
	ret

SupportSlotEmpty:
; Carry if slot c has no battler. Preserves bc, de and hl.
	push bc
	ld a, c
	call SupportSlotMask
	ld b, a
	ld a, [wEmptyBattlerSlots]
	and b
	pop bc
	ret z
	scf
	ret

SupportSlotMask:
; a = 1 << (slot a). Preserves bc, de and hl.
	push bc
	slot_bits
	ld b, a
	ld a, 1
	jr z, .done
.loop
	add a
	dec b
	jr nz, .loop
.done
	pop bc
	ret

SupportFail:
	farcall AnimateFailedMove
	farjp PrintButItFailed

; ---------------------------------------------------------------- Helping Hand

_BattleCommand_HelpingHand:
; The partner's damaging moves do 1.5x this turn (SUBSTATUS_HELPED; BattleCommand_DamageCalc).
; In a triple battle, the ally it was aimed at (SupportAllySlot).
; Fails in a single battle, with no partner, or if the partner already acted this turn.
	call SupportAllySlot
	jr c, SupportFail
	ld a, c
	call SupportSlotMask
	ld hl, wDoublesActed
	and [hl]
	jr nz, SupportFail
	ld hl, BSLOT_SUBSTATUS + 4
	ld b, 1 << SUBSTATUS_HELPED
	call SupportOrBattlerVar
	farcall AnimateCurrentMove
	ld hl, HelpingHandText
	jmp StdBattleTextbox

SupportOrBattlerVar:
; Field hl (BSLOT_*) of the battler in slot c |= b. Preserves bc.
	farcall BattlerVarAddress ; hl, a = its WRAM bank
	ld d, a
	ldh a, [rSVBK]
	ld e, a
	ld a, d
	ldh [rSVBK], a
	ld a, [hl]
	or b
	ld [hl], a
	ld a, e
	ldh [rSVBK], a
	ret

; ---------------------------------------------------------------- Follow Me, Rage Powder

_BattleCommand_FollowMe:
; Follow Me and Rage Powder: foes' single-target moves hit the user for the rest of the turn
; (SUBSTATUS_CENTER; FollowMeRedirect). The partner stops being the center if it was.
; Fails in a single battle or with no partner.
	call SupportPartnerSlot
	jmp c, SupportFail
	call SupportUserSlot
	farcall OtherSideSlots
	push bc
	ld c, b
	call .not_center
	pop bc
	call .not_center
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	set SUBSTATUS_CENTER, [hl]
	farcall AnimateCurrentMove
	ld hl, CenterOfAttentionText
	jmp StdBattleTextbox

.not_center
; the ally in slot c, if there is one
	call SupportSlotEmpty
	ret c
	ld hl, BSLOT_SUBSTATUS + 4
	ld b, ~(1 << SUBSTATUS_CENTER)
	farjp AndBattlerVar

FollowMeRedirect::
; DoublesLoadTarget: a = the foe slot that the move of the battler in slot c (loaded) aims
; at. Carry, with a = the center, if that side has a center (Follow Me, Rage Powder) out and
; the move targets one foe (SELECTED, RANDOM_FOE). Rage Powder doesn't draw a Grass type or
; a Safety Goggles holder. Else a is unchanged (nc). Preserves bc, de and hl.
	push bc
	push de
	push hl
	ld e, a ; the aim
	ld b, c ; the user
	ld a, [wCurPlayerMove]
	ld hl, wBattleMonType1
	bit BATTLER_SLOT_ENEMY_F, b
	jr z, .got_user
	ld a, [wCurEnemyMove]
	ld hl, wEnemyMonType1
.got_user
	push hl
	farcall GetMoveTarget
	pop hl
	cp MOVE_TARGET_SELECTED
	jr z, .single
	cp MOVE_TARGET_RANDOM_FOE
	jr nz, .keep
.single
	ld a, e
	slot_side_first
	ld c, a ; the aimed side's first slot
	call .IsCenter
	jr nz, .found
	inc c
	call .IsCenter
	jr nz, .found
	inc c
	call .IsCenter
	jr z, .keep
.found
	; c = the center: Rage Powder?
	push hl
	push bc
	ld hl, BSLOT_CUR_MOVE
	farcall ReadBattlerVar
	ld bc, RAGE_POWDER
	farcall CompareMove
	pop bc
	pop hl
	jr nz, .redirect
	; hl = the user's types (it's loaded), then its item
	ld a, [hli]
	cp GRASS
	jr z, .keep
	ld a, [hl]
	cp GRASS
	jr z, .keep
	push bc
	push de
	ld e, 0
	bit BATTLER_SLOT_ENEMY_F, b
	jr z, .got_side
	inc e
.got_side
	ld a, HELD_SAFETY_GOGGLES
	call SideHasHeldEffect
	pop de
	pop bc
	jr z, .keep
.redirect
	ld a, c
	scf
	jr .done

.keep
	ld a, e
	and a
.done
	pop hl
	pop de
	pop bc
	ret

.IsCenter:
; nz if slot c has a battler with SUBSTATUS_CENTER. Preserves bc, de and hl.
	call SupportSlotEmpty
	jr c, .no
	push hl
	ld hl, BSLOT_SUBSTATUS + 4
	farcall ReadBattlerVar
	pop hl
	and 1 << SUBSTATUS_CENTER
	ret
.no
	xor a
	ret

; ---------------------------------------------------------------- Wide Guard

_BattleCommand_WideGuard:
; Foes' spread moves (BOTH_FOES, ALL_OTHERS) miss the user's side for the rest of the turn
; (SCREENS_WIDE_GUARD; WideGuardBlocks). No penalty for using it again (modern rule).
; Fails if the side is already guarded this turn.
	call GetUserScreens
	bit SCREENS_WIDE_GUARD, [hl]
	jp nz, SupportFail
	set SCREENS_WIDE_GUARD, [hl]
	farcall AnimateCurrentMove
	ld hl, WideGuardText
	jmp StdBattleTextbox

WideGuardBlocks::
; BattleCommand_CheckHit: nz (after "<TARGET> is protected by Wide Guard!") if the move is a
; spread move and the target's side has Wide Guard up, or (QuickGuardBlocks) a priority move
; and it has Quick Guard up. Else z. Preserves bc, de and hl.
	push bc
	push de
	push hl
	call .Check
	pop hl
	pop de
	pop bc
	ret

.Check:
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	farcall GetMoveTarget
	cp MOVE_TARGET_BOTH_FOES
	jr z, .spread
	cp MOVE_TARGET_ALL_OTHERS
	jp nz, QuickGuardBlocks
.spread
	call GetTargetScreens ; the target's real side (an ally's spread move is blocked too)
	bit SCREENS_WIDE_GUARD, [hl]
	jp z, QuickGuardBlocks
	ld c, 40
	call DelayFrames
	ld hl, WideGuardProtectedText
	call StdBattleTextbox
	ld c, 40
	call DelayFrames
	ld a, 1
	and a
	ret

ClearWideGuard::
; At the start of each turn (singles and doubles): Wide Guard and Quick Guard end.
; Preserves bc, de and hl.
	push hl
	ld hl, wPlayerScreens
	res SCREENS_WIDE_GUARD, [hl]
	res SCREENS_QUICK_GUARD, [hl]
	ld hl, wEnemyScreens
	res SCREENS_WIDE_GUARD, [hl]
	res SCREENS_QUICK_GUARD, [hl]
	pop hl
	ret

; ---------------------------------------------------------------- Heal Pulse

_BattleCommand_HealPulse:
; Heal the target by half its max HP (rounded down, at least 1): the battler loaded opposite
; the user, which is its ally if the move was aimed at it (DoublesLoadTarget). Fails if the
; target's HP is full or it's behind a substitute.
	farcall CheckSubstituteOpp
	jp nz, SupportFail
	farcall BattleCommand_SwitchTurn
	ld hl, AICheckPlayerMaxHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_check
	ld hl, AICheckEnemyMaxHP
.got_check
	ld a, BANK(AICheckPlayerMaxHP) ; aka BANK(AICheckEnemyMaxHP)
	call FarCall_hl
	jr c, .full
	farcall BattleCommand_SwitchTurn
	farcall AnimateCurrentMove
	farcall BattleCommand_SwitchTurn
	farcall GetHalfMaxHP ; (the target's)
	farcall BattleCommand_SwitchTurn
	farcall RestoreHP ; (of the battler opposite hBattleTurn's)
	farcall UpdateOpponentInParty
	ld hl, HealPulseText
	jmp StdBattleTextbox

.full
	farcall BattleCommand_SwitchTurn
	jp SupportFail

; ---------------------------------------------------------------- moves aimed at an ally

AllyDefaultTarget::
; DoublesChooseTarget: carry if the loaded player battler's move (wCurPlayerMove) is one
; that helps its target, so the target menu starts on its ally. Preserves bc, de and hl.
	push hl
	ld a, [wCurPlayerMove]
	ld l, a
	ld a, MOVE_EFFECT
	call GetMoveAttribute
	pop hl
	; fallthrough

HelpsAnAlly::
; Carry if the loaded player battler's move (wCurPlayerMove) helps an ally without being
; aimed (Helping Hand): a triple battle asks which ally. Preserves bc, de and hl.
	push hl
	ld a, [wCurPlayerMove]
	ld l, a
	ld a, MOVE_EFFECT
	call GetMoveAttribute
	pop hl
	cp EFFECT_HELPING_HAND
	scf
	ret z
	and a
	ret

HelpsItsTarget:
; Carry if effect a is one that helps its target (Heal Pulse, Coaching, Aromatic Mist).
	cp EFFECT_HEAL_PULSE
	scf
	ret z
	cp EFFECT_COACHING
	scf
	ret z
	cp EFFECT_AROMATIC_MIST
	scf
	ret z
	and a
	ret

AllyGoneFails::
; DoublesLoadTarget: the ally that the move of the battler in slot c (loaded) was aimed at
; is gone. Carry if the move fails (one that helps its target); else it goes to a foe.
; Preserves bc.
	call SlotMoveEffect
	jr HelpsItsTarget

SlotMoveEffect:
; a = the effect of the move chosen by the battler in slot c (loaded). Preserves bc and de.
	ld a, [wCurPlayerMove]
	bit BATTLER_SLOT_ENEMY_F, c
	jr z, .got_move
	ld a, [wCurEnemyMove]
.got_move
	ld l, a
	ld a, MOVE_EFFECT
	jmp GetMoveAttribute

AllyTargetFails::
; DoublesLoadTarget: carry if the move of the battler in slot c (loaded) can't be used on
; its ally (AllyFailEffects). Preserves bc.
	call SlotMoveEffect
	ld hl, AllyFailEffects
	ld de, 1
	push bc
	call IsInArray
	pop bc
	ret

AllyFailEffects:
; Effects that fail against the user's ally.
	db EFFECT_FORCE_SWITCH ; Roar, Whirlwind
	db EFFECT_FUTURE_SIGHT
	db -1

AllyTargetFailed::
; The move of hBattleTurn's battler, aimed at its ally, fails: "<USER> used <MOVE>!",
; "But it failed!".
	farcall UpdateMoveData
	farcall DisplayUsedMoveText
	farjp PrintButItFailed

; ---------------------------------------------------------------- Fake Out

_BattleCommand_FakeOut:
; Fake Out only works as the first move the user uses since it came in: its turns taken
; (counted by the doturn before this) must be 1. Then the script hits and flinches.
	ld a, [wPlayerTurnsTaken]
	ld b, a
	ldh a, [hBattleTurn]
	and a
	jr z, .got_turns
	ld a, [wEnemyTurnsTaken]
	ld b, a
.got_turns
	ld a, b
	cp 1
	ret z
	farcall PrintButItFailed
	farjp EndMoveEffect

; ---------------------------------------------------------------- the AI's helpers

AISupportPartner::
; The AI (the loaded enemy battler): c = the slot of its first ally out (in a double battle,
; its partner). Carry in a single battle or if none is. Preserves de and hl.
	ld a, [wDoubleBattle]
	and a
	scf
	ret z
	ld a, [wAreaSlots + 1]
	farcall FirstOtherSlot
	ld c, a
	ret

AISupportOtherPartner:
; The AI: c = the slot of an ally out -> c = the slot of its other ally. Carry if it isn't
; out. Preserves de and hl.
	push de
	ld e, c
	ld a, [wAreaSlots + 1]
	farcall OtherSideSlots
	ld a, e
	pop de
	cp c
	jp nz, SupportSlotEmpty
	ld c, b
	jp SupportSlotEmpty

AISupportMoveAlly::
; The AI chose wCurEnemyMove in a double battle: if it's a move for an ally, c = the ally it's
; for. Heal Pulse: the one lowest on HP; Coaching, and Helping Hand in a triple battle: one
; that attacks, else the first. Carry if it isn't or no ally is out.
	ld a, [wCurEnemyMove]
	ld l, a
	ld a, MOVE_EFFECT
	call GetMoveAttribute
	cp EFFECT_HEAL_PULSE
	jr z, AISupportHurtPartner
	cp EFFECT_AROMATIC_MIST
	jr z, AISupportPartner
	cp EFFECT_COACHING
	jr z, .attacks
	cp EFFECT_HELPING_HAND
	scf
	ret nz
	ld a, [wDoubleBattle]
	cp BATTLE_TRIPLES
	scf
	ret nz
.attacks
	call AISupportPartnerAttacks
	jr z, AISupportPartner
	ret ; (no carry)

AISupportHurtPartner:
; The AI: c = the slot of its ally out with the least HP for its max HP (the first one, if
; they're level). Carry if none is out.
	call AISupportPartner
	ret c
	push bc
	call AISupportOtherPartner
	ld a, c
	pop bc
	jr c, .done
	ld b, a ; the other ally
	push bc
	call .Pixels
	pop bc
	push de
	push bc
	ld c, b
	call .Pixels
	ld a, e
	pop bc
	pop de
	cp e
	jr nc, .done
	ld c, b
.done
	and a
	ret

.Pixels:
; e = slot c's HP as an HP bar's pixels
	call AISupportHP
	push hl
	ld b, d
	ld c, e
	pop de
	farjp ComputeHPBarPixels

AISupportHP:
; de = slot c's HP, hl = its max HP. Clobbers everything.
	ld hl, BSLOT_MON + BATTLEMON_HP
	farcall BattlerVarAddress
	ld d, a
	ldh a, [rSVBK]
	ld e, a
	ld a, d
	ldh [rSVBK], a
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld c, a ; dc = HP
	ld a, [hli]
	ld b, a
	ld l, [hl]
	ld h, b ; hl = max HP
	ld a, e
	ldh [rSVBK], a
	ld e, c ; de = HP
	ret

AISupportPartnerHP::
; The AI: a = 0 if the HP of its ally lowest on HP is full, 1 if it's at least half, 2 if it's
; below half. Carry if no ally is out (or in a single battle).
	call AISupportHurtPartner
	ret c
	call AISupportHP
	ld a, d
	cp h
	jr nz, .not_full
	ld a, e
	cp l
	ld a, 0
	ret z ; nc
.not_full
	; below half: HP * 2 < max HP
	sla e
	rl d
	ld a, d
	cp h
	jr c, .low
	jr nz, .half
	ld a, e
	cp l
	jr c, .low
.half
	ld a, 1
	and a
	ret

.low
	ld a, 2
	and a
	ret

AISupportSeenSpread::
; The AI: nz if a foe on the field was seen using a spread move (BOTH_FOES, ALL_OTHERS).
	ld c, BATTLER_SLOT_P1
.slot
	call SupportSlotEmpty
	jr c, .next_slot
	ld b, 0
.move
	push bc
	ld hl, BSLOT_USED_MOVES
	ld a, l
	add b
	ld l, a
	farcall ReadBattlerVar
	pop bc
	and a
	jr z, .next_slot
	push bc
	farcall GetMoveTarget
	pop bc
	cp MOVE_TARGET_BOTH_FOES
	jr z, .yes
	cp MOVE_TARGET_ALL_OTHERS
	jr z, .yes
	inc b
	ld a, b
	cp NUM_MOVES
	jr nz, .move
.next_slot
	inc c
	ld a, c
	cp BATTLER_SLOT_P1 + BATTLER_SIDE_SLOTS
	jr nz, .slot
	xor a
	ret

.yes
	ld a, 1
	and a
	ret

AISupportPartnerAttacks::
; The AI: nz if an ally that is out knows a damaging move (power > 0); c = its slot.
	call AISupportPartner
	jr c, .none
	call .Attacks
	ret nz
	call AISupportOtherPartner
	jr nc, .Attacks
.none
	xor a
	ret

.Attacks:
; nz if the battler in slot c knows a damaging move. Preserves c.
	ld b, 0
.loop
	push bc
	ld hl, BSLOT_MON + BATTLEMON_MOVES
	ld a, l
	add b
	ld l, a
	farcall ReadBattlerVar
	pop bc
	and a
	jr z, .no
	push bc
	ld l, a
	ld a, MOVE_POWER
	call GetMoveAttribute
	pop bc
	and a
	ret nz
	inc b
	ld a, b
	cp NUM_MOVES
	jr nz, .loop
.no
	xor a
	ret
