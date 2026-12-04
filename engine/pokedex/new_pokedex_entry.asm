NewPokedexEntryForCatch::
; The Pokedex entry of a Pokemon that was just caught: afterwards the screen stays blank
; (the catch card follows).
	xor a
	jr NewPokedexEntry.start

NewPokedexEntry:
; Show wTempSpecies's Pokedex entry, then its picture in the top left corner of a blank screen.
	ld a, TRUE
.start
	push af
	ldh a, [hMapAnims]
	push af
	xor a
	ldh [hMapAnims], a
	call LowVolume
	call ClearBGPalettes
	call ClearTilemap
	call UpdateSprites
	call ClearSprites
	ld a, [wPokedexStatus]
	push af
	ldh a, [hSCX]
	add POKEDEX_SCX
	ldh [hSCX], a
	xor a
	ld [wPokedexStatus], a
	farcall _NewPokedexEntry
	call WaitPressAorB_BlinkCursor
	ld a, 1 ; page 2
	ld [wPokedexStatus], a
	farcall DisplayDexEntry
	call WaitPressAorB_BlinkCursor
	pop af
	ld [wPokedexStatus], a
	call MaxVolume
	ld c, 15
	call FadeToWhite
	ldh a, [hSCX]
	add -POKEDEX_SCX
	ldh [hSCX], a
	pop af
	ldh [hMapAnims], a
	call ClearTilemap
	call LoadFontsExtra
	call LoadStandardFont
	pop af
	and a
	jmp z, WaitBGMap2
	farcall Pokedex_PlaceFrontpicTopLeftCorner
	call WaitBGMap2
	ld a, [wEnemyAbilitySlot]
	ld [wTempMonAbilitySlot], a ; shiny
	farcall GetEnemyMonDVs
	ld a, [hli]
	ld [wTempMonDVs], a
	ld a, [hl]
	ld [wTempMonDVs + 1], a
	ld b, SCGB_TRAINER_OR_MON_FRONTPIC_PALS
	call GetSGBLayout
	jmp SetDefaultBGPAndOBP
