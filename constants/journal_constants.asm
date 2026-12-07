; Journal missions (engine/menus/journal.asm, data/events/journal_missions.asm).
; A mission's progress is read from the game's state each time: it has a start
; check (it shows in the journal once that passes) and one check per step; a
; step is done when its check passes.

; mission checks: db MC_*; dw argument
	const_def
	const MC_NONE        ; always passes
	const MC_EVENT       ; event flag set
	const MC_NOT_EVENT   ; event flag not set
	const MC_ENGINE      ; engine flag set
	const MC_JOHTO_BADGES ; at least n Johto badges
	const MC_KANTO_BADGES ; at least n Kanto badges
	const MC_HOENN_BADGES ; at least n Hoenn badges
	const MC_BADGES      ; at least n badges in total
	const MC_ITEM        ; item (index) in the bag or key items
	const MC_HALL_OF_FAME ; a Hall of Fame entry for League n (LEAGUE_*)
	const MC_REMATCH     ; League n's rematch won
	const MC_TOWER       ; Battle Tower best streak of at least n
	const MC_DEFENSES    ; at least n World Cup title defenses
	const MC_CAUGHT      ; species (index) caught, per the Pokédex
	const MC_CALL        ; routine (in the journal's section) returns carry
	const MC_COUNTER     ; counter (low byte) at least n (high byte): JournalCounters
DEF NUM_MISSION_CHECKS EQU const_value

; mission regions (the detail page's label)
	const_def
	const MREGION_JOHTO
	const MREGION_KANTO
	const MREGION_HOENN
	const MREGION_WORLD
DEF NUM_MISSION_REGIONS EQU const_value

DEF MAX_MISSION_STEPS EQU 7 ; rows on the detail page
DEF MISSION_TITLE_LENGTH EQU 15 ; the list shows NEW after it

; wJournalState entries
DEF MISSION_STARTED_F EQU 7
DEF MISSION_DONE_F    EQU 6
DEF MISSION_OFFERED_F EQU 5 ; offered, not taken (JournalOffers): shown grayed, never done
DEF MISSION_REWARD_F  EQU 4 ; every step done, its reward not collected yet (JournalRewards): not done
DEF MISSION_STEPS_MASK EQU %1111 ; steps done

; journal tabs
	const_def
	const JOURNALTAB_ACTIVE
	const JOURNALTAB_DONE
DEF NUM_JOURNAL_TABS EQU const_value

DEF JOURNAL_LIST_ROWS EQU 5 ; missions, two rows each

; journal region filters: all, then MREGION_* + 1
DEF JOURNALREGION_ALL EQU 0
DEF NUM_JOURNAL_REGIONS EQU NUM_MISSION_REGIONS + 1

; missions, in journal order (data/events/journal_missions.asm)
	const_def
; main goals
	const MISSION_JOHTO_CHALLENGE
	const MISSION_KANTO_CHALLENGE
	const MISSION_HOENN_CHALLENGE
	const MISSION_WORLD_CUP
; story
	const MISSION_MYSTERY_EGG
	const MISSION_TOGEPI_EGG
	const MISSION_ROCKETS_SIGNAL
	const MISSION_JANES_TRAIL
; legendaries
	const MISSION_RED_GYARADOS
	const MISSION_BELL_TOWER
	const MISSION_WHIRL_ISLANDS
	const MISSION_LEGENDARY_BIRDS
	const MISSION_MEWTWO
	const MISSION_REGI_TRIO
	const MISSION_WEATHER_DUO
	const MISSION_METEOR_PEAK
	const MISSION_DESERT_SHRINE
; errands
	const MISSION_PARCELS
	const MISSION_FAST_SHIP
; challenges
	const MISSION_JOHTO_AIDES
	const MISSION_KANTO_AIDES
	const MISSION_HOENN_AIDES
	const MISSION_JOHTO_HALLS
	const MISSION_KANTO_HALLS
	const MISSION_HOENN_HALLS
	const MISSION_BATTLE_TOWER
	const MISSION_LEAGUE_REMATCHES
	const MISSION_TITLE_DEFENSE
; added later: kept at the end so saved journal progress stays in place
; (JournalOrder sets where they show)
	const MISSION_KANTO_ROCKETS
	const MISSION_JOHTO_BEASTS
if DEF(_DEBUG)
	const MISSION_DEBUG_COUNTERS ; the counters' test (debug builds: started by counter 7)
endc
DEF NUM_MISSIONS EQU const_value

; wJournalStatus: 2 bits per mission, for the missions in JournalOffers (and
; rewards, later): set by the journal's specials
	const_def
	const JSTATUS_NONE      ; not offered (or taken on an old save: JournalOffers' taken check)
	const JSTATUS_OFFERED   ; the player said no
	const JSTATUS_TAKEN     ; the player said yes
	const JSTATUS_COLLECTED ; the reward was collected
DEF JOURNAL_STATUS_MISSIONS EQU 32

; JournalRewards kinds
	const_def
	const JREWARD_NONE
	const JREWARD_ITEM   ; argument: the item, count: how many
	const JREWARD_MONEY  ; argument: the amount
	const JREWARD_BP     ; argument: the amount (up to 255)
	const JREWARD_SCRIPT ; argument: a script in the journal's section (collected only)
DEF JREWARD_AUTO_F EQU 7 ; paid by itself when the player is next free (else: from the giver)
DEF JREWARD_AUTO EQU 1 << JREWARD_AUTO_F

; JournalCounters kinds (MC_COUNTER steps): a counter counts only while its
; mission is in progress
	const_def
	const JCOUNT_SCRIPT       ; raised by scripts: journalcount
	const JCOUNT_CATCH        ; catches of a species (index; 0: any)
	const JCOUNT_CATCH_TYPE   ; catches of a type
	const JCOUNT_TRAINER_WINS ; trainer battles won on a map (group, number; number 0: any map of the group)
	const JCOUNT_WILD_KO      ; wild Pokémon knocked out (species index; 0: any)
DEF NUM_JOURNAL_COUNTERS EQU 8 ; wJournalCounters

; wJournalSeen holds the first JOURNAL_SEEN_MISSIONS missions; wJournalSeen2, at
; the end of the save extension, the ones after
DEF JOURNAL_SEEN_MISSIONS EQU 28
