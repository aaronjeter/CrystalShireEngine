; End-of-turn effects that only touch their own battler, in double battles: each battler in
; Speed order (wDoublesSpeedOrder) gets all the effects of a list in turn, so it is loaded
; once for the list. An entry is the two routines its Handle* gives ForEachBattlerPair in
; single battles (the player's, the enemy's).

DoublesHealEffects::
	ld hl, .Effects
	jr DoublesBattlerEffects

.Effects:
	dw HandleLeftovers.do_it,            HandleLeftovers.do_it
	dw HandleGrassyTerrain.do_it,        HandleGrassyTerrain.do_it
	dw HandleRootRing.do_it,             HandleRootRing.do_it
	dw HandleHealAbilities.do_it,        HandleHealAbilities.do_it
	dw HandleWeatherHealAbilities.do_it, HandleWeatherHealAbilities.do_it
	dw HandleShedSkin.do_it,             HandleShedSkin.do_it
	dw HandleSpeedBoost.do_it,           HandleSpeedBoost.do_it
	dw HandleMysteryberry.do_it,         HandleMysteryberry.do_it
	dw 0

DoublesItemEffects::
	ld hl, .Effects
	jr DoublesBattlerEffects

.Effects:
	dw HandleHealingItems.do_it, HandleHealingItems.do_it
	dw HandleStatusOrbs.do_it,   HandleStatusOrbs.do_it
	dw 0

DoublesCountEffects::
	ld hl, .Effects
	jr DoublesBattlerEffects

.Effects:
	dw HandleEncore.do_player, HandleEncore.do_enemy
	dw HandleTaunt.do_player,  HandleTaunt.do_enemy
	dw HandleYawn.do_it,       HandleYawn.do_it
	dw 0

DoublesBattlerEffects:
; hl = the list
	ld c, 0
.battler
	push bc
	push hl
	push hl
	ld hl, wDoublesSpeedOrder
	ld b, 0
	add hl, bc
	ld a, [hl]
	pop hl
	cp $ff
	jr z, .next_battler
	ld c, a
.effect
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	jr z, .next_battler
	ld a, [hli]
	ld b, a
	ld a, [hli]
	push hl
	push bc
	ld h, d
	ld l, e
	ld d, a
	ld e, b
	farcall DoublesCallForSlot
	pop bc
	pop hl
	jr .effect

.next_battler
	pop hl
	pop bc
	inc c
	ld a, c
	cp NUM_BATTLERS
	jr nz, .battler
	ret
