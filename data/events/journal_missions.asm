; Journal missions (engine/menus/journal.asm)
;
; mission REGION, title (up to MISSION_TITLE_LENGTH), description, done summary
; mstart MC_*, argument: when the mission appears in the journal
; msteps N, then N times:
; mstep MC_*, argument, step text (up to 16), next text (2 lines of 18)
;
; Texts are dialogue strings: <LF> moves down one row. The description has up
; to 3 lines; the done summary up to 2.

MACRO mission
	db \1
	dw \2, \3, \4
ENDM

MACRO mstart
	db \1
	dw \2
ENDM

MACRO msteps
	db \1
	assert \1 <= MAX_MISSION_STEPS, "too many mission steps"
ENDM

MACRO mstep
	db \1
	dw \2, \3, \4
ENDM

MACRO mtitle
	db \1, "@"
	assert STRLEN(\1) <= MISSION_TITLE_LENGTH, "mission title too long: \1"
ENDM

MACRO mtext
	compress_descriptions
	dialog_db \#, "@"
	end_compress_descriptions
ENDM

JournalMissions:
; entries correspond to MISSION_* constants
	table_width 2
	dw JournalMission_JohtoChallenge
	dw JournalMission_KantoChallenge
	dw JournalMission_HoennChallenge
	dw JournalMission_WorldCup
	dw JournalMission_MysteryEgg
	dw JournalMission_TogepiEgg
	dw JournalMission_RocketsSignal
	dw JournalMission_JanesTrail
	dw JournalMission_RedGyarados
	dw JournalMission_BellTower
	dw JournalMission_WhirlIslands
	dw JournalMission_LegendaryBirds
	dw JournalMission_Mewtwo
	dw JournalMission_RegiTrio
	dw JournalMission_WeatherDuo
	dw JournalMission_MeteorPeak
	dw JournalMission_DesertShrine
	dw JournalMission_Parcels
	dw JournalMission_FastShip
	dw JournalMission_JohtoAides
	dw JournalMission_KantoAides
	dw JournalMission_HoennAides
	dw JournalMission_JohtoHalls
	dw JournalMission_KantoHalls
	dw JournalMission_HoennHalls
	dw JournalMission_BattleTower
	dw JournalMission_LeagueRematches
	dw JournalMission_TitleDefense
	dw JournalMission_KantoRockets
	dw JournalMission_JohtoBeasts
if DEF(_DEBUG)
	dw JournalMission_DebugCounters
endc
	assert_table_length NUM_MISSIONS

JournalOrder:
; the order missions show in the journal's lists
	db MISSION_JOHTO_CHALLENGE
	db MISSION_KANTO_CHALLENGE
	db MISSION_HOENN_CHALLENGE
	db MISSION_WORLD_CUP
	db MISSION_MYSTERY_EGG
	db MISSION_TOGEPI_EGG
	db MISSION_ROCKETS_SIGNAL
	db MISSION_KANTO_ROCKETS
	db MISSION_JANES_TRAIL
	db MISSION_JOHTO_BEASTS
	db MISSION_RED_GYARADOS
	db MISSION_BELL_TOWER
	db MISSION_WHIRL_ISLANDS
	db MISSION_LEGENDARY_BIRDS
	db MISSION_MEWTWO
	db MISSION_REGI_TRIO
	db MISSION_WEATHER_DUO
	db MISSION_METEOR_PEAK
	db MISSION_DESERT_SHRINE
	db MISSION_PARCELS
	db MISSION_FAST_SHIP
	db MISSION_JOHTO_AIDES
	db MISSION_KANTO_AIDES
	db MISSION_HOENN_AIDES
	db MISSION_JOHTO_HALLS
	db MISSION_KANTO_HALLS
	db MISSION_HOENN_HALLS
	db MISSION_BATTLE_TOWER
	db MISSION_LEAGUE_REMATCHES
	db MISSION_TITLE_DEFENSE
if DEF(_DEBUG)
	db MISSION_DEBUG_COUNTERS
endc
	db -1
	assert @ - JournalOrder == NUM_MISSIONS + 1, "JournalOrder must list every mission once"

JournalOffers:
; missions that start with an offer (the giver asks first): MISSION_*; a check
; for taken without the offer (old saves; another way in); a check for offered
; by the game's own flags; the preview's hint while it's only offered.
; The giver's script: setval MISSION_*, special JournalCheckOffer (TRUE: taken),
; then special JournalTakeOffer or JournalDeclineOffer.
	db MISSION_TOGEPI_EGG
	db MC_CALL
	dw Journal_GotTogepiEgg
	db MC_EVENT
	dw EVENT_REFUSED_TO_TAKE_EGG_FROM_ELMS_AIDE
	dw .togepi
	db MISSION_PARCELS
	db MC_CALL
	dw Journal_HasOrDeliveredParcels
	db MC_CALL
	dw Journal_Never
	dw .parcels
	db MISSION_JOHTO_AIDES
	db MC_CALL
	dw Journal_JohtoAidesTaken
	db MC_CALL
	dw Journal_Never
	dw .johto_aides
	db MISSION_KANTO_AIDES
	db MC_CALL
	dw Journal_KantoAidesTaken
	db MC_CALL
	dw Journal_Never
	dw .kanto_aides
	db MISSION_HOENN_AIDES
	db MC_CALL
	dw Journal_HoennAidesTaken
	db MC_CALL
	dw Journal_Never
	dw .hoenn_aides
	db -1

.togepi      mtext "Talk to the aide<LF>again to take it."
.parcels     mtext "Talk to your<LF>professor again."
.johto_aides mtext "Talk to the aide<LF>at Route 31 gate."
.kanto_aides mtext "Talk to the aide<LF>at Route 2 gate."
.hoenn_aides mtext "Talk to the aide<LF>in Petalburg."

JournalAllStepsMissions:
; missions whose steps can be done in any order: their page names them all
	db MISSION_JOHTO_BEASTS
	db MISSION_LEGENDARY_BIRDS
	db MISSION_REGI_TRIO
if DEF(_DEBUG)
	db MISSION_DEBUG_COUNTERS
endc
	db -1

MACRO jreward
; mission, JREWARD_* (| JREWARD_AUTO), argument, count, name, the preview's line
	db \1, \2
	dw \3
	db \4
	dw \5, \6
	assert (\2) != (JREWARD_SCRIPT | JREWARD_AUTO), "a script reward is collected from its giver"
	assert (\1) < JOURNAL_STATUS_MISSIONS, "a reward's mission needs a wJournalStatus entry"
ENDM

JournalRewards:
; missions with a reward: it's paid once every step is done, by itself
; (JREWARD_AUTO: when the player is next free) or by the giver, whose script
; runs JournalRewardScript (setval MISSION_*, farscall JournalRewardScript).
; Until then the mission stays in progress, with the name and the line in its
; preview.
	jreward MISSION_TOGEPI_EGG, JREWARD_ITEM, RARE_CANDY, 3, .candies, .see_aide
	jreward MISSION_PARCELS, JREWARD_ITEM, ABILITY_PATCH, 1, .patch, .see_professor
	jreward MISSION_JOHTO_HALLS, JREWARD_BP | JREWARD_AUTO, 5, 0, .bp5, .auto
	jreward MISSION_KANTO_HALLS, JREWARD_BP | JREWARD_AUTO, 5, 0, .bp5, .auto
	jreward MISSION_HOENN_HALLS, JREWARD_BP | JREWARD_AUTO, 5, 0, .bp5, .auto
if DEF(_DEBUG)
	jreward MISSION_DEBUG_COUNTERS, JREWARD_SCRIPT, JournalDebugRewardScript, 0, .debug, .debug_where
endc
	db -1

.candies       db "3 Rare Candies@"
.patch         db "An Ability Patch@"
.bp5           db "5 BP@"
.see_aide      db "See the aide.@"
.see_professor db "See your professor@"
.auto          db "Paid on its own.@"
if DEF(_DEBUG)
.debug         db "A script@"
.debug_where   db "Debug: see a test.@"
endc

MACRO jcounter
; JCOUNT_*, mission, argument (a species index, a type; or a map group and
; number)
	db \1, \2
	if _NARG == 4
		db \3, \4
	else
		dw \3
	endc
ENDM

JournalCounters:
; counter steps' counters (MC_COUNTER), by number: up to NUM_JOURNAL_COUNTERS
if DEF(_DEBUG)
	jcounter JCOUNT_WILD_KO, MISSION_DEBUG_COUNTERS, 0
	jcounter JCOUNT_CATCH, MISSION_DEBUG_COUNTERS, RATTATA
	jcounter JCOUNT_CATCH_TYPE, MISSION_DEBUG_COUNTERS, NORMAL
	jcounter JCOUNT_TRAINER_WINS, MISSION_DEBUG_COUNTERS, GROUP_ROUTE_29, 0
	jcounter JCOUNT_SCRIPT, MISSION_DEBUG_COUNTERS, 0
endc
	db -1
	assert @ - JournalCounters <= NUM_JOURNAL_COUNTERS * 4 + 1, "too many journal counters"

; Main goals ------------------------------------------------------------------

JournalMission_JohtoChallenge:
	mission MREGION_JOHTO, .title, .desc, .summary
	mstart MC_JOHTO_BADGES, 1
	msteps 3
	mstep MC_JOHTO_BADGES, 8, .s1, .n1
	mstep MC_EVENT, EVENT_BEAT_RIVAL_SILVER_PASS, .s2, .n2
	mstep MC_EVENT, EVENT_BEAT_JOHTO_LEAGUE, .s3, .n3
.title   mtitle "Johto Challenge"
.desc    mtext "Collect Johto's 8<LF>Badges, then take<LF>on its League."
.summary mtext "You became the<LF>Johto Champion!"
.s1 mtext "8 Johto Badges"
.n1 mtext "Collect all 8<LF>Johto Badges."
.s2 mtext "The Silver Pass"
.n2 mtext "Go north past the<LF>Lake of Rage."
.s3 mtext "The Johto League"
.n3 mtext "Win the League in<LF>Silver Town."

JournalMission_KantoChallenge:
	mission MREGION_KANTO, .title, .desc, .summary
	mstart MC_KANTO_BADGES, 1
	msteps 3
	mstep MC_KANTO_BADGES, 8, .s1, .n1
	mstep MC_ENGINE, ENGINE_FLYPOINT_INDIGO_PLATEAU, .s2, .n2
	mstep MC_EVENT, EVENT_BEAT_INDIGO_LEAGUE, .s3, .n3
.title   mtitle "Kanto Challenge"
.desc    mtext "Collect Kanto's 8<LF>Badges, then take<LF>on its League."
.summary mtext "You became the<LF>Kanto Champion!"
.s1 mtext "8 Kanto Badges"
.n1 mtext "Collect all 8<LF>Kanto Badges."
.s2 mtext "Victory Road"
.n2 mtext "Climb Victory Road<LF>to Indigo Plateau."
.s3 mtext "The Kanto League"
.n3 mtext "Win the League at<LF>Indigo Plateau."

JournalMission_HoennChallenge:
	mission MREGION_HOENN, .title, .desc, .summary
	mstart MC_HOENN_BADGES, 1
	msteps 3
	mstep MC_HOENN_BADGES, 8, .s1, .n1
	mstep MC_EVENT, EVENT_FOUND_VICTORY_ROAD_WALLY, .s2, .n2
	mstep MC_EVENT, EVENT_BEAT_HOENN_LEAGUE, .s3, .n3
.title   mtitle "Hoenn Challenge"
.desc    mtext "Collect Hoenn's 8<LF>Badges, then take<LF>on its League."
.summary mtext "You became the<LF>Hoenn Champion!"
.s1 mtext "8 Hoenn Badges"
.n1 mtext "Collect all 8<LF>Hoenn Badges."
.s2 mtext "Wally's test"
.n2 mtext "Wally waits in<LF>Ever Grande City."
.s3 mtext "The Hoenn League"
.n3 mtext "Win the League in<LF>Ever Grande City."

JournalMission_WorldCup:
	mission MREGION_WORLD, .title, .desc, .summary
	mstart MC_CALL, Journal_WorldCupOpen
	msteps 7
	mstep MC_EVENT, EVENT_WORLD_CUP_REGISTERED, .s1, .n1
	mstep MC_EVENT, EVENT_WORLD_CUP_QUALIFIED, .s2, .n2
	mstep MC_EVENT, EVENT_WORLD_CUP_BEAT_ROUND_ONE, .s3, .n3
	mstep MC_EVENT, EVENT_WORLD_CUP_BEAT_ROUND_TWO, .s4, .n3
	mstep MC_EVENT, EVENT_WORLD_CUP_BEAT_ROUND_THREE, .s5, .n3
	mstep MC_EVENT, EVENT_WORLD_CUP_BEAT_ROUND_FOUR, .s6, .n3
	mstep MC_EVENT, EVENT_WORLD_CUP_CHAMPION, .s7, .n7
.title   mtitle "The World Cup"
.desc    mtext "The best trainers<LF>of three regions<LF>meet in one cup."
.summary mtext "You are the World<LF>Cup Champion!"
.s1 mtext "Register"
.n1 mtext "Sign up at the<LF>Battle Resort."
.s2 mtext "The qualifiers"
.n2 mtext "Win the three<LF>qualifier rounds."
.s3 mtext "Round one"
.s4 mtext "Round two"
.s5 mtext "Round three"
.s6 mtext "Round four"
.n3 mtext "Win your next<LF>World Cup round."
.s7 mtext "The finals"
.n7 mtext "Win the World Cup<LF>finals!"

; Story -----------------------------------------------------------------------

JournalMission_MysteryEgg:
	mission MREGION_JOHTO, .title, .desc, .summary
	mstart MC_CALL, Journal_GotElmStarter
	msteps 2
	mstep MC_EVENT, EVENT_GOT_MYSTERY_EGG_FROM_MR_POKEMON, .s1, .n1
	mstep MC_EVENT, EVENT_GAVE_MYSTERY_EGG_TO_ELM, .s2, .n2
.title   mtitle "The Mystery Egg"
.desc    mtext "Prof.Elm wants to<LF>know what Mr.<LF>#mon found."
.summary mtext "Elm is studying<LF>the mystery Egg."
.s1 mtext "Mr.#mon"
.n1 mtext "Visit Mr.#mon<LF>past Cherrygrove."
.s2 mtext "Back to Elm"
.n2 mtext "Take the Egg back<LF>to Prof.Elm."

JournalMission_TogepiEgg:
	mission MREGION_WORLD, .title, .desc, .summary
	mstart MC_CALL, Journal_GotTogepiEgg
	msteps 2
	mstep MC_CALL, Journal_GotTogepiEgg, .s1, .n1
	mstep MC_EVENT, EVENT_TOGEPI_HATCHED, .s2, .n2
.title   mtitle "A Togepi Egg"
.desc    mtext "A professor's aide<LF>gave you an Egg to<LF>care for."
.summary mtext "The Egg hatched<LF>into a Togepi!"
.s1 mtext "The aide's Egg"
.n1 mtext "Take the aide's<LF>Egg."
.s2 mtext "Hatch it"
.n2 mtext "Keep it in your<LF>party and walk."

JournalMission_RocketsSignal:
	mission MREGION_JOHTO, .title, .desc, .summary
	mstart MC_EVENT, EVENT_DECIDED_TO_HELP_LANCE
	msteps 4
	mstep MC_EVENT, EVENT_CLEARED_ROCKET_HIDEOUT, .s1, .n1
	mstep MC_EVENT, EVENT_STARTED_RADIO_ROCKETS, .s2, .n2
	mstep MC_EVENT, EVENT_RECEIVED_CARD_KEY, .s3, .n3
	mstep MC_EVENT, EVENT_CLEARED_RADIO_TOWER, .s4, .n4
.title   mtitle "Rocket's Signal"
.desc    mtext "A Rocket signal is<LF>hurting #mon.<LF>Stop it!"
.summary mtext "Team Rocket left<LF>the Radio Tower."
.s1 mtext "Mahogany hideout"
.n1 mtext "Raid the hideout<LF>in Mahogany Town."
.s2 mtext "Rockets return"
.n2 mtext "Earn the Glacier<LF>Badge in Mahogany."
.s3 mtext "The Card Key"
.n3 mtext "Get the Card Key<LF>under Goldenrod."
.s4 mtext "Stop Archer"
.n4 mtext "Free the Radio<LF>Tower from Archer."

JournalMission_JanesTrail:
	mission MREGION_HOENN, .title, .desc, .summary
	mstart MC_EVENT, EVENT_BEAT_GRUNTS_RUSTURF
	msteps 5
	mstep MC_EVENT, EVENT_BEAT_GRUNTS_RUSTURF, .s1, .n1
	mstep MC_EVENT, EVENT_BEAT_MAUVILLE_ROCKETS, .s2, .n2
	mstep MC_EVENT, EVENT_BEAT_GRUNTS_ROUTE_121, .s3, .n3
	mstep MC_EVENT, EVENT_BEAT_PYRE_ROCKETS, .s4, .n4
	mstep MC_EVENT, EVENT_BEAT_SHRINE_JANE, .s5, .n5
.title   mtitle "Jane's Trail"
.desc    mtext "Team Rocket's Jane<LF>is up to something<LF>in Hoenn."
.summary mtext "Jane's plans in<LF>Hoenn are over."
.s1 mtext "Rusturf Tunnel"
.n1 mtext "Chase the Rockets<LF>out of Rusturf."
.s2 mtext "Mauville"
.n2 mtext "Check Mauville's<LF>Game Corner."
.s3 mtext "Route 121"
.n3 mtext "Stop the Rockets<LF>on Route 121."
.s4 mtext "Mt.Pyre"
.n4 mtext "Follow them up<LF>Mt.Pyre."
.s5 mtext "Desert Shrine"
.n5 mtext "Find Jane at the<LF>Desert Shrine."

JournalMission_KantoRockets:
	mission MREGION_KANTO, .title, .desc, .summary
	mstart MC_CALL, Journal_KantoRocketsSeen
	msteps 5
	mstep MC_EVENT, EVENT_BEAT_GRUNTS_MT_MOON, .s1, .n1
	mstep MC_EVENT, EVENT_RETURNED_MACHINE_PART, .s2, .n2
	mstep MC_EVENT, EVENT_SAFFRON_CITY_OPEN, .s3, .n3
	mstep MC_EVENT, EVENT_BEAT_SAFARI_ROCKETS, .s4, .n4
	mstep MC_EVENT, EVENT_FOUND_SILPH_GREEN, .s5, .n5
.title   mtitle "Petra's Plan"
.desc    mtext "Team Rocket is<LF>scheming all over<LF>Kanto."
.summary mtext "Petra's plans in<LF>Kanto are over."
.s1 mtext "Mt.Moon"
.n1 mtext "Stop the Rockets<LF>in Mt.Moon."
.s2 mtext "Machine Part"
.n2 mtext "Find the Power<LF>Plant's lost part."
.s3 mtext "Saffron"
.n3 mtext "Find out what's<LF>wrong in Saffron."
.s4 mtext "Safari Zone"
.n4 mtext "Chase the Rockets<LF>out of the Safari."
.s5 mtext "Silph Co."
.n5 mtext "See Green at<LF>Silph Co."

; Legendaries -----------------------------------------------------------------

JournalMission_JohtoBeasts:
	mission MREGION_JOHTO, .title, .desc, .summary
	mstart MC_EVENT, EVENT_RELEASED_THE_BEASTS
	msteps 3
	mstep MC_CAUGHT, RAIKOU, .s1, .n1
	mstep MC_CAUGHT, ENTEI, .s2, .n2
	mstep MC_CAUGHT, SUICUNE, .s3, .n3
.title   mtitle "Johto's Beasts"
.desc    mtext "Three beasts fled<LF>the Burned Tower<LF>in Ecruteak."
.summary mtext "You caught all<LF>three beasts!"
.s1 mtext "Raikou"
.n1 mtext "It roams Johto's<LF>routes."
.s2 mtext "Entei"
.n2 mtext "Roams Johto. Try<LF>Mt. Mortar Summit."
.s3 mtext "Suicune"
.n3 mtext "It waits in the<LF>Bell Tower."

JournalMission_RedGyarados:
	mission MREGION_JOHTO, .title, .desc, .summary
	mstart MC_ENGINE, ENGINE_FLYPOINT_MAHOGANY
	msteps 2
	mstep MC_ENGINE, ENGINE_FLYPOINT_LAKE_OF_RAGE, .s1, .n1
	mstep MC_EVENT, EVENT_LAKE_OF_RAGE_RED_GYARADOS, .s2, .n2
.title   mtitle "Red Gyarados"
.desc    mtext "People say a red<LF>Gyarados rages in<LF>the lake up north."
.summary mtext "You calmed the<LF>Red Gyarados."
.s1 mtext "Lake of Rage"
.n1 mtext "Head north from<LF>Mahogany Town."
.s2 mtext "Red Gyarados"
.n2 mtext "Face the Red<LF>Gyarados."

JournalMission_BellTower:
	mission MREGION_JOHTO, .title, .desc, .summary
	mstart MC_EVENT, EVENT_GOT_CLEAR_BELL
	msteps 3
	mstep MC_EVENT, EVENT_GOT_CLEAR_BELL, .s1, .n1
	mstep MC_EVENT, EVENT_GOT_RAINBOW_WING, .s2, .n2
	mstep MC_CAUGHT, HO_OH, .s3, .n3
.title   mtitle "The Bell Tower"
.desc    mtext "Ho-Oh is said to<LF>rest atop the Bell<LF>Tower in Ecruteak."
.summary mtext "Ho-Oh joined you<LF>atop the tower."
.s1 mtext "The Clear Bell"
.n1 mtext "Get the Clear<LF>Bell."
.s2 mtext "The Rainbow Wing"
.n2 mtext "Win the League,<LF>own the 3 beasts."
.s3 mtext "Ho-Oh"
.n3 mtext "Climb the tower<LF>and catch Ho-Oh."

JournalMission_WhirlIslands:
	mission MREGION_JOHTO, .title, .desc, .summary
	mstart MC_EVENT, EVENT_GOT_SILVER_WING
	msteps 2
	mstep MC_EVENT, EVENT_GOT_SILVER_WING, .s1, .n1
	mstep MC_CAUGHT, LUGIA, .s2, .n2
.title   mtitle "Whirl Islands"
.desc    mtext "The Silver Wing<LF>calls to Lugia in<LF>the Whirl Islands."
.summary mtext "Lugia rose from<LF>the depths."
.s1 mtext "The Silver Wing"
.n1 mtext "Get the Silver<LF>Wing."
.s2 mtext "Lugia"
.n2 mtext "Find Lugia in the<LF>Whirl Islands."

JournalMission_LegendaryBirds:
	mission MREGION_KANTO, .title, .desc, .summary
	mstart MC_CALL, Journal_BirdsOpen
	msteps 3
	mstep MC_CAUGHT, ARTICUNO, .s1, .n1
	mstep MC_CAUGHT, ZAPDOS, .s2, .n2
	mstep MC_CAUGHT, MOLTRES, .s3, .n3
.title   mtitle "Legendary Birds"
.desc    mtext "Three legendary<LF>birds nest in<LF>Kanto."
.summary mtext "You caught all<LF>three birds!"
.s1 mtext "Articuno"
.n1 mtext "Search the Seafoam<LF>Islands."
.s2 mtext "Zapdos"
.n2 mtext "Find its roost off<LF>Route 10."
.s3 mtext "Moltres"
.n3 mtext "Search Cinnabar's<LF>volcano."

JournalMission_Mewtwo:
	mission MREGION_KANTO, .title, .desc, .summary
	mstart MC_EVENT, EVENT_BEAT_INDIGO_LEAGUE
	msteps 1
	mstep MC_CAUGHT, MEWTWO, .s1, .n1
.title   mtitle "Cerulean Cave"
.desc    mtext "Something strong<LF>waits deep inside<LF>Cerulean Cave."
.summary mtext "Mewtwo joined<LF>your team."
.s1 mtext "Mewtwo"
.n1 mtext "Explore the depths<LF>of Cerulean Cave."

JournalMission_RegiTrio:
	mission MREGION_HOENN, .title, .desc, .summary
	mstart MC_CALL, Journal_RegisOpen
	msteps 3
	mstep MC_CAUGHT, REGICE, .s1, .n1
	mstep MC_CAUGHT, REGISTEEL, .s2, .n2
	mstep MC_CAUGHT, REGIROCK, .s3, .n3
.title   mtitle "The Regi Trio"
.desc    mtext "Ancient writing<LF>seals three lairs<LF>in Hoenn."
.summary mtext "You met all three<LF>Regis!"
.s1 mtext "Regice"
.n1 mtext "Find the lair off<LF>Route 105."
.s2 mtext "Registeel"
.n2 mtext "Find the lair off<LF>Route 120."
.s3 mtext "Regirock"
.n3 mtext "Look under the<LF>Desert Ruin."

JournalMission_WeatherDuo:
	mission MREGION_HOENN, .title, .desc, .summary
	mstart MC_ENGINE, ENGINE_RAINBADGE
	msteps 2
	mstep MC_CAUGHT, KYOGRE, .s1, .n1
	mstep MC_CAUGHT, GROUDON, .s2, .n2
.title   mtitle "Sea and Land"
.desc    mtext "Kyogre and Groudon<LF>sleep deep within<LF>Hoenn."
.summary mtext "You caught Kyogre<LF>and Groudon!"
.s1 mtext "Kyogre"
.n1 mtext "Enter Sootopolis's<LF>Cave of Origin."
.s2 mtext "Groudon"
.n2 mtext "Search the depths<LF>off Fiery Path."

JournalMission_MeteorPeak:
	mission MREGION_HOENN, .title, .desc, .summary
	mstart MC_CALL, Journal_MeteorPeakOpen
	msteps 1
	mstep MC_CAUGHT, RAYQUAZA, .s1, .n1
.title   mtitle "Meteor Peak"
.desc    mtext "Rayquaza rests on<LF>the peak above<LF>Meteor Falls."
.summary mtext "Rayquaza came down<LF>from the peak."
.s1 mtext "Rayquaza"
.n1 mtext "Climb past Meteor<LF>Falls to the peak."

JournalMission_DesertShrine:
	mission MREGION_HOENN, .title, .desc, .summary
	mstart MC_EVENT, EVENT_BEAT_PYRE_ROCKETS
	msteps 4
	mstep MC_EVENT, EVENT_BEAT_SHRINE_JANE, .s1, .n1
	mstep MC_EVENT, EVENT_BEAT_DESERT_SHRINE_UNOWN, .s2, .n2
	mstep MC_CAUGHT, LATIAS, .s3, .n3
	mstep MC_CAUGHT, LATIOS, .s4, .n4
.title   mtitle "Desert Shrine"
.desc    mtext "Jane took Latias<LF>and flew off to<LF>the Desert Shrine."
.summary mtext "The Eon duo joined<LF>you at last!"
.s1 mtext "Jane"
.n1 mtext "Find Jane in the<LF>Desert Shrine."
.s2 mtext "Unown X"
.n2 mtext "Go deeper into the<LF>Desert Shrine."
.s3 mtext "Latias"
.n3 mtext "Something stirs in<LF>Lavaridge Desert."
.s4 mtext "Latios"
.n4 mtext "Something stirs in<LF>Lavaridge Desert."

; Errands ---------------------------------------------------------------------

JournalMission_Parcels:
	mission MREGION_WORLD, .title, .desc, .summary
	mstart MC_EVENT, EVENT_TRAVEL_PROF_CALLED ; (an offer: JournalOffers)
	msteps 3
	mstep MC_CALL, Journal_HasOrDeliveredParcels, .s1, .n1
	mstep MC_CALL, Journal_OneParcelDelivered, .s2, .n2
	mstep MC_CALL, Journal_TwoParcelsDelivered, .s3, .n2
.title   mtitle "Parcels"
.desc    mtext "Your professor has<LF>parcels for the<LF>other two labs."
.summary mtext "Both parcels were<LF>delivered!"
.s1 mtext "The parcels"
.n1 mtext "Visit your<LF>professor's lab."
.s2 mtext "First parcel"
.s3 mtext "Second parcel"
.n2 mtext "Sail on the S.S.<LF>Aqua to a lab."

JournalMission_FastShip:
	mission MREGION_WORLD, .title, .desc, .summary
	mstart MC_EVENT, EVENT_GOT_TRAVEL_PARCELS
	msteps 2
	mstep MC_EVENT, EVENT_GOT_METAL_COAT_FROM_GRANDPA_ON_SS_AQUA, .s1, .n1
	mstep MC_EVENT, EVENT_FAST_SHIP_HAS_ARRIVED, .s2, .n2
.title   mtitle "The S.S.Aqua"
.desc    mtext "Your first voyage<LF>on the Fast Ship<LF>S.S.Aqua."
.summary mtext "Your first voyage<LF>is over."
.s1 mtext "A lost girl"
.n1 mtext "A passenger lost<LF>his granddaughter."
.s2 mtext "Arrival"
.n2 mtext "Talk to the sailor<LF>at the exit."

; Challenges ------------------------------------------------------------------

MACRO aide_steps
; the early aides' three rewards, shared by all regions; the hints (\1-\3) name
; the region's own early aide
	mstep MC_EVENT, EVENT_GOT_LUCKY_EGG_FROM_DEX_AIDE, JournalAideStep10, \1
	mstep MC_EVENT, EVENT_GOT_ABILITY_CAPSULE_FROM_DEX_AIDE, JournalAideStep25, \2
	mstep MC_EVENT, EVENT_GOT_EVIOLITE_FROM_DEX_AIDE, JournalAideStep40, \3
ENDM

JournalAideStep10: mtext "10 caught"
JournalAideStep25: mtext "25 caught"
JournalAideStep40: mtext "40 caught"
JournalAideSummary: mtext "Every aide here<LF>rewarded you!"

JournalMission_JohtoAides:
	mission MREGION_JOHTO, .title, .desc, JournalAideSummary
	mstart MC_JOHTO_BADGES, 1
	msteps 5
	aide_steps .n1, .n2, .n3
	mstep MC_EVENT, EVENT_GOT_WISE_GLASSES_FROM_DEX_AIDE, .s4, .n4
	mstep MC_EVENT, EVENT_GOT_LEFTOVERS_FROM_DEX_AIDE, .s5, .n5
.title   mtitle "Johto Aides"
.desc    mtext "Elm's aides reward<LF>#dex progress."
.n1 mtext "Show 10 kinds at<LF>the Route 31 gate."
.n2 mtext "Show 25 kinds at<LF>the Route 31 gate."
.n3 mtext "Show 40 kinds at<LF>the Route 31 gate."
.s4 mtext "75 caught"
.n4 mtext "Show 75 kinds at<LF>the Route 43 gate."
.s5 mtext "120 caught"
.n5 mtext "Show 120 kinds in<LF>Blackthorn."

JournalMission_KantoAides:
	mission MREGION_KANTO, .title, .desc, JournalAideSummary
	mstart MC_KANTO_BADGES, 1
	msteps 5
	aide_steps .n1, .n2, .n3
	mstep MC_EVENT, EVENT_GOT_BIG_ROOT_FROM_DEX_AIDE, .s4, .n4
	mstep MC_EVENT, EVENT_GOT_ABILITY_PATCH_FROM_DEX_AIDE, .s5, .n5
.title   mtitle "Kanto Aides"
.desc    mtext "Oak's aides reward<LF>#dex progress."
.n1 mtext "Show 10 kinds at<LF>the Route 2 gate."
.n2 mtext "Show 25 kinds at<LF>the Route 2 gate."
.n3 mtext "Show 40 kinds at<LF>the Route 2 gate."
.s4 mtext "60 caught"
.n4 mtext "Show 60 kinds in<LF>Celadon."
.s5 mtext "100 caught"
.n5 mtext "Show 100 kinds at<LF>Saffron's gate."

JournalMission_HoennAides:
	mission MREGION_HOENN, .title, .desc, JournalAideSummary
	mstart MC_HOENN_BADGES, 1
	msteps 5
	aide_steps .n1, .n2, .n3
	mstep MC_EVENT, EVENT_GOT_BINDING_BAND_FROM_DEX_AIDE, .s4, .n4
	mstep MC_EVENT, EVENT_GOT_MASTER_BALL_FROM_DEX_AIDE, .s5, .n5
.title   mtitle "Hoenn Aides"
.desc    mtext "Birch's aides<LF>reward #dex<LF>progress."
.n1 mtext "Show 10 kinds in<LF>Petalburg Center."
.n2 mtext "Show 25 kinds in<LF>Petalburg Center."
.n3 mtext "Show 40 kinds in<LF>Petalburg Center."
.s4 mtext "90 caught"
.n4 mtext "Show 90 kinds in<LF>Lilycove."
.s5 mtext "150 caught"
.n5 mtext "Show 150 kinds in<LF>Sootopolis."

JournalMission_JohtoHalls:
	mission MREGION_JOHTO, .title, .desc, .summary
	mstart MC_JOHTO_BADGES, 1
	msteps 3
	mstep MC_EVENT, EVENT_FACILITY_INTRO_JOHTO, .s1, .n1
	mstep MC_EVENT, EVENT_FACILITY_HALL_JOHTO, .s2, .n2
	mstep MC_EVENT, EVENT_FACILITY_HARD_JOHTO, .s3, .n3
.title   mtitle "Johto Halls"
.desc    mtext "Test your skills<LF>in Johto's battle<LF>facilities."
.summary mtext "You cleared every<LF>Johto hall!"
.s1 mtext "Earl's Academy"
.n1 mtext "Clear Earl's<LF>Academy, Violet."
.s2 mtext "Goldenrod Hall"
.n2 mtext "Clear Goldenrod's<LF>Challenge Hall."
.s3 mtext "Route 40 Hall"
.n3 mtext "Clear the hall on<LF>Route 40."

JournalMission_KantoHalls:
	mission MREGION_KANTO, .title, .desc, .summary
	mstart MC_KANTO_BADGES, 1
	msteps 3
	mstep MC_EVENT, EVENT_FACILITY_INTRO_KANTO, .s1, .n1
	mstep MC_EVENT, EVENT_FACILITY_HALL_KANTO, .s2, .n2
	mstep MC_EVENT, EVENT_FACILITY_HARD_KANTO, .s3, .n3
.title   mtitle "Kanto Halls"
.desc    mtext "Test your skills<LF>in Kanto's battle<LF>facilities."
.summary mtext "You cleared every<LF>Kanto hall!"
.s1 mtext "Trainer House"
.n1 mtext "Clear the Trainer<LF>House, Viridian."
.s2 mtext "Vermilion Hall"
.n2 mtext "Clear Vermilion's<LF>Challenge Hall."
.s3 mtext "Saffron Hall"
.n3 mtext "Clear Saffron's<LF>Challenge Hall."

JournalMission_HoennHalls:
	mission MREGION_HOENN, .title, .desc, .summary
	mstart MC_HOENN_BADGES, 1
	msteps 3
	mstep MC_EVENT, EVENT_FACILITY_INTRO_HOENN, .s1, .n1
	mstep MC_EVENT, EVENT_FACILITY_HALL_HOENN, .s2, .n2
	mstep MC_EVENT, EVENT_FACILITY_HARD_HOENN, .s3, .n3
.title   mtitle "Hoenn Halls"
.desc    mtext "Test your skills<LF>in Hoenn's battle<LF>facilities."
.summary mtext "You cleared every<LF>Hoenn hall!"
.s1 mtext "Trainer's School"
.n1 mtext "Clear Rustboro's<LF>Trainer's School."
.s2 mtext "Mauville Hall"
.n2 mtext "Clear Mauville's<LF>Challenge Hall."
.s3 mtext "Lilycove Hall"
.n3 mtext "Clear Lilycove's<LF>Challenge Hall."

JournalMission_BattleTower:
	mission MREGION_WORLD, .title, .desc, .summary
	mstart MC_CALL, Journal_TowerOpen
	msteps 2
	mstep MC_TOWER, 7, .s1, .n1
	mstep MC_TOWER, 49, .s2, .n2
.title   mtitle "Battle Tower"
.desc    mtext "The Battle Tower<LF>opened at the<LF>Battle Resort."
.summary mtext "You conquered the<LF>Battle Tower!"
.s1 mtext "7 wins in a row"
.n1 mtext "Win 7 battles in<LF>a row."
.s2 mtext "49 wins in a row"
.n2 mtext "Win 49 battles in<LF>a row."

JournalMission_LeagueRematches:
	mission MREGION_WORLD, .title, .desc, .summary
	mstart MC_CALL, Journal_AnyLeagueBeaten
	msteps 3
	mstep MC_EVENT, EVENT_BEAT_JOHTO_LEAGUE_REMATCH, .s1, .n1
	mstep MC_EVENT, EVENT_BEAT_INDIGO_LEAGUE_REMATCH, .s2, .n2
	mstep MC_EVENT, EVENT_BEAT_HOENN_LEAGUE_REMATCH, .s3, .n3
.title   mtitle "Rematches"
.desc    mtext "The Leagues' best<LF>want a rematch, in<LF>double battles."
.summary mtext "You won every<LF>League rematch!"
.s1 mtext "Johto rematch"
.n1 mtext "Beat Lance's team<LF>in Silver Town."
.s2 mtext "Kanto rematch"
.n2 mtext "Beat Agatha's team<LF>at Indigo Plateau."
.s3 mtext "Hoenn rematch"
.n3 mtext "Beat Steven's team<LF>in Ever Grande."

JournalMission_TitleDefense:
	mission MREGION_WORLD, .title, .desc, .summary
	mstart MC_EVENT, EVENT_WORLD_CUP_CHAMPION
	msteps 3
	mstep MC_DEFENSES, 1, .s1, .n1
	mstep MC_CALL, Journal_ChampionsDefended, .s2, .n2
	mstep MC_EVENT, EVENT_TITLE_DEFENSE_BEAT_RED, .s3, .n3
.title   mtitle "Title Defense"
.desc    mtext "Challengers want<LF>your World Cup<LF>title!"
.summary mtext "Even Red couldn't<LF>take your title!"
.s1 mtext "First defense"
.n1 mtext "Accept a challenge<LF>at Battle Resort."
.s2 mtext "Three Champions"
.n2 mtext "Lance, Agatha and<LF>Steven will come."
.s3 mtext "Red"
.n3 mtext "Defeat Red, the<LF>final challenger."

if DEF(_DEBUG)
JournalMission_DebugCounters:
; the counters' test (tools/claude_emu/test_journal_rewards.py): counter 7
; starts it
	mission MREGION_WORLD, .title, .desc, .summary
	mstart MC_COUNTER, 1 << 8 | 7
	msteps 5
	mstep MC_COUNTER, 2 << 8 | 0, .s1, .n1
	mstep MC_COUNTER, 1 << 8 | 1, .s2, .n2
	mstep MC_COUNTER, 2 << 8 | 2, .s3, .n3
	mstep MC_COUNTER, 2 << 8 | 3, .s4, .n4
	mstep MC_COUNTER, 3 << 8 | 4, .s5, .n5
.title   mtitle "Counter test"
.desc    mtext "Debug: the<LF>journal's counter<LF>steps."
.summary mtext "Every counter got<LF>there."
.s1 mtext "Wild KOs"
.n1 mtext "Knock out 2 wild<LF>#mon."
.s2 mtext "A Rattata"
.n2 mtext "Catch a Rattata."
.s3 mtext "Normal"
.n3 mtext "Catch 2 Normal<LF>#mon."
.s4 mtext "Route 29"
.n4 mtext "Beat 2 trainers in<LF>its map group."
.s5 mtext "Script"
.n5 mtext "journalcount 4,<LF>three times."

JournalDebugRewardScript:
	writetext .text
	waitbutton
	end
.text
	text "The debug reward"
	line "script ran."
	done
endc

; MC_CALL checks: carry if passed ----------------------------------------------

Journal_WorldCupOpen:
; eligible for the World Cup or already registered
	farcall CheckWorldCupStarted
	ret z
	scf
	ret

Journal_BirdsOpen:
; a bird's room entered; or, for saves from before that was recorded, a bird
; fought or caught
	ld hl, .flags
	call Journal_CountFlags
	and a
	jr nz, Journal_CheckPassed
	ld hl, .birds
	jr Journal_AnyCaught

.flags
	dw EVENT_SAW_LEGENDARY_BIRD
	dw EVENT_GOT_ARTICUNO
	dw EVENT_GOT_ZAPDOS
	dw EVENT_GOT_MOLTRES
	dw -1

.birds
	dw ARTICUNO
	dw ZAPDOS
	dw MOLTRES
	dw -1

Journal_RegisOpen:
; a lair's writing read; or, for saves from before that was recorded, a lair
; opened or a Regi fought or caught
	ld hl, .flags
	call Journal_CountFlags
	and a
	jr nz, Journal_CheckPassed
	ld hl, .regis
	jr Journal_AnyCaught

.flags
	dw EVENT_READ_REGI_WRITING
	dw EVENT_REGIROCK_WALL_OPEN
	dw EVENT_REGICE_WALL_OPEN
	dw EVENT_REGISTEEL_WALL_OPEN
	dw EVENT_GOT_RIGIROCK
	dw EVENT_GOT_REGICE
	dw EVENT_GOT_REGISTEEL
	dw -1

.regis
	dw REGICE
	dw REGISTEEL
	dw REGIROCK
	dw -1

Journal_CheckPassed:
	scf
	ret

Journal_AnyCaught:
; hl = species (dw, ending with -1) -> carry if any is caught
.loop
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	and e
	inc a
	ret z
	push hl
	call CheckCaughtMonIndex
	pop hl
	ld a, c
	and a
	jr z, .loop
	scf
	ret

Journal_MeteorPeakOpen:
; Rain Badge, or Rayquaza already caught
	ld de, ENGINE_RAINBADGE
	ld b, CHECK_FLAG
	farcall EngineFlagAction
	ld a, c
	and a
	jr nz, .yes
	ld de, RAYQUAZA
	call CheckCaughtMonIndex
	ld a, c
	and a
	ret z
.yes
	scf
	ret

Journal_ChampionsDefended:
; Lance, Agatha and Steven all beaten in title defenses
	ld hl, .flags
	call Journal_CountFlags
	cp 3
	ccf
	ret

.flags
	dw EVENT_TITLE_DEFENSE_BEAT_LANCE
	dw EVENT_TITLE_DEFENSE_BEAT_AGATHA
	dw EVENT_TITLE_DEFENSE_BEAT_STEVEN
	dw -1

Journal_GotElmStarter:
	ld de, EVENT_START_JOHTO
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	ret z
	ld hl, .flags
	call Journal_CountFlags
	and a
	ret z
	scf
	ret
.flags
	dw EVENT_GOT_CYNDAQUIL_FROM_ELM, EVENT_GOT_TOTODILE_FROM_ELM, EVENT_GOT_CHIKORITA_FROM_ELM, -1

Journal_GotTogepiEgg:
	ld hl, .flags
	call Journal_CountFlags
	and a
	ret z
	scf
	ret
.flags
	dw EVENT_GOT_TOGEPI_EGG_FROM_ELMS_AIDE, EVENT_GOT_TOGEPI_EGG_FROM_OAKS_AIDE, EVENT_GOT_TOGEPI_EGG_FROM_BIRCHS_AIDE, -1

Journal_OneParcelDelivered:
	ld b, 1
	jr Journal_ParcelsDelivered

Journal_TwoParcelsDelivered:
	ld b, 2
Journal_ParcelsDelivered:
	push bc
	ld hl, .flags
	call Journal_CountFlags
	pop bc
	cp b
	ccf
	ret
.flags
	dw EVENT_DELIVERED_ELM_PARCEL, EVENT_DELIVERED_OAK_PARCEL, EVENT_DELIVERED_BIRCH_PARCEL, -1

Journal_Never:
	and a
	ret

Journal_HasOrDeliveredParcels:
; carry if the player has a parcel or delivered one (declining the errand gives
; none)
	ld hl, Journal_ParcelsDelivered.flags
	call Journal_CountFlags
	and a
	jr nz, .yes
	ld hl, .parcels
.loop
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	ret z ; nc
	push hl
	ld h, d
	ld l, e
	call GetItemIDFromIndex
	ld [wCurItem], a
	ld hl, wNumItems
	call CheckItem
	pop hl
	jr nc, .loop
.yes
	scf
	ret

.parcels
	dw ELM_PARCEL, OAK_PARCEL, BIRCH_PARCEL, 0

; The Aides missions on an old save: an aide's reward from that region (the
; early aides' rewards are shared, so they count with a badge of the region).
Journal_JohtoAidesTaken:
	ld hl, .late
	ld a, [wJohtoBadges]
	jr Journal_AidesTaken
.late
	dw EVENT_GOT_WISE_GLASSES_FROM_DEX_AIDE, EVENT_GOT_LEFTOVERS_FROM_DEX_AIDE, -1

Journal_KantoAidesTaken:
	ld hl, .late
	ld a, [wKantoBadges]
	jr Journal_AidesTaken
.late
	dw EVENT_GOT_BIG_ROOT_FROM_DEX_AIDE, EVENT_GOT_ABILITY_PATCH_FROM_DEX_AIDE, -1

Journal_HoennAidesTaken:
	ld hl, .late
	ld a, [wHoennBadges]
	jr Journal_AidesTaken
.late
	dw EVENT_GOT_BINDING_BAND_FROM_DEX_AIDE, EVENT_GOT_MASTER_BALL_FROM_DEX_AIDE, -1

Journal_AidesTaken:
; hl = the region's late aides' flags, a = its first badges byte
	push af
	call Journal_CountFlags
	and a
	jr nz, .yes_pop
	pop af
	and a
	ret z ; no badge here: nc
	ld hl, .early
	call Journal_CountFlags
	and a
	ret z
	scf
	ret
.yes_pop
	pop af
	scf
	ret
.early
	dw EVENT_GOT_LUCKY_EGG_FROM_DEX_AIDE, -1

Journal_KantoRocketsSeen:
; any of the Kanto Rockets' first sightings
	ld hl, .flags
	call Journal_CountFlags
	and a
	ret z
	scf
	ret
.flags
	dw EVENT_BEAT_MOON_GRUNT1, EVENT_BEAT_MOON_GRUNT2, EVENT_BEAT_GRUNTS_MT_MOON
	dw EVENT_MET_MANAGER_AT_POWER_PLANT, EVENT_SAFFRON_CITY_OPEN, -1

Journal_TowerOpen:
; all three hard halls cleared
	ld hl, .flags
	call Journal_CountFlags
	cp 3
	ccf
	ret
.flags
	dw EVENT_FACILITY_HARD_JOHTO, EVENT_FACILITY_HARD_KANTO, EVENT_FACILITY_HARD_HOENN, -1

Journal_AnyLeagueBeaten:
	ld hl, .flags
	call Journal_CountFlags
	and a
	ret z
	scf
	ret
.flags
	dw EVENT_BEAT_JOHTO_LEAGUE, EVENT_BEAT_INDIGO_LEAGUE, EVENT_BEAT_HOENN_LEAGUE, -1
