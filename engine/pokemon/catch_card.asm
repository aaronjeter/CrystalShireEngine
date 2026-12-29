; The card shown when a Pokemon is caught, received as a gift, hatched or traded: what
; it is, and the nickname question (catches, gifts and eggs).

DEF CATCH_CARD_STAR       EQU $43 ; vTiles2 tiles for the quality stars
DEF CATCH_CARD_EMPTY_STAR EQU $44
DEF CATCH_CARD_NUM_STARS  EQU 5
DEF CATCH_CARD_LABELS     EQU $45 ; vTiles2 tiles for the row icons, two each:
	const_def
	const CATCH_CARD_NATURE_ICON
	const CATCH_CARD_ABILITY_ICON
	const CATCH_CARD_ITEM_ICON
	const CATCH_CARD_BOX_ICON
DEF CATCH_CARD_NUM_ICONS EQU const_value
DEF CATCH_CARD_VALUE_X EQU 3 ; the rows' values start after their icon
DEF CATCH_CARD_PIC_Y      EQU 2
DEF CATCH_CARD_BALL_X     EQU 16 ; the caught-in ball's picture, 3x3 tiles
DEF CATCH_CARD_BALL_Y     EQU 6
DEF CATCH_CARD_BALL_TILE  EQU $80 ; the item picture tiles (VRAM bank 1)

; MonCard flags
	const_def
	const MONCARD_ASK_F      ; "Give a nickname?" on the card
	const MONCARD_NUZLOCKE_F ; in Nuzlocke mode no question: the naming screen follows
	const MONCARD_CAUGHT_F   ; the place it was caught (otherwise where the player is)
	const MONCARD_NEWEST_F   ; the newest party Pokemon (otherwise [wCurPartyMon])
	const MONCARD_OT_F       ; "From" and its original trainer in the box

CatchCard::
; Show the card of the Pokemon just caught and ask "Give a nickname?" on it.
; [wMonType] = PARTYMON: the newest party Pokemon; otherwise wBufferMon (sent to a Box,
; whose name the card shows).
; Carry: no nickname. In Nuzlocke mode there is no question: the naming screen follows.
	ld de, MonCardTitles.Caught
	ld b, 1 << MONCARD_ASK_F | 1 << MONCARD_NUZLOCKE_F | 1 << MONCARD_CAUGHT_F | 1 << MONCARD_NEWEST_F
	jr MonCard

GiftCard::
; The card of a gift Pokemon, with the nickname question. [wMonType] = PARTYMON: party
; Pokemon [wCurPartyMon]; otherwise wBufferMon. Carry: no nickname.
	ld de, MonCardTitles.Received
	ld b, 1 << MONCARD_ASK_F
	jr MonCard

GiftCardNoQuestion::
; The card of a gift Pokemon that already has its name; a button closes it.
	ld de, MonCardTitles.Received
	ld b, 0
	jr MonCard

HatchCard::
; The card of the Pokemon just hatched (party Pokemon [wCurPartyMon]), with the
; nickname question. Carry: no nickname.
	xor a ; PARTYMON
	ld [wMonType], a
	ld de, MonCardTitles.Hatched
	ld b, 1 << MONCARD_ASK_F
	jr MonCard

GiftCardNickname::
; The gift card in the overworld, then the naming screen for Yes. de = the nickname buffer.
; A gift to the party after a setnextability with GIFT_COLOR gets its color first.
	push de
	ld a, [wAbilitySlotOverride]
	and GIFT_COLOR
	jr z, .got_color
	ld a, [wMonType]
	and a ; PARTYMON
	jr nz, .got_color
	ld hl, wPartyMon1Color
	ld bc, PARTYMON_STRUCT_LENGTH
	ld a, [wCurPartyMon]
	rst AddNTimes
	ld a, [wWildMonColor]
	ld [hl], a
.got_color
	call LoadStandardMenuHeader
	call DisableSpriteUpdates
	call GiftCard
	pop de
	jr c, .done
	push de
	ld b, NAME_MON
	farcall NamingScreen
	pop hl
	ld de, wStringBuffer1
	call InitName
.done
	jmp ExitAllMenus

GiftCardShow::
; The card of a gift Pokemon that already has its name, in the overworld.
	call LoadStandardMenuHeader
	call DisableSpriteUpdates
	call GiftCardNoQuestion
	jmp ExitAllMenus

TradeCard::
; The card of the Pokemon just received in a trade (the newest party Pokemon), with its
; original trainer; a button closes it.
	xor a ; PARTYMON
	ld [wMonType], a
	ld de, MonCardTitles.Traded
	ld b, 1 << MONCARD_OT_F | 1 << MONCARD_NEWEST_F
	; fallthrough

MonCard:
; de = the title, b = MONCARD_* flags. Carry: no nickname.
	push bc
	call CatchCard_Draw
	pop bc
	bit MONCARD_NUZLOCKE_F, b
	jr z, .no_nuzlocke
	ld a, [wOptions2]
	and 1 << NUZLOCKE_ON
	jr nz, .nuzlocke
.no_nuzlocke
	bit MONCARD_ASK_F, b
	jr nz, .ask
	bit MONCARD_OT_F, b
	call nz, .PlaceOT
	call CatchCard_Show
	call CatchCard_WaitButton
	scf
	ret

.ask
	ld de, .AskString
	hlcoord 1, 15
	rst PlaceString
	ld de, .YesNoString
	hlcoord 3, 16
	rst PlaceString
	call CatchCard_Show
	ld c, 0 ; the cursor: 0 = Yes, 1 = No
.loop
	hlcoord 2, 16
	ld [hl], ' '
	hlcoord 9, 16
	ld [hl], ' '
	ld a, c
	and a
	hlcoord 2, 16
	jr z, .got_cursor
	hlcoord 9, 16
.got_cursor
	ld [hl], '▶'
.wait
	call DelayFrame
	push bc
	call JoyTextDelay
	pop bc
	ldh a, [hJoyPressed]
	bit B_BUTTON_F, a
	jr nz, .no
	bit A_BUTTON_F, a
	jr nz, .chosen
	and D_LEFT | D_RIGHT
	jr z, .wait
	ld a, c
	xor 1
	ld c, a
	jr .loop

.chosen
	call PlayClickSFX
	push bc
	call CatchCard_Close
	pop bc
	ld a, c
	and a
	ret z ; Yes: no carry
	scf
	ret

.no
	call PlayClickSFX
	call CatchCard_Close
	scf
	ret

.nuzlocke
	ld de, .NameString
	hlcoord 1, 15
	rst PlaceString
	call CatchCard_Show
	call CatchCard_WaitButton
	and a
	ret

.PlaceOT:
	ld de, .FromString
	hlcoord 1, 15
	rst PlaceString
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMonOTs
	ld bc, NAME_LENGTH
	rst AddNTimes
	ld d, h
	ld e, l
	hlcoord 6, 15
	rst PlaceString
	ret

.AskString:
	db "Give a nickname?@"
.FromString:
	db "From@"
.YesNoString:
	db "Yes    No@"
.NameString:
	db "Choose its name!@"

CatchCard_WaitButton:
.wait
	call DelayFrame
	call JoyTextDelay
	ldh a, [hJoyPressed]
	and A_BUTTON | B_BUTTON
	jr z, .wait
	call PlayClickSFX
	; fallthrough

CatchCard_Close:
; The card is done with: a white screen, also for a fade from it (wBGPals1), and no sprites.
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	push af
	jr nz, .white
	farcall StatsScreenGradientWhite
.white
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1
	ld bc, 8 palettes
	ld a, $ff
	rst ByteFill
	pop af
	ldh [rSVBK], a
	call ClearBGPalettes
	pop af
	jr nz, .hide_icons
	farcall StatsScreenGradientOff
.hide_icons
	call ClearSprites
	farjp HideTypeIcons

CatchCard_Show:
; Put the drawn card on the screen, with the type icons and the gradient.
	ld b, SCGB_CATCH_CARD
	call GetSGBLayout
; the ball's picture and its two colours in BG palette 6, on the card's background colour
	ld a, [wTempMonCaughtTime]
	farcall GetCaughtBallItem
	lb bc, CATCH_CARD_BALL_Y, 6
	farcall ShowItemPictureAt
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, [wBGPals1 palette 3]
	ld [wBGPals1 palette 6], a
	ld a, [wBGPals1 palette 3 + 1]
	ld [wBGPals1 palette 6 + 1], a
	pop af
	ldh [rSVBK], a
; the tilemap goes to the screen first, then the palettes, the gradient and the sprites
; (white until then: ShowItemPictureAt has put the ball's colors on)
	call ClearBGPalettes
	call SetDefaultBGPAndOBP
	call .Icons
	ld b, CATCH_CARD_PIC_Y * TILE_WIDTH
	farcall PicWhite_StillSprites
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	call DelayFrame
	ld a, [wControlOptions]
	bit NO_FIELD_GRADIENT, a
	ret nz
	farjp MenuGradientOn

.Icons:
; The type icons: sprites on rows 5 and 6, in OBJ palettes 0 and 1. One to a row: the pic
; beside them can have six sprites of its own there, and a screen line has room for ten.
	ld a, [wBaseType1]
	farcall GetTypeIcon
	lb bc, 5, 8 * TILE_WIDTH
	lb de, 0, 0
	farcall PlaceTypeIconAtX
	ld a, [wBaseType2]
	ld hl, wBaseType1
	cp [hl]
	ret z
	farcall GetTypeIcon
	lb bc, 6, 8 * TILE_WIDTH
	lb de, 1, 1
	farjp PlaceTypeIconAtX

CatchCard_Draw:
; Draw the card in the tilemap, with its graphics loaded. The text box (rows 14-17) is empty.
; de = the title, b = MONCARD_* flags.
	push de
	push bc
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	xor a
	ldh [hBGMapMode], a
	farcall StatsScreen_LoadFont
	ld de, CatchCardStarsGFX
	ld hl, vTiles2 tile CATCH_CARD_STAR
	lb bc, BANK(CatchCardStarsGFX), 2
	call Get1bpp
	ld de, CatchCardLabelsGFX
	ld hl, vTiles2 tile CATCH_CARD_LABELS
	lb bc, BANK(CatchCardLabelsGFX), 2 * CATCH_CARD_NUM_ICONS
	call Get2bpp
	farcall LoadTypeIconGFX

; the Pokemon, as wTempMon
	pop bc
	push bc
	ld hl, wBufferMon
	ld a, [wMonType]
	and a ; PARTYMON
	jr nz, .got_mon
	ld a, [wCurPartyMon]
	bit MONCARD_NEWEST_F, b
	jr z, .got_party_index
	ld a, [wPartyCount]
	dec a
.got_party_index
	ld hl, wPartyMon1
	ld bc, PARTYMON_STRUCT_LENGTH
	rst AddNTimes
.got_mon
	ld de, wTempMon
	ld bc, PARTYMON_STRUCT_LENGTH
	rst CopyBytes
	ld a, [wTempMonSpecies]
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	call GetBaseData

; the title bar: the title, and the place right-aligned on the second row (a catch: where
; it was caught; otherwise where the player is)
	pop bc
	pop de
	push bc
	hlcoord 1, 0
	rst PlaceString
	pop bc
	ld a, [wTempMonCaughtLocation]
	bit MONCARD_CAUGHT_F, b
	jr nz, .got_landmark
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	cp LANDMARK_SPECIAL
	jr nz, .got_landmark
	ld a, [wBackupMapGroup]
	ld b, a
	ld a, [wBackupMapNumber]
	ld c, a
	call GetWorldMapLocation
.got_landmark
	and a
	jr z, .no_place
	cp NUM_LANDMARKS
	jr nc, .no_place
	ld e, a
	farcall GetLandmarkName
	ld hl, wStringBuffer1
	ld c, SCREEN_WIDTH - 1
.place_length
	ld a, [hl]
	cp '@'
	jr z, .got_place_length
	cp '<BSP>'
	jr nz, .place_char
	ld [hl], ' '
.place_char
	inc hl
	dec c
	jr .place_length
.got_place_length
	ld b, 0
	hlcoord 0, 1
	add hl, bc
	ld de, wStringBuffer1
	rst PlaceString
.no_place

; the picture
	ld hl, wTempMonDVs
	predef GetUnownLetter
	ld de, vTiles2
	predef GetMonFrontpic
	xor a
	ldh [hGraphicStartTile], a
	hlcoord 0, CATCH_CARD_PIC_Y
	lb bc, 7, 7
	predef PlaceGraphic
	farcall PicWhite_Still ; the white inside its outline, for the gradient

; name, shiny mark, level, gender (the type icons are placed by CatchCard_Show)
	ld a, [wCurSpecies]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	hlcoord 8, 3
	rst PlaceString
	ld bc, wTempMonDVs
	farcall CheckShininess
	jr nc, .not_shiny
	hlcoord 18, 3
	ld [hl], '⁂'
.not_shiny
	ld a, [wTempMonFlags]
	bit MON_ALPHA_F, a
	jr z, .not_alpha
	hlcoord 15, 4
	ld [hl], 'α'
.not_alpha
	hlcoord 8, 4
	call PrintLevel
	ld a, [wMonType]
	push af
	ld a, TEMPMON
	ld [wMonType], a
	farcall GetGender
	jr c, .genderless
	ld a, '♂'
	jr nz, .got_gender
	ld a, '♀'
.got_gender
	hlcoord 13, 4
	ld [hl], a
.genderless
	pop af
	ld [wMonType], a

; quality: 1-5 stars from the total of the four DVs (0-60)
	ld hl, wTempMonDVs
	ld a, [hl]
	swap a
	and $f
	ld b, a
	ld a, [hli]
	and $f
	add b
	ld b, a
	ld a, [hl]
	swap a
	and $f
	add b
	ld b, a
	ld a, [hl]
	and $f
	add b
	ld b, a
	ld hl, .StarBands
	ld c, 1
.band
	ld a, b
	cp [hl]
	jr c, .got_stars
	inc hl
	inc c
	ld a, c
	cp CATCH_CARD_NUM_STARS
	jr c, .band
.got_stars
	hlcoord 8, 8
	ld b, CATCH_CARD_NUM_STARS
.star
	ld a, c
	and a
	ld a, CATCH_CARD_EMPTY_STAR
	jr z, .place_star
	dec c
	ld a, CATCH_CARD_STAR
.place_star
	ld [hli], a
	dec b
	jr nz, .star

; the ball it was caught in: the item picture's tiles (CatchCard_Show loads the picture)
	hlcoord CATCH_CARD_BALL_X, CATCH_CARD_BALL_Y
	ld a, CATCH_CARD_BALL_TILE
	ld b, 3
.ball_row
	ld c, 3
.ball_tile
	ld [hli], a
	inc a
	dec c
	jr nz, .ball_tile
	ld de, SCREEN_WIDTH - 3
	add hl, de
	dec b
	jr nz, .ball_row

; the nature, and the stats it raises and lowers
	hlcoord 0, 9
	ld a, CATCH_CARD_NATURE_ICON
	call .PlaceIcon
	ld a, [wTempMonMarks]
	call CopyNatureName
	push de
	ld de, wStringBuffer1
	hlcoord CATCH_CARD_VALUE_X, 9
	rst PlaceString
	pop de
	ld a, d
	cp e
	jr z, .neutral
	push de
	ld a, d
	hlcoord CATCH_CARD_VALUE_X, 10
	ld [hl], '▲'
	inc hl
	call .PlaceStatName
	pop de
	ld a, e
	hlcoord CATCH_CARD_VALUE_X + 5, 10
	ld [hl], '▼'
	inc hl
	call .PlaceStatName
.neutral

; the ability
	hlcoord 0, 11
	ld a, CATCH_CARD_ABILITY_ICON
	call .PlaceIcon
	ld hl, wTempMon
	farcall GetMonAbility
	farcall GetAbilityName
	ld de, wStringBuffer2
	hlcoord CATCH_CARD_VALUE_X, 11
	rst PlaceString

; the held item, if any
	ld a, [wTempMonItem]
	and a
	jr z, .no_item
	ld [wNamedObjectIndex], a
	hlcoord 0, 12
	ld a, CATCH_CARD_ITEM_ICON
	call .PlaceIcon
	call GetItemName
	hlcoord CATCH_CARD_VALUE_X, 12
	rst PlaceString
.no_item

; a Pokemon sent to a Box: the Box's name
	ld a, [wMonType]
	and a ; PARTYMON
	jr z, .no_box
	ld a, CATCH_CARD_BOX_ICON
	hlcoord 0, 13
	call .PlaceIcon
	ld a, [wBufferMonBox]
	ld b, a
	farcall GetBoxName
	ld de, wStringBuffer1
	hlcoord CATCH_CARD_VALUE_X, 13
	rst PlaceString
.no_box

	hlcoord 0, 14
	lb bc, 2, 18
	jmp Textbox

.PlaceIcon:
; Place row icon a's two tiles at hl.
	add a
	add CATCH_CARD_LABELS
	ld [hli], a
	inc a
	ld [hl], a
	ret

.PlaceStatName:
; hl = where to print the name of nature stat a (0-4)
	ld e, a
	add a
	add e
	add LOW(.StatNames)
	ld e, a
	adc HIGH(.StatNames)
	sub e
	ld d, a
	ld b, 3
.stat_char
	ld a, [de]
	inc de
	ld [hli], a
	dec b
	jr nz, .stat_char
	ret

.StatNames:
; in the natures' order
	db "Atk"
	db "Def"
	db "Spe"
	db "SpA"
	db "SpD"

.StarBands:
; a DV total below each of these is 1, 2, 3 or 4 stars; the rest is 5
	db 18, 27, 36, 50


MonCardTitles:
.Caught:   db "Caught!@"
.Received: db "Received!@"
.Hatched:  db "Hatched!@"
.Traded:   db "Traded!@"

CatchCardStarsGFX:
INCBIN "gfx/catch_card/stars.1bpp"

CatchCardLabelsGFX:
INCBIN "gfx/catch_card/labels.2bpp"
