; Support moves, second batch (Dec 8, 2026; claude/ally-hits.md in the project): Quick Guard,
; Tailwind, Trick Room and Aurora Veil.
; In "Effect Commands 2" (bank $7e), behind the BattleCommand_* stubs in effect_commands.asm.
; They work in single battles too.
;
; Quick Guard sets a per-side bit for the turn (SCREENS_QUICK_GUARD; ClearWideGuard clears
; it). Tailwind counts turns per side in wTailwindCounts' nibbles and Trick Room in
; wTrickRoomCount; HandleFieldMoves counts them down at the end of each turn.
; GetTurnOrderSpeed doubles a Tailwind side's Speed (MachoBraceSpeed); the turn order
; routines put the slower battler first in Trick Room (TrickRoomOrder, TrickRoomKey).

; ---------------------------------------------------------------- Quick Guard

_BattleCommand_QuickGuard:
; Priority moves miss the user's side for the rest of the turn (QuickGuardBlocks). No penalty
; for using it again. Fails if the side is already guarded this turn.
	call GetUserScreens
	bit SCREENS_QUICK_GUARD, [hl]
	jp nz, SupportFail
	set SCREENS_QUICK_GUARD, [hl]
	farcall AnimateCurrentMove
	ld hl, QuickGuardText
	jmp StdBattleTextbox

QuickGuardBlocks:
; BattleCommand_CheckHit (from WideGuardBlocks): nz (after "<TARGET> is protected by Quick
; Guard!" or "...by the terrain!") if the move has priority (above BASE_PRIORITY, with
; Prankster and Gale Wings) and the target's side has Quick Guard up or the target is on
; the ground on Psychic Terrain. Else z.
	call GetTargetScreens
	bit SCREENS_QUICK_GUARD, [hl]
	ld hl, QuickGuardProtectedText
	jr nz, .check_priority
	call TerrainBlocksPriority
	ret z
	ld hl, TerrainProtectsText
.check_priority
	push hl
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	ld c, a
	farcall GetMovePriority
	ld b, a
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVarAddr
	ld a, c
	farcall ApplyPrankster
	pop hl
	ld a, b
	cp BASE_PRIORITY + 1
	jr c, .no
	ld c, 40
	call DelayFrames
	call StdBattleTextbox
	ld c, 40
	call DelayFrames
	ld a, 1
	and a
	ret

.no
	xor a
	ret

; ---------------------------------------------------------------- Tailwind

TailwindTurns::
; a = side (0: the player's, 1: the enemy's) -> a = the turns its tailwind has left; z if none.
; Preserves bc, de and hl.
	and a
	ld a, [wTailwindCounts]
	jr z, .got_side
	swap a
.got_side
	and $f
	ret

_BattleCommand_Tailwind:
; The user's side's Speed is doubled for TAILWIND_TURNS turns, this one included. Fails if
; its side has a tailwind already.
	call GetUserSide
	ld b, a
	call TailwindTurns
	jp nz, SupportFail
	ld a, [wTailwindCounts]
	ld hl, TailwindEnemyText
	dec b
	jr z, .enemy
	or TAILWIND_TURNS
	ld hl, TailwindText
	jr .set
.enemy
	or TAILWIND_TURNS << 4
.set
	ld [wTailwindCounts], a
	push hl
	farcall AnimateCurrentMove
	pop hl
	jmp StdBattleTextbox

; ---------------------------------------------------------------- Trick Room

_BattleCommand_TrickRoom:
; For TRICK_ROOM_TURNS turns, this one included, slower battlers move first among moves of
; the same priority. Using it again ends it.
	farcall AnimateCurrentMove
	ld hl, wTrickRoomCount
	ld a, [hl]
	and a
	jr nz, .end
	ld [hl], TRICK_ROOM_TURNS
	ld hl, TrickRoomText
	jmp StdBattleTextbox

.end
	ld [hl], 0
	ld hl, TrickRoomEndText
	jmp StdBattleTextbox

TrickRoomOrder::
; The single battle turn order, after comparing the two Speeds: a = $ff if the enemy is
; faster, 0 if the player is -> carry if the enemy goes first (the slower one in Trick Room).
; Preserves bc, de and hl.
	push hl
	ld hl, wTrickRoomCount
	inc [hl]
	dec [hl]
	pop hl
	jr z, .done
	cpl
.done
	add a
	ret

TrickRoomKey::
; The double battle order keys: bc = a battler's Speed, inverted in Trick Room.
; Preserves de and hl.
	ld a, [wTrickRoomCount]
	and a
	ret z
	ld a, b
	cpl
	ld b, a
	ld a, c
	cpl
	ld c, a
	ret

; ---------------------------------------------------------------- Aurora Veil

_BattleCommand_AuroraVeil:
; Only in snow: the user's side takes damage as if behind Reflect and Light Screen
; (SCREENS_AURORA_VEIL; GetAreaScreensByte) for 5 turns, 8 with Light Clay. Fails without
; snow or if the side has it already.
	ld a, [wBattleWeather]
	cp WEATHER_SNOW
	jp nz, SupportFail
	call GetUserScreens ; hl = the screens byte, de = the Safeguard count
	bit SCREENS_AURORA_VEIL, [hl]
	jp nz, SupportFail
	set SCREENS_AURORA_VEIL, [hl]
	inc de
	inc de
	inc de
	call ScreenTurns
	ld [de], a
	farcall AnimateCurrentMove
	call GetUserSide
	and a
	ld hl, AuroraVeilText
	jr z, .text
	ld hl, AuroraVeilEnemyText
.text
	jmp StdBattleTextbox

AuroraVeilTick::
; HandleScreens: count down the Aurora Veil of the side whose turn is set (its bit is set;
; "Your"/"Enemy" is in wStringBuffer1).
	ld hl, wPlayerScreens
	ld de, wPlayerAuroraVeilCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	inc hl ; wEnemyScreens
	ld de, wEnemyAuroraVeilCount
.got_side
	ld a, [de]
	dec a
	ld [de], a
	ret nz
	res SCREENS_AURORA_VEIL, [hl]
	ld hl, AuroraVeilEndText
	jmp StdBattleTextbox

; ---------------------------------------------------------------- the end of the turn

HandleFieldMoves::
; Count down each side's tailwind, Trick Room and the terrain.
	ld hl, wTailwindCounts
	ld a, [hl]
	and $f
	jr z, .enemy
	dec [hl]
	dec a
	jr nz, .enemy
	ld hl, TailwindEndedText
	call StdBattleTextbox
.enemy
	ld hl, wTailwindCounts
	ld a, [hl]
	and $f0
	jr z, .trick_room
	ld a, [hl]
	sub $10
	ld [hl], a
	and $f0
	jr nz, .trick_room
	ld hl, TailwindEnemyEndedText
	call StdBattleTextbox
.trick_room
	ld hl, wTrickRoomCount
	ld a, [hl]
	and a
	jr z, .terrain
	dec [hl]
	jr nz, .terrain
	ld hl, TrickRoomEndText
	call StdBattleTextbox
.terrain
	farcall HandleLuckyChant
	jp HandleTerrainCount

; ---------------------------------------------------------------- the AI

AISeenPriorityMove::
; The AI: nz if a foe on the field was seen using a move with priority.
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
	farcall GetMovePriority
	pop bc
	cp BASE_PRIORITY + 1
	jr nc, .yes
	inc b
	ld a, b
	cp NUM_MOVES
	jr nz, .move
.next_slot
	ld a, [wDoubleBattle]
	and a
	jr z, .no
	inc c
	ld a, c
	cp BATTLER_SLOT_P1 + BATTLER_SIDE_SLOTS
	jr nz, .slot
.no
	xor a
	ret

.yes
	ld a, 1
	and a
	ret
