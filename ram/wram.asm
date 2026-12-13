SECTION "Stack", WRAM0

wStackBottom::
	ds $100 - 1
wStackTop::
	ds 1


SECTION "Audio RAM", WRAM0

; nonzero if playing
wMusicPlaying:: db

wAudio::
; wChannel1 - wChannel8
for n, 1, NUM_CHANNELS + 1
wChannel{d:n}:: channel_struct wChannel{d:n}
endr

	ds 1

wCurTrackDuty:: db
wCurTrackVolumeEnvelope:: db
wCurTrackFrequency:: dw
wUnusedBCDNumber:: db ; BCD value, dummied out
wCurNoteDuration:: db ; used in MusicE0 and LoadNote

wCurMusicByte:: db
wCurChannel:: db
wVolume::
; corresponds to rNR50
; Channel control / ON-OFF / Volume (R/W)
;   bit 7 - Vin->SO2 ON/OFF
;   bit 6-4 - SO2 output level (volume) (# 0-7)
;   bit 3 - Vin->SO1 ON/OFF
;   bit 2-0 - SO1 output level (volume) (# 0-7)
	db
wSoundOutput::
; corresponds to rNR51
; bit 4-7: ch1-4 so2 on/off
; bit 0-3: ch1-4 so1 on/off
	db
wPitchSweep::
; corresponds to rNR10
; bit 7:   unused
; bit 4-6: sweep time
; bit 3:   sweep direction
; but 0-2: sweep shift
	db

wMusicID:: dw
wMusicBank:: db
wNoiseSampleAddress:: dw
wNoiseSampleDelay:: db
wSoundSpeedTick:: db ; frames left to skip before the next sound update (Sound Speed 2x/3x)
wMusicNoiseSampleSet:: db
wSFXNoiseSampleSet:: db

wLowHealthAlarm::
; bit 7: on/off
; bit 4: pitch
; bit 0-3: counter
	db

wMusicFade::
; fades volume over x frames
; bit 7: fade in/out
; bit 0-5: number of frames for each volume level
; $00 = none (default)
	db
wMusicFadeCount:: db
wMusicFadeID:: dw

	ds 5

wCryPitch:: dw
wCryLength:: dw

wLastVolume:: db
wUnusedMusicF9Flag:: db

wSFXPriority::
; if nonzero, turn off music when playing sfx
	db

	ds 1

wChannel1JumpCondition:: db
wChannel2JumpCondition:: db
wChannel3JumpCondition:: db
wChannel4JumpCondition:: db

wStereoPanningMask:: db

wCryTracks::
; plays only in left or right track depending on what side the monster is on
; both tracks active outside of battle
	db

wSFXDuration:: db
wCurSFX::
; id of sfx currently playing
	db

wAudioEnd::

wMapMusic:: db

wDontPlayMapMusicOnReload:: db


SECTION "Inverted Mon Colors", WRAM0

; a MON_COLOR_INVERT_F Pokemon's 2 colors, dark first (GetMonNormalOrShinyPalettePointer)
wInvertedMonColors:: ds PAL_COLOR_SIZE * 2


SECTION "WRAM", WRAM0

	ds 2

; not in the audio RAM block above: _InitSound clears wAudio, which
; reset this flag mid-flight whenever the music changed
wFlyingWithHMItem:: db

wUsingHMItem:: db

wBoxAlignment:: db

wInputType::        db
wAutoInputAddress:: dw
wAutoInputBank::    db
wAutoInputLength::  db

wDebugFlags:: db
wGameLogicPaused:: db
wSpriteUpdatesEnabled:: db

wHallOfFameLeague:: db ; LEAGUE_* constant (was wUnusedScriptByte)

wMapTimeOfDay:: db

wPalFlags:: db

	ds 2

wPrinterConnectionOpen:: db
wPrinterOpcode:: db

wBuffer1:: db

wDisableTextAcceleration:: db
wPrevLandmark:: db
wCurLandmark:: db
wLandmarkSignTimer:: dw

wLinkMode::
; a LINK_* value for the link type
	db

wScriptVar:: db

wPlayerNextMovement:: db
wPlayerMovement:: db

	ds 2 ; unused

wMovementObject::
	db
wMovementDataBank:: db
wMovementDataAddress:: dw
wIndexedMovement2Pointer:: dw

	ds 2

wContinueReadingMovement:: db

UNION
wObjectPriorities:: ds NUM_OBJECT_STRUCTS

NEXTU
wMovementPointer:: dw
	ds 3
wTempObjectCopyMapObjectIndex:: db
wTempObjectCopySprite:: db
wTempObjectCopySpriteVTile:: db
wTempObjectCopyPalette:: db
wTempObjectCopyMovement:: db
wTempObjectCopyRange:: db
wTempObjectCopyX:: db
wTempObjectCopyY:: db
wTempObjectCopyRadius:: db
ENDU

	ds 1

wTileDown::  db
wTileUp::    db
wTileLeft::  db
wTileRight:: db

wTilePermissions::
; set if tile behavior prevents
; you from walking in that direction
; bit 3: down
; bit 2: up
; bit 1: left
; bit 0: right
	db


SECTION "wSpriteAnims", WRAM0

UNION
wSpriteAnimData::

wSpriteAnimDict::
; wSpriteAnimDict pairs keys with values
; keys: SPRITE_ANIM_DICT_* indexes (taken from SpriteAnimObjects)
; values: vTiles0 offsets
	ds NUM_SPRITEANIMDICT_ENTRIES * 2

wSpriteAnimationStructs::
; wSpriteAnim1 - wSpriteAnim10
for n, 1, NUM_SPRITE_ANIM_STRUCTS + 1
; field  0:   index
; fields 1-3: loaded from SpriteAnimObjects
wSpriteAnim{d:n}:: sprite_anim_struct wSpriteAnim{d:n}
endr
wSpriteAnimationStructsEnd::

NEXTU
; mobile data
wMobileWRAM::
wMobileErrorCodeBuffer:: ds 3
wc305:: ds 1
wc306:: ds 1
wc307:: ds 1
wc308:: ds 1
wc309:: ds 1
wc30a:: ds 1
wc30b:: ds 1
wc30c:: ds 1
wc30d:: ds 1
wc30e:: ds 1
wc30f:: ds 1
wc310:: ds 1
wc311:: ds 1
wc312:: ds 1
wc313:: ds 1
wc314:: ds 5
wc319:: db
wc31a:: db
wc31b:: db
wc31c:: db
wc31d:: db
wc31e:: db
wc31f:: db
wc320:: ds 38
wc346:: ds 102
wc3ac:: ds 8
ENDU

wSpriteAnimCount:: db
wCurSpriteOAMAddr:: db

wCurIcon:: db

wCurIconTile:: db
UNION
wSpriteAnimID::
wCurSpriteOAMFlags:: db
NEXTU
wSpriteAnimAddrBackup:: dw
ENDU
wCurAnimVTile:: db
wCurAnimXCoord:: db
wCurAnimYCoord:: db
wCurAnimXOffset:: db
wCurAnimYOffset:: db
wGlobalAnimYOffset:: db
wGlobalAnimXOffset:: db

wSpriteAnimDataEnd::

	ds 11

; mobile data
wc3cc:: ds 1
wEmailAddress:: ds MOBILE_EMAIL_LENGTH
	ds 1
wc3ec:: ds 1
wc3ed:: ds 1
wc3ee:: ds 1
wc3ef:: ds 1
wc3f0:: ds 1
wc3f1:: ds 1
wc3f2:: ds 1
wc3f3:: ds 1
wc3f4:: ds 1
wc3f5:: ds 1
wc3f6:: ds 1
wc3f7:: ds 1
wc3f8:: ds 1
	ds 3
wMobileWRAMEnd::


SECTION "Sprites", WRAM0

wShadowOAM::
; wShadowOAMSprite00 - wShadowOAMSprite39
for n, NUM_SPRITE_OAM_STRUCTS
wShadowOAMSprite{02d:n}:: sprite_oam_struct wShadowOAMSprite{02d:n}
endr
wShadowOAMEnd::


SECTION "Tilemap", WRAM0

wTilemap::
; 20x18 grid of 8x8 tiles
	ds SCREEN_WIDTH * SCREEN_HEIGHT
wTilemapEnd::


; This union spans 480 bytes.
SECTION UNION "Miscellaneous", WRAM0

; box save buffer
; SaveBoxAddress uses this buffer in three steps because it
; needs more space than the buffer can hold.
wBoxPartialData:: ds 480
wBoxPartialDataEnd::


SECTION UNION "Miscellaneous", WRAM0

; battle data
wBattle::
; Per-battler variables (the player's and enemy's copies of each) must be listed in
; BattlerSwapList (engine/battle/battler_swap.asm), or double battles mix them up between slots.
; That includes per-battler variables added outside this block. Shared ones go in SHARED in
; tools/claude_emu/battle_test.py, which checks that every byte here is one or the other.
wEnemyMoveStruct::  move_struct wEnemyMoveStruct
wPlayerMoveStruct:: move_struct wPlayerMoveStruct

wEnemyMonNickname::  ds MON_NAME_LENGTH
wBattleMonNickname:: ds MON_NAME_LENGTH

wBattleMon:: battle_struct wBattleMon

wHiddenPowerPaletteMon:: db ; unused
wBattleMonAbility:: db ; ABILITY_* constant

wWildMon:: db
	ds 1

wEnemyTrainerItem1:: db
wEnemyTrainerItem2:: db
wEnemyTrainerBaseReward:: db
wEnemyTrainerAIFlags:: ds 3
wOTClassName:: ds TRAINER_CLASS_NAME_LENGTH

wCurOTMon:: db

wBattleParticipantsNotFainted::
; Bit array.  Bits 0 - 5 correspond to party members 1 - 6.
; Bit set if the mon appears in battle.
; Bit cleared if the mon faints.
; Backed up if the enemy switches.
; All bits cleared if the enemy faints.
	db

wTypeModifier::
; >10: super-effective
;  10: normal
; <10: not very effective
; bit 7: stab
	db

wCriticalHit::
; 0 if not critical
; 1 for a critical hit
; 2 for a OHKO
	db

wAttackMissed::
; nonzero for a miss
	db

wPlayerSubStatus1:: db
wPlayerSubStatus2:: db
wPlayerSubStatus3:: db
wPlayerSubStatus4:: db
wPlayerSubStatus5:: db

wEnemySubStatus1:: db
wEnemySubStatus2:: db
wEnemySubStatus3:: db
wEnemySubStatus4:: db
wEnemySubStatus5:: db

wPlayerRolloutCount:: db
wPlayerConfuseCount:: db
wPlayerToxicCount:: db
wPlayerDisableCount:: db
wPlayerEncoreCount:: db
wPlayerPerishCount:: db
wPlayerFuryCutterCount:: db
wPlayerProtectCount:: db

wEnemyRolloutCount:: db
wEnemyConfuseCount:: db
wEnemyToxicCount:: db
wEnemyDisableCount:: db
wEnemyEncoreCount:: db
wEnemyPerishCount:: db
wEnemyFuryCutterCount:: db
wEnemyProtectCount:: db

wPlayerDamageTaken:: dw
wEnemyDamageTaken::  dw

wBattleReward:: ds 3

wBattleAnimParam:: db

wBattleScriptBuffer:: ds 40

wBattleScriptBufferAddress:: dw

wTurnEnded:: db

wIsConfusionDamage:: db

wPlayerStats::
wPlayerAttack::  dw
wPlayerDefense:: dw
wPlayerSpeed::   dw
wPlayerSpAtk::   dw
wPlayerSpDef::   dw
	ds 1

wEnemyStats::
wEnemyAttack::  dw
wEnemyDefense:: dw
wEnemySpeed::   dw
wEnemySpAtk::   dw
wEnemySpDef::   dw
	ds 1

wPlayerStatLevels::
wPlayerAtkLevel::  db
wPlayerDefLevel::  db
wPlayerSpdLevel::  db
wPlayerSAtkLevel:: db
wPlayerSDefLevel:: db
wPlayerAccLevel::  db
wPlayerEvaLevel::  db
	ds 1

wEnemyStatLevels::
wEnemyAtkLevel::  db
wEnemyDefLevel::  db
wEnemySpdLevel::  db
wEnemySAtkLevel:: db
wEnemySDefLevel:: db
wEnemyAccLevel::  db
wEnemyEvaLevel::  db
	ds 1

wEnemyTurnsTaken::  db
wPlayerTurnsTaken:: db
	ds 1

wPlayerSubstituteHP:: db
wEnemySubstituteHP::  db

wPlayerChoiceMove:: db ; the move a Choice item locked the player's battler into, or 0
wEnemyChoiceMove::  db

wCurPlayerMove:: db
wCurEnemyMove::  db

wLinkBattleRNCount::
; how far through the prng stream
	db

wEnemyItemState:: db
wPlayerMetronomeCount:: db ; consecutive uses of the same move (Metronome item), 0-5
wEnemyMetronomeCount::  db
wCurEnemyMoveNum:: db

wEnemyHPAtTimeOfPlayerSwitch:: dw
wPayDayMoney:: ds 3

	ds 1
wEnemyBackupDVs:: dw ; used when enemy is transformed
wAlreadyDisobeyed:: db

wDisabledMove:: db
wEnemyDisabledMove:: db
wWhichMonFaintedFirst:: db

; exists so you can't counter on switch
wLastPlayerCounterMove:: db
wLastEnemyCounterMove:: db

wEnemyMinimized:: db

wAlreadyFailed:: db

wBattleParticipantsIncludingFainted:: db
wBattleLowHealthAlarm:: db
wPlayerMinimized:: db

wPlayerScreens::
; bit
; 0 spikes
; 1
; 2 safeguard
; 3 light screen
; 4 reflect
; 5-7 unused
	db

wEnemyScreens::
; see wPlayerScreens
	db

wPlayerSafeguardCount:: db
wPlayerLightScreenCount:: db
wPlayerReflectCount:: db
wPlayerAuroraVeilCount:: db

wEnemySafeguardCount:: db
wEnemyLightScreenCount:: db
wEnemyReflectCount:: db
wEnemyAuroraVeilCount:: db

	ds 1

wBattleWeather::
; 00 normal
; 01 rain
; 02 sun
; 03 sandstorm
; 04 rain stopped
; 05 sunliight faded
; 06 sandstorm subsided
	db

wWeatherCount::
; # turns remaining
	db

wLoweredStat:: db
wEffectFailed:: db
wFailedMessage:: db
wEnemyGoesFirst:: db

wPlayerIsSwitching:: db
wEnemyIsSwitching::  db

wPlayerUsedMoves::
; add a move that has been used once by the player
; added in order of use
	ds NUM_MOVES

wEnemyAISwitchScore:: db
wEnemySwitchMonParam:: db
wEnemySwitchMonIndex:: db
wTempLevel:: db
wLastPlayerMon:: db
wLastPlayerMove:: db
wLastEnemyMove:: db

wPlayerFutureSightCount:: db
wEnemyFutureSightCount:: db

wExpShareShift:: db ; GiveExperiencePoints: halve the EXP this many times

wBackupEnemyMonBaseStats:: ds NUM_EXP_STATS
wBackupEnemyMonCatchRate:: db
wBackupEnemyMonBaseExp:: db

wPlayerFutureSightDamage:: dw
wEnemyFutureSightDamage:: dw
wPlayerRageCounter:: db
wEnemyRageCounter:: db

wBeatUpHitAtLeastOnce:: db

wPlayerTrappingMove:: db
wEnemyTrappingMove:: db
wPlayerWrapCount:: db
wEnemyWrapCount:: db
wPlayerCharging:: db
wEnemyCharging:: db

wBattleEnded:: db

wWildMonMoves:: ds NUM_MOVES
wWildMonPP:: ds NUM_MOVES

wAmuletCoin:: db

wSomeoneIsRampaging:: db

wPlayerJustGotFrozen:: db
wEnemyJustGotFrozen:: db
wBattleEnd::

; Battle temporaries after wBattleEnd: not per-battler, not recorded by the battle test.
wExpRecipients:: db ; argument of GiveExperiencePoints: party mons to give EXP to

; The turn's action list (RunBattleActions): entries of battler slot, BATTLEPLAYERACTION_*
wNumBattleActions:: db
wCurBattleAction:: db
wBattleActions:: ds NUM_BATTLER_SLOTS * 2

; Real side of the battler in each area, as area XOR bit 0 of this (0 in singles; see
; GetAreaSide). Nonzero while an ally is loaded there (CrossLoadAlly): the slot of the foe
; it replaced * 2 + 1.
wAreaSideFlip:: ds 2

; Double battle control state (nothing reads it in singles)
wDoubleBattle:: db ; nonzero in a double battle
wAreaSlots:: ds 2 ; battler slot loaded in the player's area, the enemy's area
wEmptyBattlerSlots:: db ; mask of battler slots (1 << BATTLER_SLOT_*) with no battler
wFieldMons:: ds 2 ; the player's, the enemy's party mons on the field (bit = party index)
wPartyMonSwap:: db ; bit 7 set: SwapInPlayerPartyMon swapped a stored battler in; bits 0-1: the slot to load back

; Per-battler links (BATTLER_LINK_*), in BattlerSwapList like the variables in wBattle
wPlayerBattlerLinks:: ds NUM_BATTLER_LINKS
wEnemyBattlerLinks:: ds NUM_BATTLER_LINKS
; More per-battler doubles state (BattlerSwapList)
wPlayerLastDamage:: dw ; damage from BATTLER_LINK_LAST_ATTACKER this turn (big-endian)
wEnemyLastDamage:: dw
wPlayerFutureSightTarget:: db ; slot mask Future Sight will hit
wEnemyFutureSightTarget:: db

; Double battle turn state (engine/battle/doubles.asm)
wDoublesActions:: ds NUM_BATTLER_SLOTS ; each slot's action this turn (BATTLEPLAYERACTION_*)
wDoublesOrderKeys:: ds NUM_BATTLER_SLOTS * 4 ; per slot: move class/priority, Quick Claw, Speed (big-endian)
wDoublesSpeedOrder:: ds NUM_BATTLER_SLOTS ; the slots with a battler, fastest first ($ff after them)
wDoublesActed:: db ; mask of the slots that have acted this turn
wDoublesMenuBack:: db ; bit 0: B goes back from the battle menu (P2's); bit 7: it was pressed
wDoublesP1Chose:: db ; P1 chose a move in the battle menu this turn
wDoublesEnemyItemUsed:: db ; the AI used an item this turn (one per side per turn)
wDoublesDeferEntrance:: db ; nonzero: SendOutPlayerMon leaves the entrance ability for later
wDoublesNewMons:: db ; mask of the slots whose battler just entered (DoublesEntrances)
wDoublesRoutines:: ds 4 ; the doubles iterators' routines: the player's, the enemy's
wDoublesTemp:: db
wDoublesSpread:: db ; DOUBLES_SPREAD_* bits of the action running (0 otherwise)
wDoublesSpreadPower:: db ; Magnitude's power, kept for the later passes
; Double battle screen (engine/battle/doubles_screen.asm)
wDoublesShown:: db ; mask of the slots whose pic is on the screen
wDoublesChooser:: db ; slot + 1 of the player's battler choosing (marked in its HP box); 0: none
wDoublesHUDName:: ds MON_NAME_LENGTH ; the HP box being drawn: nickname,
wDoublesHUDLevel:: db ; level,
wDoublesHUDStatus:: ds 2 ; status,
wDoublesHUDHP:: dw ; HP (big-endian),
wDoublesHUDMaxHP:: dw ; max HP (big-endian)
UNION
wDoublesScratch:: ds 20 ; doubles_screen.asm's temporaries
NEXTU
; The AI's switch-in scorer (engine/battle/ai/switch_score.asm): never live while the doubles screen draws
wSAIAtkPtr:: dw ; the attacker's stats block (its Level byte: party or battle struct)
wSAIDefPtr:: dw ; the defender's
wSAIAtkTypes:: ds 2
wSAIDefTypes:: ds 2
wSAIDefAbility:: db
wSAIDefScreens:: db ; the defender's side's screens (wPlayerScreens or wEnemyScreens)
wSAIBestDmg:: dw ; big-endian
wSAICandTypes:: ds 2
wSAICandHP:: dw ; big-endian, after Spikes
wSAIBestScore:: db
wSAIBestIndex:: db
wSAICurIndex:: db
wSAIHitsTaken:: db ; hits the player needs to knock the candidate out
wSAIMovesPtr:: dw ; the scored Pokemon's moves
wSAIFaster:: db ; 4 if it's faster than the player's battler, else 0
wSAICandAbility:: db
wSAIBestMove:: ds 2 ; power, type byte of the move behind wSAIBestDmg
wSAIPredicted:: ds 2 ; the player's predicted move (power, type byte); power 0: none
wSAIStayScore:: db ; AIShouldSwitch: the active Pokemon's score, after SAI_StayAdjust
ENDU
wDoublesAnimMap:: ds 5 ; DANIM_*: battle animation objects' shift (engine/battle_anims/doubles_anims.asm)
wDoublesAnimWindow:: db ; DOUBLES_WINDOW_* flags: a per-line effect's partner pic is on the window (engine/battle_anims/doubles_window.asm)
; The doubles AI's choice (engine/battle/ai/doubles_ai.asm)
wDoublesAIScores:: ds 2 * NUM_MOVES ; each move against foe A, then foe B (lower is better; $ff: not a choice)
wDoublesAIFoes:: ds 2 ; foe A (the opposite slot, or the only foe), foe B ($ff: none)
wDoublesAIHits:: db ; bits 0-3: the move damages foe A; bits 4-7: foe B
wDoublesAIKOs:: db ; bits 0-3: the move should knock out foe A; bits 4-7: foe B
wDoublesAIDamaging:: db ; bits 0-3: a damaging move (power > 0) against foe A; bits 4-7: foe B
wDoublesAIBase:: db ; the foe being scored: 0 (foe A) or NUM_MOVES (foe B)
wDoublesAIUntargeted:: db ; bit = move: one choice that isn't aimed at a foe (spread, self, field)
wDoublesAIDoomed:: db ; mask of the player's slots an earlier enemy's move should knock out this turn
wDoublesAIPlanSlot:: db ; mask of the player's slot an earlier enemy's single-target attack aims at this turn (not a knockout)
wDoublesAIPlanDamage:: db ; that attack's damage, halved (255 at most)
wDoublesAIDamage:: ds 2 * NUM_MOVES ; each move's damage on foe A, then foe B, halved (255 at most)
wDoublesAIFocus:: db ; bits 0-3: with the planned attack, the move should knock out foe A; bits 4-7: foe B
wDoublesAIGuarded:: db ; bit 0: foe A may use Protect (seen using it, not used last turn); bit 1: foe B
wDoublesAIThreat:: db ; the fewest hits a foe needs to knock the choosing enemy out
wDoublesAISelf:: db ; the choosing enemy's slot
; Each battler slot's party index at the start of the turn ($ff: empty), singles too
; (SnapshotTurnStartMons; Speed Boost skips a battler that entered this turn)
wTurnStartMons:: ds NUM_BATTLER_SLOTS
; Knock Off: party mons whose held item is suppressed for the rest of the battle
; (bit = party index; the player's byte, then the enemy's)
wKnockedOffMons:: ds 2
; Life Orb: set when the user's move damaged something; cleared when a move starts
wLifeOrbHit:: db
; Shell Bell: the damage the user's move did (big-endian, capped by the targets' HP)
wShellBellDamage:: dw
; AI switching (engine/battle/ai/switch_score.asm): voluntary switches this battle, and the
; party index + 1 of the last Pokemon a voluntary switch sent in
wEnemySwitchCount:: db
wEnemyLastSwitchIn:: db
; The ability popup (engine/battle/ability_popup.asm): AP_SHOWN_F | its side, and its width in tiles
wAbilityPopup:: db
wAbilityPopupWidth:: db
wBattleStateEnd:: ; start_battle.asm clears wBattle through here


SECTION UNION "Miscellaneous", WRAM0

; link patch lists
wPlayerPatchLists:: ds SERIAL_PATCH_LIST_LENGTH
wOTPatchLists:: ds SERIAL_PATCH_LIST_LENGTH


SECTION UNION "Miscellaneous", WRAM0

; mobile
wMobileTransferData:: ds 480


SECTION UNION "Miscellaneous", WRAM0

; This union spans 200 bytes.
UNION
; timeset temp storage
wTimeSetBuffer::
	ds 20
wInitHourBuffer:: db
	ds 9
wInitMinuteBuffer:: db
	ds 19
wTimeSetBufferEnd::

NEXTU
; hall of fame temp struct
wHallOfFameTemp:: hall_of_fame wHallOfFameTemp

NEXTU
; odd egg
wOddEgg:: party_struct wOddEgg
wOddEggName:: ds MON_NAME_LENGTH
wOddEggOT:: ds NAME_LENGTH

NEXTU
; debug tileset color picker
wDebugLightTileColor:: ds 2
wDebugDarkTileColor::  ds 2
wDebugBlackTileColor:: ds 2

NEXTU
wMobileMon::       party_struct wMobileMon
wMobileMonOT::     ds NAME_LENGTH_JAPANESE - 1
wMobileMonNick::   ds NAME_LENGTH_JAPANESE - 1
wMobileMonMail::   mailmsg_jp wMobileMonMail

NEXTU
wc608:: ds 7
wc688:: ds 2
wc68a:: ds 15
ENDU

; This union spans 280 bytes.
UNION
; pokedex
wPokedexDataStart::
wDexListingScrollOffset:: dw ; offset of the first displayed entry from the start
wDexListingCursor:: db ; Dex cursor
wDexListingEnd:: dw ; Last mon to display
wDexListingHeight:: db ; number of entries displayed at once in the dex listing
wCurDexMode:: db ; Pokedex Mode
wDexSearchMonType1:: db ; first type to search
wDexSearchMonType2:: db ; second type to search
wDexSearchResultCount:: dw
UNION
wDexArrowCursorPosIndex:: db
wDexArrowCursorDelayCounter:: db
wDexArrowCursorBlinkCounter:: db
wDexSearchSlowpokeFrame:: db
NEXTU
; the main screen (engine/pokedex/pokedex_list.asm)
wDexListTopRow:: db ; the first visible row of icons
wDexListPicTimer:: db ; frames until the selected Pokemon's picture loads, 0 when it is shown
wDexListRing:: db ; the wBandColors entry applied under the first visible row
wDexListLoad:: db ; DexList_PrepareRow: TRUE to load the row's icons and colours
ENDU
wUnlockedUnownMode:: db
wDexCurUnownIndex:: db
wDexUnownCount:: db
wDexConvertedMonType:: db ; mon type converted from dex search mon type
wDexListingScrollOffsetBackup:: dw
wDexListingCursorBackup:: db
wBackupDexListingCursor:: db
wBackupDexListingPage:: dw
wDexCurLocation:: db
wPokedexStatus:: db
wPokedexDisplayNumber:: dw
wDexLastSeenIndex:: db ; index into wPokedexSeen containing the last non-zero value
wDexLastSeenValue:: db ; value at index
UNION
wDexTempCounter:: dw
NEXTU
wDexListColumn:: db ; DexList_PrepareRow: the cell being prepared
wDexListRow:: db
ENDU
wPokedexDataEnd::

wPrevDexEntry:: dw
wPrevDexEntryBackup:: dw
wPrevDexEntryJumptableIndex:: db

wPokedexNameBuffer:: ds MON_NAME_LENGTH
wDexPage:: db ; DEXPAGE_* shown on the entry screen
wDexMoveCount:: db ; lines in wDexMoveList
wDexMovesCursor:: db ; highlighted line
wDexMovesScroll:: db ; first line shown
wDexMovesSpecies:: db
wDexMovesNumber:: dw ; PrintNum buffer (big-endian for 2 bytes)
wDexEvoViewed:: dw ; species index of the mon the Evolution page is for
wDexEvoDepth:: db ; stage while building the family
wDexEvoBank:: db ; bank of the evolutions being read
wDexEvoStage:: db ; stage of the member being drawn
wDexEvoTemp:: ; one evolution, read by Pokedex_ReadEvo
wDexEvoTempMethod:: db ; EVOLVE_*
wDexEvoTempParam:: db ; level or happiness trigger
wDexEvoTempParam2:: dw ; item index, or ATK_*_DEF
wDexEvoTempSpecies:: dw
	ds 213

NEXTU
; pokegear
wPokegearPhoneDisplayPosition:: db
wPokegearPhoneCursorPosition:: db
wPokegearPhoneScrollPosition:: db
wPokegearPhoneSelectedPerson:: db
wPokegearPhoneSubmenuCursor:: db
wPokegearMapCursorObjectPointer:: dw
wPokegearMapCursorLandmark:: db
wPokegearMapPlayerIconLandmark:: db
wPokegearRadioChannelBank:: db
wPokegearRadioChannelAddr:: dw
wPokegearRadioMusicPlaying:: db

NEXTU
; trade
wPlayerTrademon:: trademon wPlayerTrademon
wOTTrademon::     trademon wOTTrademon
wTradeAnimAddress:: dw
wLinkPlayer1Name:: ds NAME_LENGTH
wLinkPlayer2Name:: ds NAME_LENGTH
wLinkTradeSendmonSpecies:: db
wLinkTradeGetmonSpecies::  db

NEXTU
; naming screen
wNamingScreenDestinationPointer:: dw
wNamingScreenCurNameLength:: db
wNamingScreenMaxNameLength:: db
wNamingScreenType:: db
wNamingScreenCursorObjectPointer:: dw
wNamingScreenLastCharacter:: db
wNamingScreenStringEntryCoord:: dw

NEXTU
; slot machine
wSlots::
wReel1:: slot_reel wReel1
wReel2:: slot_reel wReel2
wReel3:: slot_reel wReel3
wReel1Stopped:: ds 3
wReel2Stopped:: ds 3
wReel3Stopped:: ds 3
wSlotBias:: db
wSlotBet:: db
wFirstTwoReelsMatching:: db
wFirstTwoReelsMatchingSevens:: db
wSlotMatched:: db
wCurReelStopped:: ds 3
wPayout:: dw
wCurReelXCoord:: db
wCurReelYCoord:: db
	ds 2
wSlotBuildingMatch:: db
wSlotsDataEnd::
	ds 28
wSlotsEnd::

NEXTU
; card flip
wDeck:: ds 4 * 6
wDeckEnd::
wCardFlipNumCardsPlayed:: db
wCardFlipFaceUpCard:: db
wDiscardPile:: ds 4 * 6
wDiscardPileEnd::

; beta poker game
wBetaPokerSGBPals:: dw
	ds 1
wBetaPokerSGBAttr:: db
wBetaPokerSGBCol:: db
wBetaPokerSGBRow:: db

NEXTU
; unused memory game
wMemoryGameCards:: ds 9 * 5
wMemoryGameCardsEnd::
wMemoryGameLastCardPicked:: db
wMemoryGameCard1:: db
wMemoryGameCard2:: db
wMemoryGameCard1Location:: db
wMemoryGameCard2Location:: db
wMemoryGameNumberTriesRemaining:: db
wMemoryGameLastMatches:: ds 5
wMemoryGameCounter:: db
wMemoryGameNumCardsMatched:: db

NEXTU
; unown puzzle
wPuzzlePieces:: ds 6 * 6

NEXTU
; mobile data
wc6d0:: ds 56
wc708:: db
wc709:: db
wc70a:: db
wc70b:: db
wc70c:: db
wc70d:: db
wc70e:: db
wc70f:: db
wc710:: db
wc711:: db
wc712:: ds 7
wc719:: ds 53
wc7d0:: ds 1
wc7d1:: ds 1
wc7d2:: ds 1
wc7d3:: ds 2

NEXTU
; journal
wJournalTab:: db ; JOURNALTAB_*
wJournalRegion:: db ; JOURNALREGION_ALL, or MREGION_* + 1
wJournalCursor:: db ; the highlighted row
wJournalScroll:: db ; missions hidden above the list
wJournalCount:: db ; missions in the current tab
wJournalList:: ds NUM_MISSIONS ; the current tab's missions
wJournalState:: ds NUM_MISSIONS ; per mission: MISSION_STARTED_F, MISSION_DONE_F, steps done
wJournalMission:: db ; the mission on the detail page
wJournalEvalResult:: db ; scratch for the mission checks
wJournalEvalSteps:: db ; scratch for the mission checks
wJournalStepCursor:: db ; the highlighted step on the mission page; -1: its title
wJournalStepsShown:: db ; flags: the steps the mission page names
wJournalEvalMission:: db ; scratch for the mission checks

NEXTU
; new game setup pages
wSetupRow:: db ; the highlighted row
wSetupStarters:: db ; SETUP_STARTERS_* (the EVENT_ORIGIN_* to set)
wSetupNameTyped:: db ; TRUE once the player typed a name
wSetupStart:: db ; SETUP_START_*
wSetupHardMode:: db ; TRUE: Hard
wSetupLevelCaps:: db ; TRUE: on
wSetupNuzlocke:: db ; TRUE: on
wSetupButton:: db ; page 2's last row: 0 Back, 1 Start!
wSetupEnd::
ENDU


SECTION UNION "Overworld Map", WRAM0

; overworld map blocks
wOverworldMapBlocks:: ds 1300
wOverworldMapBlocksEnd::


SECTION UNION "Overworld Map", WRAM0

; GB Printer data
wGameboyPrinterRAM::
wGameboyPrinter2bppSource:: ds 40 tiles
wGameboyPrinter2bppSourceEnd::
wUnusedGameboyPrinterSafeCancelFlag:: db
wPrinterRowIndex:: db

; Printer data
wPrinterData:: ds 4
wPrinterChecksum:: dw
wPrinterHandshake:: db
wPrinterStatusFlags::
; bit 7: set if error 1 (battery low)
; bit 6: set if error 4 (too hot or cold)
; bit 5: set if error 3 (paper jammed or empty)
; if this and the previous byte are both $ff: error 2 (connection error)
	db

wHandshakeFrameDelay:: db
wPrinterSerialFrameDelay:: db
wPrinterSendByteOffset:: dw
wPrinterSendByteCounter:: dw

; tilemap backup?
wPrinterTilemapBuffer:: ds SCREEN_HEIGHT * SCREEN_WIDTH
wPrinterStatus:: db
	ds 1
; High nibble is for margin before the image, low nibble is for after.
wPrinterMargins:: db
wPrinterExposureTime:: db
	ds 16
wGameboyPrinterRAMEnd::


SECTION UNION "Overworld Map", WRAM0

; bill's pc data

	; LCD hblank code block. Labels are defined as part of the code.
	ds $de
	assert BillsPC_LCDCode.End - BillsPC_LCDCode == @ - STARTOF("Overworld Map")

; If you change ordering of this, remember to fix LCD hblank code too.
; Note that (as of when comment was written), hblank can't always keep up
; if doing 4 pals in one go during party shifting.
wBillsPC_CurPals::
wBillsPC_CurPartyPals:: ds 2 * 2 * 2 ; 2 bytes per color, 2 colors, 2 mons
wBillsPC_CurMonPals:: ds 2 * 2 * 4 ; 2 bytes per color, 2 colors, 4 mons

; Stores palettes used for party+box.
wBillsPC_PalList::
wBillsPC_PokepicPal:: ds 2 * 2 * 1

	ds 2 * 2 * 1 ; unused BG3 for shiny+pokerus icons

wBillsPC_MonPals1:: ds 2 * 2 * 4

	ds 2 * 2 * 2 ; unused row2 BG2-3

wBillsPC_MonPals2:: ds 2 * 2 * 4
wBillsPC_PartyPals3:: ds 2 * 2 * 2
wBillsPC_MonPals3:: ds 2 * 2 * 4
wBillsPC_PartyPals4:: ds 2 * 2 * 2
wBillsPC_MonPals4:: ds 2 * 2 * 4
wBillsPC_PartyPals5:: ds 2 * 2 * 2
wBillsPC_MonPals5:: ds 2 * 2 * 4

; Species lists
wBillsPC_PartyList:: ds 6
wBillsPC_BoxList:: ds 20

wBillsPC_HeldIcon:: db
wBillsPC_QuickIcon:: db

; Cursor data
wBillsPC_CursorItem:: db ; what item is selected.
wBillsPC_CursorPos:: db ; 0-3 * 4*row, row 0 is title. Bit 7 means in party.
wBillsPC_CursorHeldBox:: db ; 0 for party, 1-16 otherwise
wBillsPC_CursorHeldSlot:: db ; 0 for nothing held, or 1-20 (1-6 if party)
wBillsPC_CursorDestBox:: db ; 0 for party, 1-16 otherwise
wBillsPC_CursorDestSlot:: db ; 0 for release, or 1-20 (1-6 if party)
wBillsPC_CursorMode:: db ; 0 for regular mode (red), 1 for swap mode (blue), 2 for item mode (green)
wBillsPC_CursorAnimFlag:: db ; manage cursor behaviour

; Quick-move sprite data
wBillsPC_QuickFrom::
wBillsPC_QuickFromBox:: db
wBillsPC_QuickFromSlot:: db
wBillsPC_QuickFromX:: db
wBillsPC_QuickFromY:: db

wBillsPC_QuickTo::
wBillsPC_QuickToBox:: db
wBillsPC_QuickToSlot:: db
wBillsPC_QuickToX:: db
wBillsPC_QuickToY:: db
wBillsPC_QuickFrames:: db

wBillsPC_ApplyThemePals:: db ; used by _CGB_BillsPC

	ds 2

wBillsPC_Blank2bppTiles::
; Since we need GDMA for fast blank copy, reserve blank tiles here.
	ds 4 tiles
wBillsPC_ItemVWF:: ds 10 tiles


SECTION UNION "Overworld Map", WRAM0

; Hall of Fame data
wHallOfFamePokemonList:: hall_of_fame wHallOfFamePokemonList


SECTION UNION "Overworld Map", WRAM0

; raw link data
wLinkData:: ds 1300
wLinkDataEnd::


SECTION UNION "Overworld Map", WRAM0

; link data members
wLinkPlayerName:: ds NAME_LENGTH
wLinkPartyCount:: db
wLinkPartySpecies:: ds PARTY_LENGTH
wLinkPartyEnd:: db ; older code doesn't check PartyCount

UNION
; link player data
wLinkPlayerData::
; wLinkPlayerPartyMon1 - wLinkPlayerPartyMon6
for n, 1, PARTY_LENGTH + 1
wLinkPlayerPartyMon{d:n}:: party_struct wLinkPlayerPartyMon{d:n}
endr

wLinkPlayerPartyMonOTs::
; wLinkPlayerPartyMon1OT - wLinkPlayerPartyMon6OT
for n, 1, PARTY_LENGTH + 1
wLinkPlayerPartyMon{d:n}OT:: ds NAME_LENGTH
endr

wLinkPlayerPartyMonNicknames::
; wLinkPlayerPartyMon1Nickname - wLinkPlayerPartyMon6Nickname
for n, 1, PARTY_LENGTH + 1
wLinkPlayerPartyMon{d:n}Nickname:: ds MON_NAME_LENGTH
endr

NEXTU
; time capsule party data
wTimeCapsulePlayerData::
; wTimeCapsulePartyMon1 - wTimeCapsulePartyMon6
for n, 1, PARTY_LENGTH + 1
wTimeCapsulePartyMon{d:n}:: red_party_struct wTimeCapsulePartyMon{d:n}
endr

wTimeCapsulePartyMonOTs::
; wTimeCapsulePartyMon1OT - wTimeCapsulePartyMon6OT
for n, 1, PARTY_LENGTH + 1
wTimeCapsulePartyMon{d:n}OT:: ds NAME_LENGTH
endr

wTimeCapsulePartyMonNicknames::
; wTimeCapsulePartyMon1Nickname - wTimeCapsulePartyMon6Nickname
for n, 1, PARTY_LENGTH + 1
wTimeCapsulePartyMon{d:n}Nickname:: ds MON_NAME_LENGTH
endr

ENDU


SECTION UNION "Overworld Map", WRAM0

; link data prep
	ds 1000
wCurLinkOTPartyMonTypePointer:: dw

wLinkOTPartyMonTypes::
; wLinkOTPartyMon1Type - wLinkOTPartyMon6Type
for n, 1, PARTY_LENGTH + 1
wLinkOTPartyMon{d:n}Type:: dw
endr


SECTION UNION "Overworld Map", WRAM0

; link mail data
	ds 500
wLinkPlayerMail::
wLinkPlayerMailPreamble:: ds SERIAL_MAIL_PREAMBLE_LENGTH
wLinkPlayerMailMessages:: ds (MAIL_MSG_LENGTH + 1) * PARTY_LENGTH
wLinkPlayerMailMetadata:: ds (MAIL_STRUCT_LENGTH - (MAIL_MSG_LENGTH + 1)) * PARTY_LENGTH
wLinkPlayerMailPatchSet:: ds 100 + SERIAL_PATCH_PREAMBLE_LENGTH
wLinkPlayerMailEnd::
	ds 10
wLinkOTMail::
wLinkOTMailMessages:: ds (MAIL_MSG_LENGTH + 1) * PARTY_LENGTH
wLinkOTMailMetadata:: ds (MAIL_STRUCT_LENGTH - (MAIL_MSG_LENGTH + 1)) * PARTY_LENGTH
wLinkOTMailPatchSet:: ds 100 + SERIAL_PATCH_PREAMBLE_LENGTH
wLinkOTMailPadding:: ds SERIAL_MAIL_PREAMBLE_LENGTH
wLinkOTMailEnd::
	ds 10


SECTION UNION "Overworld Map", WRAM0

; received link mail data
	ds 500
wLinkReceivedMail:: ds MAIL_STRUCT_LENGTH * PARTY_LENGTH
wLinkReceivedMailEnd:: db


SECTION UNION "Overworld Map", WRAM0

; mystery gift data
wMysteryGiftStaging:: ds 80

UNION
wMysteryGiftTrainer:: ds 1 + (1 + 1 + NUM_MOVES) * PARTY_LENGTH + 1
wMysteryGiftTrainerEnd::

NEXTU
wNameCardData:: ds NAME_LENGTH + 2 + 2 + 1 + 8 + 12
wNameCardDataEnd::

NEXTU
wMysteryGiftCardHolderName:: ds PLAYER_NAME_LENGTH
ENDU

	ds 138

wMysteryGiftPartnerData::
wMysteryGiftPartnerGameVersion:: db
wMysteryGiftPartnerID:: dw
wMysteryGiftPartnerName:: ds NAME_LENGTH
wMysteryGiftPartnerDexCaught:: db
wMysteryGiftPartnerSentDeco:: db
wMysteryGiftPartnerWhichItem:: db
wMysteryGiftPartnerWhichDeco:: db
wMysteryGiftPartnerBackupItem:: db
	ds 1
wMysteryGiftPartnerDataEnd::

	ds 60

wMysteryGiftPlayerData::
wMysteryGiftPlayerGameVersion:: db
wMysteryGiftPlayerID:: dw
wMysteryGiftPlayerName:: ds NAME_LENGTH
wMysteryGiftPlayerDexCaught:: db
wMysteryGiftPlayerSentDeco:: db
wMysteryGiftPlayerWhichItem:: db
wMysteryGiftPlayerWhichDeco:: db
wMysteryGiftPlayerBackupItem:: db
	ds 1
wMysteryGiftPlayerDataEnd::


SECTION UNION "Overworld Map", WRAM0

	ds $200

; mystery gift data
wUnusedMysteryGiftStagedDataLength:: db
wMysteryGiftMessageCount:: db
wMysteryGiftStagedDataLength:: db


SECTION UNION "Overworld Map", WRAM0

	ds $200

; blank credits tile buffer
wCreditsBlankFrame2bpp:: ds 4 * 4 tiles
wCreditsBlankFrame2bppEnd::


SECTION UNION "Overworld Map", WRAM0

; mobile
wc807:: db
wc821:: db
wc822:: db
wc981:: db
wc982:: db
wc983:: dw
wc986:: db
wc987:: db
wMobileAPIIndex:: db
wcc60:: ds 1
wcc61:: ds 1
wcc62:: ds 2
wccb4:: ds 1
wccb5:: ds 3


SECTION "Video", WRAM0

UNION
; bg map
wBGMapBuffer::    ds 2 * SCREEN_WIDTH
wBGMapPalBuffer:: ds 2 * SCREEN_WIDTH
wBGMapBufferPointers:: ds 20 * 2
wBGMapBufferEnd::

NEXTU
; credits
wCreditsPos:: dw
wCreditsTimer:: db

NEXTU
; mobile data
wMobileMonSpeciesPointer:: dw
wMobileMonStructPointer:: dw
wMobileMonOTPointer:: dw
wMobileMonNicknamePointer:: dw
wMobileMonMailPointer:: dw

NEXTU
; more mobile data
wcd21:: ds 1
wcd23:: ds 1
wcd24:: ds 1
wMobileCommsJumptableIndex:: ds 1
wcd26:: ds 1
wcd27:: ds 1
wcd28:: ds 1
wcd29:: ds 1

wMobileMonIndex::
wMobileMonMiscSpecies::
wcd2a:: db

UNION
wTempOddEggNickname:: ds MON_NAME_LENGTH
NEXTU
wcd2b:: ds 1
wcd2c:: ds 1
wcd2d:: ds 1
wcd2e:: ds 1
wcd2f:: ds 1
wcd30:: ds 1
wcd31:: ds 1
wcd32:: ds 1
wcd33:: ds 1
wcd34:: ds 1
ENDU

; current time for link/mobile?
wcd36:: db ; hours
wcd37:: db ; mins
wcd38:: db ; secs

wcd39:: ds 1
wBattleTowerRoomMenu2JumptableIndex:: ds 1
wcd42:: ds 1
wcd43:: ds 1

; some sort of timer in link battles
wMobileInactivityTimerMinutes:: db ; mins
wMobileInactivityTimerSeconds:: db ; secs
wMobileInactivityTimerFrames:: db ; frames
wcd47:: ds 1

	ds 1

wBTTempOTSprite::
wcd49:: db

wcd4a:: ds 1
wcd4b:: ds 1

wcd4c:: db
wcd4d:: db

wcd4e:: ds 1
wcd4f:: ds 1
wcd50:: ds 1
wcd51:: ds 1
wcd52:: ds 1

wcd53:: ds 1
wcd54:: ds 1
wcd55:: ds 1
wcd56:: ds 1
wcd57:: ds 1
wcd58:: ds 1
wcd65:: ds 1
wcd66:: ds 1
wcd67:: ds 1
wcd68:: ds 1
wcd69:: ds 1
wcd6a:: ds 1
wcd6b:: ds 1
wcd6d:: ds 1
wcd6e:: ds 1
wcd6f:: ds 1
wcd70:: ds 1
wcd71:: ds 1
wcd72:: ds 1
wcd73:: ds 1
wcd74:: ds 1

wcd77:: ds 1

wMobileCrashCheckPointer:: dw
wcd7c:: ds 3
wcd7f:: ds 1
wcd80:: ds 1
wcd81:: ds 1
wcd82:: ds 1
wcd85:: ds 4
wcd89:: ds 1
wcd8a:: ds 1
wcd8b:: ds 1
wcd8c:: ds 1
wcd8d:: ds 11
ENDU

wDefaultSGBLayout:: db

wPlayerHPPal:: db
wEnemyHPPal:: db

wHPPals:: ds PARTY_LENGTH
wCurHPPal:: db

	ds 7

wSGBPals:: ds 48

wAttrmap::
; 20x18 grid of bg tile attributes for 8x8 tiles
; read horizontally from the top row
;		bit 7: priority
;		bit 6: y flip
;		bit 5: x flip
;		bit 4: pal # (non-cgb)
;		bit 3: vram bank (cgb only)
;		bit 2-0: pal # (cgb only)
	ds SCREEN_WIDTH * SCREEN_HEIGHT
wAttrmapEnd::

UNION
wTileAnimBuffer:: ds 1 tiles
ENDU

; link data (read by the battle engine's link checks)
wOtherPlayerLinkMode:: db
wOtherPlayerLinkAction:: db
	ds 3 ; unused
wPlayerLinkAction:: db
	ds 8 ; unused

wMonType:: db

wCurSpecies:: db

wNamedObjectType:: db

wItemFlags:: db

wJumptableIndex::
wBattleTowerBattleEnded::
	db

UNION
; intro data
wIntroSceneFrameCounter:: db
wIntroSceneTimer:: db

NEXTU
; trainer passport
wPassportRowShift:: db ; rows the remaining elements move up
wPassportListTop:: db ; the first challenger shown in the Title Defense page's list
wPassportListCount:: db ; the challengers in that list

NEXTU
; title data
wTitleScreenSelectedOption:: db
wTitleScreenTimer:: dw

NEXTU
; credits data
wCreditsBorderFrame:: db
wCreditsBorderMon:: db
wCreditsLYOverride:: db

NEXTU
; pokegear
wPokegearCard:: db
wPokegearMapRegion:: db
wPokegearShownRegion:: db ; the region the map card shows (was unused)

NEXTU
; pack
wPackJumptableIndex:: db
wCurPocket:: db
wPackUsedItem:: db

NEXTU
; trainer card badges
wTrainerCardBadgeFrameCounter:: db
wTrainerCardBadgeTileID:: db
wTrainerCardBadgeAttributes:: db

NEXTU
; slot machine
wSlotsDelay:: db
	ds 1
wUnusedSlotReelIconDelay:: db

NEXTU
; card flip
wCardFlipCursorY:: db
wCardFlipCursorX:: db
wCardFlipWhichCard:: db

NEXTU
; unused memory game
wMemoryGameCardChoice:: db

NEXTU
; magnet train
wMagnetTrainOffset:: db
wMagnetTrainPosition:: db
wMagnetTrainWaitCounter:: db

NEXTU
; unown puzzle data
wHoldingUnownPuzzlePiece:: db
wUnownPuzzleCursorPosition:: db
wUnownPuzzleHeldPiece:: db

NEXTU
; battle transitions
wBattleTransitionCounter:: db
wBattleTransitionSineWaveOffset::
wBattleTransitionSpinQuadrant:: db

NEXTU
; debug tileset color picker
wDebugTilesetCurPalette:: db
wDebugTilesetRGBJumptableIndex:: db
wDebugTilesetCurColor:: db

NEXTU
; stats screen
wStatsScreenFlags:: db

NEXTU
; battle tower
wNrOfBeatenBattleTowerTrainers:: db
	ds 1
wBattleTowerRoomMenuJumptableIndex:: db

NEXTU
; miscellaneous
wFrameCounter::
wMomBankDigitCursorPosition::
wNamingScreenLetterCase::
wHallOfFameMonCounter::
wTradeDialog::
	db
wFrameCounter2::
wPrinterQueueLength::
wUnusedSGB1eColorOffset::
	db
wUnusedTradeAnimPlayEvolutionMusic:: db

NEXTU
; mobile
wcf64:: db
wcf65:: db
wcf66:: db
ENDU

wRequested2bppSize:: db
wRequested2bppSource:: dw
wRequested2bppDest:: dw

wRequested1bppSize:: db
wRequested1bppSource:: dw
wRequested1bppDest:: dw

wMenuMetadata::
wWindowStackPointer:: dw
wMenuJoypad:: db
wMenuSelection:: db
wMenuSelectionQuantity:: db
wWhichIndexSet:: db
wScrollingMenuCursorPosition:: db
wWindowStackSize:: db
	ds 8
wMenuMetadataEnd::

; menu header
wMenuHeader::
wMenuFlags:: db
wMenuBorderTopCoord:: db
wMenuBorderLeftCoord:: db
wMenuBorderBottomCoord:: db
wMenuBorderRightCoord:: db
wMenuDataPointer:: dw
wMenuCursorPosition:: db
	ds 1
wMenuDataBank:: db
	ds 6
wMenuHeaderEnd::

wMenuData::
wMenuDataFlags:: db

UNION
; Vertical Menu/DoNthMenu/SetUpMenu
wMenuDataItems:: db
wMenuDataIndicesPointer:: dw
wMenuDataDisplayFunctionPointer:: dw
wMenuDataPointerTableAddr:: dw

NEXTU
; 2D Menu
wMenuData_2DMenuDimensions:: db
wMenuData_2DMenuSpacing:: db
wMenuData_2DMenuItemStringsBank:: db
wMenuData_2DMenuItemStringsAddr:: dw
wMenuData_2DMenuFunctionBank:: db
wMenuData_2DMenuFunctionAddr:: dw

NEXTU
; Scrolling Menu
wMenuData_ScrollingMenuHeight:: db
wMenuData_ScrollingMenuWidth:: db
wMenuData_ScrollingMenuItemFormat:: db
wMenuData_ItemsPointerBank:: db
wMenuData_ItemsPointerAddr:: dw
wMenuData_ScrollingMenuFunction1:: ds 3
wMenuData_ScrollingMenuFunction2:: ds 3
wMenuData_ScrollingMenuFunction3:: ds 3
ENDU
wMenuDataEnd::

wMoreMenuData::
w2DMenuData::
w2DMenuCursorInitY:: db
w2DMenuCursorInitX:: db
w2DMenuNumRows:: db
w2DMenuNumCols:: db
w2DMenuFlags1::
; bit 7: Disable checking of wMenuJoypadFilter
; bit 6: Enable sprite animations
; bit 5: Wrap around vertically
; bit 4: Wrap around horizontally
; bit 3: Set bit 7 in w2DMenuFlags2 and exit the loop if bit 5 is disabled and we tried to go too far down
; bit 2: Set bit 7 in w2DMenuFlags2 and exit the loop if bit 5 is disabled and we tried to go too far up
; bit 1: Set bit 7 in w2DMenuFlags2 and exit the loop if bit 4 is disabled and we tried to go too far left
; bit 0: Set bit 7 in w2DMenuFlags2 and exit the loop if bit 4 is disabled and we tried to go too far right
	db
w2DMenuFlags2:: db
w2DMenuCursorOffsets:: db
wMenuJoypadFilter:: db
w2DMenuDataEnd::

wMenuCursorY:: db
wMenuCursorX:: db
wCursorOffCharacter:: db
wCursorCurrentTile:: dw
	ds 3
wMoreMenuDataEnd::

wOverworldDelay:: db
wTextDelayFrames:: db
wVBlankOccurred:: db

wPredefID:: db
wPredefHL:: dw
wPredefAddress:: dw
wFarCallBC:: dw

	ds 1 ; unused

wGameTimerPaused::
; bit 0: game timer paused
; bit 7: something mobile
	db

wPalFadeMode::
; bit 0-1: which (0: everything, 1: BG, 2: OBJ)
; bit 2: perform a smooth dark flash
; bit 3: partial fade (fade b of c frames)
; bit 4: skip the last palette
	db

wJoypadDisable::
; bits 4, 6, or 7 can be used to disable joypad input
; bit 4
; bit 6: ongoing mon faint animation
; bit 7: ongoing sgb data transfer
	db

wPendingOverworldGraphics:: db

wInBattleTowerBattle:: db

wOverworldDelaySkip::
; amount of overworld frames to skip DelayFrame for
	db

wFXAnimID:: dw

wPlaceBallsX:: db
wPlaceBallsY:: db

wTileAnimationTimer:: db

; palette backups?
wBGP:: db
wOBP0:: db
wOBP1:: db

wNumHits:: db

	ds 1

wOptions::
; bit 0-2: number of frames to delay when printing text
;   fast 1; mid 3; slow 5
; bit 3: ?
; bit 4: no text delay
; bit 5: stereo off/on
; bit 6: battle style shift/set
; bit 7: battle scene off/on
	db
wSaveFileExists:: db
wTextboxFrame::
; bits 0-2: textbox frame 0-7
	db
wTextboxFlags::
; bit 0: 1-frame text delay
; bit 4: no text delay
	db
wGBPrinterBrightness::
; bit 0-6: brightness
;   lightest: $00
;   lighter:  $20
;   normal:   $40 (default)
;   darker:   $60
;   darkest:  $7F
	db
wOptions2::
; bit 1: menu account off/on
	db
	ds 2
wOptionsEnd::

; Time buffer, for counting the amount of time since
; an event began.
wSecondsSince:: db
wMinutesSince:: db
wHoursSince:: db
wDaysSince:: db

	ds 7

wTempLoopCounter:: db


SECTION "16-bit WRAM home data", WRAM0
; align to $20

wConversionTableBitmap:: ds $20


SECTION "WRAM 1", WRAMX

wGBCOnlyDecompressBuffer:: ; a $540-byte buffer that continues past this SECTION

wBetaTitleSequenceOpeningType::
; This selected the title screen animation (fire/notes) in pokegold-spaceworld.
	db

wDefaultSpawnpoint:: db


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; mon buffer
UNION
wBufferMon:: party_struct wBufferMon
wBufferMonAltSpecies:: db ; the 2nd (usually redundant) species byte, for eggs
wBufferMonNickname:: ds MON_NAME_LENGTH
wBufferMonOT:: ds NAME_LENGTH
NEXTU
wEncodedBufferMon:: savemon_struct wEncodedBufferMon
ENDU

; Points towards box + slot if using GetStorageBoxMon. Slot set to 0 if empty.
wBufferMonBox:: db
wBufferMonSlot:: db

wLuckyNumberDigitsBuffer:: ds 5

wMonOrItemNameBuffer:: ds NAME_LENGTH
	ds NAME_LENGTH


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; poke seer
wSeerAction:: db
wSeerNickname:: ds MON_NAME_LENGTH
wSeerCaughtLocation:: ds 17
wSeerTimeOfDay:: ds NAME_LENGTH
wSeerOT:: ds NAME_LENGTH
wSeerOTGrammar:: db
wSeerCaughtLevelString:: ds 4
wSeerCaughtLevel:: db
wSeerCaughtData:: db
wSeerCaughtGender:: db


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; mail temp storage
wTempMail:: mailmsg wTempMail


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; bug-catching contest
wBugContestResults::
	bugcontestwinner wBugContestFirstPlace
	bugcontestwinner wBugContestSecondPlace
	bugcontestwinner wBugContestThirdPlace
wBugContestWinnersEnd::
	bugcontestwinner wBugContestTemp
	ds 4
wBugContestWinnerName:: ds NAME_LENGTH


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; mart items
UNION
wMartItem1BCD:: ds 3
wMartItem2BCD:: ds 3
wMartItem3BCD:: ds 3
wMartItem4BCD:: ds 3
wMartItem5BCD:: ds 3
wMartItem6BCD:: ds 3
wMartItem7BCD:: ds 3
wMartItem8BCD:: ds 3
wMartItem9BCD:: ds 3
wMartItem10BCD:: ds 3
wMartItem11BCD:: ds 3
wMartItem12BCD:: ds 3
wMartItem13BCD:: ds 3
wMartItem14BCD:: ds 3
NEXTU
; the standard counter's list (count + 16-bit item indexes): BuildBadgeMart
; rebuilds it at each FarReadMart, which reads it before writing the prices
wBadgeMartList:: ds 1 + MAX_MART_ITEMS * 2
ENDU


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; town map data
wTownMapPlayerIconLandmark:: db
UNION
wTownMapCursorLandmark:: db
wTownMapCursorObjectPointer:: dw
NEXTU
wTownMapCursorCoordinates:: dw
wStartFlypoint:: db
wEndFlypoint:: db
ENDU


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; phone call data
wPhoneScriptBank:: db
wPhoneCaller:: dw


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; radio data
wCurRadioLine:: db
wNextRadioLine:: db
wRadioTextDelay:: db
wNumRadioLinesPrinted:: db
wOaksPKMNTalkSegmentCounter:: db
	ds 5
wRadioText:: ds 2 * SCREEN_WIDTH


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; movement buffer data
wMovementBufferCount:: db
wMovementBufferObject:: db
wUnusedMovementBufferBank:: db
wUnusedMovementBufferPointer:: dw
wMovementBuffer:: ds 55


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; box printing
wWhichBoxMonToPrint:: db
wFinishedPrintingBox:: db
wAddrOfBoxToPrint:: dw
wBankOfBoxToPrint:: db
wWhichBoxToPrint:: db


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; Unown printing
wPrintedUnownTileSource:: ds 1 tiles
wPrintedUnownTileDest:: ds 1 tiles


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; trainer HUD data
	ds 1
wPlaceBallsDirection:: db
wTrainerHUDTiles:: ds 4


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; mobile participant nicknames
	ds 4
wMobileParticipant1Nickname:: ds NAME_LENGTH_JAPANESE
wMobileParticipant2Nickname:: ds NAME_LENGTH_JAPANESE
wMobileParticipant3Nickname:: ds NAME_LENGTH_JAPANESE


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; battle exp gain
wExperienceGained:: ds 3


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; earthquake data buffer
wEarthquakeMovementDataBuffer:: ds 5


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; switching items in pack
wSwitchItemBuffer:: ds 3 ; may store 1 - 3 bytes


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; switching pokemon in party
; may store a name, partymon, or mail
wSwitchMonBuffer::
UNION
	ds NAME_LENGTH
NEXTU
	ds PARTYMON_STRUCT_LENGTH
NEXTU
	ds MAIL_STRUCT_LENGTH
ENDU


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; giving pokemon mail
wMonMailMessageBuffer:: ds MAIL_MSG_LENGTH + 1


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; bill's pc
UNION
wBoxNameBuffer:: ds BOX_NAME_LENGTH
NEXTU
	ds 1
wBillsPCTempListIndex:: db
wBillsPCTempBoxCount:: db
ENDU


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; prof. oak's pc
wTempPokedexSeenCount:: db
wTempPokedexCaughtCount:: db


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; player's room pc
UNION
wDecoNameBuffer:: ds ITEM_NAME_LENGTH
NEXTU
wNumOwnedDecoCategories:: db
wOwnedDecoCategories:: ds 16
ENDU


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; trade
wCurTradePartyMon:: db
wCurOTTradePartyMon:: db
wBufferTrademonNickname:: ds MON_NAME_LENGTH


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; link battle record data
wLinkBattleRecordBuffer::
wLinkBattleRecordName::   ds NAME_LENGTH
wLinkBattleRecordWins::   dw
wLinkBattleRecordLosses:: dw
wLinkBattleRecordDraws::  dw


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; miscellaneous
wTempDayOfWeek::
wPrevPartyLevel::
wCurBeatUpPartyMon::
wUnownPuzzleCornerTile::
wKeepSevenBiasChance::
wPokeFluteCuredSleep::
wTempRestorePPItem::
wApricorns::
wSuicuneFrame::
	db


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; debug color picker
wDebugColorIsTrainer:: db
wDebugColorIsShiny:: db
wDebugColorCurTMHM:: db


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; decoration shop (engine/events/deco_shop.asm)
wDecoShopID:: db
wDecoShopCount:: db
wDecoShopItems:: ds 32
wDecoShopPrice:: dw ; big-endian
wDecoShopTmp:: db


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; Battle Tower streaks (engine/events/battle_tower_streaks.asm): used inside its routines
wTowerTeamBuffer:: ds FACILITY_TEAM_SIZE * TOWER_TEAM_MON_LENGTH ; a copy of wTowerTeam
wTowerMonScratch:: ds TOWER_TEAM_MON_LENGTH ; one Pokemon's identity


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; the Challenger Lobby menu's list (engine/events/title_defense.asm)
wTitleDefenseListCount:: db
wTitleDefenseList:: ds NUM_TITLE_CHALLENGERS + 1 ; the challengers + 1, then -1


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; mobile?
wd002:: ds 1
wd003:: ds 1
	ds 19
wd030:: ds 1


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; Every previous SECTION UNION takes up 60 or fewer bytes,
; except the initial "mon buffer" one.
	ds 60

UNION
; trainer data
wSeenTrainerBank:: db
wSeenTrainerDistance:: db
wSeenTrainerDirection:: db
wTempTrainer::
wTempTrainerEventFlag:: dw
wTempTrainerClass:: db
wTempTrainerID:: db
wSeenTextPointer:: dw
wWinTextPointer:: dw
wLossTextPointer:: dw
wScriptAfterPointer:: dw
wRunningTrainerBattleScript:: db
wTempTrainerEnd::

NEXTU
; menu items list
wMenuItemsList:: ds 16
wMenuItemsListEnd::
; the start menu's slot order while it's open (wStartMenuOrderSaved unpacked)
	ds 1
wStartMenuOrder:: ds NUM_START_MENU_SLOTS
wStartMenuCarried:: db ; the STARTMENUITEM_* being moved

NEXTU
; fruit tree data
wCurFruitTree:: db
wCurFruit:: db

NEXTU
; item ball data
wItemBallData::
wItemBallItemID:: db
wItemBallQuantity:: db
wItemBallDataEnd::

NEXTU
; hidden item data
wHiddenItemData::
wHiddenItemEvent:: dw
wHiddenItemID:: dw
wHiddenItemDataEnd::

NEXTU
; elevator data
wElevatorData::
wElevatorPointerBank:: db
wElevatorPointer:: dw
wElevatorOriginFloor:: db
wElevatorDataEnd::

NEXTU
; coord event data
wCurCoordEvent::
wCurCoordEventSceneID:: db
wCurCoordEventMapY:: db
wCurCoordEventMapX:: db
	ds 1
wCurCoordEventScriptAddr:: dw

NEXTU
; BG event data
wCurBGEvent::
wCurBGEventYCoord:: db
wCurBGEventXCoord:: db
wCurBGEventType:: db
wCurBGEventScriptAddr:: dw

NEXTU
; mart data
wMartType:: db
wMartPointerBank:: db
wMartPointer:: dw
wMartJumptableIndex:: db
wBargainShopFlags:: db

NEXTU
; player movement data
wCurInput::
wFacingTileID:: db
wWalkingIntoNPC:: db
wWalkingIntoLand:: db
wWalkingIntoEdgeWarp:: db
wMovementAnimation:: db
wWalkingDirection:: db
wFacingDirection:: db
wWalkingX:: db
wWalkingY:: db
wWalkingTileCollision:: db
	ds 6
wPlayerTurningDirection:: db

NEXTU
; std script buffer
	ds 1
wJumpStdScriptBuffer:: ds 3

NEXTU
; phone script data
wCheckedTime:: db
wPhoneListIndex:: db
wNumAvailableCallers:: db
wAvailableCallers:: ds CONTACT_LIST_SIZE

NEXTU
; phone caller contact
	ds 1
wCallerContact:: ds PHONE_CONTACT_SIZE

NEXTU
; backup menu data
	ds 7
wMenuCursorPositionBackup:: db
wMenuScrollPositionBackup:: db

NEXTU
; poison step data
wPoisonStepData::
wPoisonStepFlagSum:: db
wPoisonStepPartyFlags:: ds PARTY_LENGTH
wPoisonStepDataEnd::
ENDU

	ds 12


SECTION "More WRAM 1", WRAMX

wTMHMMoveNameBackup:: ds MOVE_NAME_LENGTH

wStringBuffer1:: ds STRING_BUFFER_LENGTH
wStringBuffer2:: ds STRING_BUFFER_LENGTH
wStringBuffer3:: ds STRING_BUFFER_LENGTH
wStringBuffer4:: ds STRING_BUFFER_LENGTH
wStringBuffer5:: ds STRING_BUFFER_LENGTH

wBattleMenuCursorPosition:: db

wCurBattleMon::
; index of the player's mon currently in battle (0-5)
	db

wCurMoveNum:: db

wLastPocket:: db

wPCItemsCursor::        db
wPartyMenuCursor::      db
wPocketCursors:: ; one per pocket (*_POCKET order)
wItemsPocketCursor::     db
wMedicinePocketCursor::  db
wBallsPocketCursor::     db
wBerriesPocketCursor::   db
wHeldPocketCursor::      db
wTrainingPocketCursor::  db
wTMHMPocketCursor::      db
wKeyItemsPocketCursor::  db
wTreasuresPocketCursor:: db
	assert wKeyItemsPocketCursor - wPocketCursors == KEY_ITEM_POCKET
	assert wTMHMPocketCursor - wPocketCursors == TM_HM_POCKET

wPCItemsScrollPosition::        db
wPocketScrollPositions:: ; one per pocket (*_POCKET order)
wItemsPocketScrollPosition::     db
wMedicinePocketScrollPosition::  db
wBallsPocketScrollPosition::     db
wBerriesPocketScrollPosition::   db
wHeldPocketScrollPosition::      db
wTrainingPocketScrollPosition::  db
wTMHMPocketScrollPosition::      db
wKeyItemsPocketScrollPosition::  db
wTreasuresPocketScrollPosition:: db
	assert wKeyItemsPocketScrollPosition - wPocketScrollPositions == KEY_ITEM_POCKET

wSwitchMon::
wSwitchItem::
wSwappingMove::
	db

wMenuScrollPosition:: ds 4

wQueuedScriptBank:: db
wQueuedScriptAddr:: dw

wNumMoves:: db

wFieldMoveSucceeded::
wItemEffectSucceeded::
wBattlePlayerAction::
; 0 - use move
; 1 - use item
; 2 - switch
wSolvedUnownPuzzle::
	db

wStateFlags::
; bit 0: overworld sprite updating on/off
; bit 1: last 12 sprite OAM structs reserved
; bit 6: in text state
; bit 7: in scripted movement
	db

wBattleResult::
; WIN, LOSE, or DRAW
; bit 6: caught celebi
; bit 7: box full
	db
wUsingItemWithSelect:: db

UNION
; mart data
wCurMartCount:: db
wCurMartItems:: ds 15

NEXTU
; elevator data
wCurElevatorCount:: db
wCurElevatorFloors:: ds 15

NEXTU
; mailbox data
wCurMessageScrollPosition:: db
wCurMessageIndex:: db
wMailboxCount:: db
wMailboxItems:: ds MAILBOX_CAPACITY
ENDU

wListPointer:: dw
wUnusedNamesPointer:: dw

wItemAttributesPointer:: dw

wCurItem:: db
wCurItemQuantity::
wMartItemID::
	db

wCurPartySpecies:: db

wCurPartyMon::
; index of mon's party location (0-5)
	db

wWhichHPBar::
; 0: Enemy
; 1: Player
; 2: Party Menu
	db

wPokemonWithdrawDepositParameter::
; 0: Take from PC
; 1: Put into PC
; 2: Take from Day-Care
; 3: Put into Day-Care
	db

wItemQuantityChange:: db
wItemQuantity:: db

wTempMon:: party_struct wTempMon

wSpriteFlags:: db

wHandlePlayerStep:: db

wCurIconMonHasItemOrMail:: db

wPartyMenuActionText:: db

wItemAttributeValue:: db

wCurPartyLevel:: db

wScrollingMenuListSize:: db

; used when following a map warp
wNextWarp:: db
wNextMapGroup:: db
wNextMapNumber:: db
wPrevWarp:: db
wPrevMapGroup:: db
wPrevMapNumber:: db

wPlayerBGMapOffsetX:: db ; used in FollowNotExact; unit is pixels
wPlayerBGMapOffsetY:: db ; used in FollowNotExact; unit is pixels

; Player movement
wPlayerStepVectorX:: db
wPlayerStepVectorY:: db
wPlayerStepFlags:: db
wPlayerStepDirection:: db

wBGMapAnchor:: dw

UNION
wUsedSprites:: ds SPRITE_GFX_LIST_CAPACITY * 2
wUsedSpritesEnd::

NEXTU
	ds 31
wd173:: db ; related to command queue type 3
ENDU

wOverworldMapAnchor:: dw
wPlayerMetatileY:: db
wPlayerMetatileX:: db

wMapPartial::
wMapAttributesBank:: db
wMapTileset:: db
wEnvironment:: db
wMapAttributesPointer:: dw
wMapPartialEnd::

wMapAttributes::
wMapBorderBlock:: db
; width/height are in blocks (2x2 walkable tiles, 4x4 graphics tiles)
wMapHeight:: db
wMapWidth:: db
wMapBlocksBank:: db
wMapBlocksPointer:: dw
wMapScriptsBank:: db
wMapScriptsPointer:: dw
wMapEventsPointer:: dw
; bit set
wMapConnections:: db
wMapAttributesEnd::

wNorthMapConnection:: map_connection_struct wNorth
wSouthMapConnection:: map_connection_struct wSouth
wWestMapConnection::  map_connection_struct wWest
wEastMapConnection::  map_connection_struct wEast

wTileset::
wTilesetGFXBank:: db
wTilesetvTiles2GFXAddress:: dw
wTilesetvTiles4GFXAddress:: dw
wTilesetvTiles5GFXAddress:: dw
wTilesetBlocksBank:: db
wTilesetBlocksAddress:: dw
wTilesetCollisionBank:: db
wTilesetCollisionAddress:: dw
wTilesetAttributesBank:: db
wTilesetAttributesAddress:: dw
wTilesetAnim:: dw ; bank 3f
wTilesetEnd::
	assert wTilesetEnd - wTileset == TILESET_LENGTH

wEvolvableFlags:: flag_array PARTY_LENGTH

wForceEvolution:: db

UNION
; general-purpose HP buffers
wHPBuffer1:: dw
wHPBuffer2:: dw
wHPBuffer3:: dw

NEXTU
; HP bar animations
wCurHPAnimMaxHP::   dw
wCurHPAnimOldHP::   dw
wCurHPAnimNewHP::   dw
wCurHPAnimPal::     db
wCurHPBarPixels::   db
wNewHPBarPixels::   db
wCurHPAnimDeltaHP:: dw
wCurHPAnimLowHP::   db
wCurHPAnimHighHP::  db

NEXTU
; move AI
wEnemyAIMoveScores:: ds NUM_MOVES

NEXTU
; switch AI
wEnemyEffectivenessVsPlayerMons:: flag_array PARTY_LENGTH
wPlayerEffectivenessVsEnemyMons:: flag_array PARTY_LENGTH

NEXTU
; battle HUD
wBattleHUDTiles:: ds PARTY_LENGTH

NEXTU
; thrown ball data
wFinalCatchRate:: db
wThrownBallWobbleCount:: db

NEXTU
; evolution data
wEvolutionOldSpecies:: db
wEvolutionNewSpecies:: db
wEvolutionPicOffset::  db
wEvolutionCanceled::   db

NEXTU
; experience
wExpToNextLevel:: ds 3

NEXTU
; PP Up
wPPUpPPBuffer:: ds NUM_MOVES

NEXTU
; lucky number show
wMonIDDigitsBuffer:: ds 5

NEXTU
; mon submenu
wMonSubmenuCount:: db
wMonSubmenuItems:: ds NUM_MONMENU_ITEMS + 1

NEXTU
; field move data
wFieldMoveData::
wFieldMoveJumptableIndex:: db
wEscapeRopeOrDigType::
wSurfingPlayerState::
wFishingRodUsed:: db
wCutWhirlpoolOverworldBlockAddr:: dw
wCutWhirlpoolReplacementBlock:: db
wCutWhirlpoolAnimationType::
wStrengthSpecies::
wFishingResult:: db
	ds 1
wFieldMoveDataEnd::

NEXTU
; hidden items
wCurMapScriptBank:: db
wRemainingBGEventCount:: db
wBottomRightYCoord:: db
wBottomRightXCoord:: db

NEXTU
; heal machine anim
wHealMachineAnimType::  db
wHealMachineTempOBP1::  db
wHealMachineAnimState:: db

NEXTU
; decorations
wCurDecoration::          db
wSelectedDecorationSide:: db
wSelectedDecoration::     db
wOtherDecoration::        db
wChangedDecorations::     db
wCurDecorationCategory::  db

NEXTU
; withdraw/deposit items
wPCItemQuantityChange:: db
wPCItemQuantity:: db

NEXTU
; mail
wCurMailAuthorID:: dw
wCurMailIndex:: db

NEXTU
; kurt
wKurtApricornCount:: db
wKurtApricornItems:: ds 10

NEXTU
; tree mons
wTreeMonCoordScore:: db
wTreeMonOTIDScore::  db

NEXTU
; restart clock
wRestartClockCurDivision::   db
wRestartClockPrevDivision::  db
wRestartClockUpArrowYCoord:: db
wRestartClockDay::  db
wRestartClockHour:: db
wRestartClockMin::  db

NEXTU
; link
	ds 9
wLinkBattleRNPreamble:: ds SERIAL_RN_PREAMBLE_LENGTH
wLinkBattleRNs:: ds SERIAL_RNS_LENGTH

NEXTU
; mobile
wd1ef:: ds 1
wd1f2:: ds 1

NEXTU
; miscellaneous bytes
wSkipMovesBeforeLevelUp::
wRegisteredPhoneNumbers::
wListMovesLineSpacing:: db
wSwitchMonTo:: db
wSwitchMonFrom:: db
	ds 4
wCurEnemyItem:: db

NEXTU
; miscellaneous words
wBuySellItemPrice::
wTempMysteryGiftTimer::
wMagikarpLength:: dw

NEXTU
; 16-bit wram
	ds 3
wTrainerMonFlags:: db ; ReadTrainerMon: MONFLAG_* of the Pokemon being read
wScaledMonEvolved:: db ; ReadTrainerMon: TRUE if a scaled party's Pokemon evolved (its listed moves are skipped)
wOtherTrainerType:: db
wTrainerGroupBank:: db
wTrainerWildcardDraws:: db ; TrainerWildcardPick: draws left before a repeated species is accepted
wJournalOfferMission:: db ; the mission JournalCheckOffer looked up, for JournalTakeOffer / JournalDeclineOffer
wJournalLastRegion:: db ; the region of the last map name sign + 1 (0: none yet), for the pin banner
wJournalRewardMission:: db ; the mission JournalCheckReward looked up, for the other reward specials
	ds 2 ; unused
wItemPopupHiddenPicture:: db ; ShowItemPicturePopup: HIDDEN_PICTURE_* taken away while the box is up
wItemPopupHiddenPictureID:: db ; its trainer class or species

ENDU

wTempEnemyMonSpecies::  db
wTempBattleMonSpecies:: db

UNION
wOTLinkBattleRNData:: ds SERIAL_RN_PREAMBLE_LENGTH + SERIAL_RNS_LENGTH
NEXTU
wEnemyMon:: battle_struct wEnemyMon
wEnemyMonBaseStats:: ds NUM_EXP_STATS
wEnemyMonCatchRate:: db
wEnemyMonBaseExp::   db
wEnemyMonEnd::
ENDU

wEnemyMonAbility::  db ; ABILITY_* constant
wEnemyAbilitySlot:: db ; ABILITY_SLOT_* of the enemy (wild: rolled; trainer: from its party struct)
wAbilitySlotOverride:: db ; 0, or ABILITY_SLOT_* + 1 for the next Pokemon created (setnextability)

wBattleMode::
; 0: overworld
; 1: wild battle
; 2: trainer battle
	db

wTempWildMonSpecies:: db

wOtherTrainerClass::
; class (Youngster, Bug Catcher, etc.) of opposing trainer
; 0 if opponent is a wild Pokémon, not a trainer
	db

; BATTLETYPE_* values
wBattleType:: db

wOtherTrainerID::
; which trainer of the class that you're fighting
; (Joey, Mikey, Albert, etc.)
	db

wForcedSwitch:: db

wTrainerClass:: db

wUnownLetter:: db

wMoveSelectionMenuType:: db

; corresponds to the data/pokemon/base_stats/*.asm contents
wCurBaseData::
wBaseSpecies:: db
wBaseStats::
wBaseHP:: db
wBaseAttack:: db
wBaseDefense:: db
wBaseSpeed:: db
wBaseSpecialAttack:: db
wBaseSpecialDefense:: db
wBaseEVs::
wBaseHPAtkDefSpdEVs:: db
wBaseSpAtkSpDefEVs:: db
wBaseType::
wBaseType1:: db
wBaseType2:: db
wBaseCatchRate:: db
wBaseExp:: db
wBaseItems::
wBaseItem1:: dw
wBaseItem2:: dw
wBaseGender:: db
wBaseEggSteps:: db
wBasePicSize:: db
wBaseUnusedFrontpic:: dw
wBaseGrowthRate:: db
wBaseEggGroups:: db
wBaseTMHM:: flag_array NUM_TM_HM_TUTOR
wCurBaseDataEnd::
	assert wCurBaseDataEnd - wCurBaseData == BASE_DATA_SIZE

wCurDamage:: dw

wTilesetDataAddress:: dw

wMornEncounterRate::  db
wDayEncounterRate::   db
wNiteEncounterRate::  db
wEveEncounterRate::   db
wWaterEncounterRate:: db
wListMoves_MoveIndicesBuffer:: ds NUM_MOVES
wPutativeTMHMMove:: db
wInitListType:: db
wBattleHasJustStarted:: db

wNamedObjectIndex::
wTextDecimalByte::
wTempByteValue::
wNumSetBits::
wTypeMatchup::
wCurType::
wTempSpecies::
wTempIconSpecies::
wTempTMHM::
wTempPP::
wNextBoxOrPartyIndex::
wChosenCableClubRoom::
wBreedingCompatibility::
wApplyStatLevelMultipliersToEnemy::
wUsePPUp::
	db

wFailedToFlee:: db
wNumFleeAttempts:: db
wMonTriedToEvolve:: db

wTimeOfDay:: db

wOldTileset:: db

SECTION "Enemy Party", WRAMX

UNION
wPokedexShowPointerAddr:: dw
wPokedexShowPointerBank:: db

NEXTU
wUnusedEggHatchFlag:: db

NEXTU
; enemy party
wOTPartyData::
wOTPlayerName:: ds NAME_LENGTH
wOTPlayerID:: dw
	ds 4
wOTPartyCount::   db
wOTPartySpecies:: ds PARTY_LENGTH
wOTPartyEnd::     db ; older code doesn't check PartyCount
ENDU

UNION
; ot party mons
wOTPartyMons::
; wOTPartyMon1 - wOTPartyMon6
for n, 1, PARTY_LENGTH + 1
wOTPartyMon{d:n}:: party_struct wOTPartyMon{d:n}
endr

wOTPartyMonOTs::
; wOTPartyMon1OT - wOTPartyMon6OT
for n, 1, PARTY_LENGTH + 1
wOTPartyMon{d:n}OT:: ds NAME_LENGTH
endr

wOTPartyMonNicknames::
; wOTPartyMon1Nickname - wOTPartyMon6Nickname
for n, 1, PARTY_LENGTH + 1
wOTPartyMon{d:n}Nickname:: ds MON_NAME_LENGTH
endr
wOTPartyDataEnd::

NEXTU
; catch tutorial dude pack
wDudeNumItems:: db
wDudeItems:: ds 2 * 4 + 1

wDudeNumKeyItems:: db
wDudeKeyItems:: ds 18 + 1

wDudeNumBalls:: db
wDudeBalls:: ds 2 * 4 + 1

NEXTU
; the radio's Pokédex show: the entry's two pages, decompressed
wPokedexShowBuffer:: ds 160

ENDU

wd430:: ; mobile
wBattleAction:: db

wLinkBattleSentAction:: db
wMapStatus:: db
wMapEventStatus:: db

wScriptFlags::
; bit 2: running script
; bit 3: run deferred script
	db
wEnabledPlayerEvents::
; bit 0: count steps
; bit 1: coord events
; bit 2: warps and connections
; bit 4: wild encounters
; bit 5: unknown
	db

wScriptMode:: db
wScriptRunning:: db
wScriptBank:: db
wScriptPos:: dw

wScriptStackSize:: db
wScriptStack:: ds 3 * 5
wScriptDelay:: db

wDeferredScriptBank::
wScriptTextBank::
	db
wDeferredScriptAddr::
wScriptTextAddr::
	dw
wWildEncounterCooldown:: db

wXYComparePointer:: dw

wBattleScriptFlags:: db
wPlayerSpriteSetupFlags::
; bit 7: if set, cancel wPlayerAction
; bit 6: RefreshMapSprites doesn't reload player sprite
; bit 5: if set, set facing according to bits 0-1
; bit 2: female player has been transformed into male
; bits 0-1: direction facing
	db

wMapReentryScriptQueueFlag:: db
wMapReentryScriptBank:: db
wMapReentryScriptAddress:: dw

wBugContestMinsRemaining:: db
wBugContestSecsRemaining:: db

wMapStatusEnd::

wGameData::
wPlayerData::
wCrystalData::
wPlayerGender::
; bit 0:
;	0 male
;	1 female
	db
wPlayerCharacter:: db ; CHARACTER_* + 1 (see constants/ram_constants.asm)
wd474:: ds 1
wd475:: ds 1
wd476:: ds 1
wd477:: ds 1
wd478:: ds 1
wCrystalDataEnd::

wd479:: ds 2

wPlayerID:: dw

wPlayerName:: ds NAME_LENGTH
wMomsName::   ds NAME_LENGTH
wRivalName::  ds NAME_LENGTH
wRedsName::   ds NAME_LENGTH
wGreensName:: ds NAME_LENGTH

wSavedAtLeastOnce:: db
wSpawnAfterChampion:: db

; init time set at newgame
wStartDay::    db
wStartHour::   db
wStartMinute:: db
wStartSecond:: db

wRTC:: ds 4

wDST::
; bit 7: dst
	db

wGameTime:: ; used only for BANK(wGameTime)
wGameTimeCap::     db
wGameTimeHours::   dw
wGameTimeMinutes:: db
wGameTimeSeconds:: db
wGameTimeFrames::  db

wCurDay:: db

wObjectFollow_Leader:: db
wObjectFollow_Follower:: db
wCenteredObject:: db
wFollowerMovementQueueLength:: db
wFollowMovementQueue:: ds FOLLOW_QUEUE_SIZE

wObjectStructs::
wPlayerStruct:: object_struct wPlayer ; player is object struct 0
; wObjectStruct1 - wObjectStruct12
for n, 1, NUM_OBJECT_STRUCTS
wObject{d:n}Struct:: object_struct wObject{d:n}
endr

wCmdQueue:: ds CMDQUEUE_CAPACITY * CMDQUEUE_ENTRY_SIZE

wUsedObjectPals:: db
for n, 8
wLoadedObjPal{d:n}:: db
endr
wNeededPalIndex:: db

wMapObjects::
wPlayerObject:: map_object wPlayer ; player is map object 0
; wMap1Object - wMap15Object
for n, 1, NUM_OBJECTS
wMap{d:n}Object:: map_object wMap{d:n}
endr

wObjectMasks:: ds NUM_OBJECTS

wVariableSprites:: ds $100 - SPRITE_VARS

wMapNameSignFlags:: db

wTimeOfDayPal:: db
wTimeOfDayPalFlags:: db
wTimeOfDayPalset:: db
wCurTimeOfDay:: db

wSecretID:: dw
wStatusFlags::
; bit 0: pokedex
; bit 1: unown dex
; bit 2: flash
; bit 3: unused
; bit 4: rocket signal
; bit 5: wild encounters on/off
; bit 6: hall of fame
; bit 7: bug contest on
	db

wStatusFlags2::
; bit 0: rockets
; bit 1: safari game (unused)
; bit 2: bug contest timer
; bit 3: unused
; bit 4: bike shop call
; bit 5: can use sweet scent
; bit 6: reached goldenrod
; bit 7: rockets in mahogany
	db

wMoney:: ds 3
wMomsMoney:: ds 3

wMomSavingMoney::
; bit 0: saving some money
; bit 1: saving half money (unused)
; bit 2: saving all money (unused)
; bit 7: active
	db

wCoins:: dw

wBadges::
wJohtoBadges:: flag_array NUM_JOHTO_BADGES
wKantoBadges:: flag_array NUM_KANTO_BADGES
wHoennBadges:: flag_array NUM_HOENN_BADGES

wTMsHMs:: flag_array NUM_TMHM_BITS ; see MAX_TMS

; The Pack's list pockets: a count, then 2-byte entries (the low byte of the
; item index, the quantity) and -1; the high byte is the pocket's (PocketIndexHighs).
wNumItems:: db
wItems:: ds MAX_ITEMS * 2 + 1

wNumMedicine:: db
wMedicine:: ds MAX_MEDICINE * 2 + 1

wNumBerries:: db
wBerries:: ds MAX_BERRIES * 2 + 1

wNumHeldItems:: db
wHeldItems:: ds MAX_HELD * 2 + 1

wNumTrainingItems:: db
wTrainingItems:: ds MAX_TRAINING * 2 + 1

wNumTreasures:: db
wTreasures:: ds MAX_TREASURES * 2 + 1

wNumKeyItems:: db ; one byte each: the low byte of the item index
wKeyItems:: ds MAX_KEY_ITEMS + 1

wNumBalls:: db
wBalls:: ds MAX_BALLS * 2 + 1

wNumPCItems:: db
wPCItems:: ds MAX_PC_ITEMS * 3 + 1

wPokegearFlags::
; bit 0: map
; bit 1: radio
; bit 2: phone
; bit 3: expn
; bit 7: on/off
	db
wRadioTuningKnob:: db
wLastDexMode:: db

wUnusedRegisteredItemSlot:: db ; the old pocket/slot of wRegisteredItem; nonzero in older saves
wRegisteredItem:: db ; the ▲ registered item (see wRegisteredItems2)

wPlayerState:: db

wHallOfFameCount:: db

wTradeFlags:: flag_array NUM_NPC_TRADES
wEmotePal:: db
wMooMooBerries:: db
wUndergroundSwitchPositions:: db
wFarfetchdPosition:: db

; map scene ids
wUnusedCableClubSceneIDs::                        ds 4
wPowerPlantSceneID::                              db
wCeruleanGymSceneID::                             db
wRoute25SceneID::                                 db
wTrainerHouseB1FSceneID::                         db
wVictoryRoadGateSceneID::                         db
wSaffronMagnetTrainStationSceneID::               db
wRoute16GateSceneID::                             db
wRoute17Route18GateSceneID::                      db
wIndigoPlateauPokecenter1FSceneID::               db
wWillsRoomSceneID::                               db
wKogasRoomSceneID::                               db
wBrunosRoomSceneID::                              db
wKarensRoomSceneID::                              db
wLancesRoomSceneID::                              db
wHallOfFameSceneID::                              db
wRoute27SceneID::                                 db
wNewBarkTownSceneID::                             db
wElmsLabSceneID::                                 db
wPlayersHouse1FSceneID::                          db
wRoute29SceneID::                                 db
wCherrygroveCitySceneID::                         db
wMrPokemonsHouseSceneID::                         db
wRoute32SceneID::                                 db
wRoute35NationalParkGateSceneID::                 db
wRoute36SceneID::                                 db
wRoute36NationalParkGateSceneID::                 db
wAzaleaTownSceneID::                              db
wGoldenrodGymSceneID::                            db
wGoldenrodMagnetTrainStationSceneID::             db
wGoldenrodPokecenter1FSceneID::                   db
wOlivineCitySceneID::                             db
wRoute34SceneID::                                 db
wRoute34IlexForestGateSceneID::                   db
wEcruteakTinTowerEntranceSceneID::                db
wWiseTriosRoomSceneID::                           db
wEcruteakPokecenter1FSceneID::                    db
wEcruteakGymSceneID::                             db
wMahoganyTownSceneID::                            db
wRoute42SceneID::                                 db
wCianwoodCitySceneID::                            db
wBattleTower1FSceneID::                           db
wBattleTowerBattleRoomSceneID::                   db
wBattleTowerElevatorSceneID::                     db
wBattleTowerHallwaySceneID::                      db
wBattleTowerOutsideSceneID::                      db
wRoute43GateSceneID::                             db
wSproutTower3FSceneID::                           db
wTinTower1FSceneID::                              db
wBurnedTower1FSceneID::                           db
wBurnedTowerB1FSceneID::                          db
wRadioTower5FSceneID::                            db
wRuinsOfAlphOutsideSceneID::                      db
wRuinsOfAlphResearchCenterSceneID::               db
wRuinsOfAlphHoOhChamberSceneID::                  db
wRuinsOfAlphKabutoChamberSceneID::                db
wRuinsOfAlphOmanyteChamberSceneID::               db
wRuinsOfAlphAerodactylChamberSceneID::            db
wRuinsOfAlphInnerChamberSceneID::                 db
wMahoganyMart1FSceneID::                          db
wTeamRocketBaseB1FSceneID::                       db
wTeamRocketBaseB2FSceneID::                       db
wTeamRocketBaseB3FSceneID::                       db
wGoldenrodUndergroundSwitchRoomEntrancesSceneID:: db
wSilverCaveRoom3SceneID::                         db
wVictoryRoadSceneID::                             db
wDragonsDenB1FSceneID::                           db
wDragonShrineSceneID::                            db
wOlivinePortSceneID::                             db
wVermilionPortSceneID::                           db
wFastShip1FSceneID::                              db
wFastShipB1FSceneID::                             db
wMountMoonSquareSceneID::                         db
wMobileTradeRoomSceneID::                         db
wWCFinalsSceneID::                                db
wSpareSceneIDs:: ds 24 ; for maps added later (rename one per map)

; fight counts
wLastRepelSteps::    db ; the last Repel used (its REPEL_STEPS etc.), 0 if unknown; was wJackFightCount (unused)
wHueyFightCount::    db
wGavenFightCount::   db
wBethFightCount::    db
wJoseFightCount::    db
wReenaFightCount::   db
wJoeyFightCount::    db
wWadeFightCount::    db ;unused
wRalphFightCount::   db ;unused
wLizFightCount::     db
wAnthonyFightCount:: db
wToddFightCount::    db
wGinaFightCount::    db
wRegisteredItems2:: ds NUM_REGISTERED_ITEMS - 1 ; the ◀, ▶ and ▼ registered items (was the unused Arnie/Alan/Dana fight counts)
wChadFightCount::    db ;unused
wTullyFightCount::   db ;unused
wBrentFightCount::   db
wTiffanyFightCount:: db
wVanceFightCount::   db
wWiltonFightCount::  db
wParryFightCount::   db
wLevelMod::          db
wUsingLevelCap::     db
wLevelCap::          db 
wBaseLevel::         db 
wWildLevel::         db
wHardMode::			 db

wCurBox:: db

wCelebiEvent::
; bit 2: forest is restless
	db

wBikeFlags::
; bit 0: using strength
; bit 1: always on bike
; bit 2: downhill
	db
	ds 1 ; cleared along with wBikeFlags by ResetBikeFlags

wCurMapSceneScriptPointer:: dw

wCurCaller:: dw
wCurMapWarpEventCount:: db
wCurMapWarpEventsPointer:: dw
wCurMapCoordEventCount:: db
wCurMapCoordEventsPointer:: dw
wCurMapBGEventCount:: db
wCurMapBGEventsPointer:: dw
wCurMapObjectEventCount:: db
wCurMapObjectEventsPointer:: dw
wCurMapSceneScriptCount:: db
wCurMapSceneScriptsPointer:: dw
wCurMapCallbackCount:: db
wCurMapCallbacksPointer:: dw

; Sprite id of each decoration
wDecoBed::           db
wDecoCarpet::        db
wDecoPlant::         db
wDecoPoster::        db
wDecoConsole::       db
wDecoLeftOrnament::  db
wDecoRightOrnament:: db
wDecoBigDoll::       db

; Items bought from Mom
wWhichMomItem:: db
wWhichMomItemSet:: db
wMomItemTriggerBalance:: ds 3

wDailyResetTimer:: dw
wDailyFlags1:: db
wDailyFlags2:: db
wSwarmFlags:: db
wDailyFlags3:: db ; reset daily; free for later features
wDailyFlags4:: db ; reset daily; free for later features
wTimerEventStartDay:: db


wSpareEngineFlags:: ds 4 ; saved bytes for later engine flags

wLuckyNumberDayTimer:: dw

wSpecialPhoneCallID:: db

wBugContestStartTime:: ds 4 ; day, hour, min, sec
wUnusedTwoDayTimerOn:: db
wUnusedTwoDayTimer:: db
wUnusedTwoDayTimerStartDate:: db

wWonderTradeOTName:: db ; the OT's name: an index into WonderTradeOTNames (was wMobileOrCable_LastSelection)
wEliteFourXpBoost:: db
; the Wonder Trade's values for the Pokémon it gives (read through GetTradeAttr)
wWonderTradeDVs:: dw
wWonderTradeOTID:: dw
wWonderTradeItem:: dw ; an item index
wWonderTradeAbility:: db ; ABILITY_SLOT_* + 1
wWonderTradeDialog:: db ; TRADE_DIALOGSET_GIRL for a girl's OT name, else TRADE_DIALOGSET_COLLECTOR
wBuenasPassword:: db
wBlueCardBalance:: db
wFollowerFlags:: db ; see FOLLOWER_HIDDEN_BY_SCRIPT_F (was half of wKenjiBreakTimer)
wFollowerPickupSteps:: db ; steps since the held-item emote was last shown (was wKenjiBreakTimer)
wYanmaMapGroup:: db
wYanmaMapNumber:: db
wPlayerMonSelection:: ds 3

wTempAbility::     db

wPlayerColor:: db

wStepCount:: db
wPoisonStepCount:: db

wHappinessStepCount:: db


wParkBallsRemaining::
wSafariBallsRemaining:: db
wSafariTimeRemaining:: dw

wPhoneList:: ds CONTACT_LIST_SIZE + 1

wLuckyNumberShowFlag:: db
wLuckyIDNumber:: dw

wRepelEffect:: db ; If a Repel is in use, it contains the nr of steps it's still active
wBikeStep:: dw
wKurtApricornQuantity:: db

wPlayerDataEnd::

wCurMapData::

wVisitedSpawns:: flag_array NUM_SAVED_SPAWNS

wDigWarpNumber:: db
wDigMapGroup::   db
wDigMapNumber::  db

; used on maps like second floor pokécenter, which are reused, so we know which
; map to return to
wBackupWarpNumber:: db
wBackupMapGroup::   db
wBackupMapNumber::  db

wLastSpawnMapGroup:: db
wLastSpawnMapNumber:: db

wWarpNumber:: db
wMapGroup:: db
wMapNumber:: db
wYCoord:: db
wXCoord:: db
wScreenSave:: ds SCREEN_META_WIDTH * SCREEN_META_HEIGHT

wCurMapDataEnd::


SECTION "Party", WRAMX

wPokemonData::

wPartyCount::   db
wPartySpecies:: ds PARTY_LENGTH
wPartyEnd::     db ; older code doesn't check wPartyCount

wPartyMons::
; wPartyMon1 - wPartyMon6
for n, 1, PARTY_LENGTH + 1
wPartyMon{d:n}:: party_struct wPartyMon{d:n}
endr

wPartyMonOTs::
; wPartyMon1OT - wPartyMon6OT
for n, 1, PARTY_LENGTH + 1
wPartyMon{d:n}OT:: ds NAME_LENGTH
endr

wPartyMonNicknames::
; wPartyMon1Nickname - wPartyMon6Nickname
for n, 1, PARTY_LENGTH + 1
wPartyMon{d:n}Nickname:: ds MON_NAME_LENGTH
endr
wPartyMonNicknamesEnd::


wUnownDex:: ds NUM_UNOWN
wUnlockedUnowns:: db
wFirstUnownSeen:: db

wDayCareMan::
; bit 7: active
; bit 6: egg ready
; bit 5: monsters are compatible
; bit 0: monster 1 in day-care
	db

wBreedMon1Nickname:: ds MON_NAME_LENGTH
wBreedMon1OT:: ds NAME_LENGTH
wBreedMon1:: box_struct wBreedMon1

wDayCareLady::
; bit 7: active
; bit 0: monster 2 in day-care
	db

wStepsToEgg::
	db
wBreedMotherOrNonDitto::
;  z: yes
; nz: no
	db

wBreedMon2Nickname:: ds MON_NAME_LENGTH
wBreedMon2OT:: ds NAME_LENGTH
wBreedMon2:: box_struct wBreedMon2

wEggMonNickname:: ds MON_NAME_LENGTH
wEggMonOT:: ds NAME_LENGTH
wEggMon:: box_struct wEggMon

wBugContestSecondPartySpecies:: db
wContestMon:: party_struct wContestMon

wDunsparceMapGroup:: db
wDunsparceMapNumber:: db
wFishingSwarmFlag:: db

wRoamMon1:: roam_struct wRoamMon1
wRoamMon2:: roam_struct wRoamMon2
wRoamMon3:: roam_struct wRoamMon3

wRoamMons_CurMapNumber:: db
wRoamMons_CurMapGroup:: db
wRoamMons_LastMapNumber:: db
wRoamMons_LastMapGroup:: db

wBestMagikarpLengthFeet:: db
wBestMagikarpLengthInches:: db
wMagikarpRecordHoldersName:: ds NAME_LENGTH

wPokemonDataEnd::
wGameDataEnd::


SECTION "Pokemon Sprite Slots", WRAMX, BANK[1]

; Species indexes of SPRITE_MON_1 to SPRITE_MON_8 (setmonsprite). Not saved:
; maps set them in their callbacks.
wMonSpriteSpecies:: ds 2 * NUM_MON_SPRITE_SLOTS


SECTION "Pic Animations", WRAMX

wTempTilemap::
; 20x18 grid of 8x8 tiles
	ds SCREEN_WIDTH * SCREEN_HEIGHT

; PokeAnim data
wPokeAnimStruct::
wPokeAnimSceneIndex:: db
wPokeAnimPointer:: dw
wPokeAnimSpecies:: db
wPokeAnimUnownLetter:: db
wPokeAnimSpeciesOrUnown:: db
wPokeAnimGraphicStartTile:: db
wPokeAnimCoord:: dw
wPokeAnimFrontpicHeight:: db
wPokeAnimIdleFlag:: db
wPokeAnimSpeed:: db
wPokeAnimPointerBank:: db
wPokeAnimPointerAddr:: dw
wPokeAnimFramesBank:: db
wPokeAnimFramesAddr:: dw
wPokeAnimBitmaskBank:: db
wPokeAnimBitmaskAddr:: dw
wPokeAnimFrame:: db
wPokeAnimJumptableIndex:: db
wPokeAnimRepeatTimer:: db
wPokeAnimCurBitmask:: db
wPokeAnimWaitCounter:: db
wPokeAnimCommand:: db
wPokeAnimParameter:: db
	ds 1
wPokeAnimBitmaskCurCol:: db
wPokeAnimBitmaskCurRow:: db
wPokeAnimBitmaskCurBit:: db
wPokeAnimBitmaskBuffer:: ds 7
	ds 2
wPokeAnimStructEnd::


SECTION "16-bit WRAM tables", WRAMX
; align this section to $100
	wram_conversion_table wPokemonIndexTable, MON_TABLE
	wram_conversion_table wMoveIndexTable, MOVE_TABLE
	wram_conversion_table wItemIndexTable, ITEM_TABLE


SECTION "Metatiles", WRAMX

wDecompressedMetatiles:: ds 256 * 16


SECTION "Attributes", WRAMX

wDecompressedAttributes:: ds 256 * 16


SECTION "GBC Video", WRAMX, ALIGN[8]

; eight 4-color palettes each
wGBCPalettes:: ; used only for BANK(wGBCPalettes)
wBGPals1:: ds 8 palettes
wOBPals1:: ds 8 palettes
wBGPals2:: ds 8 palettes
wOBPals2:: ds 8 palettes

	align 8
wLYOverrides:: ds SCREEN_HEIGHT_PX
wLYOverridesEnd::

	ds 1

wMagnetTrain:: ; used only for BANK(wMagnetTrain)
wMagnetTrainDirection:: db
wMagnetTrainInitPosition:: db
wMagnetTrainHoldPosition:: db
wMagnetTrainFinalPosition:: db
wMagnetTrainPlayerSpriteInitX:: db

wPalFadeDelayFrames:: db
wPalFadeDelay:: db

; Type icons (engine/gfx/type_icons.asm): the OBJ palettes they borrowed
wTypeIconPalsSaved:: db ; TRUE while wTypeIconOBPalsBackup holds them
wTypeIconOBPalsBackup:: ds 8 palettes

	ds 104 - 1 - 8 * PAL_COLOR_SIZE * NUM_PAL_COLORS

	align 8
UNION
wLYOverridesBackup:: ds SCREEN_HEIGHT_PX
wLYOverridesBackupEnd::
NEXTU
; Colour changes between bands of screen lines (LCDBandColors, engine/gfx/band_colors.asm):
; a list of band_colors entries, each naming the entry that follows it
wBandColorsNext:: db ; low byte of the address of the next entry to apply
wBandColors:: ds SCREEN_HEIGHT_PX - 1
wBandColorsEnd::
ENDU


SECTION "Weather Fade Start Palettes", WRAMX, BANK[5]

wWeatherFadeStartPals:: ds 16 palettes ; displayed BG + object palettes when a border fade starts


SECTION "Battler Slots", WRAMX, BANK[5]

; Saved per-battler variables of the four battler slots (P1, P2, E1, E2) for double battles.
; See BattlerSwapList in engine/battle/battler_swap.asm.
wBattlerSlots:: ds NUM_BATTLER_SLOTS * BATTLER_SLOT_SIZE

; the color ForceUpdateCGBPals shows instead of white in the BG palettes (0: none; SetFieldTint).
; (Not next to "GBC Video": battle animations clear the whole page of wLYOverridesBackup.)
wFieldTint:: dw
	assert BANK(wFieldTint) == BANK(wBGPals2)

; the entry hazards on the player's side and the enemy's (HAZARD_*; ReadSideHazards)
wSideHazards:: ds 2

; Lucky Chant: the turns left on the player's side and the enemy's (support_moves_3.asm)
wLuckyChantCounts:: ds 2


SECTION "Battle Field Moves", WRAMX, BANK[1]

; Tailwind: the turns left for the player's side (low nibble) and the enemy's (high nibble)
wTailwindCounts:: db
; Trick Room: the turns left
wTrickRoomCount:: db
; the terrain (TERRAIN_*, 0: none) and the turns it has left
wBattleTerrain:: db
wTerrainCount:: db


SECTION "Doubles Screen RAM", WRAMX, BANK[5], ALIGN[4]

; Double battle screen (engine/battle/doubles_screen.asm)
wDoublesTileBuf:: ds 8 tiles ; an HP box (or the move menu's PP) being drawn (aligned: GDMA)
; caches, per battler slot
wDoublesPicKeys:: ds NUM_BATTLER_SLOTS * 2 ; species, DOUBLES_PIC_* flags of the pic in VRAM
wDoublesHUDKeys:: ds NUM_BATTLER_SLOTS * 6 ; HP (2), status, level, marker, valid of the HP box in VRAM
wDoublesSlotPals:: ds NUM_BATTLER_SLOTS palettes ; each pic's palette
wDoublesHPPals:: ds NUM_BATTLER_SLOTS ; HP_* of each HP box
; per-line effects' window (engine/battle_anims/doubles_window.asm)
wDoublesAnimWindowX:: db ; the right-hand pic's x, y and size
wDoublesAnimWindowY:: db
wDoublesAnimWindowSize:: db
wDoublesAnimWindowSavedWX:: db ; hWX, hWY before
wDoublesAnimWindowSavedWY:: db
wDoublesAnimWindowSaving:: db
wDoublesAnimWindowRows:: db
wDoublesAnimWindowCols:: db
wDoublesAnimWindowMargin:: db
wDoublesAnimWindowBuf:: ds 7 * 7 * 2 ; the right-hand pic's tiles and attributes, blanked under the window


SECTION "Follower Palette", WRAMX, BANK[5]

wFollowerColors:: ds 2 * PAL_COLOR_SIZE ; light, dark (from FollowerPalettes)
wFollowerOBPal:: ds 1 palettes ; built by BuildFollowerOBPal for CopySpritePal
wMonOBPalColors:: ds 2 * PAL_COLOR_SIZE ; light, dark for BuildMonOBPal
	assert HIGH(wFollowerColors) != HIGH(wLYOverridesBackup) && HIGH(wMonOBPalColors + 2 * PAL_COLOR_SIZE - 1) != HIGH(wLYOverridesBackup), \
		"battle animations clear the page of wLYOverridesBackup"


SECTION "Wild Spawn Emotes", WRAM0

wSpawnEmoteRequest:: db ; the map object of a spawn whose emote should show (WildSpawnEmote), or 0
wSpawnEmoteKind:: db ; ...and the emote (EMOTE_*)
wSpawnEmoteObject:: db ; the map object showing an emote, or 0
wSpawnEmoteTimer:: db ; frames until the emote goes away
wWildSpawnMove:: db ; the map object of a teleporter or burrower moving to a new spot, or 0
wSpawnSearching:: db ; SPAWN_SEARCH_* (WildSpawnStep's spot search)
wSpawnSearchTime:: db ; hVBlankCounter at the search's last slice or its end


SECTION "Overworld Weather RAM", WRAMX, BANK[1]

wCurWeather:: db ; OW_WEATHER_* for the current map
wPrevWeather:: db ; weather whose particles are still falling during the cooldown
wWeatherFlags:: db
wOverworldWeatherTimer:: db ; rolling frame counter
wOverworldWeatherCooldown:: db
wPalTintWeather:: db ; weather tint of the palettes LoadMapPals built last
wPrevPalTintWeather:: db ; ...and the one before (to detect a tint change at a connection)
wWeatherFadeSteps:: db ; steps left in the border fade (0 = not fading)
wWeatherFadeFrame:: db ; alternates BG / object palettes each frame


SECTION "Map Blocks Buffer", WRAMX, BANK[2]

wMapBlocksBuffer:: ds MAP_BLOCKS_BUFFER_SIZE ; a map's LZ-compressed blocks, unpacked (see ChangeMap)


SECTION "Follower GFX Buffer", WRAMX, BANK[2], ALIGN[4] ; (GDMA copies need 16-byte aligned sources)

wFollowerGFXBuffer:: ds FOLLOWER_GFX_BUFFER_TILES tiles ; a decompressed follower sprite (see DecompressFollowerGFX), + 4 tiles of scratch


SECTION "Diagonal Movement RAM", WRAMX, BANK[1]

wPlayerStepDiagonal:: db ; a diagonal step's other direction, or STANDING
wDiagonalX:: db
wDiagonalY:: db
wDiagonalMain:: db
wDiagonalSpeed:: db
wDiagonalGrace:: db ; frames a single direction has been held from a standstill


SECTION "Wild Mon EVs", WRAMX, BANK[1]

; laid out like a party mon's EVs and DVs, for CalcMonStats
wWildMonEVs:: ds NUM_STATS ; the wild Pokemon's EVs (RollWildMonEVs), kept if it's caught
wWildMonAbilitySlot:: db ; the wild Pokemon's MON_ABILITY_SLOT byte (MON_SHINY_F from SetWildMonColor, the rest from SetEnemyMonAbility)
	assert wWildMonAbilitySlot - wWildMonEVs == MON_ABILITY_SLOT - MON_EVS
wWildMonMarks:: db ; the wild Pokemon's stored gender (MON_GENDER_MASK bits), kept if it's caught
	ds MON_COLOR - (MON_MARKS + 1)
wWildMonColor:: db ; the wild Pokemon's MON_COLOR (SetWildMonColor), kept if it's caught
wWildMonDVs:: dw ; a copy of wEnemyMonDVs (GetEnemyMonDVs)
wNuzlockeEncounter:: db ; NUZLOCKE_* (NuzlockeWildEncounter)
wWildSpawnBattle:: db ; TRUE while battling a wandering wild Pokémon: its DVs are wWildSpawnDVs
wWildSpawnDVs:: dw
wWildSpawnTouched:: db ; the map object of a spawn the player walked into, or 0
wWildSpawnCount:: db ; AddWildSpawn: the sprite slot (0 to NUM_SPAWN_SPRITE_SLOTS - 1) of the new spawn
wWildSpawnSlot:: db ; SpawnWildMons: the map object being written
wWildSpawnSpotted:: db ; the map object of an aggressive spawn that just spotted the player, or 0
wWildSpawnBrainObject:: db ; WildSpawnBrain: the map object deciding
UNION
wWildSpawnDX:: db ; WildSpawnBrain: player x - its x
wWildSpawnDY:: db ; WildSpawnBrain: player y - its y
NEXTU
wSpawnAreaDir:: db ; BuildSpawnArea: the step being checked (SPAWN_STEP_* bit)
wSpawnAreaCellColl:: db ; BuildSpawnArea: the collision of the cell stepped from
NEXTU
wSpawnLeader:: db ; AddWildSpawn: the map object a partner is placed next to (0: none)
ENDU
wWildSpawnSteps:: db ; steps since the last respawn (WildSpawnStep); bit 7: WILD_SPAWN_FILLED_F
wWildSpawnMinDistance:: db ; FindSpawnSpot: steps from the player on one axis
wWildSpawnShared:: db ; PlaceWildSpawn: TRUE if the sprite slot is shared
wWildAlpha:: db ; WILD_ALPHA_F, WILD_ALPHA_BEATEN_F (engine/events/alphas.asm)
wWildAlphaSpecies:: db ; the alpha battled, for its drop
wAlphaSpotObjects:: ds MAX_ALPHA_SPOTS ; map objects of this visit's alpha spots (0: none)
wAlphaSpotGoneFlags:: ds MAX_ALPHA_SPOTS * 2 ; their gone flags (ALPHA_NO_FLAG: none)
wAlphaSpotGone:: dw ; the battled alpha's gone flag (ALPHA_NO_FLAG: none)
wAlphaSpotEntry:: ds ALPHA_SPOT_LENGTH ; the alpha_spot being placed
wWildSpawnRNG:: dw ; FindSpawnSpot: xorshift state
wSpawnAreaLeft:: db ; BuildSpawnArea: map x of the area's first column
wSpawnAreaTop:: db ; BuildSpawnArea: map y of the area's first row
wSpawnQueueHead:: dw
wSpawnQueueTail:: dw
wSpawnSpotCount:: dw ; entries in wSpawnAreaSpots


SECTION "Boss Battle RAM", WRAM0

wBossID:: db ; BOSS_* (loadboss); BOSS_NONE in a normal battle
wBossBarsLeft:: db ; extra health bars the boss has left
wBossBarsTotal:: db ; extra health bars it started with
wBossSlot:: db ; a trainer's boss: its party index


SECTION "AI Learnset RAM", WRAMX, BANK[1]

; the player's battler's default moveset (16-bit move indexes; 0: none), for the switch
; scorer of AI_KNOWS_LEARNSETS classes (engine/battle/ai/switch_score.asm)
wSAILearnset:: ds NUM_MOVES * 2


SECTION "Move Info RAM", WRAMX, BANK[1]

wMoveInfoMove:: db ; the move in the details box
wMoveInfoRow:: db ; the box's top row
wMoveInfoSlot:: db ; the box's first type icon slot and OBJ palette
wMoveInfoFlags:: db ; MOVEINFO_*_F
wMoveInfoMoves:: dw ; the forget screen's list of the party mon's moves
wMoveInfoTutorFirst:: db ; the Move Tutor list's first MOVETUTOR_* move
wHiddenPowerType:: db
wMoveInfoNumber:: db ; a number being printed
wMoveInfoSavedName:: ds STRING_BUFFER_LENGTH ; wStringBuffer1 while the box is up
wMoveInfoSavedIndex:: db ; wNamedObjectIndex
wMoveInfoSavedSpecies:: db ; wCurSpecies
wMoveInfoOverCards:: db ; TRUE while the box covers the party menu's cards


SECTION "Fly Map RAM", WRAMX, BANK[1]

wFlyMapRegion:: db ; the region the fly map shows (JOHTO_REGION...)


SECTION "Tile Animation RAM", WRAMX, BANK[1]

wWaveTileFrame:: db ; frame counter for AnimateDeepWaveTile (Hoenn deep water)


SECTION "Used Storage", WRAMX

wPokeDBUsedEntries::
wPokeDB1UsedEntries:: flag_array MONDB_ENTRIES
wPokeDB2UsedEntries:: flag_array MONDB_ENTRIES
wPokeDBUsedEntriesEnd::


SECTION "Battle Animations", WRAMX

wBattleAnimTileDict::
; wBattleAnimTileDict pairs keys with values
; keys: BATTLE_ANIM_GFX_* indexes (taken from anim_*gfx arguments)
; values: vTiles0 offsets
	ds NUM_BATTLEANIMTILEDICT_ENTRIES * 2

wActiveAnimObjects::
; wAnimObject1 - wAnimObject10
for n, 1, NUM_BATTLE_ANIM_STRUCTS + 1
wAnimObject{d:n}:: battle_anim_struct wAnimObject{d:n}
endr

wActiveBGEffects::
; wBGEffect1 - wBGEffect5
for n, 1, NUM_BG_EFFECTS + 1
wBGEffect{d:n}:: battle_bg_effect wBGEffect{d:n}
endr

wLastAnimObjectIndex:: db

wBattleAnimFlags:: db
wBattleAnimAddress:: dw
wBattleAnimBank:: db
wBattleAnimDelay:: db
wBattleAnimParent:: dw
wBattleAnimParentBank:: db
wBattleAnimLoops:: db
wBattleAnimVar:: db
wBattleAnimByte:: db
wBattleAnimOAMPointerLo:: db

UNION
wBattleObjectTempID:: dw
wBattleObjectTempXCoord:: db
wBattleObjectTempYCoord:: db
wBattleObjectTempParam:: db

NEXTU
wBattleBGEffectTempID:: db
wBattleBGEffectTempJumptableIndex:: db
wBattleBGEffectTempTurn:: db
wBattleBGEffectTempParam:: db

NEXTU
wBattleAnimTempOAMFlags:: db
wBattleAnimTempFixY:: db
wBattleAnimTempTileID:: db
wBattleAnimTempXCoord:: db
wBattleAnimTempYCoord:: db
wBattleAnimTempXOffset:: db
wBattleAnimTempYOffset:: db
wBattleAnimTempFrameOAMFlags:: db
wBattleAnimTempPalette:: db

NEXTU
wBattleAnimGFXTempTileID::
wBattleAnimGFXTempPicHeight:: db

NEXTU
wBattleSineWaveTempProgress:: db
wBattleSineWaveTempOffset:: db
wBattleSineWaveTempAmplitude:: db
wBattleSineWaveTempTimer:: db

NEXTU
wBattlePicResizeTempBaseTileID:: db
wBattlePicResizeTempPointer:: dw
ENDU

UNION
	ds 50
wBattleAnimEnd::

NEXTU
wSurfWaveBGEffect:: ds $40
wSurfWaveBGEffectEnd::
ENDU


SECTION "Pokedex Listings", WRAMX

wPokedexOrder:: ds 2 * (NUM_POKEMON + 1) ; enough room to expand to 1,407 entries


SECTION "Scratch RAM", WRAMX

UNION
wScratchTilemap:: ds BG_MAP_WIDTH * BG_MAP_HEIGHT
wScratchAttrmap:: ds BG_MAP_WIDTH * BG_MAP_HEIGHT

NEXTU
wDecompressScratch:: ds $100 tiles

NEXTU

	ds $80 tiles
wDecompressEnemyFrontpic:: ds $80 tiles

NEXTU
; unidentified uses
w6_d000:: ds $1000

NEXTU
; the Pokédex Moves page (after MoveInfo's saved OAM and attributes)
	ds $800
wDexMoveList:: ds 3 * 255 ; DEXMOVE_* kind, level/TM number or header, move
wDexEvoList:: ds 7 * 16 ; species index, stage, EVOLVE_* (0 for the first), param, param 2 (2 bytes)

NEXTU
; BuildSpawnArea (engine/overworld/wild_spawns.asm)
wSpawnAreaMarks:: ds 32 * 32 ; SPAWN_AREA_SIZE squared: nonzero once a cell is seen; a queued cell's collision + 1
wSpawnAreaQueue:: ds 2 * 32 * 32 ; cells (x, y) to visit
wSpawnAreaSpots:: ds 2 * 512 ; MAX_SPAWN_SPOTS spawn ground spots (x, y)
ENDU


SECTION "Stack RAM", WRAMX

wWindowStack:: ds $1000 - 1
wWindowStackBottom:: ds 1

ENDSECTION


SECTION "Facility RAM", WRAM0

wFacilityID:: db ; FACILITY_* of the challenge being run (engine/events/facility.asm)
wFacilityRound:: db ; 0 to FACILITY_ROUNDS - 1
wFacilityPickCount:: db
wFacilityPicks:: ds FACILITY_TEAM_SIZE ; the party slots entered, in order
wFacilityLevel:: db ; the level both sides use during a run, or 0
wFacilityStyle:: db ; FACILITY_SINGLES or FACILITY_DOUBLES during a run
wTowerNumber:: dw ; a Battle Tower number for texts (big-endian)
wTowerSetRound:: db ; the battle in the current set, 0 to TOWER_SET_LENGTH - 1
wTowerLastTrainer:: db ; the last TowerTrainers entry, so it doesn't come twice in a row
wTowerTrainerClass:: db ; the picked trainer
wTowerTrainerID:: db
wBPShopPrice:: db ; the price shown or asked about in a BP shop
wBPShopBalance:: dw ; the player's BP, big-endian, for printing (wBattlePoints is in WRAM bank 5)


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


SECTION "TM Pocket RAM", WRAMX, BANK[1]

wTMHMPocketList:: ds NUM_TMS + NUM_HMS ; nonzero for each TM/HM owned (BuildTMHMPocketList)


if DEF(ANIM_LOG) ; test builds only (tools/claude_emu): each PlayBattleAnim call's wFXAnimID
; (WRAMX bank 1: PlayBattleAnim logs before switching to the animation bank)
SECTION "Anim Log", WRAMX, BANK[1]
wAnimLogCount:: db
wAnimLog:: ds 2 * 16
endc


SECTION "Wild Double RAM", WRAMX, BANK[5]

wWildDoublePartner:: db ; the second wild Pokémon of the next wild battle (0: a single battle)
wWildDoublePartnerLevel:: db
wWildDoublePartnerObject:: db ; the partner's map object, if it's a spawn (0: none)
wSpawnPartners:: ds NUM_OBJECTS ; each spawn's partner map object (0: none)
	assert HIGH(wWildDoublePartner) != HIGH(wLYOverridesBackup) && HIGH(wSpawnPartners + NUM_OBJECTS - 1) != HIGH(wLYOverridesBackup), \
		"battle animations clear the page of wLYOverridesBackup"
