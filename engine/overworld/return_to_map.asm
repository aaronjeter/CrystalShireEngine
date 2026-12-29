_ReturnToMapWithSpeechTextbox::
; ReturnToMapWithSpeechTextbox's work (home/map.asm).
	ld a, TRUE
	ld [wSpriteUpdatesEnabled], a
	call ClearBGPalettes
	call ClearSprites
	farcall ClearSavedObjPals
	farcall DisableDynPalUpdates
	call ReloadTilesetAndPalettes
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox
	ld hl, wStateFlags
	set SPRITE_UPDATES_DISABLED_F, [hl]
	call UpdateSprites
	call WaitBGMap2
	ld b, SCGB_MAPPALS
	call GetSGBLayout
	farcall LoadOW_BGPal7
	call UpdateTimePals
	farcall EnableDynPalUpdates
	call DelayFrame
	ld a, $1
	ldh [hMapAnims], a
	ret
