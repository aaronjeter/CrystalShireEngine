; Challenge facility scripts (engine/events/facility.asm)

MACRO facility_battles
; facility_battles OPPONENT, WinText, LossText, NextText, Won, Lost
; After FacilitySetup and FacilityChooseTeam: runs the FACILITY_ROUNDS battles.
; OPPONENT is an object with SPRITE_BATTLE_TOWER_OPPONENT, which shows each
; round's trainer. NextText comes between rounds. Then jumps to Won or Lost;
; either way the party is back as it was (the map sets the cleared flag and
; gives the prize).
	special FacilityStartRun
.facility_round\@
	special FacilityOpponentSprite
	special LoadUsedSpritesGFX
	special FacilityLoadTrainer
	winlosstext \2, \3
	setlasttalked \1
	startbattle
	reloadmap
	iftrue .facility_lost\@
	special FacilityNextRound
	iffalse .facility_won\@
	special HealParty
	opentext
	writetext \4
	waitbutton
	closetext
	sjump .facility_round\@
.facility_won\@
	special FacilityEndRun
	sjump \5
.facility_lost\@
	special FacilityEndRun
	sjump \6
ENDM

MACRO facility_prize_room
; facility_prize_room HELD, CANDY, CAPSULES, PATCHES: wScriptVar = TRUE if a
; facility's first-clear prizes (HELD, 3 of CANDY, CAPSULES Ability Capsules and
; PATCHES Ability Patches) all fit in the Pack. HELD, CAPSULES or PATCHES may be
; 0 (none). It tries giving them, then takes them back.
	if \1
	giveitem \1
	iffalse .prize_room_none\@
	endc
	giveitem \2, 3
	iffalse .prize_room_held\@
	if \3
	giveitem ABILITY_CAPSULE, \3
	iffalse .prize_room_candy\@
	endc
	if \4
	giveitem ABILITY_PATCH, \4
	iffalse .prize_room_capsules\@
	takeitem ABILITY_PATCH, \4
	endc
	if \3
	takeitem ABILITY_CAPSULE, \3
	endc
	takeitem \2, 3
	if \1
	takeitem \1
	endc
	setval TRUE
	sjump .prize_room_done\@
.prize_room_capsules\@
	if \3
	takeitem ABILITY_CAPSULE, \3
	endc
.prize_room_candy\@
	takeitem \2, 3
.prize_room_held\@
	if \1
	takeitem \1
	endc
.prize_room_none\@
; set last: takeitem overwrites wScriptVar
	setval FALSE
.prize_room_done\@
ENDM
