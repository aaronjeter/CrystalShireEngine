; credits page data (data/credits_pages.asm): a page is its first row, then
; lines and headings (shown in the heading color; each is followed by an empty
; row), extra gaps and specials, then CREDITS_PAGE_END
DEF CREDITS_PAGE_END  EQU $ff
DEF CREDITS_GAP       EQU $fe ; one more empty row
DEF CREDITS_COPYRIGHT EQU $fd ; the original game's copyright lines (5 rows)
DEF CREDITS_THE_END   EQU $fc ; the "The End" graphic (2 rows)
DEF CREDITS_HEADING_F EQU 7   ; set in a line's column byte
DEF NUM_CREDITS_PAGES EQU 12

MACRO credits_page
; first row
	db \1
ENDM

MACRO credits_line
; text, centered
	assert CHARLEN(\1) <= SCREEN_WIDTH
	db (SCREEN_WIDTH - CHARLEN(\1)) / 2
	db \1, "@"
ENDM

MACRO credits_heading
; text, centered, in the heading color
	assert CHARLEN(\1) <= SCREEN_WIDTH
	db (SCREEN_WIDTH - CHARLEN(\1)) / 2 | 1 << CREDITS_HEADING_F
	db \1, "@"
ENDM


SECTION "Credits", ROMX

Credits::
; Show the credits pages: A turns the page, and the last page ("The End")
; ends them. b = wStatusFlags from before this Hall of Fame entry: if the Hall
; of Fame had been entered before, B skips to the last page.
	xor a
	bit STATUSFLAGS_HALL_OF_FAME_F, b
	jr z, .first_time
	inc a
.first_time
	ld [wCreditsTimer], a ; nonzero: B skips
	xor a
	ld [wCreditsPos], a ; page
	ldh [hMapAnims], a
	ldh [hSCX], a
	ldh [hSCY], a

	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites

	ld de, CopyrightGFX
	ld hl, vTiles2 tile COPYRIGHT_TILE
	lb bc, BANK(CopyrightGFX), 29
	call Request2bpp

	ld de, TheEndGFX
	ld hl, vTiles2 tile $40
	lb bc, BANK(TheEndGFX), 16
	call Request2bpp

	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, CreditsPalettes
	ld de, wBGPals1
	ld bc, 2 palettes
	rst CopyBytes
	ld hl, CreditsPalettes
	ld de, wBGPals2
	ld bc, 2 palettes
	rst CopyBytes
	pop af
	ldh [rSVBK], a

	ld de, MUSIC_NONE
	call PlayMusic
	call DelayFrame
	ld de, MUSIC_POST_CREDITS
	call PlayMusic

.page
	call Credits_ShowPage
.wait
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	bit A_BUTTON_F, a
	jr nz, .next_page
	bit B_BUTTON_F, a
	jr z, .wait
	ld a, [wCreditsTimer]
	and a
	jr z, .wait
	ld a, [wCreditsPos]
	cp NUM_CREDITS_PAGES - 1
	jr z, .wait
	ld a, NUM_CREDITS_PAGES - 1
	jr .set_page

.next_page
	ld a, [wCreditsPos]
	inc a
	cp NUM_CREDITS_PAGES
	jmp z, ClearBGPalettes
.set_page
	ld [wCreditsPos], a
	jr .page

Credits_ShowPage:
; Draw page [wCreditsPos].
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, " "
	rst ByteFill
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	xor a
	rst ByteFill

	ld a, [wCreditsPos]
	ld e, a
	ld d, 0
	ld hl, CreditsPages
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
; hl = the start of the page's first row
	ld a, [de]
	inc de
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes

.item
	ld a, [de]
	inc de
	cp CREDITS_PAGE_END
	jr z, .done
	cp CREDITS_GAP
	jr z, .next_row
	cp CREDITS_COPYRIGHT
	jr z, .copyright
	cp CREDITS_THE_END
	jr z, .the_end
; a line: its column (with CREDITS_HEADING_F for a heading), then its text
	push hl
	bit CREDITS_HEADING_F, a
	jr z, .place
	push af
	push hl
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld bc, SCREEN_WIDTH
	ld a, 1
	rst ByteFill
	pop hl
	pop af
	res CREDITS_HEADING_F, a
.place
	ld c, a
	ld b, 0
	add hl, bc
	rst PlaceString
	inc de ; past the "@"
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
.next_row
	ld bc, SCREEN_WIDTH
	add hl, bc
	jr .item

.copyright
	push de
	push hl
	inc hl
	inc hl
	ld de, .CopyrightTiles
	call PlaceTileString
	pop hl
	pop de
	ld bc, SCREEN_WIDTH * 5
	add hl, bc
	jr .item

.the_end
	ld a, $40
	call .TheEndRow
	call .TheEndRow
	jr .item

.done
	call CopyTilemapAtOnce
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.TheEndRow:
; 8 tiles from tile a at column 6 of row hl; then the next row and tile
	push hl
	ld bc, 6
	add hl, bc
	ld c, 8
.the_end_loop
	ld [hli], a
	inc a
	dec c
	jr nz, .the_end_loop
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	ret

.CopyrightTiles:
; raw tiles of CopyrightGFX
	;    (C) 1  9  9  5 - 2  0  0  1     N  i  n  t  e  n  d  o
	db   $60,$61,$62,$63,$64,$65,$66,$67,$68,$69,$6a,$6b,$6c
	;    (C) 1  9  9  5 - 2  0  0  1    C  r  e  a  t  u  r  e  s     i  n  c .
	next $60,$61,$62,$63,$64,$65,$66,$6d,$6e,$6f,$70,$71,$72,  $7a,$7b,$7c
	;    (C) 1  9  9  5 - 2  0  0  1  G  A  M  E  F  R  E  A  K     i  n  c .
	next $60,$61,$62,$63,$64,$65,$66,$73,$74,$75,$76,$77,$78,$79,  $7a,$7b,$7c
	db "@"
	assert COPYRIGHT_TILE == $60

CreditsPalettes:
; text; headings
	RGB 03,13,31, 00,00,00, 31,31,31, 31,31,31
	RGB 03,13,31, 00,00,00, 31,27,00, 31,27,00

INCLUDE "data/credits_pages.asm"
