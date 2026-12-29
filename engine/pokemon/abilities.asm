; Ability lookups. See data/abilities/species_abilities.asm.

GetSpeciesAbility::
; in:  bc = species index (16-bit), a = ability slot (ABILITY_SLOT_*)
; out: a = ability ID
;      carry if the slot is empty (NO_ABILITY) or invalid, so ability 1 was used
; Preserves bc, de and hl.
	push hl
	push bc
	push de
	ld e, a
	ld d, 0
	ld hl, SpeciesAbilities
	ld a, BANK(SpeciesAbilities)
	call LoadIndirectPointer
	jr z, .done ; out-of-range species: a = 0 = NO_ABILITY, no carry
; The entries are in this bank, so read them directly.
	ld a, e
	cp NUM_ABILITY_SLOTS
	jr nc, .ability_1
	push hl
	add hl, de
	ld a, [hl]
	pop hl
	and a
	jr nz, .done ; and a cleared the carry
.ability_1
	ld a, [hl]
	scf
.done
	pop de
	pop bc
	pop hl
	ret

GetSpeciesIDAbility::
; in:  a = species ID (8-bit), b = ability slot (ABILITY_SLOT_*)
; out: a = ability ID, carry as GetSpeciesAbility
; Preserves bc, de and hl.
	and a
	ret z ; no Pokemon: NO_ABILITY
	push hl
	push bc
	push bc
	call GetPokemonIndexFromID
	pop bc
	ld a, b
	ld b, h
	ld c, l
	call GetSpeciesAbility
	pop bc
	pop hl
	ret

GetMonAbilitySlot::
; in:  hl = box_struct or party_struct
; out: a = its ability slot (ABILITY_SLOT_*; 3 is possible and means ability 1)
; Preserves bc, de and hl.
	push hl
	push bc
	ld bc, MON_ABILITY_SLOT
	add hl, bc
	ld a, [hl]
	and ABILITY_SLOT_MASK
	pop bc
	pop hl
	ret

SetMonAbilitySlot::
; in:  hl = box_struct or party_struct, a = ABILITY_SLOT_*
; Leaves the other bits of the byte alone. Preserves bc, de and hl.
	push hl
	push bc
	and ABILITY_SLOT_MASK
	ld c, a
	push bc
	ld bc, MON_ABILITY_SLOT
	add hl, bc
	pop bc
	ld a, [hl]
	and ~ABILITY_SLOT_MASK
	or c
	ld [hl], a
	pop bc
	pop hl
	ret

GetMonAbility::
; in:  hl = box_struct or party_struct
; out: a = the Pokemon's ability (species + slot), carry as GetSpeciesAbility
; Preserves bc, de and hl.
	push bc
	call GetMonAbilitySlot
	ld b, a
	ld a, [hl] ; species
	call GetSpeciesIDAbility
	pop bc
	ret

GetMonAbilitySlotInUse::
; in:  hl = box_struct or party_struct
; out: a = the slot of the ability the Pokemon actually has: its slot, or
;      ABILITY_SLOT_1 if that slot is empty or invalid
; Preserves bc, de and hl.
	push bc
	call GetMonAbility
	ld a, ABILITY_SLOT_1
	jr c, .done
	call GetMonAbilitySlot
.done
	pop bc
	ret

; Changing a Pokemon's ability. Used by the Ability Capsule and Ability Patch
; items (engine/items/item_effects.asm); an NPC offering the same service
; should call these too, then SetMonAbilitySlot.
; in:  hl = box_struct or party_struct (not an Egg: the caller checks that)
; out: carry if it would have no effect;
;      otherwise a = the new ABILITY_SLOT_* and b = the new ability
; Preserves de and hl.

GetAbilityCapsuleSlot::
; Swap abilities 1 and 2. No effect with the hidden ability, or if the
; species has no ability 2 or it's the same as ability 1.
	call GetMonAbilitySlotInUse
	cp ABILITY_SLOT_HIDDEN
	jr z, AbilityChange_NoEffect
	xor ABILITY_SLOT_1 ^ ABILITY_SLOT_2
	jr AbilityChange_TrySlot

GetAbilityPatchSlot::
; Give the hidden ability, or turn a hidden ability back into ability 1.
; No effect if the species has no hidden ability or it's the same as the
; ability the Pokemon has now.
	call GetMonAbilitySlotInUse
	cp ABILITY_SLOT_HIDDEN
	ld a, ABILITY_SLOT_1
	jr z, AbilityChange_TrySlot
	ld a, ABILITY_SLOT_HIDDEN
	; fallthrough

AbilityChange_TrySlot:
; a = the proposed slot. No effect if it's empty or gives the current ability.
	push de
	ld e, a
	ld b, a
	ld a, [hl] ; species
	call GetSpeciesIDAbility
	jr c, .no_effect
	ld d, a
	call GetMonAbility
	cp d
	jr z, .no_effect
	ld b, d
	ld a, e
	pop de
	and a
	ret

.no_effect
	pop de
AbilityChange_NoEffect:
	scf
	ret

RollNewMonAbilityByte::
; The MON_ABILITY_SLOT byte for a newly created Pokemon of species a (8-bit ID):
; RollAbilitySlot, a random Hidden Power type, and shiny 1 time in 256.
; Preserves bc, de and hl.
	call RollAbilitySlot
	push bc
	ld b, a
	call Random
	cp SHINY_SPDSPC_DV
	jr nz, .not_shiny
	set MON_SHINY_F, b
.not_shiny
	call RollHiddenPowerBits
	or b
	pop bc
	ret

RollHiddenPowerBits:
; a = a random Hidden Power type as MON_HIDDEN_POWER_MASK bits.
; Preserves bc, de and hl.
	call Random
	and %00011111
	cp NUM_HIDDEN_POWER_TYPES
	jr nc, RollHiddenPowerBits
	inc a
	add a
	add a
	ret

SetMonAbilityByte::
; in:  hl = box_struct or party_struct, a = its whole MON_ABILITY_SLOT byte
; Preserves bc, de and hl.
	push hl
	push bc
	ld bc, MON_ABILITY_SLOT
	add hl, bc
	ld [hl], a
	pop bc
	pop hl
	ret

RollAbilitySlot::
; Pick the ability slot for a newly created Pokemon of species a (8-bit ID):
; the setnextability slot if one is waiting (and clear it), otherwise
; ability 1 or 2 at random if the species has an ability 2, else ability 1.
; out: a = ABILITY_SLOT_*. Preserves bc, de and hl.
	assert ABILITY_SLOT_1 == 0 && ABILITY_SLOT_2 == 1
	push bc
	ld c, a
	ld a, [wAbilitySlotOverride]
	and ~(PERFECT_DVS | GIFT_COLOR) & $ff
	jr z, .roll
	dec a
	ld b, a
	ld a, [wAbilitySlotOverride]
	and PERFECT_DVS | GIFT_COLOR ; (kept for GiftDVs and GiftCardNickname)
	ld [wAbilitySlotOverride], a
	ld a, b
	jr .done

.roll
	ld a, c
	ld b, ABILITY_SLOT_2
	call GetSpeciesIDAbility
	ld a, ABILITY_SLOT_1
	jr c, .done ; no ability 2
	call Random
	and 1
.done
	pop bc
	ret

RollWildAbilitySlot:
; RollAbilitySlot for a wild Pokemon of species a (8-bit ID): first a chance
; of the hidden ability (MaybeHiddenAbility), then the usual roll.
; out: a = ABILITY_SLOT_*. Preserves bc, de and hl.
	push af
	call MaybeHiddenAbility
	pop af
	jr RollAbilitySlot

RollGiftHiddenAbility::
; Called by givepoke before GivePoke: the same hidden ability chance as wild
; Pokemon, for species wCurPartySpecies. Preserves all registers but a.
	ld a, [wCurPartySpecies]
	; fallthrough

MaybeHiddenAbility:
; Unless setnextability already chose a slot, make the next RollAbilitySlot
; for species a (8-bit ID) give the hidden ability, WILD_HIDDEN_ABILITY_CHANCE
; of the time, if the species has one. Preserves bc, de and hl.
	push bc
	push de
	push hl
	ld c, a
	ld a, [wAbilitySlotOverride]
	and a
	jr nz, .done ; setnextability wins
	ld a, c
	ld b, ABILITY_SLOT_HIDDEN
	call GetSpeciesIDAbility
	jr c, .done ; no hidden ability
	farcall WildQualityHiddenAbilityChance
	ld b, a
	call Random
	cp b
	jr nc, .done
	ld a, ABILITY_SLOT_HIDDEN + 1
	ld [wAbilitySlotOverride], a
.done
	pop hl
	pop de
	pop bc
	ret

SetBattleMonAbility::
; Set wBattleMonAbility from wBattleMonSpecies and the ability slot of
; party mon wCurPartyMon (the one InitBattleMon copied).
; Preserves bc, de and hl.
	push hl
	push bc
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1
	call GetPartyLocation
	call GetMonAbilitySlot
	ld b, a
	ld a, [wBattleMonSpecies]
	call GetSpeciesIDAbility
	ld [wBattleMonAbility], a
	pop bc
	pop hl
	ret

SetEnemyMonAbility::
; Called by LoadEnemyMon. Set wEnemyAbilitySlot (the enemy's MON_ABILITY_SLOT
; byte: its ability slot, its Hidden Power type and MON_SHINY_F), then wEnemyMonAbility.
; - Trainer and link battles: the byte from party struct wOTPartyMon[wCurPartyMon].
; - A wild Pokemon re-loaded in battle to catch it (SUBSTATUS_TRANSFORMED is
;   set then): keep the slot.
; - A new wild Pokemon: RollWildAbilitySlot (10% hidden ability) and a random
;   Hidden Power type (in a type's colors: that type); shiny as SetWildMonColor found.
; - Otherwise (a gift Pokemon going to the PC): RollNewMonAbilityByte.
; Preserves bc, de and hl.
	push hl
	push bc
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr z, .trainer
	and a
	jr z, .roll
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .got_slot
.roll
	ld a, [wBattleMode]
	cp WILD_BATTLE
	ld a, [wEnemyMonSpecies]
	jr nz, .not_wild
	call RollWildAbilitySlot
	ld b, a
	ld a, [wWildMonColor]
	dec a
	cp NUM_HIDDEN_POWER_TYPES
	jr nc, .roll_hidden_power
	inc a
	add a
	add a
	jr .got_hidden_power

.roll_hidden_power
	call RollHiddenPowerBits
.got_hidden_power
	or b
	ld b, a
	ld a, [wWildMonAbilitySlot]
	and 1 << MON_SHINY_F
	or b
	ld [wWildMonAbilitySlot], a
	jr .set_slot

.not_wild
	call RollNewMonAbilityByte
	jr .set_slot

.trainer
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1AbilitySlot
	call GetPartyLocation
	ld a, [hl]
.set_slot
	ld [wEnemyAbilitySlot], a
.got_slot
	ld a, [wEnemyAbilitySlot]
	and ABILITY_SLOT_MASK
	ld b, a
	ld a, [wEnemyMonSpecies]
	call GetSpeciesIDAbility
	ld [wEnemyMonAbility], a
	pop bc
	pop hl
	ret

INCLUDE "data/abilities/species_abilities.asm"
