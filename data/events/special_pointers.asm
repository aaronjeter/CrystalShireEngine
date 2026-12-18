; Special routines can be used with the "special" map script command.
; They often use wScriptVar for arguments and return values.

MACRO add_special
\1Special::
	dba \1
ENDM

SpecialsPointers::
	add_special WarpToSpawnPoint

; Communications
	add_special CheckMysteryGift
	add_special GetMysteryGiftItem
	add_special UnlockMysteryGift

; Map events
	add_special BugContestJudging
	add_special CheckPartyFullAfterContest
	add_special ContestDropOffMons
	add_special ContestReturnMons
	add_special GiveParkBalls
	add_special CheckMagikarpLength
	add_special MagikarpHouseSign
	add_special HealParty ; this is both a special and a predef
	add_special PokemonCenterPC
	add_special PlayersHousePC
	add_special DayCareMan
	add_special DayCareLady
	add_special DayCareManOutside
	add_special MoveDeletion
	add_special BankOfMom
	add_special MagnetTrain
	add_special NameRival
	add_special SetJohtoRivalName
	add_special SetDayOfWeek
	add_special OverworldTownMap
	add_special UnownPrinter
	add_special MapRadio
	add_special UnownPuzzle
	add_special SlotMachine
	add_special CardFlip
	add_special ClearBGPalettesBufferScreen ; unused
	add_special FadeOutToWhite
	add_special FadeOutToBlack
	add_special FadeInPalettes
	add_special FadeInFromBlack
	add_special ReloadSpritesNoPalettes ; bank 0
	add_special ClearBGPalettes ; bank 0
	add_special UpdateTimePals ; bank 0
	add_special ClearTilemap ; bank 0; unused as special
	add_special UpdateSprites ; bank 0
	add_special UpdatePlayerSprite ; bank 0
	add_special GameCornerPrizeMonCheckDex
	add_special UnusedSetSeenMon ; unused
	add_special WaitSFX ; bank 0
	add_special PlayMapMusic ; bank 0
	add_special RestartMapMusic ; bank 0
	add_special HealMachineAnim
	add_special SurfStartStep
	add_special FindPartyMonAboveLevel ; unused
	add_special FindPartyMonAtLeastThatHappy ; unused
	add_special FindPartyMonThatSpecies
	add_special FindPartyMonThatSpeciesYourTrainerID
	add_special UnusedCheckUnusedTwoDayTimer ; unused
	add_special DayCareMon1
	add_special DayCareMon2
	add_special SelectRandomBugContestContestants
	add_special ActivateFishingSwarm
	add_special ToggleMaptileDecorations
	add_special ToggleDecorationsVisibility
	add_special GiveShuckle
	add_special ReturnShuckie
	add_special BillsGrandfather
	add_special DisplayCoinCaseBalance
	add_special DisplayMoneyAndCoinBalance
	add_special PlaceMoneyTopRight
	add_special CheckForLuckyNumberWinners
	add_special CheckLuckyNumberShowFlag
	add_special ResetLuckyNumberShowFlag
	add_special PrintTodaysLuckyNumber
	add_special SelectApricornForKurt
	add_special NameRater
	add_special DisplayLinkRecord
	add_special GetFirstPokemonHappiness
	add_special CheckFirstMonIsEgg
	add_special LoadUsedSpritesGFX
	add_special PlaySlowCry
	add_special SnorlaxAwake
	add_special OlderHaircutBrother
	add_special YoungerHaircutBrother
	add_special DaisysGrooming
	add_special PlayCurMonCry
	add_special ProfOaksPCBoot
	add_special GameboyCheck
	add_special TrainerHouse
	add_special PhotoStudio
	add_special InitRoamMons
	add_special RespawnRaikou
	add_special FadeOutMusic
	add_special Diploma
	add_special PrintDiploma

; Crystal only
	add_special GiveOddEgg
	add_special Reset ; bank 0
	add_special MoveTutor
	add_special OmanyteChamber
	add_special DisplayUnownWords
	add_special HoOhChamber
	add_special CelebiShrineEvent
	add_special CheckCaughtCelebi
	add_special PokeSeer
	add_special BuenasPassword
	add_special BuenaPrize
	add_special GiveDratini
	add_special BeastsCheck
	add_special MonCheck
	add_special RefreshSprites
	add_special AskRememberPassword
	add_special LoadMapPalettes

	add_special InitialSetDSTFlag
	add_special InitialClearDSTFlag

	add_special FadeInPalettes_EnableDynNoApply

	add_special MoveReminder
	add_special EggMoveTutor
	add_special DecoShop
	add_special WardrobeColorMenu
	add_special MonPaletteService
	add_special MoveTutorMenu
	add_special FacilitySetup
	add_special FacilityChooseTeam
	add_special FacilityStartRun
	add_special FacilityLoadTrainer
	add_special FacilityNextRound
	add_special FacilityEndRun
	add_special FacilitySetCleared
	add_special FacilityOpponentSprite
	add_special GiveBattlePoints
	add_special AddLeagueRematchWin
	add_special CheckWorldCupEligibleScript
	add_special BPShop
	add_special TowerCheck
	add_special TowerShowBest
	add_special TowerEndStreak
	add_special TowerBeginStreak
	add_special TowerResumeTeam
	add_special TowerStartSet
	add_special TowerRest
	add_special TowerPrizeDue
	add_special TowerPickTrainer
	add_special TowerLoadTrainer
	add_special TowerWon
	add_special TowerSetBP
	add_special TowerMilestone
	add_special TowerHas49Medal
	add_special TowerSaveGame
	add_special TitleDefenseMenu
	add_special TitleDefenseCancel
	add_special TitleDefenseSetup
	add_special TitleDefenseIntro
	add_special TitleDefenseLoadTrainer
	add_special TitleDefenseWon
	add_special TitleDefenseBP
	add_special TitleDefensePrizeQuantity
	add_special TitleDefensePrizeItem
	add_special TitleDefenseMarkBeaten
	add_special RegiLeadType
	add_special RegiPartyMoveType
	add_special MakeLastPartyMonShiny
	add_special JournalCheckOffer
	add_special JournalTakeOffer
	add_special JournalDeclineOffer
	add_special JournalAideMission
	add_special JournalCheckReward
	add_special JournalRewardItem
	add_special JournalPayReward
	add_special JournalCollectReward
	add_special JournalCount
	add_special JournalOfferDeclined
	add_special TestroomPickMon
	add_special TestroomOfferMons
	add_special TestroomPickRaidMon
	add_special TestroomPickRaidStyle
	add_special LoadRaidRandomStyle
	add_special LoadRaidRank
	add_special GiveBoon
	add_special CheckBoonOwnedScript
	add_special GiveAllBoons
	add_special PickOne
	add_special MonShop
	add_special RecruitPartyHasType
	add_special RecruitPartyHasLine
	add_special RecruitCheckRoom
	add_special RecruitLoadBattle
	add_special ScriptMonPortrait
	add_special DialogChoice
	add_special StandingCommand
	add_special CountPartyNoEggs
