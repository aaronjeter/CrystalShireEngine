GetLevelScalingProgress::
; a = the player's progress that world levels and trainer tiers scale with:
; the badges earned in all three regions. Preserves bc, de, hl.
	push bc
	push de
	push hl
	ld hl, wBadges
	ld b, wHoennBadges - wBadges + (NUM_HOENN_BADGES + 7) / 8
	call CountSetBits
	pop hl
	pop de
	pop bc
	ret

LevelScalingProgressToScriptVar::
; wScriptVar = GetLevelScalingProgress
	call GetLevelScalingProgress
	ld [wScriptVar], a
	ret

GetWorldLevelOffset::
; wScriptVar = the world level offset for the player's progress (WorldLevelOffsets;
; the last entry past its end)
	call GetLevelScalingProgress
	cp WorldLevelOffsets.end - WorldLevelOffsets
	jr c, .got_progress
	ld a, WorldLevelOffsets.end - WorldLevelOffsets - 1
.got_progress
	ld e, a
	ld d, 0
	ld hl, WorldLevelOffsets
	add hl, de
	ld a, [hl]
	ld [wScriptVar], a
	ret

INCLUDE "data/events/world_levels.asm"
