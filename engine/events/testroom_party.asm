; Drawn species' 16-bit indexes are kept here while TestroomOfferMons draws more
DEF wTestroomDrawn EQUS "wStringBuffer4"
	assert TESTROOM_OFFER * 2 <= STRING_BUFFER_LENGTH

TestroomPickMon::
; in: wScriptVar = TESTROOM_* list
; out: wScriptVar = an 8-bit species ID from that list, not already in the
; party (after TESTROOM_PICK_TRIES draws a repeat is accepted)
	xor a
	ld [wPickCount], a
	call TestroomDrawMon
	call GetPokemonIDFromIndex
	ld [wScriptVar], a
	ret

TestroomOfferMons::
; in: wScriptVar = TESTROOM_* list
; Draws TESTROOM_OFFER different species from the list (fewer if the list is
; shorter), none already in the party, and the player picks one on the
; pick-one screen (no cancel).
; out: wScriptVar = the chosen 8-bit species ID
	xor a
	ld [wPickCount], a
.draw
	call TestroomDrawMon
	ld a, [wPickCount]
	add a
	ld e, a
	ld d, 0
	ld a, l
	ld hl, wTestroomDrawn
	add hl, de
	ld [hli], a
	ld [hl], b
	ld hl, wPickCount
	inc [hl]
	ld a, [hl]
	cp TESTROOM_OFFER
	jr z, .drawn
	push af
	call TestroomListPointer
	pop af
	cp [hl] ; the whole list drawn?
	jr nz, .draw
.drawn
	; the indexes become the options' 8-bit IDs, each locked as it is made
	ld a, PICK_MONS
	ld [wPickMode], a
	ld hl, wTestroomDrawn
	ld c, 0
.convert
	ld a, [hli]
	ld e, a
	ld a, [hli]
	push hl
	ld h, a
	ld l, e
	call GetPokemonIDFromIndex
	ld d, a
	call TestroomMonLevel
	ld e, a
	farcall Pick_SetOption
	pop hl
	inc c
	ld a, [wPickCount]
	cp c
	jr nz, .convert
	ld a, PICK_NO_CANCEL | PICK_RETURN_ID
	ld [wPickFlags], a
	farjp PickOneShow

TestroomMonLevel:
; a = the level the Test Room's Pokemon come at: TESTROOM_NO_STARTER_LEVEL before the player
; has a starter (EVENT_GOT_A_POKEMON), else the scaled gift level. Preserves bc, de, hl.
	push bc
	push de
	push hl
	ld de, EVENT_GOT_A_POKEMON
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	pop hl
	pop de
	pop bc
	and a
	ld a, TESTROOM_NO_STARTER_LEVEL
	ret z
	ld a, TESTROOM_LEVEL
	farjp GetGiftLevel

CountPartyNoEggs::
; out: wScriptVar = how many Pokemon are in the party, without eggs
	ld c, 0
	ld hl, wPartySpecies
.loop
	ld a, [hli]
	cp -1
	jr z, .done
	cp EGG
	jr z, .loop
	inc c
	jr .loop

.done
	ld a, c
	ld [wScriptVar], a
	ret

TestroomListPointer:
; hl = the TESTROOM_* list in wScriptVar (db count, then dw species indexes)
	ld a, [wScriptVar]
	add a
	ld e, a
	ld d, 0
	ld hl, TestroomMonLists
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

TestroomDrawMon:
; in: wScriptVar = TESTROOM_* list; wPickCount indexes already in wTestroomDrawn
; out: hl = a 16-bit species index from the list (b = h too), not in the party
; or already drawn (after TESTROOM_PICK_TRIES draws a repeat is accepted)
	call TestroomListPointer
	ld b, TESTROOM_PICK_TRIES
.try
	push bc
	push hl
	ld a, [hli]
	call RandomRange
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop de ; the list
	pop bc
	dec b
	jr z, .done ; the last try is accepted
	push de
	push bc
	call .Taken
	pop bc
	jr z, .free
	pop hl ; the list
	jr .try

.free
	pop de
.done
	ld b, h
	ret

.Taken:
; nz if index hl is already drawn or its species is in the party; keeps hl
	push hl
	ld a, [wPickCount]
	and a
	jr z, .party
	ld c, a
	ld de, wTestroomDrawn
.drawn_loop
	ld a, [de]
	inc de
	cp l
	jr nz, .next
	ld a, [de]
	cp h
	jr z, .taken
.next
	inc de
	dec c
	jr nz, .drawn_loop
.party
	ld a, [wPartyCount]
	and a
	jr z, .not_taken
	ld b, a
	call GetPokemonIDFromIndex
	ld c, a
	ld hl, wPartySpecies
.party_loop
	ld a, [hli]
	cp c
	jr z, .taken
	dec b
	jr nz, .party_loop
.not_taken
	pop hl
	xor a
	ret

.taken
	pop hl
	or 1
	ret

; The Test Room's random party: the player picks one of three Pokemon drawn from
; each list (TestroomOfferMons). Lists can be edited freely; each must be 1-255 entries.
; Every non-legendary first form of Kanto, Johto, Hoenn and the alternate and
; beta species is in exactly one list: the starters (with the Alola starters
; and Kotora) and babies in theirs, first forms with no evolution or only a
; Mega form in SingleStage, the rest by region. Skarmory2, Yanma2 and
; Scyther2 are left out: the game doesn't treat them as first forms. Iron Bundle
; is left out too.

TestroomMonLists:
	table_width 2
	dw .Starters
	dw .Babies
	dw .Kanto
	dw .Johto
	dw .Hoenn
	dw .SingleStage
	dw .AltForms
	assert_table_length NUM_TESTROOM_MON_LISTS



.Starters:
	db 17
	dw CHARMANDER, SQUIRTLE, BULBASAUR, CHIKORITA, CYNDAQUIL, TOTODILE
	dw TREECKO, TORCHIC, MUDKIP, HONOBEA, KURUSU, EEVEE
	dw PIKACHU, ROWLET, LITTEN, POPPLIO, KOTORA

.Babies:
	db 11
	dw PICHU, CLEFFA, IGGLYBUFF, TOGEPI, TYROGUE, SMOOCHUM
	dw ELEKID, MAGBY, AZURILL, WYNAUT, MUNCHLAX

.Kanto:
	db 55
	dw CATERPIE, WEEDLE, PIDGEY, RATTATA, SPEAROW, EKANS
	dw SANDSHREW, NIDORAN_F, NIDORAN_M, VULPIX, ZUBAT, ODDISH
	dw PARAS, VENONAT, DIGLETT, MEOWTH, PSYDUCK, MANKEY
	dw GROWLITHE, POLIWAG, ABRA, MACHOP, BELLSPROUT, TENTACOOL
	dw GEODUDE, PONYTA, SLOWPOKE, MAGNEMITE, FARFETCH_D, DODUO
	dw SEEL, GRIMER, SHELLDER, GASTLY, ONIX, DROWZEE
	dw KRABBY, VOLTORB, EXEGGCUTE, CUBONE, LICKITUNG, KOFFING
	dw RHYHORN, CHANSEY, TANGELA, HORSEA, GOLDEEN, STARYU
	dw MR__MIME, SCYTHER, MAGIKARP, PORYGON, OMANYTE, KABUTO
	dw DRATINI

.Johto:
	db 27
	dw SENTRET, HOOTHOOT, LEDYBA, SPINARAK, CHINCHOU, NATU
	dw MAREEP, HOPPIP, AIPOM, SUNKERN, YANMA, WOOPER
	dw MURKROW, MISDREAVUS, GIRAFARIG, PINECO, GLIGAR, SNUBBULL
	dw SNEASEL, TEDDIURSA, SLUGMA, SWINUB, REMORAID, HOUNDOUR
	dw PHANPY, STANTLER, LARVITAR

.Hoenn:
	db 38
	dw POOCHYENA, ZIGZAGOON, WURMPLE, LOTAD, SEEDOT, TAILLOW
	dw WINGULL, RALTS, SURSKIT, SHROOMISH, MAKUHITA, NOSEPASS
	dw SKITTY, ARON, MEDITITE, ELECTRIKE, ROSELIA, GULPIN
	dw CARVANHA, WAILMER, NUMEL, SPOINK, TRAPINCH, CACNEA
	dw SWABLU, BARBOACH, CORPHISH, BALTOY, LILEEP, ANORITH
	dw FEEBAS, SHUPPET, DUSKULL, SNORUNT, SPHEAL, CLAMPERL
	dw BAGON, BELDUM

.SingleStage:
	db 36
	dw KANGASKHAN, TAUROS, LAPRAS, DITTO, SUDOWOODO, DUNSPARCE
	dw QWILFISH, SHUCKLE, CORSOLA, DELIBIRD, MANTINE, SKARMORY
	dw SMEARGLE, MILTANK, SABLEYE, MAWILE, PLUSLE, MINUN
	dw VOLBEAT, ILLUMISE, TORKOAL, SPINDA, ZANGOOSE, SEVIPER
	dw LUNATONE, SOLROCK, KECLEON, RELICANTH, LUVDISC, PINSIR
	dw AERODACTYL, UNOWN, HERACROSS, TROPIUS, CHIMECHO, ABSOL

.AltForms:
	db 21
	dw AGRIMER, ASANDSHREW, AVULPIX, AGEODUDE, HVOLTORB, HGROWLITHE
	dw GPONYTA, ADIGLETT, VOLTORB2, EXEGGCUTE2, TENTACOOL2
	dw PONYTA2, VULPIX2, ABRA2, TOTODILE2, CYNDAQUIL2, HANAMOLE
	dw HANEEI, CHIKORITA2, ASHIBOMB, SUNBOU
