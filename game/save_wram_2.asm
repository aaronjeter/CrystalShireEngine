; Saved game data in WRAMX banks 5 and 2: the save extension and wPlayerData2
; (event flags, Pokédex bits). Each game owns this layout. Included from ram/wram.asm.

SECTION "Save Extension", WRAMX, BANK[5]

; Saved to sSaveExtension (SRAM bank 0) with every save and loaded on Continue;
; zero in new games and in saves made before it existed. New data goes at the
; end, before the reserved bytes.
wSaveExtension::
wBattlePoints:: dw ; BP (big-endian), for the Battle Resort
wResortBestStreaks:: ds NUM_FACILITY_CATEGORIES ; best Resort streak per category
wResortStreaks:: ds 2 ; the current streak of each Resort hall
wTowerStreak:: dw ; the Battle Tower's current streak (big-endian)
wTowerBestStreak:: dw ; its best streak (big-endian)
wTowerState:: db ; TOWER_*_F bits
wTowerTeam:: ds FACILITY_TEAM_SIZE * TOWER_TEAM_MON_LENGTH ; the locked team, in battle order
wLeagueRematchWins:: ds NUM_LEAGUES ; rematch wins per League (LEAGUE_* order), up to 255
wPassportStats:: ds NUM_PASSPORT_STATS * 2 ; PASSPORT_* counters (big-endian), up to 65535
wPassportSteps:: ds 3 ; steps taken (big-endian), up to 9999999
wHallOfFameCounts:: ds NUM_LEAGUES ; Hall of Fame entries per League (LEAGUE_* order), up to 255
wTitleDefenses:: dw ; World Cup title defenses won (big-endian)
wPassportFallen:: dw ; Pokémon buried or released by Nuzlocke mode (big-endian)
wTitleDefenseChallenger:: db ; the accepted title challenger + 1 until the match is over, 0 otherwise
wJournalSeen:: ds JOURNAL_SEEN_MISSIONS / 2 ; per mission, a nibble: the progress last announced (0: not started, else 1 + steps done)
wJournalUnread:: ds 4 ; flags: missions updated since the player last opened them (NEW)
	assert NUM_MISSIONS <= 32, "wJournalUnread holds 32 missions"
wStartMenuOrderSaved:: ds (NUM_START_MENU_SLOTS + 1) / 2 ; per slot, a nibble: the slot's entry xor the slot's index (all 0: the default order)
wFollowerPickupItem:: dw ; the item the following Pokémon picked up (an item index; 0: none)
wVsSeekerCharge:: db ; steps left until the Vs Seeker can be used again (0: charged)
wJournalSeen2:: ds 1 ; as wJournalSeen, for missions JOURNAL_SEEN_MISSIONS and JOURNAL_SEEN_MISSIONS + 1
wMonFlagsFormat:: db ; MON_FLAGS_FORMAT once the saved party-side Pokémon are up to date (UpgradeMonFlags)
; added Dec 2026, after the bytes above (saved games keep their places)
wJournalSeen3:: ds 1 ; as wJournalSeen, for missions JOURNAL_SEEN_MISSIONS + 2 and + 3
	assert NUM_MISSIONS <= JOURNAL_SEEN_MISSIONS + 4, "wJournalSeen2 and wJournalSeen3 hold 4 missions"
wJournalStatus:: ds JOURNAL_STATUS_MISSIONS / 4 ; per mission, 2 bits: JSTATUS_*
	assert NUM_MISSIONS <= JOURNAL_STATUS_MISSIONS
wJournalPinned:: db ; the pinned mission + 1 (0: none)
wJournalCounters:: ds NUM_JOURNAL_COUNTERS ; JournalCounters' counts (up to 255)
wBoonsOwned:: ds BOON_BYTES ; per BOON_*, a bit: the player has the boon
wBoonSlots:: ds MAX_BOON_SLOTS ; per slot: the BOON_* equipped there + 1, or 0 (empty)
	ds BOON_BYTES - MAX_BOON_SLOTS
wStandings:: ds NUM_STANDINGS ; per STANDING_*: its value, 0-255 (addstanding, checkstanding)
wSaveExtensionUsed::
	ds SAVE_EXTENSION_LENGTH - (wSaveExtensionUsed - wSaveExtension)
wSaveExtensionEnd::
	assert wSaveExtensionEnd - wSaveExtension == SAVE_EXTENSION_LENGTH


SECTION "Saved WRAM 2", WRAMX, BANK[2]
; Saved game data that doesn't fit in WRAMX bank 1. Saved and loaded with
; wPlayerData (see SavePlayerData); cleared on a new game.

wPlayerData2::
wEventFlags:: flag_array NUM_EVENTS ; read and written through EventFlagAction
wOptions3:: db ; unused options byte
wPokedexCaught:: flag_array NUM_SAVED_POKEMON
wEndPokedexCaught::

wPokedexSeen:: flag_array NUM_SAVED_POKEMON
wEndPokedexSeen::
wNuzlockeAreaFlags:: ds NUM_NUZLOCKE_AREA_BYTES ; read and written through FlagActionInPlayerData2
wFruitTreeFlags:: flag_array NUM_SAVED_FRUIT_TREES
wReservedSaveBytes:: ds 16 ; spare saved bytes for later features
wPlayerData2End::
