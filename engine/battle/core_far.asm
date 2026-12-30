; Battle Core code moved out of the Battle Core bank (double battles phase 1, item 7) to make
; room there: enemy mon loading, EXP and the EXP bar, and the link battle records.
; Calls between here and Battle Core are farcall/farjp (far calls keep a, bc, de, hl and the
; flags). Code here must not pass Battle Core a pointer to data in this bank, or the reverse.

KnockedOffBit:
; a = party index -> a = its bit in wKnockedOffMons (1 << index). Preserves bc, de, hl.
	push bc
	ld b, a
	inc b
	xor a
	scf
.loop
	rla
	dec b
	jr nz, .loop
	pop bc
	ret

SetBattleMonAbilityAndItem:
; InitBattleMon: set wBattleMonAbility, and clear wBattleMonItem if Knock Off
; suppressed this mon's item earlier in the battle. Preserves bc, de, hl.
	push hl
	ld a, [wCurPartyMon]
	call KnockedOffBit
	ld hl, wKnockedOffMons
	and [hl]
	jr z, .done
	xor a
	ld [wBattleMonItem], a
.done
	pop hl
	farjp SetBattleMonAbility

_LoadEnemyMon:
; Initialize enemy monster parameters
; To do this we pull the species from wTempEnemyMonSpecies

; Notes:
;   BattleRandom is used to ensure sync between Game Boys

; Clear the whole enemy mon struct (wEnemyMon)
	xor a
	ld hl, wEnemyMonSpecies
	ld bc, wEnemyMonEnd - wEnemyMon
	rst ByteFill

; We don't need to be here if we're in a link battle
	ld a, [wLinkMode]
	and a
	jr z, .not_link
	farjp InitEnemyMon
.not_link

; Make sure everything knows what species we're working with
	ld a, [wTempEnemyMonSpecies]
	ld [wEnemyMonSpecies], a
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a

; Grab the BaseData for this species
	call GetBaseData

; Let's get the item:

; Is the item predetermined?
	ld a, [wBattleMode]
	dec a
	jr z, .WildItem

; If we're in a trainer battle, the item is in the party struct
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1Item
	call GetPartyLocation ; bc = PartyMon[wCurPartyMon] - wPartyMons
	ld b, [hl]
; unless Knock Off suppressed it earlier in the battle
	ld a, [wCurPartyMon]
	call KnockedOffBit
	ld hl, wKnockedOffMons + 1
	and [hl]
	jr z, .UpdateItem
	ld b, NO_ITEM
	jr .UpdateItem

.WildItem:
; In a wild battle, we pull from the item slots in BaseData

; Force Item1
; Used for Ho-Oh, Lugia and Snorlax encounters
	ld a, [wBattleType]
	cp BATTLETYPE_FORCEITEM
; 16 bit
	push af
	ld hl, wBaseItem1
	call GetItemIDFromHL
	ld b, a
	pop af
	jr z, .UpdateItem

; Failing that, it's all up to chance
;  Effective chances:
;    50% None
;    37.5% Item1
;    12.5% Item2

; 50% chance of getting an item (more with a build quality tier)
	farcall WildQualityNoItemChance
	ld b, a
	call BattleRandom
	cp b
	ld b, NO_ITEM
	jr c, .UpdateItem

; From there, an 8% chance for Item2
; item 1
	ld hl, wBaseItem1
	call GetItemIDFromHL
	ld b, a
	call BattleRandom
	cp 25 percent ; 25% of 50% = 12.5% Item2
	jr nc, .UpdateItem
; item 2
	ld hl, wBaseItem2
	call GetItemIDFromHL
	ld b, a

.UpdateItem:
	ld a, b
	ld [wEnemyMonItem], a

; Initialize DVs

; If we're in a trainer battle, DVs are predetermined
	ld a, [wBattleMode]
	and a
	jr z, .InitDVs

	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr z, .InitDVs

; Unknown
	ld hl, wEnemyBackupDVs
	ld de, wEnemyMonDVs
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	jmp .Happiness

.InitDVs:
	xor a
	ld [wTempByteValue], a ; a wild Unown's tries for an unlocked letter
	ld a, [wBattleMode]
	dec a
	jr z, .WildDVs

; Custom DVs
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1DVs
	call GetPartyLocation
	ld b, [hl]
	inc hl
	ld c, [hl]
	jr .UpdateDVs

.WildDVs
; Wild DVs
; Here's where the fun starts

; Roaming monsters (Entei, Raikou) work differently
; They have their own structs, which are shorter than normal
	ld a, [wBattleType]
	cp BATTLETYPE_ROAMING
	jr nz, .NotRoaming

; Grab HP
	farcall GetRoamMonHP
	ld a, [hl]
; Check if the HP has been initialized
	and a
; We'll do something with the result in a minute
	push af

; Grab DVs
	farcall GetRoamMonDVs
	inc hl
	ld a, [hld]
	ld c, a
	ld b, [hl]

; Get back the result of our check
	pop af
; If the RoamMon struct has already been initialized, we're done
	jr nz, .UpdateDVs

; If it hasn't, we need to initialize the DVs
; (HP is initialized at the end of the battle)
	farcall GetRoamMonDVs
	inc hl
	call BattleRandom
	ld [hld], a
	ld c, a
	call BattleRandom
	ld [hl], a
	ld b, a
; We're done with DVs
	jr .UpdateDVs

.NotRoaming:
; Register a contains wBattleType

; A wandering wild Pokémon keeps the DVs it was shown with
	ld a, [wWildSpawnBattle]
	and a
	jr z, .not_spawn
	ld a, [wWildSpawnDVs]
	ld b, a
	ld a, [wWildSpawnDVs + 1]
	ld c, a
	jr .UpdateDVs

.not_spawn
	ld a, [wBattleType]
; Forced shiny battle type
; Used by Red Gyarados at Lake of Rage
	cp BATTLETYPE_FORCESHINY
	jr nz, .GenerateDVs

	lb bc, ATKDEFDV_SHINY, SPDSPCDV_SHINY ; $ea / $aa
	jr .UpdateDVs

.GenerateDVs:
; Generate new random DVs
	call BattleRandom
	ld b, a
	call BattleRandom
	ld c, a
	call ShinyCharmBattleDVs
	farcall WildQualityDVs

.UpdateDVs:
; Input DVs in register bc
	ld hl, wEnemyMonDVs
	ld a, b
	ld [hli], a
	ld [hl], c

; We've still got more to do if we're dealing with a wild monster
	ld a, [wBattleMode]
	dec a
	jp nz, .Happiness
	farcall SetWildMonColor
	farcall AlphaWildColor

; Species-specfic:

; Unown
	ld a, [wTempEnemyMonSpecies]
	call GetPokemonIndexFromID ; will be preserved for the Magikarp check
	ld a, l
	sub LOW(UNOWN)
	if HIGH(UNOWN) == 0
		or h
	else
		jr nz, .Magikarp
		ld a, h
		if HIGH(UNOWN) == 1
			dec a
		else
			cp HIGH(UNOWN)
		endc
	endc
	jr nz, .Magikarp

; Get letter based on DVs
	ld hl, wEnemyMonDVs
	predef GetUnownLetter
; Can't use any letters that haven't been unlocked
; If combined with forced shiny battletype, causes an infinite loop
	call CheckUnownLetter
	jp nc, .Happiness ; skip the Magikarp check
; A letter that isn't unlocked: other DVs, up to UNOWN_LETTER_TRIES times; after that the
; Unown is taken with the letter it has. The elite tier's DVs are fixed (one letter), so for
; it each DV is 9 or more with any letter.
	ld hl, wTempByteValue
	inc [hl]
	ld a, [hl]
	cp UNOWN_LETTER_TRIES
	jp nc, .Happiness
	call BattleRandom
	ld b, a
	call BattleRandom
	ld c, a
	call ShinyCharmBattleDVs
	farcall GetWildQualityTier
	cp WILDQUALITY_ELITE
	jr c, .unown_quality
	ld a, b
	or $99
	ld b, a
	ld a, c
	or $99
	ld c, a
	jp .UpdateDVs

.unown_quality
	farcall WildQualityDVs
	jp .UpdateDVs

.Magikarp:
; These filters are untranslated.
; They expect at wMagikarpLength a 2-byte value in mm,
; but the value is in feet and inches (one byte each).

; The first filter is supposed to make very large Magikarp even rarer,
; by targeting those 1600 mm (= 5'3") or larger.
; After the conversion to feet, it is unable to target any,
; since the largest possible Magikarp is 5'3", and $0503 = 1283 mm.
	ld a, l
	sub LOW(MAGIKARP)
	if HIGH(MAGIKARP) == 0
		or h
	else
		jr nz, .Happiness
		if HIGH(MAGIKARP) == 1
			dec h
		else
			ld a, h
			cp HIGH(MAGIKARP)
		endc
	endc
	jr nz, .Happiness

; Get Magikarp's length
	ld de, wEnemyMonDVs
	ld bc, wPlayerID
	farcall CalcMagikarpLength

; No reason to keep going if length > 1536 mm (i.e. if HIGH(length) > 6 feet)
	ld a, [wMagikarpLength]
	cp 5
	jr nz, .CheckMagikarpArea

; 5% chance of skipping both size checks
	call Random
	cp 5 percent
	jr c, .CheckMagikarpArea
; Try again if length >= 1616 mm (i.e. if LOW(length) >= 4 inches)
	ld a, [wMagikarpLength + 1]
	cp 4
	jp nc, .GenerateDVs

; 20% chance of skipping this check
	call Random
	cp 20 percent - 1
	jr c, .CheckMagikarpArea
; Try again if length >= 1600 mm (i.e. if LOW(length) >= 3 inches)
	ld a, [wMagikarpLength + 1]
	cp 3
	jp nc, .GenerateDVs

.CheckMagikarpArea:
	ld a, [wMapGroup]
	cp GROUP_RED_GYARADOS_LAKE
	jr nz, .Happiness
	ld a, [wMapNumber]
	cp MAP_RED_GYARADOS_LAKE
	jr nz, .Happiness
; 40% chance of not flooring
	call Random
	cp 39 percent + 1
	jr c, .Happiness
; Try again if length < 1024 mm (i.e. if HIGH(length) < 3 feet)
	ld a, [wMagikarpLength]
	cp 3
	jp c, .GenerateDVs ; try again

; Finally done with DVs

.Happiness:
; A new wild Pokemon gets random EVs (not when reloading one that's transformed
; or being caught: that path keeps its DVs, and wWildMonEVs still holds its EVs)
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE
	jr nz, .no_wild_evs
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .no_wild_evs
	call RollWildMonEVs
	farcall AlphaHardModeEVs
.no_wild_evs
; Set happiness
	ld a, BASE_HAPPINESS
	ld [wEnemyMonHappiness], a
; Set level
	ld a, [wCurPartyLevel]
	ld [wEnemyMonLevel], a
; Fill stats, with the EVs of the trainer's party mon or the wild Pokemon
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr z, .trainer_evs
	and a ; WILD_BATTLE
	jr nz, .wild_stats
; not in battle (a gift sent to the box): no EVs, and no nature in these stats
	ld [wWildMonMarks], a
	ld a, [wEnemyMonDVs]
	ld [wWildMonDVs], a
	ld a, [wEnemyMonDVs + 1]
	ld [wWildMonDVs + 1], a
	ld b, FALSE
	ld hl, wWildMonEVs - 1
	jr .fill_stats
.wild_stats
	ld a, [wEnemyMonDVs]
	ld [wWildMonDVs], a
	ld a, [wEnemyMonDVs + 1]
	ld [wWildMonDVs + 1], a
	ld hl, wWildMonEVs - 1
	jr .ev_stats
.trainer_evs
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1EVs - 1
	call GetPartyLocation
.ev_stats
	ld b, TRUE
.fill_stats
	ld de, wEnemyMonMaxHP
	predef CalcMonStats

; If we're in a trainer battle,
; get the rest of the parameters from the party struct
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr z, .OpponentParty

; If we're in a wild battle, check wild-specific stuff
	and a
	jr z, .TreeMon

	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .Moves

.TreeMon:
; If we're headbutting trees, some monsters enter battle asleep
	call CheckSleepingTreeMon
	; a = carry ? TREEMON_SLEEP_TURNS : 0
	sbc a
	and TREEMON_SLEEP_TURNS
	ld hl, wEnemyMonStatus
	ld [hli], a

; No charm (wild PokÃ©mon wear none)
	xor a
	ld [hli], a

; Full HP..
	ld a, [wEnemyMonMaxHP]
	ld [hli], a
	ld a, [wEnemyMonMaxHP + 1]
	ld [hl], a

; ..unless it's a RoamMon
	ld a, [wBattleType]
	cp BATTLETYPE_ROAMING
	jr nz, .Moves

; Grab HP
	farcall GetRoamMonHP
	ld a, [hl]
; Check if it's been initialized again
	and a
	jr z, .InitRoamHP
; Update from the struct if it has
	ld a, [hl]
	ld [wEnemyMonHP + 1], a
	jr .Moves

.InitRoamHP:
; HP only uses the lo byte in the RoamMon struct since
; Raikou and Entei will have < 256 hp at level 40
	ld a, [wEnemyMonHP + 1]
	ld [hl], a
	jr .Moves

.OpponentParty:
; Get HP from the party struct
	ld hl, (wOTPartyMon1HP + 1)
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld a, [hld]
	ld [wEnemyMonHP + 1], a
	ld a, [hld]
	ld [wEnemyMonHP], a

; Make sure everything knows which monster the opponent is using
	ld a, [wCurPartyMon]
	ld [wCurOTMon], a

; Get status and charm from the party struct
	dec hl
	ld a, [hli] ; OTPartyMonStatus
	ld [wEnemyMonStatus], a
	ld a, [hl] ; OTPartyMonCharm
	ld [wEnemyMonCharm], a

.Moves:
	ld hl, wBaseType1
	ld de, wEnemyMonType1
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a

; Get moves
	ld de, wEnemyMonMoves
; Are we in a trainer battle?
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .WildMoves
; Then copy moves from the party struct
	ld hl, wOTPartyMon1Moves
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld bc, NUM_MOVES
	rst CopyBytes
	jr .PP

.WildMoves:
; Clear wEnemyMonMoves
	xor a
	ld h, d
	ld l, e
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld [wSkipMovesBeforeLevelUp], a
; Fill moves based on level
	predef FillMoves
; then egg and TM moves with a build quality tier
	farcall WildQualityMoves

.PP:
; Trainer battle?
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr z, .TrainerPP

; Fill wild PP
	ld hl, wEnemyMonMoves
	ld de, wEnemyMonPP
	predef FillPP
	jr .Finish

.TrainerPP:
; Copy PP from the party struct
	ld hl, wOTPartyMon1PP
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld de, wEnemyMonPP
	ld bc, NUM_MOVES
	rst CopyBytes

.Finish:
; Copy the first five base stats (the enemy mon's base Sp. Atk
; is also used to calculate Sp. Def stat experience)
	ld hl, wBaseStats
	ld de, wEnemyMonBaseStats
	ld b, NUM_STATS - 1
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .loop

	ld a, [wBaseCatchRate]
	ld [de], a
	inc de

	ld a, [wBaseExp]
	ld [de], a

	ld a, [wTempEnemyMonSpecies]
	ld [wNamedObjectIndex], a

	call GetPokemonName

; Did we catch it?
	ld a, [wBattleMode]
	and a
	ret z

; Update enemy nickname
	ld hl, wStringBuffer1
	ld de, wEnemyMonNickname
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
; a trainer's Pokemon with a nickname (the party's nickname line) uses it
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .no_trainer_nickname
	ld hl, wOTPartyMonNicknames
	ld a, [wCurPartyMon]
	call SkipNames
	ld a, [hl]
	and a ; ReadTrainerParty leaves the others zeroed
	jr z, .no_trainer_nickname
	ld de, wEnemyMonNickname
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
.no_trainer_nickname

; Saw this mon
	ld a, [wTempEnemyMonSpecies]
	call SetSeenMon

	ld hl, wEnemyMonStats
	ld de, wEnemyStats
	ld bc, NUM_BATTLE_STATS * 2
	rst CopyBytes
	farjp ApplyStatusEffectOnEnemyStats

CheckSleepingTreeMon:
; Return carry if species is in the list
; for the current time of day

; Don't do anything if this isn't a tree encounter
	ld a, [wBattleType]
	cp BATTLETYPE_TREE
	jr nz, .NotSleeping

	ld a, [wTempEnemyMonSpecies]
	call GetPokemonIndexFromID
	ld b, h
	ld c, l

; Get list for the time of day
	ld hl, AsleepTreeMonsMorn
	ld a, [wTimeOfDay]
	cp DAY_F
	jr c, .Check
	ld hl, AsleepTreeMonsDay
	jr z, .Check
	ld hl, AsleepTreeMonsNite

.Check:
	ld de, 2 ; length of species id
	call IsInWordArray
; If it's a match, the opponent is asleep
	ret c

.NotSleeping:
	and a
	ret

INCLUDE "game/data/wild/treemons_asleep.asm"

DEF UNOWN_LETTER_TRIES EQU 16

CheckUnownLetter:
; Return carry if the Unown letter hasn't been unlocked yet. With none unlocked, only a script's
; battle can have an Unown: any letter will do.

	ld a, [wUnlockedUnowns]
	and a
	ret z ; nc
	ld c, a
	ld de, 0

.loop

; Don't check this set unless it's been unlocked
	srl c
	jr nc, .next

; Is our letter in the set?
	ld hl, UnlockedUnownLetterSets
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a

	push de
	ld a, [wUnownLetter]
	ld de, 1
	push bc
	call IsInArray
	pop bc
	pop de

	jr c, .match

.next
; Make sure we haven't gone past the end of the table
	inc e
	inc e
	ld a, e
	cp NUM_UNLOCKED_UNOWN_SETS * 2
	jr c, .loop

; Hasn't been unlocked, or the letter is invalid
	scf
	ret

.match
; Valid letter
	and a
	ret

INCLUDE "game/data/wild/unlocked_unowns.asm"

GiveExperiencePoints:
; Give experience to the party mons in bitfield a (bit n: party mon n).
; Then reset the participants (ResetBattleParticipants), as when the enemy faints.
; Don't give experience if linked or in a cup battle.
	ld [wExpRecipients], a
	ld a, [wLinkMode]
	and a
	ret nz

	ld a, [wBattleType]
	cp BATTLETYPE_CUP
	ret z
	
	xor a
	ld [wCurPartyMon], a
	ld bc, wPartyMon1Species

.loop
	ld hl, MON_HP
	add hl, bc
	ld a, [hli]
	or [hl]
	jmp z, .next_mon ; fainted

	push bc
	ld hl, wExpRecipients
	ld a, [wCurPartyMon]
	ld c, a
	ld b, CHECK_FLAG
	ld d, 0
	predef SmallFarFlagAction
	ld a, c
	and a
	pop bc
	jmp z, .next_mon

; Give EVs
	ld de, 0 ; e bit 1: Macho Brace (x2); d: a Power item's stat (NUM_STATS - index), or 0
	ld hl, MON_ITEM
	add hl, bc
	ld a, [hl]
	and a
	jr z, .no_macho_brace
	push de
	push bc
	ld b, a
	ld a, HELD_MACHO_BRACE
	farcall ItemHasHeldEffect
	jr z, .macho_brace
	ld a, HELD_POWER_ITEM
	farcall ItemHasHeldEffect
	ld h, b
	ld l, c
	pop bc
	pop de
	jr nz, .no_macho_brace
	ld a, NUM_STATS
	sub l
	ld d, a
	jr .no_macho_brace

.macho_brace
	pop bc
	pop de
	set 1, e
.no_macho_brace
	; its charm (an effect the item has too still counts once)
	ld hl, MON_CHARM
	add hl, bc
	bit 1, e
	jr nz, .charm_power_item
	push bc
	ld a, HELD_MACHO_BRACE
	call MonCharmHasHeldEffect
	pop bc
	jr nz, .charm_power_item
	set 1, e
.charm_power_item
	; the Macho Charm boon doubles as the Macho Brace does (once with both)
	bit 1, e
	jr nz, .got_macho
	ld a, BOON_MACHO_CHARM
	call CheckBoon
	jr z, .got_macho
	set 1, e
.got_macho
	ld a, d
	and a
	jr nz, .got_ev_items
	push bc
	ld a, HELD_POWER_ITEM
	call MonCharmHasHeldEffect
	ld a, c
	pop bc
	jr nz, .got_ev_items
	ld l, a
	ld a, NUM_STATS
	sub l
	ld d, a
.got_ev_items
	ld hl, MON_EVS
	add hl, bc
	push bc
	ld a, [wEnemyMonSpecies]
	ld [wCurSpecies], a
	call GetBaseData
; EV yield format: %hhaaddss %ttff0000
; h = hp, a = atk, d = def, s = spd
; t = sat, f = sdf, 0 = unused bits
	ld a, [wBaseHPAtkDefSpdEVs]
	ld b, a
	ld c, NUM_STATS ; six EVs
.ev_loop
	rlc b
	rlc b
	ld a, b
	and %11
; a Power item adds 8 to its stat's yield
	push hl
	ld l, a
	ld a, c
	cp d
	ld a, l
	pop hl
	jr nz, .no_power_item
	add 8
.no_power_item
; an equipped training charm adds TRAINING_CHARM_EVS to its stat's yield
	push af
	ld a, NUM_STATS
	sub c
	add BOON_HP_CHARM
	call CheckBoon
	jr z, .no_training_charm
	pop af
	add TRAINING_CHARM_EVS
	push af
.no_training_charm
	pop af
	bit 1, e
	jr z, .no_macho_brace_boost
	add a
.no_macho_brace_boost
; Add the EVs gained, each stat capped at MAX_EV (no total cap, on purpose:
; like Gen 2 stat experience)
	push de ; the boost flags in e
	add [hl]
	jr c, .ev_overflow
	cp MAX_EV + 1
	jr c, .got_ev
.ev_overflow
	ld a, MAX_EV
.got_ev
	ld [hli], a
	pop de
	dec c
	jr z, .evs_done
; Use the second byte for Sp.Atk and Sp.Def
	ld a, c
	cp 2 ; two stats left, Sp.Atk and Sp.Def
	jr nz, .ev_loop
	ld a, [wBaseSpAtkSpDefEVs]
	ld b, a
	jr .ev_loop
.evs_done
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
	ld a, [wEnemyMonBaseExp]
	ldh [hMultiplicand + 2], a
	ld a, [wEnemyMonLevel]
	ldh [hMultiplier], a
	call Multiply
	ld a, 7
	ldh [hDivisor], a
	ld b, 4
	call Divide
; An Exp. Share recipient gets a part: halve it wExpShareShift times
	ld a, [wExpShareShift]
	and a
	jr z, .full_share
.share_loop
	ld hl, hQuotient
	srl [hl]
	inc hl
	rr [hl]
	inc hl
	rr [hl]
	inc hl
	rr [hl]
	dec a
	jr nz, .share_loop
.full_share
; Boost Experience for traded Pokemon
	pop bc
	ld hl, MON_OT_ID
	add hl, bc
	ld a, [wPlayerID]
	cp [hl]
	jr nz, .boosted
	inc hl
	ld a, [wPlayerID + 1]
	cp [hl]
	ld a, 0 ; no-optimize a = 0
	jr z, .no_boost

.boosted
	call BoostExp
	ld a, 1

.no_boost
; Boost experience for a Trainer Battle
	ld [wStringBuffer2 + 2], a
	ld a, [wBattleMode]
	dec a
	call nz, BoostExp
; Boost experience for a beaten alpha
	ld a, [wWildAlpha]
	bit WILD_ALPHA_BEATEN_F, a
	call nz, BoostExp
; Boost experience for Lucky Egg
	push bc
	ld a, MON_ITEM
	call GetPartyParamLocation
	ld a, [hl]
	call GetItemIndexFromID
	cphl16 LUCKY_EGG
	jr z, .lucky_egg
	ld a, BOON_EXP_CHARM
	call CheckBoon
	call nz, BoostExpQuarter
	jr .no_exp_boost
.lucky_egg
	call BoostExp
.no_exp_boost
	ldh a, [hQuotient + 3]
	ld [wStringBuffer2 + 1], a
	ldh a, [hQuotient + 2]
	ld [wStringBuffer2], a
	ld a, [wCurPartyMon]
	ld hl, wPartyMonNicknames
	call GetNickname
	ld hl, Text_MonGainedExpPoint
	;call BattleTextbox
	ld a, [wStringBuffer2 + 1]
	ldh [hQuotient + 3], a
	ld a, [wStringBuffer2]
	ldh [hQuotient + 2], a
	pop bc
	call AnimateExpBar
	push bc
	call LoadTilemapToTempTilemap
	pop bc
; Pokemon at or above the level cap don't gain EXP. Otherwise the cap clamp
; below lowers their EXP to the cap level's amount, and once the cap rises
; their next "level up" drops their level and loops through every level,
; trying to learn their whole learnset.
	ld hl, MON_LEVEL
	add hl, bc
	ld a, [wLevelCap]
	cp [hl]
	jmp z, .next_mon
	jmp c, .next_mon
	ld hl, MON_EXP + 2
	add hl, bc
	ld d, [hl]
	ldh a, [hQuotient + 3]
	add d
	ld [hld], a
	ld d, [hl]
	ldh a, [hQuotient + 2]
	adc d
	ld [hl], a
	jr nc, .no_exp_overflow
	dec hl
	inc [hl]
	jr nz, .no_exp_overflow
	ld a, $ff
	ld [hli], a
	ld [hli], a
	ld [hl], a

.no_exp_overflow
	ld a, [wCurPartyMon]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	ld [wCurSpecies], a
	call GetBaseData
	push bc
	ld a, [wLevelCap]
	ld d, a
	farcall CalcExpAtLevel
	pop bc
	ld hl, MON_EXP + 2
	add hl, bc
	push bc
	ldh a, [hQuotient + 1]
	ld b, a
	ldh a, [hQuotient + 2]
	ld c, a
	ldh a, [hQuotient + 3]
	ld d, a
	ld a, [hld]
	sub d
	ld a, [hld]
	sbc c
	ld a, [hl]
	sbc b
	jr c, .not_max_exp
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, d
	ld [hld], a

.not_max_exp
; Check if the mon leveled up
	xor a ; PARTYMON
	ld [wMonType], a
	predef CopyMonToTempMon
	farcall CalcLevel
	pop bc
	ld hl, MON_LEVEL
	add hl, bc
	ld a, [wLevelCap]
	push bc
	ld b, a
	ld a, [hl]
	cp b
	pop bc
	jmp nc, .next_mon
	cp d
	; never "level up" to a lower level (that would loop through every level)
	jmp nc, .next_mon
; <NICKNAME> grew to level ##!
	push af
	ld a, [wCurPartyMon]
	farcall SwapInPlayerPartyMon ; doubles: load the mon if it's out in the other slot
; a mon that is out: its party HP may be older than the HP it has in battle
	push hl
	ld hl, wCurBattleMon
	cp [hl]
	pop hl
	jr nz, .party_hp_current
	push hl
	push de
	push bc
	call UpdateBattleMonInParty
	pop bc
	pop de
	pop hl
.party_hp_current
	pop af
	ld [wTempLevel], a
	ld a, [wCurPartyLevel]
	push af
	ld a, d
	ld [wCurPartyLevel], a
	ld [hl], a
	ld hl, MON_SPECIES
	add hl, bc
	ld a, [hl]
	ld [wCurSpecies], a
	ld [wTempSpecies], a ; unused?
	call GetBaseData
	ld hl, MON_MAXHP + 1
	add hl, bc
	ld a, [hld]
	ld e, a
	ld d, [hl]
	push de
	ld hl, MON_MAXHP
	add hl, bc
	ld d, h
	ld e, l
	ld hl, MON_EVS - 1
	add hl, bc
	push bc
	ld b, TRUE
	predef CalcMonStats
	pop bc
	pop de
	ld hl, MON_MAXHP + 1
	add hl, bc
	ld a, [hld]
	sub e
	ld e, a
	ld a, [hl]
	sbc d
	ld d, a
	dec hl
	ld a, [hl]
	add e
	ld [hld], a
	ld a, [hl]
	adc d
	ld [hl], a
	ld a, [wCurBattleMon]
	ld d, a
	ld a, [wCurPartyMon]
	cp d
	jr nz, .skip_active_mon_update
	ld de, wBattleMonHP
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld de, wBattleMonMaxHP
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH - MON_MAXHP
	rst CopyBytes
	pop bc
	ld hl, MON_LEVEL
	add hl, bc
	ld a, [hl]
	ld [wBattleMonLevel], a
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .transformed
	ld hl, MON_ATK
	add hl, bc
	ld de, wPlayerStats
	ld bc, PARTYMON_STRUCT_LENGTH - MON_ATK
	rst CopyBytes

.transformed
	xor a ; FALSE
	ld [wApplyStatLevelMultipliersToEnemy], a
	farcall ApplyStatLevelMultiplierOnAllStats
	farcall ApplyStatusEffectOnPlayerStats
	farcall UpdatePlayerHUD
	farcall EmptyBattleTextbox
	call LoadTilemapToTempTilemap
	ld a, $1
	ldh [hBGMapMode], a

.skip_active_mon_update
	farcall LevelUpHappinessMod
	ld a, [wDoubleBattle]
	and a
	jr nz, .grew_text ; doubles: no EXP bar, so always print it
	ld a, [wCurBattleMon]
	ld b, a
	ld a, [wCurPartyMon]
	cp b
	jr z, .skip_exp_bar_animation
.grew_text
	ld de, SFX_HIT_END_OF_EXP_BAR
	call PlaySFX
	call WaitSFX
	ld hl, BattleText_StringBuffer1GrewToLevel
	call StdBattleTextbox
	call LoadTilemapToTempTilemap

.skip_exp_bar_animation
	xor a ; PARTYMON
	ld [wMonType], a
	predef CopyMonToTempMon
	hlcoord 9, 0
	lb bc, 10, 9
	call Textbox
	farcall DoublesPushScreen ; (the box's attributes, over the double battle screen's pics)
	hlcoord 11, 1
	ld bc, 4
	predef PrintTempMonStats
	ld c, 30
	call DelayFrames
	call WaitPressAorB_BlinkCursor
	call SafeLoadTempTilemapToTilemap
	farcall DoublesRestoreAttrs
	xor a ; PARTYMON
	ld [wMonType], a
	ld a, [wCurSpecies]
	ld [wTempSpecies], a ; unused?
	ld a, [wCurPartyLevel]
	push af
	ld c, a
	ld a, [wTempLevel]
	ld b, a

.level_loop
	inc b
	ld a, b
	ld [wCurPartyLevel], a
	push bc
	predef LearnLevelMoves
	pop bc
	ld a, b
	cp c
	jr nz, .level_loop
	pop af
	ld [wCurPartyLevel], a
	ld hl, wEvolvableFlags
	ld a, [wCurPartyMon]
	ld c, a
	ld b, SET_FLAG
	predef SmallFarFlagAction
	pop af
	ld [wCurPartyLevel], a
	farcall RestorePartyMonSwap

.next_mon
	ld a, [wPartyCount]
	ld b, a
	ld a, [wCurPartyMon]
	inc a
	cp b
	jr z, .done
	ld [wCurPartyMon], a
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld b, h
	ld c, l
	jmp .loop

.done
	farjp ResetBattleParticipants

RollWildMonEVs:
; wWildMonEVs = random EVs for the wild Pokemon wCurPartyLevel (roadmap §28):
; about level x 3 in total (75-125%), in units of 4 EVs; half go to the
; species' EV yield stats (weighted by yield), half to random stats (all of
; them if the species yields none). Each stat at most MAX_EV. Needs its base data.
	ld hl, wWildMonEVs
	ld bc, NUM_STATS
	xor a
	rst ByteFill
	ld a, [wCurPartyLevel]
	ld l, a
	ld h, 0
	ld b, h
	ld c, l
	add hl, hl
	add hl, bc
	srl h
	rr l
	srl h
	rr l
	ld a, l ; level x 3 / 4 units (at most 191)
	and a
	ret z
	ld d, a
	srl a
	inc a
	call RandomRange
	ld e, a ; 0 to half of it
	ld a, d
	srl a
	srl a
	cpl
	inc a
	add d
	add e
	ld d, a ; 75-125% of it
	farcall WildQualityEVUnits ; more for a build quality tier
	ld d, a
	srl a
	ld e, a ; yield units
	ld a, d
	sub e
	ld d, a ; random units
; b = the total yield
	lb bc, 0, 0
.sum_yield
	call GetWildEVYield
	add b
	ld b, a
	inc c
	ld a, c
	cp NUM_STATS
	jr nz, .sum_yield
	ld a, b
	and a
	jr nz, .yield_units
	ld a, d
	add e
	ld d, a
	ld e, 0
.yield_units
	ld a, e
	and a
	jr z, .random_units
	dec e
	ld a, b
	call RandomRange
	push de
	ld d, a
	ld c, 0
.find_stat
	call GetWildEVYield
	ld e, a
	ld a, d
	sub e
	jr c, .found_stat
	ld d, a
	inc c
	jr .find_stat
.found_stat
	pop de
	call .AddUnit
	jr .yield_units

.random_units
	ld a, d
	and a
	ret z
	dec d
	ld a, NUM_STATS
	call RandomRange
	ld c, a
	call .AddUnit
	jr .random_units

.AddUnit:
; wWildMonEVs[c] += 4, at most MAX_EV. Preserves bc, de.
	push bc
	ld b, 0
	ld hl, wWildMonEVs
	add hl, bc
	ld a, [hl]
	add 4
	jr c, .max_ev ; (252 + 4 wraps to 0)
	cp MAX_EV + 1
	jr c, .got_ev
.max_ev
	ld a, MAX_EV
.got_ev
	ld [hl], a
	pop bc
	ret

GetWildEVYield:
; a = the base data's EV yield (0-3) for stat c (0-5: hp, atk, def, spd, sat, sdf).
; Format: %hhaaddss %ttff0000. Preserves bc, de, hl.
	push bc
	ld b, c
	ld a, [wBaseHPAtkDefSpdEVs]
	ld c, a
	ld a, b
	sub 4
	jr c, .got_byte
	ld b, a
	ld a, [wBaseSpAtkSpDefEVs]
	ld c, a
.got_byte
	inc b
	ld a, c
.rotate
	rlca
	rlca
	dec b
	jr nz, .rotate
	and %11
	pop bc
	ret

BoostExp:
; Multiply experience by 1.5x
	push bc
; load experience value
	ldh a, [hProduct + 2]
	ld b, a
	ldh a, [hProduct + 3]
	ld c, a
; halve it
	srl b
	rr c
; add it back to the whole exp value
	add c
	ldh [hProduct + 3], a
	ldh a, [hProduct + 2]
	adc b
	ldh [hProduct + 2], a
	pop bc
	ret

BoostExpQuarter:
; Multiply experience by 1.25x (the Exp. Charm boon)
	push bc
	ldh a, [hProduct + 2]
	ld b, a
	ldh a, [hProduct + 3]
	ld c, a
	srl b
	rr c
	srl b
	rr c
	add c
	ldh [hProduct + 3], a
	ldh a, [hProduct + 2]
	adc b
	ldh [hProduct + 2], a
	pop bc
	ret

Text_MonGainedExpPoint:
	text_far Text_Gained
	text_asm
	ld hl, ExpPointsText
	ld a, [wStringBuffer2 + 2] ; IsTradedMon
	and a
	ret z

	ld hl, BoostedExpPointsText
	ret

BoostedExpPointsText:
	text_far _BoostedExpPointsText
	text_end

ExpPointsText:
	text_far _ExpPointsText
	text_end

AnimateExpBar:
	push bc

	ld a, [wDoubleBattle]
	and a
	jmp nz, .finish ; no EXP bar in doubles
	ld hl, wCurPartyMon
	ld a, [wCurBattleMon]
	cp [hl]
	jmp nz, .finish

	ld a, [wLevelCap]
	push bc
	ld b, a
	ld a, [wBattleMonLevel]
	cp b
	pop bc
	jmp nc, .finish

	ldh a, [hProduct + 3]
	ld [wExperienceGained + 2], a
	push af
	ldh a, [hProduct + 2]
	ld [wExperienceGained + 1], a
	push af
	xor a
	ld [wExperienceGained], a
	xor a ; PARTYMON
	ld [wMonType], a
	predef CopyMonToTempMon
	ld a, [wTempMonLevel]
	ld b, a
	ld e, a
	push de
	ld de, wTempMonExp + 2
	call CalcExpBar
	push bc
	ld hl, wTempMonExp + 2
	ld a, [wExperienceGained + 2]
	add [hl]
	ld [hld], a
	ld a, [wExperienceGained + 1]
	adc [hl]
	ld [hld], a
	jr nc, .NoOverflow
	inc [hl]
	jr nz, .NoOverflow
	ld a, $ff
	ld [hli], a
	ld [hli], a
	ld [hl], a

.NoOverflow:
	ld a, [wLevelCap]
	ld d, a
	farcall CalcExpAtLevel
	ldh a, [hProduct + 1]
	ld b, a
	ldh a, [hProduct + 2]
	ld c, a
	ldh a, [hProduct + 3]
	ld d, a
	ld hl, wTempMonExp + 2
	ld a, [hld]
	sub d
	ld a, [hld]
	sbc c
	ld a, [hl]
	sbc b
	jr c, .AlreadyAtMaxExp
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, d
	ld [hld], a

.AlreadyAtMaxExp:
	farcall CalcLevel
	ld a, d
	pop bc
	pop de
	ld d, a
	cp e
	jr nc, .LoopLevels
	ld a, e
	ld d, a

.LoopLevels:
	ld a, [wLevelCap]
	push bc
	ld b, a
	ld a, e
	cp b
	pop bc
	jr nc, .FinishExpBar
	cp d
	jr z, .FinishExpBar
	inc a
	ld [wTempMonLevel], a
	ld [wCurPartyLevel], a
	ld [wBattleMonLevel], a
	push de
	call .PlayExpBarSound
	ld c, $40
	call .LoopBarAnimation
	farcall PrintPlayerHUD
	ld hl, wBattleMonNickname
	ld de, wStringBuffer1
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
	call TerminateExpBarSound
	ld de, SFX_HIT_END_OF_EXP_BAR
	call PlaySFX
	farcall AnimateEndOfExpBar
	call WaitSFX
	ld hl, BattleText_StringBuffer1GrewToLevel
	call StdBattleTextbox
	pop de
	inc e
	ld b, $0
	jr .LoopLevels

.FinishExpBar:
	push bc
	ld b, d
	ld de, wTempMonExp + 2
	call CalcExpBar
	ld a, b
	pop bc
	ld c, a
	call .PlayExpBarSound
	call .LoopBarAnimation
	call TerminateExpBarSound
	pop af
	ldh [hProduct + 2], a
	pop af
	ldh [hProduct + 3], a

.finish
	pop bc
	ret

.PlayExpBarSound:
	push bc
	call WaitSFX
	ld de, SFX_EXP_BAR
	call PlaySFX
	ld c, 10
	call DelayFrames
	pop bc
	ret

.LoopBarAnimation:
	ld d, 3
	dec b
.anim_loop
	inc b
	push bc
	push de
	hlcoord 17, 11
	call PlaceExpBar
	pop de
	ld a, $1
	ldh [hBGMapMode], a
	ld c, d
	call DelayFrames
	xor a
	ldh [hBGMapMode], a
	pop bc
	ld a, c
	cp b
	jr z, .end_animation
	inc b
	push bc
	push de
	hlcoord 17, 11
	call PlaceExpBar
	pop de
	ld a, $1
	ldh [hBGMapMode], a
	ld c, d
	call DelayFrames
	xor a
	ldh [hBGMapMode], a
	dec d
	jr nz, .min_number_of_frames
	ld d, 1
.min_number_of_frames
	pop bc
	ld a, c
	cp b
	jr nz, .anim_loop
.end_animation
	ld a, $1
	ldh [hBGMapMode], a
	ret

FillInExpBar:
	push hl
	call CalcExpBar
	pop hl
	ld de, 7
	add hl, de
	jr PlaceExpBar

CalcExpBar:
; Calculate the percent exp between this level and the next
; Level in b
	push de
	ld d, b
	push de
	farcall CalcExpAtLevel
	pop de
; exp at current level gets pushed to the stack
	ld hl, hMultiplicand
	ld a, [hli]
	push af
	ld a, [hli]
	push af
	ld a, [hl]
	push af
; next level
	inc d
	farcall CalcExpAtLevel
; back up the next level exp, and subtract the two levels
	ld hl, hMultiplicand + 2
	ld a, [hl]
	ldh [hMathBuffer + 2], a
	pop bc
	sub b
	ld [hld], a
	ld a, [hl]
	ldh [hMathBuffer + 1], a
	pop bc
	sbc b
	ld [hld], a
	ld a, [hl]
	ldh [hMathBuffer], a
	pop bc
	sbc b
	ld [hl], a
	pop de

	ld hl, hMultiplicand + 1
	ld a, [hli]
	push af
	ld a, [hl]
	push af

; get the amount of exp remaining to the next level
	ld a, [de]
	dec de
	ld c, a
	ldh a, [hMathBuffer + 2]
	sub c
	ld [hld], a
	ld a, [de]
	dec de
	ld b, a
	ldh a, [hMathBuffer + 1]
	sbc b
	ld [hld], a
	ld a, [de]
	ld c, a
	ldh a, [hMathBuffer]
	sbc c
	ld [hld], a
	xor a
	ld [hl], a
	ld a, 64
	ldh [hMultiplier], a
	call Multiply
	pop af
	ld c, a
	pop af
	ld b, a
.loop
	ld a, b
	and a
	jr z, .done
	srl b
	rr c
	ld hl, hProduct
	srl [hl]
	inc hl
	rr [hl]
	inc hl
	rr [hl]
	inc hl
	rr [hl]
	jr .loop

.done
	ld a, c
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 3]
	cpl
	add $40 + 1
	ld b, a
	ret

PlaceExpBar:
	ld c, $8 ; number of tiles
.loop1
	ld a, b
	sub $8
	jr c, .next
	ld b, a
	ld a, $6a ; full bar
	ld [hld], a
	dec c
	ret z
	jr .loop1

.next
	add $8
	jr z, .loop2
	add $54 ; tile to the left of small exp bar tile
	jr .skip

.loop2
	ld a, $62 ; empty bar

.skip
	ld [hld], a
	ld a, $62 ; empty bar
	dec c
	jr nz, .loop2
	ret

ShowLinkBattleParticipantsAfterEnd:
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1Status
	call GetPartyLocation
	ld a, [wEnemyMonStatus]
	ld [hl], a
	call ClearTilemap
	farjp _ShowLinkBattleParticipants

DisplayLinkBattleResult:
	ld a, [wBattleResult]
	and $f
	cp LOSE
	jr c, .win ; WIN
	jr z, .lose ; LOSE
	; DRAW
	ld de, .Draw
	jr .store_result

.win
	ld de, .YouWin
	jr .store_result

.lose
	ld de, .YouLose
.store_result
	hlcoord 6, 8
	rst PlaceString
	ld c, 200
	call DelayFrames

	call WaitPressAorB_BlinkCursor
	jmp ClearTilemap

.YouWin:
	db "YOU WIN@"
.YouLose:
	db "YOU LOSE@"
.Draw:
	db "  DRAW@"
