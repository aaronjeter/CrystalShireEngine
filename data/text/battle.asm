BattleText:: ; used only for BANK(BattleText)

BattleText_PlayerPickedUpPayDayMoney:
	text "<PLAYER> picked up"
	line "¥@"
	text_decimal wPayDayMoney, 3, 6
	text "!"
	prompt

WildPokemonAppearedText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "appeared!"
	prompt

BossCalledForHelpText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "called for help!"
	prompt

BossNoAllyCameText:
	text "But no one came!"
	prompt

WildAllyJoinedText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "joined the battle!"
	prompt

WildPairAppearedText:
	text "Wild @"
	text_ram wStringBuffer1
	text_start
	line "and @"
	text_ram wStringBuffer3
	text_start
	cont "appeared!"
	prompt

WildAlphaAppearedText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "appeared!"
	para "It's an alpha!"
	prompt

HookedPokemonAttackedText:
	text "The hooked"
	line "@"
	text_ram wEnemyMonNickname
	text_start
	cont "attacked!"
	prompt

PokemonFellFromTreeText:
	text_ram wEnemyMonNickname
	text " fell"
	line "out of the tree!"
	prompt

WildCelebiAppearedText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "appeared!"
	prompt

WantsToBattleText::
	text "<ENEMY>"
	line "wants to battle!"
	prompt

BattleText_WildFled:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "fled!"
	prompt

BattleText_EnemyFled:
	text "Enemy @"
	text_ram wEnemyMonNickname
	text_start
	line "fled!"
	prompt

HurtByPoisonText:
	text "<USER>"
	line "is hurt by poison!"
	prompt

HurtByBurnText:
	text "<USER>'s"
	line "hurt by its burn!"
	prompt

LeechSeedSapsText:
	text "Leech Seed saps"
	line "<USER>!"
	prompt

HasANightmareText:
	text "<USER>"
	line "has a Nightmare!"
	prompt

HurtByCurseText:
	text "<USER>'s"
	line "hurt by the Curse!"
	prompt

SandstormHitsText:
	text "The Sandstorm hits"
	line "<USER>!"
	prompt

PerishCountText:
	text "<USER>'s"
	line "Perish count is @"
	text_decimal wTextDecimalByte, 1, 1
	text "!"
	prompt

BattleText_TargetRecoveredWithItem:
	text "<TARGET>"
	line "recovered with"
	cont "@"
	text_ram wStringBuffer1
	text "."
	prompt

BattleText_UserRecoveredPPUsing:
	text "<USER>"
	line "recovered PP using"
	cont "@"
	text_ram wStringBuffer1
	text "."
	prompt

BattleText_TargetWasHitByFutureSight:
	text "<TARGET>"
	line "was hit by Future"
	cont "Sight!"
	prompt

BattleText_SafeguardFaded:
	text "<USER>'s"
	line "Safeguard faded!"
	prompt

BattleText_MonsLightScreenFell:
	text_ram wStringBuffer1
	text " #mon's"
	line "Light Screen fell!"
	prompt

BattleText_MonsReflectFaded:
	text_ram wStringBuffer1
	text " #mon's"
	line "Reflect faded!"
	prompt

BattleText_RainContinuesToFall:
	text "Rain continues to"
	line "fall."
	prompt

BattleText_OverworldRain:
	text "Rain is falling."
	prompt

BattleText_OverworldSnow:
	text "Snow is falling."
	prompt

BattleText_OverworldSandstorm:
	text "A sandstorm is"
	line "raging."
	prompt

BattleText_TheSunlightIsStrong:
	text "The sunlight is"
	line "strong."
	prompt

BattleText_TheSandstormRages:
	text "The Sandstorm"
	line "rages."
	prompt

BattleText_SnowContinuesToFall:
	text "Snow continues to"
	line "fall."
	prompt

BattleText_TheRainStopped:
	text "The rain stopped."
	prompt

BattleText_TheSunlightFaded:
	text "The sunlight"
	line "faded."
	prompt

BattleText_TheSandstormSubsided:
	text "The Sandstorm"
	line "subsided."
	prompt

BattleText_TheSnowStopped:
	text "The snow stopped."
	prompt

BattleText_EnemyMonFainted:
	text "Enemy @"
	text_ram wEnemyMonNickname
	text_start
	line "fainted!"
	prompt

GotMoneyForWinningText:
	text "<PLAYER> got ¥@"
	text_decimal wBattleReward, 3, 6
	text_start
	line "for winning!"
	prompt

BattleText_EnemyWasDefeated:
	text "<ENEMY>"
	line "was defeated!"
	prompt

TiedAgainstText:
	text "Tied against"
	line "<ENEMY>!"
	prompt

SentSomeToMomText:
	text "<PLAYER> got ¥@"
	text_decimal wBattleReward, 3, 6
	text_start
	line "for winning!"
	cont "Sent some to Mom!"
	prompt

SentHalfToMomText:
	text "Sent half to Mom!"
	prompt

SentAllToMomText:
	text "Sent all to Mom!"
	prompt

BattleText_MonFainted:
	text_ram wBattleMonNickname
	text_start
	line "fainted!"
	prompt

BattleText_UseNextMon:
	text "Use next #mon?"
	done

LostAgainstText:
	text "Lost against"
	line "<ENEMY>!"
	prompt

BattleText_EnemyIsAboutToUseWillPlayerChangeMon:
	text "<ENEMY>"
	line "is about to use"
	cont "@"
	text_ram wEnemyMonNickname
	text "."

	para "Will <PLAYER>"
	line "change #mon?"
	done

BattleText_EnemySentOut:
	text "<ENEMY>"
	line "sent out"
	cont "@"
	text_ram wEnemyMonNickname
	text "!"
	done

BattleText_CaughtMonCantBattle:
	text "It can't battle"
	line "until this battle"
	cont "is over!"
	prompt

BattleText_TheresNoWillToBattle:
	text "There's no will to"
	line "battle!"
	prompt

BattleText_AnEGGCantBattle:
	text "An Egg can't"
	line "battle!"
	prompt

BattleText_CantEscape2:
	text "Can't escape!"
	prompt

BattleText_TheresNoEscapeFromTrainerBattle:
	text "No! There's no"
	line "running from a"
	cont "trainer battle!"
	prompt

BattleText_GotAwaySafely:
	text "Got away safely!"
	prompt

BattleText_UserFledUsingAStringBuffer1:
	text "<USER>"
	line "fled using a"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

BattleText_CantEscape:
	text "Can't escape!"
	prompt

BattleText_UserHurtBySpikes:
	text "<USER>'s"
	line "hurt by Spikes!"
	prompt

RecoveredUsingText:
	text "<TARGET>"
	line "recovered with its"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

BattleText_UsersStringBuffer1Activated:
	text "<USER>'s"
	line "@"
	text_ram wStringBuffer1
	text_start
	cont "activated!"
	prompt

BattleText_ItemsCantBeUsedHere:
	text "Items can't be"
	line "used here."
	prompt

BattleText_MonIsAlreadyOut:
	text_ram wStringBuffer1
	text_start
	line "is already out."
	prompt

BattleText_MonCantBeRecalled:
	text_ram wBattleMonNickname
	text_start
	line "can't be recalled!"
	prompt

BattleText_TheresNoPPLeftForThisMove:
	text "There's no PP left"
	line "for this move!"
	prompt

BattleText_TheMoveIsDisabled:
	text "The move is"
	line "Disabled!"
	prompt

BattleText_MonHasNoMovesLeft:
	text_ram wBattleMonNickname
	text_start
	line "has no moves left!"
	done

BattleText_TargetsEncoreEnded:
	text "<TARGET>'s"
	line "Encore ended!"
	prompt

BattleText_StringBuffer1GrewToLevel:
	text_ram wStringBuffer1
	text " grew to"
	line "level @"
	text_decimal wCurPartyLevel, 1, 3
	text "!@"
	sound_dex_fanfare_50_79
	text_end

FastAsleepText:
	text "<USER>"
	line "is fast asleep!"
	prompt

WokeUpText:
	text "<USER>"
	line "woke up!"
	prompt

FlinchedText:
	text "<USER>"
	line "flinched!"
	prompt

MustRechargeText:
	text "<USER>"
	line "must recharge!"
	prompt

DisabledNoMoreText:
	text "<USER>'s"
	line "disabled no more!"
	prompt

IsConfusedText:
	text "<USER>"
	line "is confused!"
	prompt

HurtItselfText:
	text "It hurt itself in"
	line "its confusion!"
	prompt

ConfusedNoMoreText:
	text "<USER>'s"
	line "confused no more!"
	prompt

BecameConfusedText:
	text "<TARGET>"
	line "became confused!"
	prompt

BattleText_ItemHealedConfusion:
	text "A @"
	text_ram wStringBuffer1
	text " rid"
	line "<TARGET>"
	cont "of its confusion."
	prompt

AlreadyConfusedText:
	text "<TARGET>'s"
	line "already confused!"
	prompt

BattleText_UsersHurtByStringBuffer1:
	text "<USER>'s"
	line "hurt by"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

BattleText_UserWasReleasedFromStringBuffer1:
	text "<USER>"
	line "was released from"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

UsedBindText:
	text "<USER>"
	line "used Bind on"
	cont "<TARGET>!"
	prompt

WhirlpoolTrapText:
	text "<TARGET>"
	line "was trapped!"
	prompt

FireSpinTrapText:
	text "<TARGET>"
	line "was trapped!"
	prompt

WrappedByText:
	text "<TARGET>"
	line "was Wrapped by"
	cont "<USER>!"
	prompt

ClampedByText:
	text "<TARGET>"
	line "was Clamped by"
	cont "<USER>!"
	prompt

StoringEnergyText:
	text "<USER>"
	line "is storing energy!"
	prompt

UnleashedEnergyText:
	text "<USER>"
	line "unleashed energy!"
	prompt

StatusOrbBurnText:
; the item's name is in wStringBuffer1
	text "<TARGET>"
	line "was burned by"
	cont "the @"
	text_ram wStringBuffer1
	text "!"
	prompt

StatusOrbToxicText:
; the item's name is in wStringBuffer1
	text "<TARGET>"
	line "was badly poisoned"
	cont "by the @"
	text_ram wStringBuffer1
	text "!"
	prompt

HurtByHeldItemText:
; the item's name is in wStringBuffer1
	text "<USER>"
	line "was hurt by its"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

RockyHelmetText:
; the item's name is in wStringBuffer1
	text "<USER>"
	line "was hurt by the"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

ShellBellText:
; the item's name is in wStringBuffer1
	text "<USER>"
	line "restored HP with"
	cont "its @"
	text_ram wStringBuffer1
	text "!"
	prompt

PowerHerbText:
	text "<USER> is fully"
	line "charged by its"
	cont "Power Herb!"
	prompt

AirBalloonFloatingText:
	text "<USER>"
	line "is floating with"
	cont "its Air Balloon!"
	prompt

AirBalloonPoppedText:
	text "<TARGET>'s"
	line "Air Balloon"
	cont "popped!"
	prompt

WhiteHerbText:
	text "<TARGET>"
	line "restored its stats"
	cont "with White Herb!"
	prompt

MentalHerbText:
	text "<TARGET>"
	line "cured itself with"
	cont "its Mental Herb!"
	prompt

LifeOrbRecoilText:
	text "<USER>"
	line "lost some of"
	cont "its HP!"
	prompt

PoisonHealText:
	text "<USER>"
	line "restored HP!"
	prompt

HungOnText:
	text "<TARGET>"
	line "hung on with"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

EnduredText:
	text "<TARGET>"
	line "Endured the hit!"
	prompt

InLoveWithText:
	text "<USER>"
	line "is in love with"
	cont "<TARGET>!"
	prompt

InfatuationText:
	text "<USER>'s"
	line "infatuation kept"
	cont "it from attacking!"
	prompt

DisabledMoveText:
	text "<USER>'s"
	line "@"
	text_ram wStringBuffer1
	text " is"
	cont "Disabled!"
	prompt

LoafingAroundText:
	text_ram wBattleMonNickname
	text " is"
	line "loafing around."
	prompt

BeganToNapText:
	text_ram wBattleMonNickname
	text " began"
	line "to nap!"
	prompt

WontObeyText:
	text_ram wBattleMonNickname
	text " won't"
	line "obey!"
	prompt

TurnedAwayText:
	text_ram wBattleMonNickname
	text " turned"
	line "away!"
	prompt

IgnoredOrdersText:
	text_ram wBattleMonNickname
	text " ignored"
	line "orders!"
	prompt

IgnoredSleepingText:
	text_ram wBattleMonNickname
	text " ignored"
	line "orders…sleeping!"
	prompt

NoPPLeftText:
	text "But no PP is left"
	line "for the move!"
	prompt

HasNoPPLeftText:
	text "<USER>"
	line "has no PP left for"
	cont "@"
	text_ram wStringBuffer2
	text "!"
	prompt

WentToSleepText:
	text "<USER>"
	line "went to sleep!"
	done

RestedText:
	text "<USER>"
	line "fell asleep and"
	cont "became healthy!"
	done

RegainedHealthText:
	text "<USER>"
	line "regained health!"
	prompt

AttackMissedText:
	text "<USER>'s"
	line "attack missed!"
	prompt

AttackMissed2Text:
	text "<USER>'s"
	line "attack missed!"
	prompt

CrashedText:
	text "<USER>"
	line "kept going and"
	cont "crashed!"
	prompt

UnaffectedText:
	text "<TARGET>'s"
	line "unaffected!"
	prompt

DoesntAffectText:
	text "It doesn't affect"
	line "<TARGET>!"
	prompt

CriticalHitText:
	text "A critical hit!"
	prompt

OneHitKOText:
	text "It's a one-hit KO!"
	prompt

SuperEffectiveText:
	text "It's super-"
	line "effective!"
	prompt

NotVeryEffectiveText:
	text "It's not very"
	line "effective…"
	prompt

TookDownWithItText:
	text "<TARGET>"
	line "took down with it,"
	cont "<USER>!"
	prompt

RageBuildingText:
	text "<USER>'s"
	line "Rage is building!"
	prompt

GotAnEncoreText:
	text "<TARGET>"
	line "got an Encore!"
	prompt

SharedPainText:
	text "The battlers"
	line "shared pain!"
	prompt

TookAimText:
	text "<USER>"
	line "took aim!"
	prompt

SketchedText:
	text "<USER>"
	line "Sketched"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

DestinyBondEffectText:
	text "<USER>'s"
	line "trying to take its"
	cont "opponent with it!"
	prompt

SpiteEffectText:
	text "<TARGET>'s"
	line "@"
	text_ram wStringBuffer1
	text " was"
	cont "reduced by @"
	text_decimal wTextDecimalByte, 1, 1
	text "!"
	prompt

BellChimedText:
	text "A bell chimed!"
	line ""
	prompt

FellAsleepText:
	text "<TARGET>"
	line "fell asleep!"
	prompt

AlreadyAsleepText:
	text "<TARGET>'s"
	line "already asleep!"
	prompt

WasPoisonedText:
	text "<TARGET>"
	line "was poisoned!"
	prompt

BadlyPoisonedText:
	text "<TARGET>'s"
	line "badly poisoned!"
	prompt

AlreadyPoisonedText:
	text "<TARGET>'s"
	line "already poisoned!"
	prompt

SuckedHealthText:
	text "Sucked health from"
	line "<TARGET>!"
	prompt

DreamEatenText:
	text "<TARGET>'s"
	line "dream was eaten!"
	prompt

WasBurnedText:
	text "<TARGET>"
	line "was burned!"
	prompt

DefrostedOpponentText:
	text "<TARGET>"
	line "was defrosted!"
	prompt

GotAFrostbiteText:
	text "<TARGET>"
	line "got frostbite!"
	prompt

HurtByFrostbiteText:
	text "<USER>'s"
	line "hurt by frostbite!"
	prompt

WontRiseAnymoreText:
	text "<USER>'s"
	line "@"
	text_ram wStringBuffer2
	text " won't"
	cont "rise anymore!"
	prompt

WontDropAnymoreText:
	text "<TARGET>'s"
	line "@"
	text_ram wStringBuffer2
	text " won't"
	cont "drop anymore!"
	prompt

FledFromBattleText::
	text "<USER>"
	line "fled from battle!"
	prompt

FledInFearText:
	text "<TARGET>"
	line "fled in fear!"
	prompt

BlownAwayText:
	text "<TARGET>"
	line "was blown away!"
	prompt

PlayerHitTimesText:
	text "Hit @"
	text_decimal wPlayerDamageTaken, 1, 1
	text " times!"
	prompt

EnemyHitTimesText:
	text "Hit @"
	text_decimal wEnemyDamageTaken, 1, 1
	text " times!"
	prompt

MistText:
	text "<USER>'s"
	line "shrouded in Mist!"
	prompt

ProtectedByMistText:
	text "<TARGET>'s"
	line "protected by Mist."
	prompt

GettingPumpedText:
	text_pause
	text "<USER>'s"
	line "getting pumped!"
	prompt

RecoilText:
	text "<USER>'s"
	line "hit with recoil!"
	prompt

MadeSubstituteText:
	text "<USER>"
	line "made a Substitute!"
	prompt

HasSubstituteText:
	text "<USER>"
	line "has a Substitute!"
	prompt

TooWeakSubText:
	text "Too weak to make"
	line "a Substitute!"
	prompt

SubTookDamageText:
	text "The Substitute"
	line "took damage for"
	cont "<TARGET>!"
	prompt

SubFadedText:
	text "<TARGET>'s"
	line "Substitute faded!"
	prompt

MimicLearnedMoveText:
	text "<USER>"
	line "learned"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

WasSeededText:
	text "<TARGET>"
	line "was seeded!"
	prompt

EvadedText:
	text "<TARGET>"
	line "evaded the attack!"
	prompt

WasDisabledText:
	text "<TARGET>'s"
	line "@"
	text_ram wStringBuffer1
	text " was"
	cont "Disabled!"
	prompt

CoinsScatteredText:
	text "Coins scattered"
	line "everywhere!"
	prompt

TransformedTypeText:
	text "<USER>"
	line "transformed into"
	cont "the @"
	text_ram wStringBuffer1
	text "-type!"
	prompt

EliminatedStatsText:
	text "All stat changes"
	line "were eliminated!"
	prompt

TransformedText:
	text "<USER>"
	line "transformed into"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

LightScreenEffectText:
	text "<USER>'s"
	line "Spcl.Def rose!"
	prompt

ReflectEffectText:
	text "<USER>'s"
	line "Defense rose!"
	prompt

NothingHappenedText:
	text "But nothing"
	line "happened."
	prompt

ButItFailedText:
	text "But it failed!"
	prompt

ItFailedText:
	text "It failed!"
	prompt

DidntAffect1Text:
	text "It didn't affect"
	line "<TARGET>!"
	prompt

DidntAffect2Text:
	text "It didn't affect"
	line "<TARGET>!"
	prompt

HPIsFullText:
	text "<USER>'s"
	line "HP is full!"
	prompt

DraggedOutText:
	text "<USER>"
	line "was dragged out!"
	prompt

ParalyzedText:
	text "<TARGET>'s"
	line "paralyzed! Maybe"
	cont "it can't attack!"
	prompt

FullyParalyzedText:
	text "<USER>'s"
	line "fully paralyzed!"
	prompt

AlreadyParalyzedText:
	text "<TARGET>'s"
	line "already paralyzed!"
	prompt

AlreadyBurnedText:
	text "<TARGET>'s"
	line "already burned!"
	prompt
	
AlreadyFrozenText:
	text "<TARGET>'s"
	line "already frozen!"
	prompt

ProtectedByText:
	text "<TARGET>'s"
	line "protected by"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

MirrorMoveFailedText:
	text "The Mirror Move"
	next "failed!"
	prompt

HelpingHandText:
	text "<USER>"
	line "is ready to help"
	cont "its ally!"
	prompt

CenterOfAttentionText:
	text "<USER>"
	line "became the center"
	cont "of attention!"
	prompt

WideGuardText:
	text "<USER>"
	line "guards its side"
	cont "from wide moves!"
	prompt

WideGuardProtectedText:
	text "<TARGET>"
	line "is protected by"
	cont "Wide Guard!"
	done

QuickGuardText:
	text "<USER>"
	line "guards its side"
	cont "from quick moves!"
	prompt

QuickGuardProtectedText:
	text "<TARGET>"
	line "is protected by"
	cont "Quick Guard!"
	done

TailwindText:
	text "A tailwind blows"
	line "behind your team!"
	prompt

TailwindEnemyText:
	text "A tailwind blows"
	line "behind the foes!"
	prompt

TailwindEndedText:
	text "Your team's"
	line "tailwind died down."
	prompt

TailwindEnemyEndedText:
	text "The foes' tailwind"
	line "died down."
	prompt

TrickRoomText:
	text "<USER>"
	line "twisted the"
	cont "dimensions!"
	prompt

AuroraVeilText:
	text "Aurora Veil made"
	line "your team tougher!"
	prompt

AuroraVeilEnemyText:
	text "Aurora Veil made"
	line "the foes tougher!"
	prompt

AuroraVeilEndText:
	text_ram wStringBuffer1
	text " #mon's"
	line "Aurora Veil ended!"
	prompt

ElectricTerrainText:
	text "Electricity runs"
	line "across the field!"
	prompt

GrassyTerrainText:
	text "Grass grew to"
	line "cover the field!"
	prompt

MistyTerrainText:
	text "Mist swirled"
	line "around the field!"
	prompt

PsychicTerrainText:
	text "The field got"
	line "weird!"
	prompt

ElectricTerrainEndText:
	text "The electricity"
	line "left the field."
	prompt

GrassyTerrainEndText:
	text "The grass"
	line "disappeared."
	prompt

MistyTerrainEndText:
	text "The mist"
	line "disappeared."
	prompt

PsychicTerrainEndText:
	text "The weirdness"
	line "left the field."
	prompt

GrassyTerrainHealText:
	text "The grass heals"
	line "<TARGET>!"
	prompt

TerrainProtectsText:
	text "The terrain"
	line "protects"
	cont "<TARGET>!"
	prompt

TrickRoomEndText:
	text "The twisted"
	line "dimensions went"
	cont "back to normal!"
	prompt

HealPulseText:
	text "<TARGET>'s"
	line "HP was restored!"
	prompt

PlantedRootsText:
	text "<USER>"
	line "planted its roots!"
	prompt

AquaRingText:
	text "<USER>"
	line "surrounded itself"
	cont "with a veil of"
	cont "water!"
	prompt

IngrainHealText:
	text "<TARGET>"
	line "absorbed nutrients"
	cont "with its roots!"
	prompt

AquaRingHealText:
	text "<TARGET>"
	line "regained HP with"
	cont "Aqua Ring!"
	prompt

AnchoredRootsText:
	text "<TARGET>"
	line "anchored itself"
	cont "with its roots!"
	prompt

ShatteredBarrierText:
	text "It shattered the"
	line "barrier!"
	prompt

GrewDrowsyText:
	text "<TARGET>"
	line "grew drowsy!"
	prompt

FellForTauntText:
	text "<TARGET>"
	line "fell for the"
	cont "taunt!"
	prompt

ShookOffTauntText:
	text "<TARGET>"
	line "shook off the"
	cont "taunt!"
	prompt

AssaultVestBlocksText:
	text "<USER> can't use"
	line "status moves with"
	cont "its Assault Vest!"
	prompt

ChoiceLockedText:
	text "<USER> is"
	line "locked into"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

CantUseAfterTauntText:
	text "<USER>"
	line "can't use"
	cont "@"
	text_ram wStringBuffer1
	text " after"
	cont "the taunt!"
	prompt

KnockedOffText:
	text "<TARGET>'s"
	line "@"
	text_ram wStringBuffer1
	text " was"
	cont "knocked off!"
	prompt

StoleText:
	text "<USER>"
	line "stole @"
	text_ram wStringBuffer1
	text_start
	cont "from its foe!"
	prompt

CantEscapeNowText:
	text "<TARGET>"
	line "can't escape now!"
	prompt

StartedNightmareText:
	text "<TARGET>"
	line "started to have a"
	cont "Nightmare!"
	prompt

WasDefrostedText:
	text "<USER>"
	line "was defrosted!"
	prompt

PutACurseText:
	text "<USER>"
	line "cut its own HP and"

	para "put a Curse on"
	line "<TARGET>!"
	prompt

ProtectedItselfText:
	text "<USER>"
	line "Protected itself!"
	prompt

ProtectingItselfText:
	text "<TARGET>'s"
	line "Protected itself!"
	done

SpikesText:
	text "Spikes scattered"
	line "all around"
	cont "<TARGET>!"
	prompt

IdentifiedText:
	text "<USER>"
	line "identified"
	cont "<TARGET>!"
	prompt

StartPerishText:
	text "Each #mon will"
	line "faint in 3 turns!"
	prompt

SandstormBrewedText:
	text "A Sandstorm"
	line "brewed!"
	prompt

BracedItselfText:
	text "<USER>"
	line "braced itself!"
	prompt

FellInLoveText:
	text "<TARGET>"
	line "fell in love!"
	prompt

CoveredByVeilText:
	text "<USER>'s"
	line "covered by a veil!"
	prompt

SafeguardProtectText:
	text "<TARGET>"
	line "is protected by"
	cont "Safeguard!"
	prompt

MagnitudeText:
	text "Magnitude @"
	text_decimal wTextDecimalByte, 1, 1
	text "!"
	prompt

ReleasedByText:
	text "<USER>"
	line "was released by"
	cont "<TARGET>!"
	prompt

ShedLeechSeedText:
	text "<USER>"
	line "shed Leech Seed!"
	prompt

BlewSpikesText:
	text "<USER>"
	line "blew away Spikes!"
	prompt

DownpourText:
	text "A downpour"
	line "started!"
	prompt

SunGotBrightText:
	text "The sunlight got"
	line "bright!"
	prompt

BellyDrumText:
	text "<USER>"
	line "cut its HP and"
	cont "maximized Attack!"
	prompt

CopiedStatsText:
	text "<USER>"
	line "copied the stat"

	para "changes of"
	line "<TARGET>!"
	prompt

ForesawAttackText:
	text "<USER>"
	line "foresaw an attack!"
	prompt

BeatUpAttackText:
	text_ram wStringBuffer1
	text "'s"
	line "attack!"
	done

PresentFailedText:
	text "<TARGET>"
	line "refused the gift!"
	prompt

IgnoredOrders2Text:
	text "<USER>"
	line "ignored orders!"
	prompt

LevitateText:
	text "It doesn't affect"
	line "<TARGET>!"
	prompt

WaterproofText:
	text "It doesn't affect"
	line "<TARGET>!"
	prompt

DrizzleText:
	text "It begins"
	line "to rain!"
	prompt

DroughtText:
	text "The sunlight"
	line "grows strong!"
	prompt

SandStreamText:
	text "A sandstorm "
	line "begins!"
	prompt

SnowWarningText:
	text "It started"
	line "to snow!"
	prompt

ItStartedToSnowText:
	text "It started"
	line "to snow!"
	prompt

IntimidateCutsAttackText:
	text "<TARGET>'s"
	line "Attack fell!"
	prompt

MystifyCutsSpecialAttackText:
	text "<TARGET>'s"
	line "Spcl.Atk fell!"
	prompt

SnareCutsSpeedText:
	text "<TARGET>'s"
	line "Speed fell!"
	prompt

HasteBoostsSpeedText:
	text "<USER>'s"
	line "Speed rose!"
	prompt

AimBoostsAccuracyText:
	text "<USER>'s"
	line "Accuracy rose!"
	prompt


HealAbilityText:
	text "<TARGET>"
	line "restored HP!"
	prompt

RainDishHealsText:
	text "The rain heals"
	line "<TARGET>!"
	prompt

SunbaskHealsText:
	text "The sun heals"
	line "<TARGET>!"
	prompt

IceBodyHealsText:
	text "The snow heals"
	line "<TARGET>!"
	prompt

SandBodyHealsText:
	text "The sand heals"
	line "<TARGET>!"
	prompt

AbilityBoostsDamageText:
	text "<USER>'s"
	line "Ability Triggered!"
	prompt

ElementalFangBoostsDamageText:
	text "Elemental Fang"
	line "boosts damage!"
	prompt

ElementalFistBoostsDamageText:
	text "Elemental Fist"
	line "boosts damage!"
	prompt

ElementalBladeBoostsDamageText:
	text "Elemental Blade"
	line "boosts damage!"
	prompt

StabBoostsDamageText:
	text "<USER>'s"
	line "STAB boosted!"
	prompt

DauntCutsDefText:
	text "<TARGET>'s"
	line "Defense fell!"
	prompt

StaticParalyzedText:
	text "<TARGET>"
	line "was paralyzed!"
	prompt

FlameBodyBurnedText:
	text "<TARGET>"
	line "was burned!"
	prompt

PoisonPointPoisonedText:
	text "<TARGET>"
	line "was poisoned!"
	prompt

FrigidFrostbiteText:
	text "<TARGET>"
	line "got frostbite!"
	prompt

RoughSkinText:
	text "<USER>"
	line "was hurt!"
	prompt

EffectSporePoisonedText:
	text "<TARGET>"
	line "was poisoned!"
	prompt

EffectSporeParalyzedText:
	text "<TARGET>"
	line "was paralyzed!"
	prompt

EffectSporeSleepText:
	text "<TARGET>"
	line "fell asleep!"
	prompt

ProtectedByAbilityText:
	text "It doesn't affect"
	line "<TARGET>!"
	prompt

AbilityCuredStatusText:
	text "<USER>'s status"
	line "was cured!"
	prompt

AbilityBlocksStatLossText:
	text "<TARGET>'s"
	line "stats won't drop!"
	prompt

AbsorbAbilityRaisedText:
	text "<TARGET>'s"
	line "Spcl.Atk rose!"
	prompt

AbsorbAbilityRaisedAtkText:
	text "<TARGET>'s"
	line "Attack rose!"
	prompt

AbsorbAbilityHealedText:
	text "<TARGET>"
	line "restored HP!"
	prompt

AbsorbAbilityText:
	text "It doesn't affect"
	line "<TARGET>!"
	prompt

AirLockClearedText:
	text "The weather"
	line "disappeared!"
	prompt

AirLockKeptAwayText:
	text "But the weather"
	line "was kept away!"
	prompt


SynchronizeParalyzedText:
	text "<TARGET> is"
	line "paralyzed!"
	prompt

MoldBreakerText:
	text "<USER> breaks"
	line "the mold!"
	prompt

SpeedBoostText:
	text "<USER>'s"
	line "Speed rose!"
	prompt

ToxicSpikesText:
	text "Poison spikes"
	line "scattered around"
	cont "<TARGET>!"
	prompt

StealthRockText:
	text "Pointed stones"
	line "float around"
	cont "<TARGET>!"
	prompt

StickyWebText:
	text "A sticky web"
	line "spread around"
	cont "<TARGET>!"
	prompt

HurtByStealthRockText:
	text "<USER>'s"
	line "hurt by stones!"
	prompt

AbsorbedToxicSpikesText:
	text "<USER>"
	line "absorbed the"
	cont "Toxic Spikes!"
	prompt

CaughtInStickyWebText:
	text "<USER>"
	line "was caught in"
	cont "a Sticky Web!"
	prompt

BlewHazardsText:
	text "<USER>"
	line "blew away the"
	cont "hazards!"
	prompt

DefogScreensText:
	text "<TARGET>'s"
	line "side lost its"
	cont "barriers!"
	prompt

DefogHazardsText:
	text "The hazards were"
	line "blown away!"
	prompt

LuckyChantText:
	text "<USER>'s team"
	line "is safe from"
	cont "critical hits!"
	prompt

LuckyChantEndedText:
	text "Your team's Lucky"
	line "Chant wore off."
	prompt

LuckyChantEnemyEndedText:
	text "The foes' Lucky"
	line "Chant wore off."
	prompt

FeintText:
	text "<TARGET>"
	line "fell for the feint!"
	prompt

JungleHealingCureText:
	text "<USER>'s"
	line "status was cured!"
	prompt
