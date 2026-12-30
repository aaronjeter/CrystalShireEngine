; Replaces the functionality of sgb.asm to work with CGB hardware.

CheckCGB:
	ldh a, [hCGB]
	and a
	ret

LoadSGBLayout:
	ld a, b
	cp SCGB_DEFAULT
	jr nz, .not_default
	ld a, [wDefaultSGBLayout]
.not_default
	cp SCGB_PARTY_MENU_HP_BARS
	jmp z, CGB_ApplyPartyMenuHPPals
	farcall SetFieldTintForLayout ; a terrain's tint, on the battle screen only
	cp SCGB_PARTY_MENU
	jr z, .keep_menu_colors
	farcall MenuColorsOff ; the party menu's or the Passport's colors by line
.keep_menu_colors
	call ResetBGPals
	ld l, a
	ld h, 0
	add hl, hl
	ld de, CGBLayoutJumptable
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

CGBLayoutJumptable:
; entries correspond to SCGB_* constants (see constants/scgb_constants.asm)
	table_width 2
	dw _CGB_BattleGrayscale
	dw _CGB_BattleColors
	dw _CGB_PokegearPals
	dw _CGB_StatsScreenHPPals
	dw _CGB_Pokedex
	dw _CGB_SlotMachine
	dw _CGB_BetaTitleScreen
	dw _CGB_GSIntro
	dw _CGB_Diploma
	dw _CGB_MapPals
	dw _CGB_PartyMenu
	dw _CGB_Evolution
	dw _CGB_GSTitleScreen
	dw _CGB_Unused0D
	dw _CGB_MoveList
	dw _CGB_BetaPikachuMinigame
	dw _CGB_PokedexSearchOption
	;dw _CGB_BetaPoker
	dw _CGB_Pokepic
	dw _CGB_MagnetTrain
	dw _CGB_PackPals
	dw _CGB_TrainerCard
	dw _CGB_TrainerCardKanto
	dw _CGB_TrainerCardHoenn
	dw _CGB_PokedexUnownMode
	dw _CGB_BillsPC
	dw _CGB_UnownPuzzle
	dw _CGB_GamefreakLogo
	dw _CGB_PlayerOrMonFrontpicPals
	dw _CGB_TradeTube
	dw _CGB_TrainerOrMonFrontpicPals
	dw _CGB_MysteryGift
	dw _CGB_PokedexEntry
	dw _CGB_Plain
	dw _CGB_CatchCard
	dw _CGB_PokedexList
	assert_table_length NUM_SCGB_LAYOUTS

_CGB_BattleGrayscale:
	ld hl, PalPacket_BattleGrayscale
	ld de, wBGPals1
	ld c, 4
	call CopyPalettes
	ld hl, PalPacket_BattleGrayscale
	ld de, wBGPals1 palette PAL_BATTLE_BG_EXP
	ld c, 4
	call CopyPalettes
	ld hl, PalPacket_BattleGrayscale
	ld de, wOBPals1
	ld c, 2
	call CopyPalettes
	jmp _CGB_FinishBattleScreenLayout

	SetDefaultBattlePalette:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTempBattleMonSpecies)
	ldh [rSVBK], a
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	jr nc, .singles
	ld a, b
	cp PAL_BATTLE_BG_TEXT + 1
	jr nc, .singles
	call DoublesSetBGPalette
	pop af
	ldh [rSVBK], a
	ret

.singles
	ld a, b
	and a ; PAL_BATTLE_BG_PLAYER
	jr z, SetBattlePal_Player
	dec a ; PAL_BATTLE_BG_ENEMY
	jr z, SetBattlePal_Enemy
	dec a ; PAL_BATTLE_BG_ENEMY_HP
	jr z, SetBattlePal_EnemyHP
	dec a ; PAL_BATTLE_BG_PLAYER_HP
	jr z, SetBattlePal_PlayerHP
	dec a ; PAL_BATTLE_BG_EXP
	jr z, SetBattlePal_Exp
	dec a ; PAL_BATTLE_BG_5 (unused)
	jr z, SetBattlePal_Player
	dec a ; PAL_BATTLE_BG_6 (unused)
	jr z, SetBattlePal_Player
	dec a ; PAL_BATTLE_BG_TEXT
	jr z, SetBattlePal_Text
	dec a ; PAL_BATTLE_OB_ENEMY
	jr z, SetBattlePal_Enemy
	dec a ; PAL_BATTLE_OB_PLAYER
	jr z, SetBattlePal_Player

	; At this point, a is 1-6. Load a battle object pal.
	ld hl, BattleObjectPals - 1 palettes
	ld bc, 1 palettes
	rst AddNTimes
	; AddNTimes leaves a = 0, so set the palette buffer's WRAM bank before copying
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	pop af
	ldh [rSVBK], a
	ret

SetBattlePal_Player:
	call GetBattlemonBackpicPalettePointer
	jmp LoadPalette_White_Col1_Col2_Black

SetBattlePal_Enemy:
	call GetEnemyFrontpicPalettePointer
	jmp LoadPalette_White_Col1_Col2_Black

SetBattlePal_EnemyHP:
	ld a, [wEnemyHPPal]
	jr SetBattlePal_HP

SetBattlePal_PlayerHP:
	ld a, [wPlayerHPPal]
	; fallthrough
SetBattlePal_HP:
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, HPBarPals
	add hl, bc
	jmp LoadPalette_White_Col1_Col2_Black

SetBattlePal_Exp:
	ld hl, ExpBarPalette
	jmp LoadPalette_White_Col1_Col2_Black

SetBattlePal_Text:
	ld hl, PartyMenuBGPalette
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	jmp FarCopyWRAM

_CGB_BattleColors:
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	jmp c, _CGB_DoublesBattleColors
	ld de, wBGPals1
	call SetBattlePal_Player
	call SetBattlePal_Enemy
	call SetBattlePal_EnemyHP
	call SetBattlePal_PlayerHP
	call SetBattlePal_Exp
	ld de, wOBPals1
	call SetBattlePal_Enemy
	call SetBattlePal_Player
	ld a, SCGB_BATTLE_COLORS
	ld [wDefaultSGBLayout], a
	call ApplyPals
_CGB_FinishBattleScreenLayout:
	ldh a, [hDoublesScreen]
	rra ; DOUBLES_SCREEN_F
	jr c, .doubles
	call InitPartyMenuBGPal7
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, PAL_BATTLE_BG_ENEMY_HP
	rst ByteFill
	hlcoord 0, 4, wAttrmap
	lb bc, 8, 9
	ld a, PAL_BATTLE_BG_PLAYER
	call FillBoxCGB
	hlcoord 11, 0, wAttrmap
	lb bc, 7, 9
	ld a, PAL_BATTLE_BG_ENEMY
	call FillBoxCGB
	hlcoord 0, 0, wAttrmap
	lb bc, 4, 10
	ld a, PAL_BATTLE_BG_ENEMY_HP
	call FillBoxCGB
	hlcoord 10, 7, wAttrmap
	lb bc, 5, 10
	ld a, PAL_BATTLE_BG_PLAYER_HP
	call FillBoxCGB
	hlcoord 10, 11, wAttrmap
	lb bc, 1, 9
	ld a, PAL_BATTLE_BG_EXP
	call FillBoxCGB
	hlcoord 0, 12, wAttrmap
	ld bc, 6 * SCREEN_WIDTH
	ld a, PAL_BATTLE_BG_TEXT
	rst ByteFill
.object_pals
	ld hl, BattleObjectPals
	ld de, wOBPals1 palette PAL_BATTLE_OB_GRAY
	ld bc, 6 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	farcall AbilityPopupAttrs
	ldh a, [hDoublesScreen]
	add a ; DOUBLES_NO_WAIT_F
	ret c
	jmp ApplyAttrmap

; Double battles: the four pics, four HP boxes and their palettes, see engine/battle/doubles_screen.asm.
.doubles
	farcall DoublesBuildAttrmap
	jr .object_pals

_CGB_DoublesBattleColors:
; BG palettes: 0 P1, 1 E1, 2 E1's HP, 3 P1's HP, 4 E2's HP, 5 P2, 6 E2, 7 P2's HP (and the
; text). The triples and raid layouts: six pics and two shared HP box palettes
; (DoublesSetBGPalette.Kinds). OBJ palettes 0-1: the loaded enemy and player battlers, as in singles.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld de, wBGPals1
	ld b, 0
.loop
	call DoublesSetBGPalette
	inc b
	ld a, b
	cp PAL_BATTLE_BG_TEXT + 1
	jr nz, .loop
	pop af
	ldh [rSVBK], a
	ld de, wOBPals1
	call SetBattlePal_Enemy
	call SetBattlePal_Player
	ld a, SCGB_BATTLE_COLORS
	ld [wDefaultSGBLayout], a
	call ApplyPals
	jr _CGB_FinishBattleScreenLayout.doubles

DoublesSetBGPalette:
; Double battles: BG palette b's colors (a pic's or an HP box's) at de, which is advanced past
; them. WRAMX bank BANK(wBGPals1) must be selected. Preserves b.
	assert BANK(wDoublesSlotPals) == BANK(wBGPals1)
	push bc
	ldh a, [hDoublesScreen]
	and DOUBLES_LAYOUT_MASK
	assert DOUBLES_LAYOUT_TRIPLES == 4 && DOUBLES_LAYOUT_RAID == 8
	add a ; * 8 palettes
	add b
	ld c, a
	ld b, 0
	ld hl, .Kinds
	add hl, bc
	ld a, [hl]
	ld c, a
	and $3f
	bit 6, c
	jr nz, .hud
	bit 7, c
	jr nz, .hp
	; the pic's palette (wDoublesSlotPals)
	ld hl, wDoublesSlotPals
	ld bc, 1 palettes
	rst AddNTimes
	ld c, 1 palettes
.copy
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .copy
	pop bc
	ret

.hp
	ld hl, wDoublesHPPals
	ld c, a
	add hl, bc
	ld a, [hl]
	call SetBattlePal_HP
	pop bc
	ret

.hud
; a = 0: white, green, yellow, black; 1: white, red, red, black
	push de
	and a
	ld hl, HPBarPals + HP_GREEN * 4 + 2
	ld de, HPBarPals + HP_YELLOW * 4 + 2
	jr z, .got_colors
	ld hl, HPBarPals + HP_RED * 4 + 2
	ld d, h
	ld e, l
.got_colors
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld a, [de]
	inc de
	ld l, a
	ld a, [de]
	ld h, a
	pop de
	ld a, LOW(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, HIGH(PALRGB_WHITE)
	ld [de], a
	inc de
	ld a, b
	ld [de], a
	inc de
	ld a, c
	ld [de], a
	inc de
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	inc de
	xor a
	ld [de], a
	inc de
	ld [de], a
	inc de
	pop bc
	ret

.Kinds:
; a slot's pic palette, $80 | a slot's HP box palette, or $40 | a shared HP box palette (0, 1)
	db BATTLER_SLOT_P1        ; PAL_BATTLE_BG_PLAYER
	db BATTLER_SLOT_E1        ; PAL_BATTLE_BG_ENEMY
	db $80 | BATTLER_SLOT_E1  ; PAL_BATTLE_BG_ENEMY_HP
	db $80 | BATTLER_SLOT_P1  ; PAL_BATTLE_BG_PLAYER_HP
	db $80 | BATTLER_SLOT_E2  ; PAL_BATTLE_BG_EXP
	db BATTLER_SLOT_P2        ; PAL_BATTLE_BG_5
	db BATTLER_SLOT_E2        ; PAL_BATTLE_BG_6
	db $80 | BATTLER_SLOT_P2  ; PAL_BATTLE_BG_TEXT
	; DOUBLES_LAYOUT_TRIPLES (TriplesSlotGeometry)
	db BATTLER_SLOT_P1        ; PAL_BATTLE_BG_PLAYER
	db BATTLER_SLOT_E1        ; PAL_BATTLE_BG_ENEMY
	db BATTLER_SLOT_P2        ; PAL_BATTLE_BG_ENEMY_HP
	db BATTLER_SLOT_P3        ; PAL_BATTLE_BG_PLAYER_HP
	db BATTLER_SLOT_E2        ; PAL_BATTLE_BG_EXP
	db BATTLER_SLOT_E3        ; PAL_BATTLE_BG_5
	db $40 | 0                ; PAL_BATTLE_BG_HUD_1
	db $40 | 1                ; PAL_BATTLE_BG_HUD_2
	; DOUBLES_LAYOUT_RAID (RaidSlotGeometry)
	db BATTLER_SLOT_P1        ; PAL_BATTLE_BG_PLAYER
	db RAID_BOSS_SLOT         ; PAL_BATTLE_BG_ENEMY
	db BATTLER_SLOT_P2        ; PAL_BATTLE_BG_ENEMY_HP
	db BATTLER_SLOT_P3        ; PAL_BATTLE_BG_PLAYER_HP
	db BATTLER_SLOT_E1        ; PAL_BATTLE_BG_EXP
	db BATTLER_SLOT_E3        ; PAL_BATTLE_BG_5
	db $40 | 0                ; PAL_BATTLE_BG_HUD_1
	db $40 | 1                ; PAL_BATTLE_BG_HUD_2

DoublesGetPicPalette::
; Double battles: the palette of the pic of the battler loaded in area a (0: the player's,
; 1: the enemy's) at de (in WRAMX bank BANK(wBGPals1)).
	and a
	jr nz, .enemy
	call GetBattlemonBackpicPalettePointer
	jmp LoadPalette_White_Col1_Col2_Black
.enemy
	call GetEnemyFrontpicPalettePointer
	jmp LoadPalette_White_Col1_Col2_Black

DoublesSetHPPalette::
; Double battles: BG palette c = HP palette a (HP_*), in wBGPals1 and wBGPals2 (shown at once).
	push af
	ld hl, wBGPals1
	ld b, 0
	ld a, c
	ld c, a
	sla c
	sla c
	sla c ; * 1 palettes
	add hl, bc
	ld d, h
	ld e, l
	pop af
	push af
	push de
	call SetBattlePal_HP
	pop de
	ld hl, wBGPals2 - wBGPals1
	add hl, de
	ld d, h
	ld e, l
	pop af
	call SetBattlePal_HP
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

InitPartyMenuBGPal7:
	ld hl, PartyMenuBGPalette
	ld de, wBGPals1 palette 7
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	jmp FarCopyWRAM

_CGB_PokegearPals:
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .male
	ld hl, FemalePokegearPals
	jr .got_pals

.male
	ld hl, MalePokegearPals
.got_pals
	ld de, wBGPals1
	ld bc, 6 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ld hl, PokegearOBPals
	ld de, wOBPals1
	ld bc, 2 palettes
	call FarCopyColorWRAM
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_StatsScreenHPPals:
	ld de, wBGPals1
	ld a, [wCurHPPal]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, HPBarPals
	add hl, bc
	call LoadPalette_White_Col1_Col2_Black ; hp palette
	ld a, [wCurPartySpecies]
	ld bc, wTempMonDVs
	call GetPlayerOrMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black ; mon palette
	ld hl, ExpBarPalette
	call LoadPalette_White_Col1_Col2_Black ; exp palette
	ld hl, StatsScreenPagePals
	ld de, wBGPals1 palette 3
	ld bc, 5 palettes ; pink, green, blue, and orange page palettes; the nature palette
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call WipeAttrmap

	hlcoord 0, 0, wAttrmap
	lb bc, 8, SCREEN_WIDTH
	ld a, $1 ; mon palette
	call FillBoxCGB

	hlcoord 10, 16, wAttrmap
	ld bc, 10
	ld a, $2 ; exp palette
	rst ByteFill

	hlcoord 11, 5, wAttrmap
	lb bc, 2, 2
	ld a, $3 ; pink page palette
	call FillBoxCGB

	hlcoord 13, 5, wAttrmap
	lb bc, 2, 2
	ld a, $4 ; green page palette
	call FillBoxCGB

	hlcoord 15, 5, wAttrmap
	lb bc, 2, 2
	ld a, $4 ; the green page palette's second colour (StatsScreen_PageIndicators)
	call FillBoxCGB

	hlcoord 17, 5, wAttrmap
	lb bc, 2, 2
	ld a, $3 ; the pink page palette's second colour (StatsScreen_PageIndicators)
	call FillBoxCGB

	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

StatsScreenPagePals:
INCLUDE "gfx/stats/pages.pal"

StatsScreenPals:
INCLUDE "gfx/stats/stats.pal"

_CGB_CatchCard:
; The catch card (engine/pokemon/catch_card.asm): 0 the raised stat (blue), 1 the picture,
; 2 the lowered stat (red), 3 text on the card, 4 the stars, the shiny mark and the rows'
; icons, 5 the white text box, 6 the ball's picture (CatchCard_Show loads its colours), 7 the
; title bar. CatchCardGradient needs them in this order: LCDMenuGradient writes 1, 3, 4 and 6
; together, and 0, 2 and 7, which row 10 has alone.
	ld de, wBGPals1
	ld hl, CatchCardPals
	call LoadHLPaletteIntoDE
	push hl
	ld a, [wCurPartySpecies]
	ld bc, wTempMonDVs
	call GetPlayerOrMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	pop hl
	ld c, 6 palettes
	call LoadHLBytesIntoDE

	hlcoord 0, 0, wAttrmap
	ld bc, 2 * SCREEN_WIDTH
	ld a, $7 ; title bar
	rst ByteFill
	ld bc, 12 * SCREEN_WIDTH
	ld a, $3 ; the card
	rst ByteFill
	ld bc, 4 * SCREEN_WIDTH
	ld a, $5 ; text box
	rst ByteFill

	hlcoord 0, 2, wAttrmap
	lb bc, 7, 7
	ld a, $1 ; picture
	call FillBoxCGB

	hlcoord 18, 3, wAttrmap
	ld [hl], $4 ; shiny mark
	hlcoord 8, 8, wAttrmap
	ld bc, 5
	ld a, $4 ; stars
	rst ByteFill

	hlcoord 16, 6, wAttrmap
	lb bc, 3, 3
	ld a, VRAM_BANK_1 | $6 ; the ball
	call FillBoxCGB

	hlcoord 0, 9, wAttrmap
	lb bc, 5, 2
	ld a, $4 ; the rows' icons
	call FillBoxCGB

	hlcoord 0, 10, wAttrmap
	ld bc, 8
	xor a ; raised stat
	rst ByteFill
	ld bc, SCREEN_WIDTH - 8
	ld a, $2 ; lowered stat
	rst ByteFill

	farcall CatchCardGradient
	jmp ApplyAttrmap ; (CatchCard_Show shows the palettes, once everything else is on the screen)

CatchCardPals::
INCLUDE "gfx/catch_card/catch_card.pal"

_CGB_PokedexEntry:
; The Pokédex palettes, with the top row (the page tabs) in VRAM bank 1. The attributes stay
; in wAttrmap and the palettes in wBGPals1 and wOBPals1: Pokedex_ShowPage shows them with
; the page's tiles.
	ld a, VRAM_BANK_1
	jr _CGB_Pokedex.Load

_CGB_Pokedex:
	xor a
	call .Load
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.Load:
; the palettes and wAttrmap, with a for the top row
	push af
	ld de, wBGPals1
	ld a, PREDEFPAL_POKEDEX
	call GetPredefPal
	call LoadHLPaletteIntoDE ; dex interface palette
	ld a, [wCurPartySpecies]
	cp $ff
	jr nz, .is_pokemon
	ld hl, PokedexQuestionMarkPalette
	call LoadHLPaletteIntoDE ; green question mark palette
	jr .got_palette

.is_pokemon
	call GetMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black ; mon palette
.got_palette
	call WipeAttrmap
	hlcoord 1, 1, wAttrmap
	lb bc, 7, 7
	ld a, $1 ; green question mark palette
	call FillBoxCGB
	pop af
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH
	rst ByteFill
	call InitPartyMenuOBPals
	ld hl, PokedexCursorPalette
	ld de, wOBPals1 palette 7 ; green cursor palette
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	jmp FarCopyWRAM

_CGB_PokedexList:
; The Pokedex's main screen (engine/pokedex/pokedex_list.asm): 0 the black bars, 1 the picture
; ([wCurPartySpecies], -1 for the question mark), 2-6 the grid's columns of icons (the grid's tint,
; black; the rows' colours are set as the screen is drawn), 7 the panel's black text on its background colour.
	ld de, wBGPals1
	ld hl, .BarPalette
	call LoadHLPaletteIntoDE
	call .PicPalette
	ld b, 5
.icon_palette
	push bc
	ld hl, .IconPalette
	call LoadHLPaletteIntoDE
	pop bc
	dec b
	jr nz, .icon_palette
	ld hl, .TextPalette
	call LoadHLPaletteIntoDE

	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, $7 ; text
	rst ByteFill
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH
	xor a ; the title bar
	rst ByteFill
	hlcoord 0, SCREEN_HEIGHT - 1, wAttrmap
	ld bc, SCREEN_WIDTH
	xor a ; the button bar
	rst ByteFill
	hlcoord 0, 1, wAttrmap
	lb bc, 7, 7
	ld a, $1 ; the picture
	call FillBoxCGB
	; the grid: its tinted background is colour 0 of the icon palettes, in VRAM bank 1
	hlcoord 0, 8, wAttrmap
	ld bc, 3 * 3 * SCREEN_WIDTH
	ld a, VRAM_BANK_1 | $2
	rst ByteFill
	; three tile rows of five two-tile icons, a palette per column
	hlcoord 3, 8, wAttrmap
	ld b, 3 * 3
.grid_row
	ld a, VRAM_BANK_1 | $2
	ld c, 5
.grid_cell
	ld [hli], a
	ld [hli], a
	inc hl
	inc a
	dec c
	jr nz, .grid_cell
	ld de, SCREEN_WIDTH - 5 * 3
	add hl, de
	dec b
	jr nz, .grid_row

	; the grid's lines: the panel's palette (its gray and white)
	hlcoord 0, 8, wAttrmap
	ld bc, SCREEN_WIDTH
	ld a, VRAM_BANK_1 | $7
	rst ByteFill
	hlcoord 2, 11, wAttrmap
	ld bc, 5 * 3 + 1
	rst ByteFill
	hlcoord 2, 14, wAttrmap
	ld bc, 5 * 3 + 1
	rst ByteFill
	hlcoord 2, 9, wAttrmap
	ld b, 3 * 3 - 1
.line_row
	ld c, 5 + 1
.line_col
	ld [hl], a
	inc hl
	inc hl
	inc hl
	dec c
	jr nz, .line_col
	inc hl
	inc hl
	dec b
	jr nz, .line_row

	; the bars beside the grid, with its edges: the black bars' palette
	hlcoord 0, 8, wAttrmap
	ld b, 3 * 3
	ld a, VRAM_BANK_1 | $0
.side_row
rept 3
	ld [hli], a
endr
	ld de, SCREEN_WIDTH - 2 * 3
	add hl, de
rept 3
	ld [hli], a
endr
	dec b
	jr nz, .side_row

	; the highlights: along the panel's top and down its left, and the left bar's last tile
	hlcoord 7, 1, wAttrmap
	ld bc, SCREEN_WIDTH - 7
	rst ByteFill
	hlcoord 7, 2, wAttrmap
	ld de, SCREEN_WIDTH
	ld b, 6
.panel_left
	ld [hl], a
	add hl, de
	dec b
	jr nz, .panel_left
	hlcoord 0, SCREEN_HEIGHT - 1, wAttrmap
	ld [hl], a

	call InitPartyMenuOBPals
	ld hl, .CursorPalette
	ld de, wOBPals1 palette 7
	call LoadHLPaletteIntoDE
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.BarPalette:
; the Pokedex's own palette, with the red of this screen's panel
	RGB 31, 31, 31
	RGB 31, 20, 10
	RGB 30, 10, 06
	RGB 00, 00, 00

.CursorPalette:
; the cursor's arrow (red) and the scroll marker (white, black)
	RGB 31, 31, 31
	RGB 28, 05, 05
	RGB 31, 31, 31
	RGB 00, 00, 00

.PicPalette:
; de = the picture's palette in a palette buffer
	ld a, [wCurPartySpecies]
	cp $ff
	jr nz, .is_pokemon
	ld hl, PokedexQuestionMarkPalette
	jmp LoadHLPaletteIntoDE
.is_pokemon
	call GetMonPalettePointer
	jmp LoadPalette_White_Col1_Col2_Black

.IconPalette:
; the grid's background (colour 0 of every icon), an icon's two colours (set row by row), black
	RGB 31, 31, 31
	RGB 31, 31, 31
	RGB 31, 31, 31
	RGB 00, 00, 00

.TextPalette:
; the panel beside the picture. The Pokedex's font is white on black: here colour 0 is the
; text and colour 3 the panel's background
	RGB 00, 00, 00
	RGB 20, 20, 20 ; the grid's lines
	RGB 31, 31, 31 ; ... and the white around them
	RGB 30, 10, 06 ; the red of this screen's bars (.BarPalette)

LoadPokedexListPicPalette::
; The picture's palette alone, in both palette buffers.
	ld de, wBGPals1 palette 1
	call _CGB_PokedexList.PicPalette
	ld de, wBGPals2 palette 1
	call _CGB_PokedexList.PicPalette
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

PokedexQuestionMarkPalette:
INCLUDE "gfx/pokedex/question_mark.pal"

PokedexCursorPalette:
INCLUDE "gfx/pokedex/cursor.pal"

_CGB_BillsPC:
	farcall GetBoxTheme
BillsPC_PreviewTheme:
	; hl = BillsPC_ThemePals + a * 4 * 2
	ld h, 0
	ld l, a
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, BillsPC_ThemePals
	add hl, de
	; Load palettes
	ld de, wBGPals1
	push hl
	ld c, 2 * 2
	call LoadHLBytesIntoDE
	pop hl
	ld c, 2 * 2
	call LoadHLBytesIntoDE
	push hl
	ld hl, wBGPals1 palette 0
	ld c, 1 * 2
	call LoadHLBytesIntoDE
	pop hl
	ld c, 2 * 2
	call LoadHLBytesIntoDE
	ld hl, BillsPC_WhitePalette
	call LoadHLPaletteIntoDE
	ld hl, wBGPals1 palette 0
	ld de, wBGPals1 palette 3
	ld c, 1 * 2
	call LoadHLBytesIntoDE
	ld a, [wBillsPC_ApplyThemePals]
	and a
	jr nz, .apply_pals
	ld de, wOBPals1 palette 1
	ld hl, BillsPC_CursorPalette
	push hl
	call LoadHLPaletteIntoDE
	pop hl
	push hl
	call LoadHLPaletteIntoDE
	pop hl
	ld de, wOBPals1 palette 5
	push hl
	call LoadHLPaletteIntoDE
	pop hl
	ld de, wOBPals1 palette 3
	call LoadHLPaletteIntoDE
	ld hl, BillsPC_ItemPalette
	ld de, wOBPals1 palette 0
	call LoadHLPaletteIntoDE
	ld hl, BillsPC_PackPalette
	ld de, wOBPals1 palette 4
	call LoadHLPaletteIntoDE
	ld hl, BillsPC_WhitePalette
	ld de, wOBPals1 palette 6
	jmp LoadHLPaletteIntoDE
.apply_pals
	farjp BillsPC_SetPals

.GetMonPalette:
	ld bc, wTempMonDVs
	call GetPlayerOrMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black
.GotPalette:
	call WipeAttrmap
	hlcoord 1, 4, wAttrmap
	lb bc, 7, 7
	ld a, $1 ; mon palette
	call FillBoxCGB
	call InitPartyMenuOBPals
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_PokedexUnownMode:
	ld de, wBGPals1
	ld a, PREDEFPAL_POKEDEX
	call GetPredefPal
	call LoadHLPaletteIntoDE
	ld a, [wCurPartySpecies]
	call GetMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	call WipeAttrmap
	hlcoord 7, 5, wAttrmap
	lb bc, 7, 7
	ld a, $1 ; mon palette
	call FillBoxCGB
	call InitPartyMenuOBPals
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_SlotMachine:
	ld hl, SlotMachinePals
	ld de, wBGPals1
	ld bc, 16 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call WipeAttrmap
	hlcoord 0, 2, wAttrmap
	lb bc, 10, 3
	ld a, $2 ; "3" palette
	call FillBoxCGB
	hlcoord 17, 2, wAttrmap
	lb bc, 10, 3
	ld a, $2 ; "3" palette
	call FillBoxCGB
	hlcoord 0, 4, wAttrmap
	lb bc, 6, 3
	ld a, $3 ; "2" palette
	call FillBoxCGB
	hlcoord 17, 4, wAttrmap
	lb bc, 6, 3
	ld a, $3 ; "2" palette
	call FillBoxCGB
	hlcoord 0, 6, wAttrmap
	lb bc, 2, 3
	ld a, $4 ; "1" palette
	call FillBoxCGB
	hlcoord 17, 6, wAttrmap
	lb bc, 2, 3
	ld a, $4 ; "1" palette
	call FillBoxCGB
	hlcoord 4, 2, wAttrmap
	lb bc, 2, 12
	ld a, $1 ; Vileplume palette
	call FillBoxCGB
	hlcoord 3, 2, wAttrmap
	lb bc, 10, 1
	ld a, $1 ; lights palette
	call FillBoxCGB
	hlcoord 16, 2, wAttrmap
	lb bc, 10, 1
	ld a, $1 ; lights palette
	call FillBoxCGB
	hlcoord 0, 12, wAttrmap
	ld bc, 6 * SCREEN_WIDTH
	ld a, $7 ; text palette
	rst ByteFill
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_BetaTitleScreen:
	ld hl, PalPacket_BetaTitleScreen
	call CopyFourPalettes
	call WipeAttrmap
	ld de, wOBPals1
	ld a, PREDEFPAL_PACK
	call GetPredefPal
	call LoadHLPaletteIntoDE
	hlcoord 0, 6, wAttrmap
	lb bc, 12, SCREEN_WIDTH
	ld a, $1
	call FillBoxCGB
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_GSIntro:
	ld b, 0
	ld hl, .Jumptable
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.Jumptable:
	dw .ShellderLaprasScene
	dw .JigglypuffPikachuScene
	dw .StartersCharizardScene

.ShellderLaprasScene:
	ld hl, .ShellderLaprasBGPalette
	ld de, wBGPals1
	call LoadHLPaletteIntoDE
	ld hl, .ShellderLaprasOBPals
	ld de, wOBPals1
	ld bc, 2 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	jmp WipeAttrmap

.ShellderLaprasBGPalette:
INCLUDE "gfx/intro/gs_shellder_lapras_bg.pal"

.ShellderLaprasOBPals:
INCLUDE "gfx/intro/gs_shellder_lapras_ob.pal"

.JigglypuffPikachuScene:
	ld de, wBGPals1
	ld a, PREDEFPAL_GS_INTRO_JIGGLYPUFF_PIKACHU_BG
	call GetPredefPal
	call LoadHLPaletteIntoDE

	ld de, wOBPals1
	ld a, PREDEFPAL_GS_INTRO_JIGGLYPUFF_PIKACHU_OB
	call GetPredefPal
	call LoadHLPaletteIntoDE
	jmp WipeAttrmap

.StartersCharizardScene:
	ld hl, PalPacket_Pack
	call CopyFourPalettes
	ld de, wOBPals1
	ld a, PREDEFPAL_GS_INTRO_STARTERS_TRANSITION
	call GetPredefPal
	call LoadHLPaletteIntoDE
	jmp WipeAttrmap

;_CGB_BetaPoker:
	;ld hl, BetaPokerPals
	;ld de, wBGPals1
	;ld bc, 5 palettes
	;ld a, BANK(wBGPals1)
	;call FarCopyWRAM
	;call ApplyPals
	;call WipeAttrmap
	;jmp ApplyAttrmap

_CGB_Diploma:
	ld hl, DiplomaPalettes
	ld de, wBGPals1
	ld bc, 16 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM

	ld hl, PalPacket_Diploma
	call CopyFourPalettes
	call WipeAttrmap
	jmp ApplyAttrmap

_CGB_MapPals:
	call LoadMapPals
	ld a, SCGB_MAPPALS
	ld [wDefaultSGBLayout], a
	ret

_CGB_PartyMenu:
	call InitPartyMenuBGPal7
	call InitPartyMenuOBPals
	farcall PartyCardsLoadPals
	farcall LoadPartyMonIconOBPals
	; with the LCD on, DrawPartyCards shows the attributes together with the tiles
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	ret nz
	jmp ApplyAttrmap

_CGB_Evolution:
	ld de, wBGPals1
	ld a, c
	and a
	jr z, .pokemon
	ld a, PREDEFPAL_BLACKOUT
	call GetPredefPal
	call LoadHLPaletteIntoDE
	jr .got_palette

.pokemon
	ld hl, wPartyMon1DVs
	ld bc, PARTYMON_STRUCT_LENGTH
	ld a, [wCurPartyMon]
	rst AddNTimes
	ld c, l
	ld b, h
	ld a, [wPlayerHPPal]
	call GetPlayerOrMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld hl, BattleObjectPals
	ld de, wOBPals1 palette PAL_BATTLE_OB_GRAY
	ld bc, 6 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM

.got_palette
	call WipeAttrmap
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_GSTitleScreen:
	ld hl, wBGPals1
	ld de, wBGPals1
	ld bc, 5 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ld hl, wOBPals1
	ld de, wOBPals1
	ld bc, 2 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	ld a, SCGB_DIPLOMA
	ld [wDefaultSGBLayout], a
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_Unused0D:
	ld hl, PalPacket_Diploma
	call CopyFourPalettes
	call WipeAttrmap
	jmp ApplyAttrmap

_CGB_UnownPuzzle:
	ld hl, PalPacket_UnownPuzzle
	call CopyFourPalettes
	ld de, wOBPals1
	ld a, PREDEFPAL_UNOWN_PUZZLE
	call GetPredefPal
	call LoadHLPaletteIntoDE
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld hl, wOBPals1
	ld a, LOW(palred 31 + palgreen 0 + palblue 0)
	ld [hli], a
	ld [hl], HIGH(palred 31 + palgreen 0 + palblue 0)
	pop af
	ldh [rSVBK], a
	call WipeAttrmap
	jmp ApplyAttrmap

_CGB_TrainerCard:
	ld de, wBGPals1
	call GetPlayerColor ; the player
	call LoadPalette_White_Col1_Col2_Black
	ld a, FALKNER ; KRIS
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, BUGSY
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, WHITNEY
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, MORTY
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, CHUCK
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, JASMINE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, PRYCE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld hl, .BadgePalettes
	ld bc, 8 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM

	; fill screen with Player palette for the card border
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, $0 ; player
	rst ByteFill
	; fill trainer sprite area with same-gender palette
	hlcoord 14, 1, wAttrmap
	lb bc, 7, 5
	ld a, $0 ; player
	call FillBoxCGB
	; top-right corner still uses the border's palette
	hlcoord 18, 1, wAttrmap
	ld [hl], $1
	hlcoord 3, 10, wAttrmap
	lb bc, 3, 3
	ld a, $1 ; falkner
	call FillBoxCGB
	hlcoord 7, 10, wAttrmap
	lb bc, 3, 3
	ld a, $2 ; bugsy
	call FillBoxCGB
	hlcoord 11, 10, wAttrmap
	lb bc, 3, 3
	ld a, $3 ; whitney
	call FillBoxCGB
	hlcoord 15, 10, wAttrmap
	lb bc, 3, 3
	ld a, $4 ; morty
	call FillBoxCGB
	hlcoord 3, 13, wAttrmap
	lb bc, 3, 3
	ld a, $5 ; chuck
	call FillBoxCGB
	hlcoord 7, 13, wAttrmap
	lb bc, 3, 3
	ld a, $6 ; jasmine
	call FillBoxCGB
	hlcoord 11, 13, wAttrmap
	lb bc, 3, 3
	ld a, $7 ; pryce
	call FillBoxCGB
	; clair uses kris's palette
	ld a, 1;[wPlayerGender]
	and a
	push af
	jr z, .got_gender3
	hlcoord 15, 13, wAttrmap
	lb bc, 3, 3
	ld a, $1
	call FillBoxCGB
.got_gender3
	pop af
	ld c, $0
	jr nz, .got_gender4
	inc c
.got_gender4
	ld a, c
	hlcoord 18, 1, wAttrmap
	ld [hl], a
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.BadgePalettes:
INCLUDE "gfx/trainer_card/johto_badges.pal"

_CGB_TrainerCardKanto:
	ld de, wBGPals1
	call GetPlayerColor ; the player (MISTY shares this palette)
	call LoadPalette_White_Col1_Col2_Black
	ld a, FALKNER ; KRIS
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, BROCK
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, LT_SURGE ; ERIKA
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, JANINE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, SABRINA
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, BLAINE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, BLUE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld hl, .BadgePalettes
	ld bc, 8 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM

	; fill screen with Player palette for the card border
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, $0 ; player
	rst ByteFill
	; fill trainer sprite area
	hlcoord 14, 1, wAttrmap
	lb bc, 7, 5
	ld a, $0 ; player
	call FillBoxCGB
	hlcoord 3, 10, wAttrmap
	lb bc, 3, 3
	ld a, $2 ; brock
	call FillBoxCGB
	hlcoord 7, 10, wAttrmap
	lb bc, 3, 3
	xor a ; misty / chris
	call FillBoxCGB
	hlcoord 11, 10, wAttrmap
	lb bc, 3, 3
	ld a, $3 ; lt.surge / erika
	call FillBoxCGB
	hlcoord 15, 10, wAttrmap
	lb bc, 3, 3
	ld a, $3 ; erika / lt.surge
	call FillBoxCGB
	hlcoord 3, 13, wAttrmap
	lb bc, 3, 3
	ld a, $4 ; janine
	call FillBoxCGB
	hlcoord 7, 13, wAttrmap
	lb bc, 3, 3
	ld a, $5 ; sabrina
	call FillBoxCGB
	hlcoord 11, 13, wAttrmap
	lb bc, 3, 3
	ld a, $6 ; blaine
	call FillBoxCGB
	hlcoord 15, 13, wAttrmap
	lb bc, 3, 3
	ld a, $7 ; blue
	call FillBoxCGB
	; top-right corner still uses the border's palette
	ld a, [wPlayerGender]
	and a
	ld a, $1 ; kris
	jr z, .got_gender3
	xor a ; chris
.got_gender3
	hlcoord 18, 1, wAttrmap
	ld [hl], a
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.BadgePalettes:
INCLUDE "gfx/trainer_card/kanto_badges.pal"


_CGB_TrainerCardHoenn:
	ld de, wBGPals1
	call GetPlayerColor ; the player
	call LoadPalette_White_Col1_Col2_Black
	ld a, FALKNER ; KRIS
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, BROCK
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, LT_SURGE ; ERIKA
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, JANINE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, SABRINA
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, BLAINE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, BLUE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld hl, .HoennBadgePalettes
	ld bc, 8 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM

	; fill screen with Player palette for the card border
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, $0 ; player
	rst ByteFill
	; fill trainer sprite area
	hlcoord 14, 1, wAttrmap
	lb bc, 7, 5
	ld a, $0 ; player
	call FillBoxCGB
	hlcoord 3, 10, wAttrmap
	lb bc, 3, 3
	ld a, $2 ; brock
	call FillBoxCGB
	hlcoord 7, 10, wAttrmap
	lb bc, 3, 3
	xor a ; misty / chris
	call FillBoxCGB
	hlcoord 11, 10, wAttrmap
	lb bc, 3, 3
	ld a, $3 ; lt.surge / erika
	call FillBoxCGB
	hlcoord 15, 10, wAttrmap
	lb bc, 3, 3
	ld a, $3 ; erika / lt.surge
	call FillBoxCGB
	hlcoord 3, 13, wAttrmap
	lb bc, 3, 3
	ld a, $4 ; janine
	call FillBoxCGB
	hlcoord 7, 13, wAttrmap
	lb bc, 3, 3
	ld a, $5 ; sabrina
	call FillBoxCGB
	hlcoord 11, 13, wAttrmap
	lb bc, 3, 3
	ld a, $6 ; blaine
	call FillBoxCGB
	hlcoord 15, 13, wAttrmap
	lb bc, 3, 3
	ld a, $7 ; blue
	call FillBoxCGB
	; top-right corner still uses the border's palette
	ld a, [wPlayerGender]
	and a
	ld a, $1 ; kris
	jr z, .got_gender3
	xor a ; chris
.got_gender3
	hlcoord 18, 1, wAttrmap
	ld [hl], a
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.HoennBadgePalettes:
INCLUDE "gfx/trainer_card/hoenn_badges.pal"


_CGB_MoveList:
	ld de, wBGPals1
	ld a, PREDEFPAL_GOLDENROD
	call GetPredefPal
	call LoadHLPaletteIntoDE
	ld a, [wPlayerHPPal]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, HPBarPals
	add hl, bc
	call LoadPalette_White_Col1_Col2_Black
	call WipeAttrmap
	hlcoord 11, 1, wAttrmap
	lb bc, 2, 9
	ld a, $1
	call FillBoxCGB
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_BetaPikachuMinigame:
	ld hl, PalPacket_BetaPikachuMinigame
	call CopyFourPalettes
	call WipeAttrmap
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_PokedexSearchOption:
	ld de, wBGPals1
	ld a, PREDEFPAL_POKEDEX
	call GetPredefPal
	call LoadHLPaletteIntoDE
	call WipeAttrmap
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_PackPals:
; pack pals
	ld a, [wBattleType]
	cp BATTLETYPE_TUTORIAL
	jr z, .tutorial_male

	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .tutorial_male

	ld hl, .KrisPackPals
	jr .got_gender

.tutorial_male
	ld hl, .ChrisPackPals

.got_gender
	ld de, wBGPals1
	ld bc, 6 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call WipeAttrmap
	hlcoord 0, 0, wAttrmap
	lb bc, 1, SCREEN_WIDTH
	ld a, $1
	call FillBoxCGB
	hlcoord 7, 2, wAttrmap
	lb bc, 9, 1
	ld a, $3
	call FillBoxCGB
	hlcoord 0, 3, wAttrmap
	lb bc, 3, 7
	ld a, $1
	call FillBoxCGB
	farcall PackItemPictureAttrs
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.ChrisPackPals:
INCLUDE "gfx/pack/pack.pal"

.KrisPackPals:
INCLUDE "gfx/pack/pack_f.pal"

_CGB_Pokepic:
	call _CGB_MapPals
	ld de, SCREEN_WIDTH
	hlcoord 0, 0, wAttrmap
	ld a, [wMenuBorderTopCoord]
.loop
	and a
	jr z, .found_top
	dec a
	add hl, de
	jr .loop

.found_top
	ld a, [wMenuBorderLeftCoord]
	ld e, a
	ld d, 0
	add hl, de
	ld a, [wMenuBorderTopCoord]
	ld b, a
	ld a, [wMenuBorderBottomCoord]
	inc a
	sub b
	ld b, a
	ld a, [wMenuBorderLeftCoord]
	ld c, a
	ld a, [wMenuBorderRightCoord]
	sub c
	inc a
	ld c, a
	ld a, PAL_BG_GRAY
	call FillBoxCGB
	jmp ApplyAttrmap

_CGB_MagnetTrain: ; unused
	ld hl, PalPacket_MagnetTrain
	call CopyFourPalettes
	call WipeAttrmap
	hlcoord 0, 4, wAttrmap
	lb bc, 10, SCREEN_WIDTH
	ld a, PAL_BG_GREEN
	call FillBoxCGB
	hlcoord 0, 6, wAttrmap
	lb bc, 6, SCREEN_WIDTH
	ld a, PAL_BG_RED
	call FillBoxCGB
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_GamefreakLogo:
	ld de, wBGPals1
	ld a, PREDEFPAL_GAMEFREAK_LOGO_BG
	call GetPredefPal
	call LoadHLPaletteIntoDE
	ld hl, .GamefreakDittoPalette
	ld de, wOBPals1
	call LoadHLPaletteIntoDE
	ld hl, .GamefreakDittoPalette
	ld de, wOBPals1 palette 1
	call LoadHLPaletteIntoDE
	call WipeAttrmap
	call ApplyAttrmap
	jmp ApplyPals

.GamefreakDittoPalette:
INCLUDE "gfx/splash/ditto.pal"

_CGB_PlayerOrMonFrontpicPals:
	ld de, wBGPals1
	ld a, [wCurPartySpecies]
	ld bc, wTempMonDVs
	call GetPlayerOrMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	call WipeAttrmap
	call ApplyAttrmap
	jmp ApplyPals

_CGB_TradeTube:
	ld hl, PalPacket_TradeTube
	call CopyFourPalettes
	ld hl, PartyMenuOBPals
	ld de, wOBPals1
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	ld de, wOBPals1 palette 7
	ld a, PREDEFPAL_TRADE_TUBE
	call GetPredefPal
	call LoadHLPaletteIntoDE
	jmp WipeAttrmap

_CGB_TrainerOrMonFrontpicPals:
	ld de, wBGPals1
	ld a, [wCurPartySpecies]
	ld bc, wTempMonDVs
	call GetFrontpicPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	call WipeAttrmap
	call ApplyAttrmap
	jmp ApplyPals

_CGB_MysteryGift:
	ld hl, .MysteryGiftPalettes
	ld de, wBGPals1
	ld bc, 2 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call ApplyPals
	call WipeAttrmap
	hlcoord 3, 7, wAttrmap
	lb bc, 8, 14
	ld a, $1
	call FillBoxCGB
	hlcoord 1, 5, wAttrmap
	lb bc, 1, 18
	ld a, $1
	call FillBoxCGB
	hlcoord 1, 16, wAttrmap
	lb bc, 1, 18
	ld a, $1
	call FillBoxCGB
	hlcoord 0, 0, wAttrmap
	lb bc, 17, 2
	ld a, $1
	call FillBoxCGB
	hlcoord 18, 5, wAttrmap
	lb bc, 12, 1
	ld a, $1
	call FillBoxCGB
	jmp ApplyAttrmap

.MysteryGiftPalettes:
INCLUDE "gfx/mystery_gift/mystery_gift.pal"

_CGB_Plain:
	ld b, 8
	ld de, wBGPals1
.loop
	ld hl, Gen1DiplomaPalette
	call LoadHLPaletteIntoDE
	dec b
	jr nz, .loop

	; de == wOBPals1
	ld hl, PokegearOBPals
	ld c, 8 palettes
	call LoadHLBytesIntoDE

	call WipeAttrmap
	jmp ApplyAttrmap

Gen1DiplomaPalette:
INCLUDE "gfx/diploma/plain.pal" ; todo: replace this polished port

PokegearOBPals:
INCLUDE "gfx/icons/icons.pal" ; todo: replace this polished port

