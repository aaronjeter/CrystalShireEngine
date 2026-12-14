TestroomPickMon::
; in: wScriptVar = TESTROOM_* list
; out: wScriptVar = an 8-bit species ID from that list, not already in the
; party (after TESTROOM_PICK_TRIES draws a repeat is accepted)
	ld a, [wScriptVar]
	add a
	ld e, a
	ld d, 0
	ld hl, TestroomMonLists
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld b, TESTROOM_PICK_TRIES
.draw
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
	call GetPokemonIDFromIndex
	ld [wScriptVar], a
	ld c, a
	pop hl
	pop de
	dec d
	ret z
	ld b, d
	ld a, [wPartyCount]
	and a
	ret z
	ld e, a
	push hl
	ld hl, wPartySpecies
.check
	ld a, [hli]
	cp c
	jr z, .repeat
	dec e
	jr nz, .check
	pop hl
	ret

.repeat
	pop hl
	jr .draw

; The Test Room's random party: one Pokemon from each list, chosen by
; TestroomPickMon. Lists can be edited freely; each must be 1-255 entries.
; Every non-legendary first form of Kanto, Johto, Hoenn and the alternate and
; beta species is in exactly one list: the starters (with the Alola starters
; and Kotora) and babies in theirs, first forms with no evolution or only a
; Mega form in SingleStage, the rest by region. Skarmory2, Yanma2 and
; Scyther2 are left out: the game doesn't treat them as first forms.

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
	db 22
	dw AGRIMER, ASANDSHREW, AVULPIX, AGEODUDE, HVOLTORB, HGROWLITHE
	dw GPONYTA, ADIGLETT, IRONBUNDLE, VOLTORB2, EXEGGCUTE2, TENTACOOL2
	dw PONYTA2, VULPIX2, ABRA2, TOTODILE2, CYNDAQUIL2, HANAMOLE
	dw HANEEI, CHIKORITA2, ASHIBOMB, SUNBOU
