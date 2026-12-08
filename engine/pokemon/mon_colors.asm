; Hidden Power's type (stored in MON_ABILITY_SLOT, MON_HIDDEN_POWER_MASK), and a
; Pokémon's colors (MON_COLOR, the byte right before the DVs in the party, box
; and save structs; 0 keeps the species' colors).
; The colors themselves are MonColorPalettes (engine/gfx/color.asm).

GetMonHiddenPowerType::
; a = Hidden Power's type for the box_struct or party_struct at hl.
; Preserves bc, de, hl.
	push hl
	push bc
	ld bc, MON_ABILITY_SLOT
	add hl, bc
	ld a, [hl]
	pop bc
	pop hl
	; fallthrough

HiddenPowerTypeFromByte::
; a = a MON_ABILITY_SLOT byte -> a = its Hidden Power type
; (DEFAULT_HIDDEN_POWER's if none is stored). Preserves bc, de, hl.
	and MON_HIDDEN_POWER_MASK
	jr z, .default
	rrca
	rrca
	dec a
	cp NUM_HIDDEN_POWER_TYPES
	jr c, .got_number
.default
	ld a, DEFAULT_HIDDEN_POWER
.got_number
	push hl
	ld hl, HiddenPowerTypes
	; fallthrough

_MonColorsTableByte:
; a = [hl + a]; pops hl
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	pop hl
	ret

SetMonHiddenPower::
; Store Hidden Power type number a (HP_TYPE_*) in the box_struct or party_struct
; at hl. Preserves bc, de, hl.
	push hl
	push de
	inc a
	add a
	add a
	ld e, a
	ld a, MON_ABILITY_SLOT
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	and LOW(~MON_HIDDEN_POWER_MASK)
	or e
	ld [hl], a
	pop de
	pop hl
	ret

HiddenPowerTypes:
; type number -> type
	table_width 1
	db FIGHTING
	db FLYING
	db POISON
	db GROUND
	db ROCK
	db BUG
	db GHOST
	db STEEL
	db FIRE
	db WATER
	db GRASS
	db ELECTRIC
	db PSYCHIC_TYPE
	db ICE
	db DRAGON
	db DARK
	db FAIRY
	assert_table_length NUM_HIDDEN_POWER_TYPES

HiddenPowerBlessings:
; type number -> the shrine blessing for that type (MONPAL_SHINY), or 0 (plain shiny)
	table_width 1
	db 0                 ; Fighting
	db MONCOLOR_LUGIA    ; Flying
	db 0                 ; Poison
	db MONCOLOR_GROUDON  ; Ground
	db 0                 ; Rock
	db 0                 ; Bug
	db MONCOLOR_MEW      ; Ghost
	db MONCOLOR_JIRACHI  ; Steel
	db MONCOLOR_HO_OH    ; Fire
	db MONCOLOR_KYOGRE   ; Water
	db MONCOLOR_CELEBI   ; Grass
	db 0                 ; Electric
	db MONCOLOR_MEWTWO   ; Psychic
	db 0                 ; Ice
	db MONCOLOR_RAYQUAZA ; Dragon
	db 0                 ; Dark
	db 0                 ; Fairy
	assert_table_length NUM_HIDDEN_POWER_TYPES

GetServiceMonColor::
; The colors a palette service option gives: b = its Hidden Power type number
; (HP_TYPE_*), c = its kind (MONPAL_*). Returns a = the new MON_COLOR, or carry
; to keep the Pokémon's colors (MONPAL_ALIGN).
	ld a, c
	cp MONPAL_TYPE_COLORS
	jr z, .type
	cp MONPAL_SHINY
	scf
	ret nz
	push hl
	ld a, b
	ld hl, HiddenPowerBlessings
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	pop hl
	and a
	ret
.type
	ld a, b
	inc a ; MONCOLOR_FIGHTING + type number
	and a
	ret

SetTrainerMonHiddenPower::
; A trainer Pokémon whose spd/spc DV byte is HP_SPDSPC_DV (a dvs HP_<TYPE>
; preset): its atk/def byte is a Hidden Power type number, with HP_TYPE_COLOR_F
; to also give it the type's colors. Its DVs become DVS_PERFECT.
; de = its spd/spc DV byte. Preserves bc, de, hl.
	assert MON_COLOR == MON_DVS - 1
	assert MON_ABILITY_SLOT == MON_COLOR - 3
	ld a, [de]
	cp HP_SPDSPC_DV
	ret nz
	push bc
	ld a, LOW(DVS_PERFECT)
	ld [de], a
	dec de
	ld a, [de]
	ld b, a
	ld a, HIGH(DVS_PERFECT)
	ld [de], a
	dec de ; MON_COLOR
	ld a, b
	and %00011111
	inc a ; MONCOLOR_FIGHTING + type number
	ld c, a
	bit HP_TYPE_COLOR_F, b
	jr z, .no_colors
	ld [de], a
.no_colors
	dec de
	dec de
	dec de ; MON_ABILITY_SLOT
	ld a, c
	add a
	add a
	ld c, a
	ld a, [de]
	and LOW(~MON_HIDDEN_POWER_MASK)
	or c
	ld [de], a
rept 5
	inc de
endr
	pop bc
	ret

SetWildMonColor::
; wWildMonColor for a wild Pokémon with DVs bc (copied to wWildMonDVs). A
; spd/spc byte of SHINY_SPDSPC_DV makes it shiny (MON_SHINY_F in
; wWildMonAbilitySlot); it then gets a new spd/spc byte, unless its DVs are
; kept with it (roaming) or set (BATTLETYPE_FORCESHINY). A shiny
; one gets a random blessing with a 1 in WILD_BLESSING_ODDS chance. Any other
; (not roaming) gets a random type's colors with a 1 in WILD_TYPE_COLORS_ODDS
; chance (SetEnemyMonAbility then gives it that type's Hidden Power). The rest
; keep their species' colors.
; Its gender is rolled from the species' ratio (wBaseGender) and stored in
; wWildMonMarks, so it doesn't depend on the DVs; its nature goes there too.
	ld hl, wWildMonDVs
	ld a, b
	ld [hli], a
	ld [hl], c
	call BattleRandom
	ld d, a
	ld a, [wBaseGender]
	cp d ; as GetGender: a roll above the ratio is male
	ld a, 1 << MON_GENDER_SET_F
	jr c, .got_gender
	ld a, MON_GENDER_MASK ; female
.got_gender
	ld d, a
	farcall RollWildNatureBits
	or d
	ld [wWildMonMarks], a
	xor a
	ld [wWildMonAbilitySlot], a
	ld a, c
	cp SHINY_SPDSPC_DV
	jr nz, .not_shiny
	ld a, 1 << MON_SHINY_F
	ld [wWildMonAbilitySlot], a
	ld a, [wBattleType]
	cp BATTLETYPE_ROAMING
	jr z, .shiny_dvs_done
	cp BATTLETYPE_FORCESHINY
	jr z, .shiny_dvs_done
	call BattleRandom
; (improved for the map's build quality tier, like any other wild DVs)
	push bc
	ld c, a
	farcall WildQualityDVs
	ld a, c
	pop bc
	ld [wEnemyMonDVs + 1], a
	ld [wWildMonDVs + 1], a
.shiny_dvs_done
	call BattleRandom
	cp 256 / WILD_BLESSING_ODDS
	ld a, 0
	jr nc, .got_color
	call BattleRandom
.mod
	cp NUM_BLESSINGS
	jr c, .got_blessing
	sub NUM_BLESSINGS
	jr .mod
.got_blessing
	add MONCOLOR_FIRST_BLESSING
.got_color
	ld [wWildMonColor], a
	ret

.not_shiny
	xor a
	ld [wWildMonColor], a
	ld a, [wBattleType]
	cp BATTLETYPE_ROAMING
	ret z ; its DVs are kept with it
	; a 16-bit roll below 65536 / WILD_TYPE_COLORS_ODDS
	call BattleRandom
	cp HIGH(WILD_TYPE_COLORS_CHANCE)
	jr c, .type_colors
	ret nz
	call BattleRandom
	cp LOW(WILD_TYPE_COLORS_CHANCE)
	ret nc
.type_colors
	call BattleRandom
.type_mod
	cp NUM_HIDDEN_POWER_TYPES
	jr c, .got_type
	sub NUM_HIDDEN_POWER_TYPES
	jr .type_mod
.got_type
	inc a ; MONCOLOR_FIGHTING + type number
	ld [wWildMonColor], a
	ret

SetTempMonEnemyMarks::
; wTempMonMarks for the enemy battler's DVs copied to wTempMonDVs: a wild
; Pokémon's stored gender (wWildMonMarks); none for a trainer's (its DVs').
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE
	ld a, 0
	jr nz, .got_marks
	ld a, [wWildMonMarks]
.got_marks
	ld [wTempMonMarks], a
	ret

GetMonColorIconColors::
; a = a MON_COLOR byte -> bc, de = its light and dark colors (menu icons and
; followers; exchanged with MON_COLOR_INVERT_F), or carry with bc and de as
; they were if it has no MONCOLOR_*. Preserves hl.
	push af
	and MON_COLOR_MASK
	jr z, .none
	cp NUM_MONCOLORS + 1
	jr c, .colors
.none
	pop af
	scf
	ret

.colors
	push hl
	dec a
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl ; * PAL_COLOR_SIZE * 2
	ld bc, MonColorPalettes
	add hl, bc
	push hl
	ld a, BANK(MonColorPalettes)
	call GetFarWord
	ld b, h
	ld c, l
	pop hl
	inc hl
	inc hl
	ld a, BANK(MonColorPalettes)
	call GetFarWord
	ld d, h
	ld e, l
	pop hl
	pop af
	assert MON_COLOR_INVERT_F == 7
	add a
	ret nc
; exchange bc and de
	push bc
	ld b, d
	ld c, e
	pop de
	and a
	ret

LoadMonColorFollowerColors::
; wFollowerColors = the 2 colors of the MON_COLOR byte a, or carry if it has
; no MONCOLOR_* (bc and de as they were).
	call GetMonColorIconColors
	ret c
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFollowerColors)
	ldh [rSVBK], a
	ld hl, wFollowerColors
	ld a, c
	ld [hli], a
	ld a, b
	ld [hli], a
	ld a, e
	ld [hli], a
	ld [hl], d
	pop af
	ldh [rSVBK], a
	and a
	ret
