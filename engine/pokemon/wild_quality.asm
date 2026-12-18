; Wild build quality: a map's tier (0-3) makes its
; wild Pokemon better built: DVs, an egg or TM move or two, the hidden ability
; and a held item more often. Species and levels don't change.

GetWildQualityTier::
; a = the current map's tier: from WildQualityMaps, else WILDQUALITY_SEASONED in caves
; and forests (map environment CAVE), else 0; an alpha's, or a raid boss's with a style (and
; its allies'), always WILDQUALITY_ELITE. Preserves bc, de and hl.
	ld a, [wWildAlpha]
	bit WILD_ALPHA_F, a
	ld a, WILDQUALITY_ELITE
	ret nz
; so is a raid boss with a style
	ld a, [wBossID]
	sub FIRST_STYLE_BOSS
	cp NUM_STYLE_BOSSES
	ld a, WILDQUALITY_ELITE
	ret c
	push hl
	push bc
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	ld hl, WildQualityMaps
.loop
	ld a, [hli]
	cp -1
	jr z, .environment
	cp b
	ld a, [hli]
	jr nz, .next
	cp c
	jr nz, .next
	ld a, [hl]
	jr .done
.next
	inc hl
	jr .loop

.environment
	ld a, [wEnvironment]
	cp CAVE
	ld a, WILDQUALITY_SEASONED
	jr z, .done
	xor a ; WILDQUALITY_NONE
.done
	; the Pedigree boon: one tier higher
	ld b, a
	ld a, BOON_PEDIGREE
	call CheckBoon
	ld a, b
	jr z, .no_pedigree
	cp WILDQUALITY_ELITE
	jr nc, .no_pedigree
	inc a
.no_pedigree
	pop bc
	pop hl
	ret

WildQualityDVs::
; b = Attack/Defense DVs, c = Speed/Special DVs, improved for the map's tier.
; A shiny Speed/Special byte stays; an improved one that would become shiny is
; moved off it. Preserves de and hl.
	call GetWildQualityTier
	and a
	ret z
	push de
	push hl
	ld e, a
	ld a, b
	call .Byte
	ld b, a
	ld a, c
	cp SHINY_SPDSPC_DV
	jr z, .done
	call .Byte
	cp SHINY_SPDSPC_DV
	jr nz, .got_spdspc
	xor 1 ; Special one lower
.got_spdspc
	ld c, a
.done
	pop hl
	pop de
	ret

.Byte:
; a = two DVs, improved for tier e
	ld d, a
	swap a
	and $f
	call .DV
	swap a
	ld h, a
	ld a, d
	and $f
	call .DV
	or h
	ret

.DV:
; a = one DV (0-15), improved for tier e: tier 1 the better of it and a new roll,
; tier 2 the same but at least 8, tier 3 15. Preserves de and h.
	ld l, a
	ld a, e
	cp WILDQUALITY_ELITE
	ld a, 15
	ret nc
	call Random
	and $f
	cp l
	jr nc, .higher
	ld a, l
.higher
	ld l, a
	ld a, e
	cp WILDQUALITY_VETERAN
	ld a, l
	ret c
	cp 8
	ret nc
	ld a, 8
	ret

WildQualityNoItemChance::
; a = the chance (out of 256) that a wild Pokemon on this map holds no item
	call GetWildQualityTier
	push hl
	ld hl, .Chances
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	pop hl
	; the Compound Charm boon halves it
	push bc
	ld b, a
	ld a, BOON_COMPOUND_CHARM
	call CheckBoon
	ld a, b
	pop bc
	ret z
	srl a
	ret

.Chances:
	db 50 percent + 1 ; WILDQUALITY_NONE
	db 35 percent     ; WILDQUALITY_SEASONED
	db 20 percent     ; WILDQUALITY_VETERAN
	db 0              ; WILDQUALITY_ELITE

WildQualityHiddenAbilityChance::
; a = the chance (out of 256) of the hidden ability: by the map's tier in a wild
; battle, else (gifts) WILD_HIDDEN_ABILITY_CHANCE
	ld a, [wBattleMode]
	cp WILD_BATTLE
	ld a, 0 ; WILDQUALITY_NONE
	call z, GetWildQualityTier
	push hl
	ld hl, .Chances
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	pop hl
	ret

.Chances:
	db WILD_HIDDEN_ABILITY_CHANCE ; WILDQUALITY_NONE
	db 20 percent                 ; WILDQUALITY_SEASONED
	db 30 percent                 ; WILDQUALITY_VETERAN
	db 50 percent                 ; WILDQUALITY_ELITE

; wStringBuffer5 (STRING_BUFFER_LENGTH bytes), while WildQualityMoves runs
DEF wHfqBest  EQUS "wStringBuffer5"        ; 3 candidates: score, index (2 bytes), best first
DEF wHfqKnown EQUS "(wStringBuffer5 + 9)"  ; the 4 known moves' indexes ($ffff: just given)
DEF wHfqCount EQUS "(wStringBuffer5 + 17)" ; how many moves to give
DEF wHfqSlot  EQUS "(wStringBuffer5 + 18)" ; the slot to replace
	assert 19 <= STRING_BUFFER_LENGTH

WildQualityEVUnits::
; a = a wild Pokemon's EVs (in units of 4), more for the map's tier: tier 1
; x1.25, tier 2 x1.5, tier 3 x2. At most 255. Preserves bc, de and hl.
	push bc
	push de
	ld b, a
	call GetWildQualityTier
	and a
	jr z, .ev_none
	cp WILDQUALITY_ELITE
	jr c, .quarters
	inc a ; four quarters
.quarters
	ld c, a
	ld a, b
	srl a
	srl a
	ld e, a ; a quarter
	ld a, b
.add_quarter
	add e
	jr c, .ev_cap
	dec c
	jr nz, .add_quarter
	jr .ev_done

.ev_none
	ld a, b
	jr .ev_done

.ev_cap
	ld a, 255
.ev_done
	pop de
	pop bc
	ret

WildQualityMoves::
; In a wild battle, after FillMoves: give wEnemyMonMoves egg or TM moves for the
; map's tier (tier 1: a third of the time one, tier 2: one, tier 3: two). The
; candidates are the species' egg moves (its first stage's) and the TMs it can
; learn; the best scores (power, own type, the better attacking stat) win.
; Needs the species' base data and wCurPartySpecies. Nothing outside a wild battle
; (GivePoke loads a gift for the PC with LoadEnemyMon too).
	ld a, [wBattleMode]
	cp WILD_BATTLE
	ret nz
	call GetWildQualityTier
	and a
	ret z
	cp WILDQUALITY_SEASONED
	jr nz, .not_one_in_three
	call Random
	cp 33 percent
	ret nc
	ld a, WILDQUALITY_SEASONED
.not_one_in_three
	cp WILDQUALITY_ELITE
	ld a, 1
	jr c, .got_count
	inc a
.got_count
	ld [wHfqCount], a

	ld hl, wHfqBest
	ld bc, 9
	xor a
	rst ByteFill
; the known moves' indexes
	ld de, wEnemyMonMoves
	ld hl, wHfqKnown
	ld b, NUM_MOVES
.known
	ld a, [de]
	inc de
	push bc
	push de
	push hl
	ld hl, 0
	and a
	call nz, GetMoveIndexFromID
	ld b, h
	ld c, l
	pop hl
	ld [hl], c
	inc hl
	ld [hl], b
	inc hl
	pop de
	pop bc
	dec b
	jr nz, .known

	call .EggMoves
	call .TMMoves

	ld a, [wHfqBest]
	and a
	ret z ; no candidates
	ld a, [wHfqCount]
	cp 2
	jr nz, .random_pick
; tier 3: the best two
	ld hl, wHfqBest
	call .Give
	ld a, [wHfqBest + 3]
	and a
	ret z
	ld hl, wHfqBest + 3
	jr .Give

.random_pick
; one of the (up to) three best
	ld c, 1
	ld a, [wHfqBest + 3]
	and a
	jr z, .roll
	inc c
	ld a, [wHfqBest + 6]
	and a
	jr z, .roll
	inc c
.roll
	call Random
	and 3
	cp c
	jr nc, .roll
	ld c, a
	add a
	add c ; 3 bytes each
	ld hl, wHfqBest
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	; fallthrough

.Give:
; the candidate at hl (score, index) replaces the lowest-scoring known move if
; it scores higher (an empty slot first)
	ld a, [hli]
	ld [wHfqCount], a ; its score (the count isn't needed any more)
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl
	ld a, NUM_MOVES
	ld [wHfqSlot], a
	ld de, wHfqKnown
	lb bc, 0, $ff ; slot, lowest score so far
.slots
	ld a, [de]
	ld l, a
	inc de
	ld a, [de]
	ld h, a
	inc de
	or l
	jr z, .empty
	ld a, h
	and l
	inc a
	jr z, .next_slot ; just given
	push bc
	ld b, h
	ld c, l
	call .Score
	pop bc
	cp c
	jr nc, .next_slot
	ld c, a
	ld a, b
	ld [wHfqSlot], a
.next_slot
	inc b
	ld a, b
	cp NUM_MOVES
	jr c, .slots
	jr .replace

.empty
	ld a, b
	ld [wHfqSlot], a
	ld c, 0
.replace
	pop hl
	ld a, [wHfqSlot]
	cp NUM_MOVES
	ret nc
	ld a, [wHfqCount]
	cp c
	ret c
	ret z
	ld a, [wHfqSlot]
	ld c, a
	ld b, 0
	push bc
	call GetMoveIDFromIndex
	pop bc
	ld hl, wEnemyMonMoves
	add hl, bc
	ld [hl], a
	ld hl, wHfqKnown
	add hl, bc
	add hl, bc
	ld a, $ff
	ld [hli], a
	ld [hl], a
	ret

.EggMoves:
	ld a, [wCurPartySpecies]
	call GetPokemonIndexFromID
	ld bc, FirstEvoStages - 2
	add hl, hl
	add hl, bc
	ld a, BANK(FirstEvoStages)
	call GetFarWord
	ld b, h
	ld c, l
	ld hl, EggMovePointers
	ld a, BANK(EggMovePointers)
	call LoadDoubleIndirectPointer
	ld e, a ; bank
	ld a, h
	or l
	ret z ; no egg moves (species after Johto's)
.egg_loop
	push hl
	ld a, e
	push de
	call GetFarWord ; the move's index; -1 ends the list
	pop de
	ld a, h
	and l
	inc a
	jr z, .egg_done
	ld b, h
	ld c, l
	push de
	call .Consider
	pop de
	pop hl
	inc hl
	inc hl
	jr .egg_loop

.egg_done
	pop hl
	ret

.TMMoves:
	ld e, 0 ; TM/HM/tutor number - 1 (its bit in wBaseTMHM)
	ld hl, TMHMMoves
.tm_loop
	push hl
	ld a, BANK(TMHMMoves)
	push de
	call GetFarWord
	pop de
	ld a, h
	or l
	jr z, .tm_done
	ld b, h
	ld c, l
	push bc
	ld a, e
	srl a
	srl a
	srl a
	ld c, a
	ld b, 0
	ld hl, wBaseTMHM
	add hl, bc
	ld a, e
	and 7
	inc a
	ld b, a
	ld a, [hl]
.shift
	dec b
	jr z, .got_bit
	rrca
	jr .shift
.got_bit
	pop bc
	rra
	jr nc, .tm_next
	push de
	call .Consider
	pop de
.tm_next
	pop hl
	inc hl
	inc hl
	inc e
	jr .tm_loop

.tm_done
	pop hl
	ret

.Consider:
; move index bc: a candidate unless it's known or excluded, or scores 0
	ld hl, wHfqKnown
	ld d, NUM_MOVES
.known_loop
	ld a, [hli]
	cp c
	ld a, [hli]
	jr nz, .not_known
	cp b
	ret z
.not_known
	dec d
	jr nz, .known_loop
	ld hl, .Excluded
.excluded_loop
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	jr z, .allowed
	ld a, e
	cp c
	jr nz, .excluded_loop
	ld a, d
	cp b
	jr nz, .excluded_loop
	ret

.allowed
; not already a candidate
	ld hl, wHfqBest + 1
	ld d, 3
.dup_loop
	ld a, [hli]
	cp c
	ld a, [hli]
	inc hl
	jr nz, .not_dup
	cp b
	ret z
.not_dup
	dec d
	jr nz, .dup_loop
	call .Score
	and a
	ret z
	ld d, a
; insert by score into the best three
	ld a, [wHfqBest]
	cp d
	jr c, .first
	ld a, [wHfqBest + 3]
	cp d
	jr c, .second
	ld a, [wHfqBest + 6]
	cp d
	ret nc
	ld hl, wHfqBest + 6
	jr .write

.first
	ld hl, wHfqBest + 3
	ld de, wHfqBest + 6
	call .Copy3
	ld hl, wHfqBest
	ld de, wHfqBest + 3
	call .Copy3
	ld hl, wHfqBest
	jr .rescore

.second
	ld hl, wHfqBest + 3
	ld de, wHfqBest + 6
	call .Copy3
	ld hl, wHfqBest + 3
.rescore
	call .Score
	ld d, a
.write
	ld [hl], d
	inc hl
	ld [hl], c
	inc hl
	ld [hl], b
	ret

.Copy3:
; 3 bytes from hl to de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ret

.Score:
; a = move index bc's score. Damaging moves: their power, x1.5 for the Pokemon's
; own type, x1.25 if the category suits its better attacking stat (x0.75 if
; not), at most 255. Other moves: 1. Preserves bc, de and hl.
	push bc
	push de
	push hl
	ld hl, Moves
	ld a, BANK(Moves)
	call LoadIndirectPointer
	ld e, a ; bank
	push hl
	ld bc, MOVE_POWER - 1
	add hl, bc
	ld a, e
	call GetFarByte
	pop hl
	ld d, a ; power
	cp 2
	ld a, 1
	jr c, .score_done
	ld bc, MOVE_TYPE - 1
	add hl, bc
	ld a, e
	call GetFarByte
	ld e, a ; type and category
	ld h, 0
	ld l, d
; own type: x1.5
	and TYPE_MASK
	ld b, a
	ld a, [wBaseType1]
	cp b
	jr z, .stab
	ld a, [wBaseType2]
	cp b
	jr nz, .no_stab
.stab
	ld b, h
	ld c, l
	srl b
	rr c
	add hl, bc
.no_stab
; the category against the better attacking stat
	ld a, [wBaseSpecialAttack]
	ld b, a
	ld a, [wBaseAttack]
	cp b
	ld a, e
	jr c, .special_better
	and PHYSICAL
	jr .got_fit
.special_better
	and SPECIAL
.got_fit
	push af
	ld b, h
	ld c, l
	srl b
	rr c
	srl b
	rr c ; a quarter
	pop af
	jr z, .worse
	add hl, bc ; x1.25
	jr .cap
.worse
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc b
	ld h, a ; x0.75
.cap
	ld a, h
	and a
	ld a, l
	jr z, .score_done
	ld a, 255
.score_done
	pop hl
	pop de
	pop bc
	ret

.Excluded:
; never given: self-KOs, recharging, charging up, situational moves and
; 50%-accurate ones
	dw SELFDESTRUCT
	dw EXPLOSION
	dw HYPER_BEAM
	dw DREAM_EATER
	dw SNORE
	dw FALSE_SWIPE
	dw FOCUS_PUNCH
	dw RAZOR_WIND
	dw SKULL_BASH
	dw SKY_ATTACK
	dw DYNAMICPUNCH ; 50% accuracy
	dw ZAP_CANNON
	dw HELPING_HAND ; (partner only)
	dw COACHING
	dw 0

INCLUDE "game/data/wild/build_quality_maps.asm"
