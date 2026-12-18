; Raids for any species (data/battle/raid_styles.asm): a style and a rank (1 to
; NUM_RAID_RANKS) pick one of the records from FIRST_STYLE_BOSS on, whose commands use what
; depends on the boss's species: its moves, break attack, status moves and partner from
; RaidSpecies, the stat its moves use, and its types' weather or terrain. A species that isn't
; in RaidSpecies keeps the moves it was built with.

LoadRaidRandomStyle::
; special, after loadwildmon: wScriptVar = the rank. The next battle is a raid against that
; Pokémon, in one of the styles that suit it, at its rank's level.
	ld a, [wTempWildMonSpecies]
	call GetPokemonIndexFromID
	call RaidFindSpecies
	ld a, RAID_BRUTE | RAID_WALL | RAID_SPEEDSTER | RAID_TRICKSTER
	jr nc, .got_styles
	ld bc, RAIDMON_STYLES
	add hl, bc
	ld a, [hl]
.got_styles
	call RaidPickStyle
	call RaidStyleBoss
	; fallthrough

LoadRaidRank::
; special: wScriptVar = the rank, wBossID = a style's first record. The level and the record of
; that rank.
	ld a, [wScriptVar]
	dec a
	ld e, a
	ld d, 0
	ld hl, wBossID
	add [hl]
	ld [hl], a
	ld hl, RaidRankLevels
	add hl, de
	ld a, [wWildLevel]
	add [hl]
	jr c, .max
	cp MAX_LEVEL + 1
	jr c, .got_level
.max
	ld a, MAX_LEVEL
.got_level
	ld [wCurPartyLevel], a
	ret

RaidStyleBoss:
; wBossID = the first record of style a
	ld b, a
	add a
	add b
	assert NUM_RAID_RANKS == 3
	add FIRST_STYLE_BOSS
	ld [wBossID], a
	ret

RaidPickStyle:
; a = one of the styles (RAID_STYLE_*_F) in the flags a
	ld d, a
	ld b, 0 ; how many
.count
	srl a
	jr nc, .next
	inc b
.next
	and a
	jr nz, .count
	ld a, b
	call RandomRange
	; fallthrough

RaidNthStyle:
; a = the style of the flags d's set bit number a (from 0)
	ld b, a
	inc b
	ld c, -1
.loop
	inc c
	srl d
	jr nc, .loop
	dec b
	jr nz, .loop
	ld a, c
	ret

RaidFindSpecies:
; carry and hl = the RaidSpecies entry of the species index hl, if it has one
	ld d, h
	ld e, l
	ld hl, RaidSpecies
	ld bc, RAIDMON_LENGTH - 1
	ld a, NUM_RAID_SPECIES
.loop
	push af
	ld a, [hli]
	cp e
	jr nz, .next
	ld a, [hl]
	cp d
	jr z, .found
.next
	add hl, bc
	pop af
	dec a
	jr nz, .loop
	ret ; (no carry)

.found
	pop af
	dec hl
	scf
	ret

RaidBossEntry:
; carry and hl = the boss's RaidSpecies entry + bc, if it has one
	push bc
	ld a, [wEnemyMonSpecies]
	call GetPokemonIndexFromID
	call RaidFindSpecies
	pop bc
	ret nc
	add hl, bc ; (no carry)
	scf
	ret

RaidOwnMoves:
; BOSS_OWN_MOVES: nz and de = the boss's moves, or z if it keeps those it has. Preserves hl.
	push hl
	ld bc, RAIDMON_MOVES
	call RaidBossEntry
	ld d, h
	ld e, l
	pop hl
	jr nc, .none
	or 1
	ret

.none
	xor a
	ret

RaidOwnBreakMove:
; de = the move index of a boss_move: BOSS_OWN_BREAK_MOVE, BOSS_OWN_TRICK_1 and _2 become the
; boss's. Preserves hl.
	ld a, d
	or e
	ld bc, RAIDMON_BREAK
	jr z, .own
	ld a, d
	inc a
	assert HIGH(BOSS_OWN_TRICK_1) == $ff && HIGH(BOSS_OWN_TRICK_2) == $ff
	ret nz
	ld bc, RAIDMON_TRICKS
	ld a, e
	dec a
	jr z, .own
	ld bc, RAIDMON_TRICKS + 2
.own
	push hl
	push de
	call RaidBossEntry
	pop de
	jr nc, .default
	ld a, [hli]
	ld d, [hl]
	ld e, a
	or d
	jr z, .default_trick
.done
	pop hl
	ret

.default
; a species without moves of its own
	ld a, d
	or e
	jr z, .strongest
.default_trick
	ld a, e
	ld de, TOXIC
	assert LOW(BOSS_OWN_TRICK_1) == 1
	dec a
	jr z, .done
	ld de, CONFUSE_RAY
	jr .done

.strongest
	lb bc, NUM_MOVES, 0 ; c = the best power so far
	ld hl, wEnemyMonMoves
	ld e, [hl]
.loop
	ld a, [hli]
	and a
	jr z, .next
	push hl
	ld d, a
	ld l, a
	ld a, MOVE_POWER
	call GetMoveAttribute
	pop hl
	cp c
	jr c, .next
	jr z, .next
	ld c, a
	ld e, d
.next
	dec b
	jr nz, .loop
	ld a, e
	call GetMoveIndexFromID
	ld d, h
	ld e, l
	jr .done

RaidPartner:
; BOSS_OWN_PARTNER: bc = the species the boss calls, d = its level as WildDoubleBossCall takes
; it. A species without a partner calls one of the map's wild Pokémon (0).
	ld bc, RAIDMON_PARTNER
	call RaidBossEntry
	ld bc, 0
	ld d, RAID_PARTNER_GAP
	ret nc
	ld a, [hli]
	ld c, a
	ld b, [hl]
	or b
	ret z
	ld d, 1 << BELOW_BOSS_F | RAID_PARTNER_GAP
	ret

RaidStyleStat:
; a boss_stat's stat a: BOSS_OWN_ATTACK and BOSS_WEAKER_DEFENSE become the boss's. Preserves hl.
	cp BOSS_OWN_ATTACK
	jr z, .attack
	cp BOSS_WEAKER_DEFENSE
	ret nz
	push hl
	ld hl, wEnemyMonDefense
	ld de, wEnemyMonSpclDef
	lb bc, DEFENSE, SP_DEFENSE
	call .HigherAtHL
	pop hl
	ld a, b
	ret nc
	ld a, c
	ret

.attack
; more physical moves than special ones: Attack; fewer: Special Attack; as many: the higher
	push hl
	ld hl, wEnemyMonMoves
	lb bc, NUM_MOVES, 0 ; c = physical - special
.move
	ld a, [hli]
	and a
	jr z, .next
	push hl
	ld l, a
	ld a, MOVE_TYPE
	call GetMoveAttribute
	pop hl
	and TYPE_MASK ^ $ff
	cp PHYSICAL
	jr z, .physical
	cp SPECIAL
	jr nz, .next
	dec c
	jr .next
.physical
	inc c
.next
	dec b
	jr nz, .move
	ld a, c
	and a
	ld a, ATTACK
	jr z, .as_many
	bit 7, c
	jr z, .got_attack
	ld a, SP_ATTACK
.got_attack
	pop hl
	ret

.as_many
	ld hl, wEnemyMonAttack
	ld de, wEnemyMonSpclAtk
	call .HigherAtHL
	ld a, SP_ATTACK
	jr nc, .got_attack
	ld a, ATTACK
	jr .got_attack

.HigherAtHL:
; carry if the stat at hl is higher than the one at de
	ld a, [de]
	cp [hl]
	ret nz
	inc hl
	inc de
	ld a, [de]
	cp [hl]
	ret

RaidTypeField:
; BOSS_TYPE_FIELD, c = turns: the weather or terrain of the boss's first type, else of its
; second. Carry and b = the WEATHER_*, c as it was; a terrain starts here, without carry.
	ld a, [wEnemyMonType1]
	call .Find
	jr nc, .found
	ld a, [wEnemyMonType2]
	call .Find
	ccf
	ret nc ; neither has one
.found
	bit RAID_FIELD_TERRAIN_F, b
	scf
	ret z
	ld a, b
	and ~(1 << RAID_FIELD_TERRAIN_F)
	push bc
	farcall SurgeAbility
	pop bc
	ld a, c
	ld [wTerrainCount], a
	and a
	ret

.Find:
; b = type a's entry; carry if it has none. Preserves c.
	ld d, a
	ld hl, RaidTypeFields
.loop
	ld a, [hli]
	cp -1
	scf
	ret z
	ld b, [hl]
	inc hl
	cp d
	jr nz, .loop
	and a
	ret
