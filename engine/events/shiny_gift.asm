MakeLastPartyMonShiny:
; Make the last party Pokémon shiny.
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMon1AbilitySlot
	ld bc, PARTYMON_STRUCT_LENGTH
	rst AddNTimes
	set MON_SHINY_F, [hl]
	ret
