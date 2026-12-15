; Standing values (wStandings; see constants/dialog_constants.asm): this game's.
; New games start every value at 0; a script can setstanding a different start.
	const_def
	const STANDING_TESTROOM ; the Test Room's chatty NPC
	assert const_value <= NUM_STANDINGS, "wStandings holds NUM_STANDINGS values"
