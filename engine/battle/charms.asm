; Charms in battle. A battler's charm is its battle struct's Charm byte (wBattleMonCharm,
; wEnemyMonCharm: the party struct's MON_CHARM, copied when it's sent out; wild Pokémon have
; none). An ability charm adds an ability (HasAbilityAt and the rest); a held-effect charm
; adds a passive held effect (BattlerHasHeldEffect, SideHasHeldEffect); both are resolved
; with GetCharm.

MonCharmHasHeldEffect:
; z if the charm at hl (a party struct's MON_CHARM) has held effect a; then c = its
; parameter. For a Pokémon that isn't a battler (Exp. and EVs). Preserves a, de and hl.
	push de
	ld d, a
	ld a, [hl]
	call GetCharm
	cp CHARMKIND_HELD
	ld a, d
	pop de
	ret nz
	cp b
	ret

SideHasHeldEffect:
; z if the battler loaded on side e (0: the player's) has passive held effect a from its
; held item or its charm; then c = its parameter. Preserves a, b, de and hl.
	push hl
	push bc
	call .Check
	pop hl
	ld b, h
	pop hl
	ret

.Check:
	push af
	ld hl, wBattleMonItem
	ld a, e
	and a
	jr z, .got_item
	ld hl, wEnemyMonItem
.got_item
	ld b, [hl]
	call GetItemHeldEffect
	ld a, e
	jmp BattlerHasHeldEffect

SideHasChoiceEffect:
; z if the battler loaded on side e has a Choice effect (Band, Specs or Scarf).
; Preserves b, de and hl.
	ld a, HELD_CHOICE_BAND
	call SideHasHeldEffect
	ret z
	ld a, HELD_CHOICE_SPECS
	call SideHasHeldEffect
	ret z
	ld a, HELD_CHOICE_SCARF
	jr SideHasHeldEffect

INCLUDE "data/items/charms.asm"
