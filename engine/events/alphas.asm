; Alphas: rare overworld spawns (1 in ALPHA_SPAWN_ODDS of those with a sprite
; slot of their own, and alpha spots: game/data/wild/alpha_spots.asm) that are stronger than the
; rest: ALPHA_CAP_GAP levels under the level cap (or ALPHA_LEVEL_BONUS more than
; the spawn's level, if that's higher; AlphaSpawnLevel), the top wild build
; quality tier (DVs, moves, EVs x2, item, hidden ability; full EVs in Hard mode),
; the bosses' AI, Aggressive and Bold, half the catch rate and their own colors
; (MONCOLOR_ALPHA), kept if caught (with MON_ALPHA_F). Beating one gives Exp x1.5
; and an item drop.
; The spawn's sprite slot has SPAWN_SLOT_ALPHA_F set (an alpha never shares one);
; wWildAlpha carries "alpha" while one is placed and while it's battled.

DEF NUM_ALPHA_VITAMIN_DROPS EQU 6
DEF NUM_ALPHA_VALUABLE_DROPS EQU 2
DEF NUM_ALPHA_UNCOMMON_DROPS EQU 4
DEF NUM_ALPHA_HELD_DROPS EQU 8
DEF NUM_ALPHA_VERY_RARE_DROPS EQU 2

RollWildAlpha::
; Before a spawn with a sprite slot of its own is placed: set WILD_ALPHA_F in
; wWildAlpha for an alpha (1 in ALPHA_SPAWN_ODDS).
	xor a
	ld [wWildAlpha], a
	ld a, BOON_ALPHA_CHARM
	call CheckBoon
	ld a, ALPHA_SPAWN_ODDS
	jr z, .got_odds
	ld a, ALPHA_SPAWN_ODDS / 2
.got_odds
	call RandomRange
	and a
	ret nz
	ld a, 1 << WILD_ALPHA_F
	ld [wWildAlpha], a
	ret

AlphaSpawnLevel::
; For an alpha being placed: wCurPartyLevel = ALPHA_CAP_GAP under the level cap
; (GetWorldLevelCap), or wCurPartyLevel + ALPHA_LEVEL_BONUS if that's higher.
	ld a, ALPHA_LEVEL_BONUS
	ld e, ALPHA_CAP_GAP
	jr AlphaSpawnLevelUnderCap

AlphaSpawnLevelBy::
; The same for an alpha spot (ALPHA_PLUS + a): the level cap, or
; wCurPartyLevel + a if that's higher.
	ld e, 0
AlphaSpawnLevelUnderCap:
; a = levels to add, e = levels under the cap
	ld d, a
	ld a, [wWildAlpha]
	bit WILD_ALPHA_F, a
	ret z
	push de
	farcall GetWorldLevelCap
	pop de
	sub e
	jr nc, .got_cap_level
	xor a
.got_cap_level
	ld c, a
	ld a, [wCurPartyLevel]
	add d
	cp c
	jr nc, .got_level ; the spawn's level + the bonus is higher
	ld a, c
.got_level
	cp MAX_LEVEL + 1
	jr c, .ok
	ld a, MAX_LEVEL
.ok
	ld [wCurPartyLevel], a
	ret

AlphaSpawnBehavior::
; hl = an alpha spawn's MAPOBJECT_SPAWN_STATE: Aggressive and Bold (Repels don't
; stop it), never asleep or timid.
	ld a, [hl]
	and ~WILDSPAWN_BEHAVIOR_MASK
	or OW_AGGRESSIVE
	ld [hl], a
	ld de, MAPOBJECT_SPAWN_MODS - MAPOBJECT_SPAWN_STATE
	add hl, de
	ld a, [hl]
	and ~(OW_NOCTURNAL | OW_DIURNAL | OW_TIMID | OW_SLUGGISH)
	or OW_BOLD
	ld [hl], a
	ret

ResetJohtoAlphaSpots::
; The gone flags of Johto's alpha spots are cleared (on a Johto League win).
	ld de, EVENT_ALPHA_JOHTO_FIRST
	ld c, EVENT_ALPHA_JOHTO_END - EVENT_ALPHA_JOHTO_FIRST
	jr ResetAlphaSpotFlags

ResetKantoAlphaSpots::
; The same for Kanto's (on a Kanto League win).
	ld de, EVENT_ALPHA_KANTO_FIRST
	ld c, EVENT_ALPHA_KANTO_END - EVENT_ALPHA_KANTO_FIRST
	jr ResetAlphaSpotFlags

ResetHoennAlphaSpots::
; The same for Hoenn's (on a Hoenn League win).
	ld de, EVENT_ALPHA_HOENN_FIRST
	ld c, EVENT_ALPHA_HOENN_END - EVENT_ALPHA_HOENN_FIRST
ResetAlphaSpotFlags:
; Clears c event flags from de on.
.loop
	push bc
	push de
	ld b, RESET_FLAG
	call EventFlagAction
	pop de
	inc de
	pop bc
	dec c
	jr nz, .loop
	ret

InitAlphaSpots::
; On arrival: no alpha spots placed yet.
	xor a
	ld [wWildAlpha], a
	ld hl, wAlphaSpotObjects
	ld bc, MAX_ALPHA_SPOTS
	rst ByteFill
	ld a, LOW(ALPHA_NO_FLAG)
	ld hl, wAlphaSpotGone
	ld [hli], a
	ld [hl], a
	ret

PlaceAlphaSpots::
; On arrival (after the spawn area is built): place this map's alpha spots
; whose flags allow them and whose chances come up.
	ld hl, AlphaSpots
.loop
	ld a, [hl]
	cp -1
	ret z
	ld a, [wMapGroup]
	cp [hl]
	jr nz, .next
	inc hl
	ld a, [wMapNumber]
	cp [hl]
	dec hl
	jr nz, .next
	push hl
	ld de, wAlphaSpotEntry
	ld bc, ALPHA_SPOT_LENGTH
	rst CopyBytes
	call TryAlphaSpot
	pop hl
.next
	ld bc, ALPHA_SPOT_LENGTH
	add hl, bc
	jr .loop

TryAlphaSpot:
; wAlphaSpotEntry: place it, unless it's gone, its flag doesn't allow it or its
; chance doesn't come up.
	ld hl, wAlphaSpotEntry + ALPHA_SPOT_GONE_FLAG
	call .CheckFlag
	ret nz ; gone for good
	ld hl, wAlphaSpotEntry + ALPHA_SPOT_FLAG
	call .CheckFlag
	jr c, .chance ; no condition
	ld b, a ; nz if set
	ld a, [wAlphaSpotEntry + ALPHA_SPOT_RULE]
	cp ALPHA_IF_CLEAR
	jr z, .if_clear
	ld a, b
	and a
	ret z ; not set
	jr .chance
.if_clear
	ld a, b
	and a
	ret nz ; set
.chance
	ld a, [wAlphaSpotEntry + ALPHA_SPOT_CHANCE]
	cp 100
	jr nc, .place
	ld b, a
	ld a, 100
	call RandomRange
	cp b
	ret nc
.place
	farjp AddAlphaSpotSpawn

.CheckFlag:
; hl = a flag word: carry if it's ALPHA_NO_FLAG (and z), else a = nz if set.
	ld a, [hli]
	ld e, a
	ld d, [hl]
	and d
	inc a
	jr nz, .flag
	scf
	ret ; (z: ALPHA_NO_FLAG isn't "set")
.flag
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	ret

AlphaWildColor::
; After SetWildMonColor: an alpha's colors are its own.
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE
	ret nz
	ld a, [wWildAlpha]
	bit WILD_ALPHA_F, a
	ret z
	ld a, MONCOLOR_ALPHA
	ld [wWildMonColor], a
	ret

AlphaHardModeEVs::
; In Hard mode, an alpha's EVs (wWildMonEVs) are MAX_EV in every stat, scaled
; like a trainer boss's (level x 4 / 256: full from level 64).
	ld a, [wWildAlpha]
	bit WILD_ALPHA_F, a
	ret z
	ld a, [wHardMode] ; 0 = Hard
	and a
	ret nz
	ld a, [wCurPartyLevel]
	cp 64
	ld a, MAX_EV
	jr nc, .got_ev
	ld a, [wCurPartyLevel]
	add a
	add a ; level x 4 (below 256)
	ld b, a
	swap a
	rrca
	rrca
	and %00000011 ; / 64
	cpl
	inc a
	add b ; x 63/64 = x MAX_EV/256
.got_ev
	ld hl, wWildMonEVs
	ld bc, NUM_STATS
	rst ByteFill
	ret

AlphaEnemyHUDMark::
; Wild battle HUD: "α" right of the caught Poké Ball for an alpha.
	ld a, [wWildAlpha]
	bit WILD_ALPHA_F, a
	ret z
	hlcoord 2, 1
	ld [hl], 'α'
	ret

AlphaPlayerHUDMark::
; Player HUD: "α" left of the level for a Pokémon caught as an alpha.
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1Flags
	call GetPartyLocation
	bit MON_ALPHA_F, [hl]
	ret z
	hlcoord 10, 8
	ld [hl], 'α'
	ret

AlphaBeaten::
; The wild Pokemon fainted: if it's an alpha, it gives Exp x1.5 and a drop.
	ld hl, wWildAlpha
	bit WILD_ALPHA_F, [hl]
	ret z
	set WILD_ALPHA_BEATEN_F, [hl]
	ret

WildSpawnAlphaDrop::
; After a wild spawn battle: wScriptVar = the item a beaten alpha dropped, or 0.
; A beaten or caught alpha spot's gone flag is set. wWildAlpha is cleared.
	xor a
	ld [wScriptVar], a
	ld hl, wWildAlpha
	ld a, [hl]
	ld [hl], 0
	push af
	and (1 << WILD_ALPHA_BEATEN_F) | (1 << WILD_ALPHA_CAUGHT_F)
	call nz, .SetGoneFlag
	ld hl, wAlphaSpotGone
	ld a, LOW(ALPHA_NO_FLAG)
	ld [hli], a
	ld [hl], a
	pop af
	bit WILD_ALPHA_BEATEN_F, a
	ret z
	call AlphaRollDrop
	call GetItemIDFromIndex
	ld [wScriptVar], a
	ret

.SetGoneFlag:
	ld hl, wAlphaSpotGone
	ld a, [hli]
	ld e, a
	ld d, [hl]
	and d
	inc a
	ret z ; ALPHA_NO_FLAG
	ld b, SET_FLAG
	jmp EventFlagAction

AlphaRollDrop:
; hl = a drop's item index, rolled by tier: common 50%, uncommon 35%, rare 12%,
; very rare 3%.
	call Random
	cp 50 percent
	jr c, .common
	cp 85 percent
	jr c, .uncommon
	cp 97 percent
	jr c, .rare
; very rare
	ld hl, AlphaVeryRareDrops
	ld a, NUM_ALPHA_VERY_RARE_DROPS
	jr .from_list

.rare
; a Rare Candy, an Ability Capsule or a strong held item
	ld a, 3
	call RandomRange
	ld hl, RARE_CANDY
	and a
	ret z
	ld hl, ABILITY_CAPSULE
	dec a
	ret z
	ld hl, AlphaHeldDrops
	ld a, NUM_ALPHA_HELD_DROPS
	jr .from_list

.uncommon
; a bigger Exp Candy, or one of AlphaUncommonDrops
	ld a, NUM_ALPHA_UNCOMMON_DROPS + 1
	call RandomRange
	and a
	jr z, .big_candy
	dec a
	ld hl, AlphaUncommonDrops
	jr .list_entry

.big_candy
	call AlphaCandySize
	inc a
	jr .candy

.common
; its type's item (2 in 5), a small Exp Candy, a vitamin or a valuable
	ld a, 5
	call RandomRange
	cp 2
	jr c, .type_item
	jr z, .small_candy
	ld hl, AlphaVitaminDrops
	cp 3
	ld a, NUM_ALPHA_VITAMIN_DROPS
	jr z, .from_list
	ld hl, AlphaValuableDrops
	ld a, NUM_ALPHA_VALUABLE_DROPS
	jr .from_list

.type_item
	ld a, [wWildAlphaSpecies]
	ld [wCurSpecies], a
	call GetBaseData
	call Random
	rrca
	ld a, [wBaseType1]
	jr nc, .got_type
	ld a, [wBaseType2]
.got_type
	ld b, a
	ld hl, AlphaTypeItems
.type_loop
	ld a, [hli]
	cp -1
	jr z, .small_candy ; no item for its type
	cp b
	jr z, .read_word
	inc hl
	inc hl
	jr .type_loop

.small_candy
	call AlphaCandySize
.candy
	ld hl, AlphaCandies
	jr .list_entry

.from_list
; hl = a random entry of the list hl of a entries
	call RandomRange
.list_entry
; hl = entry a of the list hl
	add a
	add l
	ld l, a
	adc h
	sub l
	ld h, a
.read_word
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

AlphaCandySize:
; a = the small Exp Candy's size for the badges: S (0) before 8, M (1) before
; 16, then L (2); the bigger one is the next size.
	ld hl, wBadges
	ld b, (NUM_BADGES + 7) / 8
	call CountSetBits
	cp 8
	ld a, 0
	ret c
	ld a, [wNumSetBits]
	cp 16
	ld a, 1
	ret c
	inc a
	ret

AlphaCandies:
	dw EXP_CANDY_S
	dw EXP_CANDY_M
	dw EXP_CANDY_L
	dw EXP_CANDY_XL

AlphaTypeItems:
; type, its boosting item
	dbw NORMAL,       PINK_BOW
	dbw FIGHTING,     BLACKBELT_I
	dbw FLYING,       SHARP_BEAK
	dbw POISON,       POISON_BARB
	dbw GROUND,       SOFT_SAND
	dbw ROCK,         HARD_STONE
	dbw BUG,          SILVERPOWDER
	dbw GHOST,        SPELL_TAG
	dbw STEEL,        METAL_COAT
	dbw FIRE,         CHARCOAL
	dbw WATER,        MYSTIC_WATER
	dbw GRASS,        MIRACLE_SEED
	dbw ELECTRIC,     MAGNET
	dbw PSYCHIC_TYPE, TWISTEDSPOON
	dbw ICE,          NEVERMELTICE
	dbw DRAGON,       DRAGON_FANG
	dbw DARK,         BLACKGLASSES
	dbw FAIRY,        POLKADOT_BOW
	db -1

AlphaVitaminDrops:
	dw HP_UP
	dw PROTEIN
	dw IRON
	dw CALCIUM
	dw ZINC
	dw CARBOS
	assert NUM_ALPHA_VITAMIN_DROPS == (@ - AlphaVitaminDrops) / 2

AlphaValuableDrops:
	dw BIG_MUSHROOM
	dw PEARL
	assert NUM_ALPHA_VALUABLE_DROPS == (@ - AlphaValuableDrops) / 2

AlphaUncommonDrops:
	dw PP_UP
	dw STAR_PIECE
	dw BIG_PEARL
	dw MINT
	assert NUM_ALPHA_UNCOMMON_DROPS == (@ - AlphaUncommonDrops) / 2

AlphaHeldDrops:
	dw LEFTOVERS
	dw LIFE_ORB
	dw CHOICE_BAND
	dw CHOICE_SPECS
	dw CHOICE_SCARF
	dw ASSAULT_VEST
	dw FOCUS_SASH
	dw EXPERT_BELT
	assert NUM_ALPHA_HELD_DROPS == (@ - AlphaHeldDrops) / 2

AlphaVeryRareDrops:
	dw ABILITY_PATCH
	dw EXP_CANDY_XL
	assert NUM_ALPHA_VERY_RARE_DROPS == (@ - AlphaVeryRareDrops) / 2

INCLUDE "game/data/wild/alpha_spots.asm"
