; Wild double battles: two wild Pokémon at once (wWildDoublePartner is the second).
; Both are made like any wild Pokémon, then kept in the OT party, so the double battle
; engine sends them out and swaps them like a trainer's. Each foe's wild data (wWildMon*,
; wNuzlockeEncounter) goes with its battler slot (BattlerSwapList).

; Debug builds (pokecrystal_debug.gbc): every ordinary wild battle is a double, the
; partner a twin of the first foe, unless a partner is set. 0 turns this off.
DEF DEBUG_WILD_DOUBLES EQU 0

InitWildDouble::
; After InitEnemyWildmon loaded the first foe: if a partner is set and this battle can be
; a double, the partner is made too, both go to the OT party, and wDoubleBattle is set.
; The partner is used up either way; wWildDoublePartnerObject stays only if it battles
; (WildSpawnRemoveLastTalked takes it away after the battle).
	ld hl, wWildDoublePartner
	call GetWildDoubleByte
	ld b, a ; species
	xor a
	call SetWildDoubleByte
	inc hl
	call GetWildDoubleByte
	ld c, a ; level
	call .BossDouble
	jr c, .no_partner
	call .Pair
	ret c
.no_partner
	ld hl, wWildDoublePartnerObject
	xor a
	jp SetWildDoubleByte

.BossDouble:
; A wild boss whose record has BOSS_DOUBLE or BOSS_RAID: a double battle or a raid with the
; boss alone, the OT party's only Pokémon (its allies come with boss_call). Carry if so. Preserves bc.
	ld a, [wBossID]
	and a
	ret z
	ld a, [wLinkMode]
	and a
	ret nz
	push bc
	farcall BossDoubleRecord
	pop bc
	ret z ; (no carry)
	push bc
	farcall NuzlockeWildEncounter ; (a boss is a forced battle)
	xor a
	call CopyEnemyMonToOTParty
	ld hl, MON_WILD_EXEMPT
	add hl, bc
	ld [hl], 1
	ld hl, wOTPartyCount
	ld a, 1
	ld [hli], a
	ld a, [wOTPartyMon1Species]
	ld [hli], a
	ld [hl], -1
	xor a
	ld [wOTPartyMonNicknames], a
	ld [wBossSlot], a
	farcall BossDoubleRecord
	and BOSS_RAID
	ld a, 1
	jr z, .got_style
	ld a, RAID_BATTLE
	ld [wRaidFlags], a
	ld a, BATTLE_TRIPLES
.got_style
	ld [wDoubleBattle], a
	pop bc
	scf
	ret

.Pair:
; carry if the partner battles
if DEF(_DEBUG) && DEBUG_WILD_DOUBLES
	ld a, b
	and a
	jr nz, .got_partner
	ld a, [wEnemyMonSpecies] ; debug builds: a twin of the first foe
	ld b, a
	ld a, [wCurPartyLevel]
	ld c, a
.got_partner
endc
	ld a, b
	and a
	ret z
	call .CanPair
	ret nc
	push bc

	; the area's Nuzlocke catch before this encounter (d: nonzero if used)
	farcall NuzlockeAreaUsed
	ld d, c
	ld a, [wNuzlockeEncounter]
	ld e, a ; the rule a script set for this battle
	push de
	farcall NuzlockeWildEncounter
	xor a
	call CopyEnemyMonToOTParty
	pop de
	push de
	call .SetExempt

	; the partner (with its own DVs if it's a wandering spawn)
	pop de
	pop bc
	push de
	ld a, e
	ld [wNuzlockeEncounter], a
	ld a, b
	ld [wTempEnemyMonSpecies], a
	ld a, c
	ld [wCurPartyLevel], a
	ld a, [wWildSpawnBattle]
	push af
	ld a, [wWildSpawnDVs]
	push af
	ld a, [wWildSpawnDVs + 1]
	push af
	call .PartnerSpawnDVs
	farcall LoadEnemyMon
	pop af
	ld [wWildSpawnDVs + 1], a
	pop af
	ld [wWildSpawnDVs], a
	pop af
	ld [wWildSpawnBattle], a
	farcall NuzlockeWildEncounter
	pop de
	farcall NuzlockeWildPartner
	ld a, 1
	call CopyEnemyMonToOTParty
	call .SetExempt

	; the OT party: no nicknames
	ld hl, wOTPartyCount
	ld a, 2
	ld [hli], a
	ld a, [wOTPartyMon1Species]
	ld [hli], a
	ld a, [wOTPartyMon2Species]
	ld [hli], a
	ld [hl], -1
	xor a
	ld [wOTPartyMonNicknames], a
	ld [wOTPartyMonNicknames + MON_NAME_LENGTH], a
	inc a
	ld [wDoubleBattle], a
	scf
	ret

.PartnerSpawnDVs:
; wWildSpawnBattle and wWildSpawnDVs for the partner: a spawn's DVs (wWildDoublePartnerObject),
; else none (random).
	ld hl, wWildDoublePartnerObject
	call GetWildDoubleByte
	and a
	ld [wWildSpawnBattle], a
	ret z
	call GetMapObject
	ld hl, MAPOBJECT_SPAWN_DVS
	add hl, bc
	ld a, [hli]
	ld [wWildSpawnDVs], a
	ld a, [hl]
	ld [wWildSpawnDVs + 1], a
	ld a, TRUE
	ld [wWildSpawnBattle], a
	ret

.SetExempt:
; OT party struct bc: MON_WILD_EXEMPT = whether the foe just made is always catchable (a
; forced battle's, a shiny or a legendary): catching it doesn't use the area's catch. e = the
; rule a script set for this battle.
	ld a, e
	cp NUZLOCKE_FORCED
	jr z, .exempt
	push bc
	farcall NuzlockeExempt
	pop bc
	ld a, 0
	jr nc, .got_exempt
.exempt
	ld a, 1
.got_exempt
	ld hl, MON_WILD_EXEMPT
	add hl, bc
	ld [hl], a
	ret

.CanPair:
; Carry if a partner can join: an ordinary wild battle (no link, boss or alpha).
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, [wBattleType]
	cp BATTLETYPE_NORMAL
	ret nz
	ld a, [wBossID]
	and a
	ret nz
	ld a, [wWildAlpha]
	bit WILD_ALPHA_F, a
	ret nz
	scf
	ret

CopyEnemyMonToOTParty:
; OT party mon a = the wild Pokémon just loaded (wEnemyMon, its wWildMon* data, and its
; Nuzlocke rule in MON_WILD_RULE). Returns bc = its party struct.
	ld hl, wOTPartyMon1
	call GetPartyLocation
	push hl
	ld bc, PARTYMON_STRUCT_LENGTH
	xor a
	rst ByteFill
	pop bc ; the party struct
	ld hl, .Fields
.loop
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a ; de = the source
	or e
	jr z, .done
	ld a, [hli] ; the struct offset
	push hl
	push bc
	add c
	ld c, a
	adc b
	sub c
	ld b, a ; bc = the field
	ld a, [hl] ; the length
	ld h, d
	ld l, e
	ld d, b
	ld e, c
	ld c, a
	ld b, 0
	rst CopyBytes
	pop bc
	pop hl
	inc hl
	jr .loop

.done
	ld hl, MON_CAUGHTTIME
	add hl, bc
	ld [hl], 0
	ld hl, MON_CHARM
	add hl, bc
	ld [hl], 0 ; wild Pokémon wear none
	ld hl, MON_WILD_RULE
	add hl, bc
	ld a, [wNuzlockeEncounter]
	ld [hl], a
	ret

.Fields:
; source, struct offset, length
	dw wEnemyMonSpecies
	db MON_SPECIES, MON_OT_ID - MON_SPECIES ; species, item, moves
	dw wWildMonEVs
	db MON_EVS, MON_DVS + 2 - MON_EVS ; EVs, ability slot, marks, color, DVs
	dw wEnemyMonPP
	db MON_PP, NUM_MOVES
	dw wEnemyMonHappiness
	db MON_HAPPINESS, 1
	dw wEnemyMonLevel
	db MON_LEVEL, 1
	dw wEnemyMonStatus
	db MON_STATUS, 1
	dw wEnemyMonHP
	db MON_HP, MON_STATS + NUM_BATTLE_STATS * 2 - MON_HP ; HP, max HP, stats
	dw 0
	assert wEnemyMonSpecies + MON_OT_ID == wEnemyMonDVs
	assert wEnemyMonHP + 4 == wEnemyMonStats && wEnemyMonStats + 10 == wEnemyMonType
	assert wWildMonDVs - wWildMonEVs == MON_DVS - MON_EVS

LoadWildDoubleGlobals::
; Wild double battles, after OT party mon wCurPartyMon was loaded like a trainer's: its
; wild data (wWildMon*, wNuzlockeEncounter) from its party struct.
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1EVs
	call GetPartyLocation
	ld de, wWildMonEVs
	ld bc, MON_DVS + 2 - MON_EVS
	rst CopyBytes
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1Moves
	call GetPartyLocation
	ld de, wWildMonMoves
	ld bc, NUM_MOVES
	rst CopyBytes
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1PP
	call GetPartyLocation
	ld de, wWildMonPP
	ld bc, NUM_MOVES
	rst CopyBytes
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1 + MON_WILD_RULE
	call GetPartyLocation
	ld a, [hl]
	ld [wNuzlockeEncounter], a
	ret

WildPairNames::
; wStringBuffer1 = the first foe's name, wStringBuffer3 = the second's.
	ld a, [wOTPartyMon2Species]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	ld hl, wStringBuffer1
	ld de, wStringBuffer3
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
	ld a, [wOTPartyMon1Species]
	ld [wNamedObjectIndex], a
	jmp GetPokemonName

WildDoubleJoined::
; Wild double battles: the foe just caught joined the party, where it can't battle until the
; battle ends (PartyMonsThatCanBattle).
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1 + MON_WILD_JOINED
	call GetPartyLocation
	ld [hl], 1
	ret

SetWildDoublePartner::
; The next wild battle is a double with species b at level c; e = its map object if it's a
; wandering spawn, else 0.
	ld hl, wWildDoublePartner
	ld a, b
	call SetWildDoubleByte
	inc hl
	ld a, c
	call SetWildDoubleByte
	inc hl
	ld a, e
	jp SetWildDoubleByte

ClearWildDoublePartner::
	ld hl, wWildDoublePartner
	xor a
	call SetWildDoubleByte
	ld hl, wWildDoublePartnerObject
	jp SetWildDoubleByte

TakeWildDoublePartnerObject::
; After a wild battle: a = the partner's map object if it was a spawn that battled (else 0),
; which is then forgotten.
	ld hl, wWildDoublePartnerObject
	call GetWildDoubleByte
	push af
	xor a
	call SetWildDoubleByte
	pop af
	ret

WildDoubleBossCall::
; boss_call, in a wild boss double battle or raid (BOSS_DOUBLE, BOSS_RAID): the boss calls an ally. bc = its
; species (0: one of the map's wild Pokémon); d = its level (over wWildLevel, as with
; loadwildmon, or levels below the boss with BELOW_BOSS_F set; for the map's: levels below the
; boss, 0: the map's own level). It's made
; like any wild Pokémon and added to the OT party; the end of the turn sends it into the
; boss's empty spot (or it waits for one).
; Nothing in a single battle or with the OT party full.
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE
	ret nz
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, [wOTPartyCount]
	cp PARTY_LENGTH
	ret nc
	push de ; (d: the level)
	push bc ; (the species)
	ld hl, BossCalledForHelpText
	call StdBattleTextbox
	; the loaded foe (the boss) waits in its battler slot meanwhile
	ld a, [wAreaSlots + 1]
	farcall SaveBattlerSlot
	ld a, [wCurPartyLevel]
	push af
	ld a, [wTempEnemyMonSpecies]
	push af
	ld a, [wCurPartySpecies]
	push af
	ld a, [wWildSpawnBattle]
	push af
	ld hl, sp + 8
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a ; species
	inc hl
	ld d, [hl] ; level

	; the ally's species and level
	ld a, b
	or c
	jr nz, .fixed
	push de
	farcall ChooseWildSpawnMon
	pop de
	jr nz, .no_ally
	ld a, d
	and a
	jr z, .got_ally ; the map's level
.below_boss
	ld a, [wEnemyMonLevel] ; (the boss's)
	sub d
	jr z, .min_level
	jr nc, .map_level
.min_level
	ld a, 1
.map_level
	ld [wCurPartyLevel], a
	jr .got_ally

.fixed
	ld h, b
	ld l, c
	call GetPokemonIDFromIndex
	ld [wTempWildMonSpecies], a
	bit BELOW_BOSS_F, d
	res BELOW_BOSS_F, d
	jr nz, .below_boss
	ld a, [wWildLevel] ; scaled like loadwildmon's level
	add d
	jr c, .max_level
	cp MAX_LEVEL + 1
	jr c, .fixed_level
.max_level
	ld a, MAX_LEVEL
.fixed_level
	ld [wCurPartyLevel], a
.got_ally
	ld a, [wTempWildMonSpecies]
	ld [wTempEnemyMonSpecies], a
	; made like a wild single's foe (LoadEnemyMon's wild path)
	xor a
	ld [wDoubleBattle], a
	ld [wWildSpawnBattle], a
	farcall LoadEnemyMon
	ld a, [wRaidFlags]
	and a
	ld a, 1
	jr z, .got_style
	ld a, BATTLE_TRIPLES
.got_style
	ld [wDoubleBattle], a
	ld a, NUZLOCKE_NO_RULE ; (it can't be caught)
	ld [wNuzlockeEncounter], a
	ld a, [wOTPartyCount]
	call CopyEnemyMonToOTParty
	; the OT party
	ld hl, wOTPartyCount
	ld a, [hl]
	inc [hl]
	ld e, a
	ld d, 0
	inc hl
	add hl, de
	ld a, [wEnemyMonSpecies]
	ld [hli], a
	ld [hl], -1
	ld a, e
	ld hl, wOTPartyMonNicknames
	ld bc, MON_NAME_LENGTH
	rst AddNTimes
	ld [hl], 0
	ld hl, 0 ; (its text comes when it joins)
	jr .restore

.no_ally
	ld hl, BossNoAllyCameText
.restore
	push hl
	ld a, [wAreaSlots + 1]
	farcall LoadBattlerSlot ; back to the boss
	pop hl
	pop af
	ld [wWildSpawnBattle], a
	pop af
	ld [wCurPartySpecies], a
	pop af
	ld [wTempEnemyMonSpecies], a
	pop af
	ld [wCurPartyLevel], a
	pop bc
	pop de
	ld a, h
	or l
	ret z
	jmp StdBattleTextbox
