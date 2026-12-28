DEF TILES_PER_CYCLE EQU 8
DEF MOBILE_TILES_PER_CYCLE EQU 6

Get2bppViaHDMA::
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	jmp z, Copy2bpp

	homecall HDMATransfer2bpp

	ret

Get1bppViaHDMA::
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	jmp z, Copy1bpp

	homecall HDMATransfer1bpp

	ret

FarCopyBytesDouble_DoubleBankSwitch::
	ldh [hTempBank], a
	ldh a, [hROMBank]
	push af
	ldh a, [hTempBank]
	rst Bankswitch

	call FarCopyBytesDouble

	pop af
	rst Bankswitch
	ret

SafeHDMATransfer::
; Copy c 2bpp tiles from b:de to hl using GDMA. Assumes $00 < c <= $80.
	dec c
	ldh a, [hBGMapMode]
	push af
	xor a
	ldh [hBGMapMode], a
	ldh a, [hROMBank]
	push af
	ld a, b
	rst Bankswitch

	; load the source and target MSB and LSB
	ld a, d
	ldh [rHDMA1], a ; source MSB
	ld a, e
	ldh [rHDMA2], a ; source LSB
	ld a, h
	ldh [rHDMA3], a ; target MSB
	ld a, l
	ldh [rHDMA4], a ; target LSB

	; if LCD is disabled, just run all of it
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	jr nz, .lcd_enabled

	ld a, c
	ldh [rHDMA5], a
	jr .done

.lcd_enabled
	push de
	di
	; no interrupt while the tiles are copied, but an LYC one (the battle field's gradient:
	; it comes at the start of a line, and a copy starts in an HBlank)
	ldh a, [rIE]
	push af
	ldh a, [rSTAT]
	and 1 << rSTAT_INT_MODE_0 | 1 << rSTAT_INT_LYC
	sub 1 << rSTAT_INT_LYC
	jr z, .lyc
	xor a
	jr .got_interrupts
.lyc
	ldh a, [rIE]
	and 1 << LCD_STAT
.got_interrupts
	ldh [rIE], a
	ld e, a
	ei
.loop
	ld a, c
	cp 4
	ld d, c
	jr c, .got_tilecopy
	ld d, 3
.got_tilecopy
	push bc
	lb bc, %11, LOW(rSTAT)
; The copy starts as an HBlank starts: the screen is seen outside HBlank, then in it, with no
; interrupt between the two (one that came there could return late in an HBlank). An LYC
; interrupt that came as its line started (e: it is let in) is taken first, not held until
; the copy is made.
.wait_hblank1
	ei
	nop
	di
	ldh a, [c]
	and b
	jr z, .wait_hblank1
	ldh a, [rIF]
	and e
	jr nz, .wait_hblank1
	ldh a, [c]
	and b
	jr z, .wait_hblank1
.wait_hblank2
	ldh a, [c]
	and b
	jr nz, .wait_hblank2

	ld a, d
	ldh [rHDMA5], a
	ei
	pop bc
	ld a, c
	sub 4
	ld c, a
	jr nc, .loop
	di
	pop af
	ldh [rIE], a
	; the other interrupts that came meanwhile are dropped. (An LYC interrupt may have come
	; between that read and that write: on its line, it is asked for again.)
	ldh a, [rIF]
	and 1 << LCD_STAT
	ldh [rIF], a
	ldh a, [rLYC]
	ld d, a
	ldh a, [rLY]
	cp d
	jr nz, .no_lyc
	ldh a, [rSTAT]
	bit rSTAT_INT_LYC, a
	jr z, .no_lyc
	ldh a, [rIF]
	or 1 << LCD_STAT
	ldh [rIF], a
.no_lyc
	ei
	pop de
.done
	pop af
	rst Bankswitch
	pop af
	ldh [hBGMapMode], a
	ret

UpdatePlayerSprite::
	farjp _UpdatePlayerSprite

LoadStandardFont::
	farjp _LoadStandardFont

LoadFontsBattleExtra::
	farjp _LoadFontsBattleExtra

LoadFontsExtra::
	farjp LoadFrame

DecompressRequest2bpp::
	ld a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ld [rSVBK], a

	push de
	push bc

	ld de, wDecompressScratch
	ld a, b
	call FarDecompress

	pop bc
	pop hl

	ld de, wDecompressScratch
	call Get2bpp

	pop af
	ld [rSVBK], a
	ret

FarCopyBytes::
; copy bc bytes from a:hl to de

	ldh [hTempBank], a
	ldh a, [hROMBank]
	push af
	ldh a, [hTempBank]
	rst Bankswitch

	rst CopyBytes

	pop af
	rst Bankswitch
	ret

FarCopyBytesDouble:
; Copy bc bytes from a:hl to bc*2 bytes at de,
; doubling each byte in the process.

	ldh [hTempBank], a
	ldh a, [hROMBank]
	push af
	ldh a, [hTempBank]
	rst Bankswitch

; switcheroo, de <> hl
	ld a, h
	ld h, d
	ld d, a
	ld a, l
	ld l, e
	ld e, a

	inc b
	inc c
	jr .dec

.loop
	ld a, [de]
	inc de
	ld [hli], a
	ld [hli], a
.dec
	dec c
	jr nz, .loop
	dec b
	jr nz, .loop

	pop af
	rst Bankswitch
	ret

CheckGDMA:
; Check if we can use GDMA. Return carry if we can.
	ldh a, [hCGB]
	and a
	ret z

	; The 4 least significant bits must be zero.
	ld a, e
	or l
	and $f
	ret nz

	; Must be a copy from non-VRAM to VRAM.
	ld a, d
	sub $80
	cp $20
	ccf
	ret nc
	ld a, h
	sub $80
	cp $20
	ret nc

	; Must not be a copy of >$80 tiles.
	ld a, c
	dec a
	add a
	ccf
	ret

Request2bpp::
; Load 2bpp at b:de to occupy c tiles of hl.
	call CheckGDMA
	jmp c, SafeHDMATransfer

	ldh a, [hBGMapMode]
	push af
	xor a
	ldh [hBGMapMode], a

	ldh a, [hROMBank]
	push af
	ld a, b
	rst Bankswitch

	ldh a, [hTilesPerCycle]
	push af
	ld a, TILES_PER_CYCLE
	ldh [hTilesPerCycle], a

	ld a, [wLinkMode]
	cp LINK_MOBILE
	jr nz, .NotMobile
	ldh a, [hMobile]
	and a
	jr nz, .NotMobile
	ld a, MOBILE_TILES_PER_CYCLE
	ldh [hTilesPerCycle], a

.NotMobile:
	ld a, e
	ld [wRequested2bppSource], a
	ld a, d
	ld [wRequested2bppSource + 1], a
	ld a, l
	ld [wRequested2bppDest], a
	ld a, h
	ld [wRequested2bppDest + 1], a
.loop
	ld a, c
	ld hl, hTilesPerCycle
	cp [hl]
	jr nc, .cycle

	ld [wRequested2bppSize], a
.wait
	call DelayFrame
	ld a, [wRequested2bppSize]
	and a
	jr nz, .wait

	pop af
	ldh [hTilesPerCycle], a

	pop af
	rst Bankswitch

	pop af
	ldh [hBGMapMode], a
	ret

.cycle
	ldh a, [hTilesPerCycle]
	ld [wRequested2bppSize], a

.wait2
	call DelayFrame
	ld a, [wRequested2bppSize]
	and a
	jr nz, .wait2

	ld a, c
	ld hl, hTilesPerCycle
	sub [hl]
	ld c, a
	jr .loop

Get2bpp::
; copy c 2bpp tiles from b:de to hl
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	jr nz, Request2bpp
	; fallthrough

Copy2bpp:
	call CheckGDMA
	jmp c, SafeHDMATransfer

	push hl
	ld h, d
	ld l, e
	pop de

; bank
	ld a, b

; bc = c * LEN_2BPP_TILE
	push af
	swap c
	ld a, $f
	and c
	ld b, a
	ld a, $f0
	and c
	ld c, a
	pop af

	jmp FarCopyBytes

GetOpaque1bppSpaceTile::
	ld de, TextboxSpaceGFX
GetOpaque1bppFontTile::
; Two bytes in VRAM define eight pixels (2 bits/pixel)
; Bits are paired from the bytes, e.g. %ABCDEFGH %abcdefgh defines pixels
; %Aa, %Bb, %Cc, %Dd, %Ee, %Ff, %Gg, %Hh
; %00 = white, %11 = black, %10 = light, %01 = dark
	lb bc, BANK(Font), 1
GetOpaque1bpp::
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	jr nz, RequestOpaque1bpp
CopyOpaque1bpp:
	ld a, 1
	ldh [hRequestOpaque1bpp], a
	jr _Copy1bpp

Get1bpp::
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	jr nz, Request1bpp
Copy1bpp::
	xor a
	ldh [hRequestOpaque1bpp], a
_Copy1bpp::
; copy c 1bpp tiles from b:de to hl
	call StackCallInBankB

.Function:
	call WriteVCopyRegistersToHRAM
	ld b, c
	di
	call _Serve1bppRequest
	reti

	RequestOpaque1bpp:
	ld a, 1
	ldh [hRequestOpaque1bpp], a
	jr _Request1bpp
Request1bpp::
	xor a
	ldh [hRequestOpaque1bpp], a
_Request1bpp:
; Load 1bpp at b:de to occupy c tiles of hl.
	call StackCallInBankB

.Function:
	ldh a, [hBGMapMode]
	push af
	xor a
	ldh [hBGMapMode], a

	call WriteVCopyRegistersToHRAM
	ldh a, [rLY]
	cp $88
	jr c, .handleLoop
.loop
	ldh a, [hTilesPerCycle]
	sub 16
	ldh [hTilesPerCycle], a
	jr c, .copyRemainingTilesAndExit
	jr nz, .copySixteenTilesAndContinue
.copyRemainingTilesAndExit
	add 16
	ldh [hRequested1bpp], a
	xor a
	ldh [hTilesPerCycle], a
	call DelayFrame
	ldh a, [hRequested1bpp]
	and a
	jr z, .clearTileCountAndFinish
.addUncopiedTilesToCount
	ld b, a
	ldh a, [hTilesPerCycle]
	add b
	ldh [hTilesPerCycle], a
	xor a
	ldh [hRequested1bpp], a
	jr .handleLoop
.clearTileCountAndFinish
	xor a
	ldh [hTilesPerCycle], a
	jr .done
.copySixteenTilesAndContinue
	ld a, 16
	ldh [hRequested1bpp], a
	call DelayFrame
	ldh a, [hRequested1bpp]
	and a
	jr nz, .addUncopiedTilesToCount
.handleLoop
	call HBlankCopy1bpp
	jr c, .loop
.done
	pop af
	ldh [hBGMapMode], a
	ret

HBlankCopy1bpp:
	di
	ld [hSPBuffer], sp
	ld hl, hRequestedVTileDest
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a ; destination

	ld sp, hl ; source
	pop hl
	ld sp, hl ; set source to sp
	ld h, d ; exchange hl and de
	ld l, e
	jr .innerLoop
.outerLoop
	ldh a, [rLY]
	cp $88
	jr nc, ContinueHBlankCopy
.innerLoop
	pop bc
	pop de
	ldh a, [hRequestOpaque1bpp]
	dec a
	jr z, .waitNoHBlankOpaque
.waitNoHBlank
	ldh a, [rSTAT]
	and rSTAT_MODE_MASK
	jr z, .waitNoHBlank
.waitHBlank
	ldh a, [rSTAT]
	and rSTAT_MODE_MASK
	jr nz, .waitHBlank
; preloads r us
	ld a, c
	ld [hli], a
	ld [hli], a
	ld a, b
	ld [hli], a
	ld [hli], a
	ld a, e
	ld [hli], a
	ld [hli], a
	ld a, d
	ld [hli], a
	ld [hli], a
rept 2
	pop de
	ld a, e
	ld [hli], a
	ld [hli], a
	ld a, d
	ld [hli], a
	ld [hli], a
endr
	ldh a, [hTilesPerCycle]
	dec a
	ldh [hTilesPerCycle], a
	jr nz, .outerLoop
	jr DoneHBlankCopy

.waitNoHBlankOpaque
	ldh a, [rSTAT]
	and rSTAT_MODE_MASK
	jr z, .waitNoHBlankOpaque
.waitHBlankOpaque
	ldh a, [rSTAT]
	and rSTAT_MODE_MASK
	jr nz, .waitHBlankOpaque
; preloads r us
	ld a, $ff
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, $ff
	ld [hli], a
	ld a, b
	ld [hli], a
	ld a, $ff
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, $ff
	ld [hli], a
	ld a, d
	ld [hli], a
rept 2
	pop de
	ld a, $ff
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, $ff
	ld [hli], a
	ld a, d
	ld [hli], a
endr
	ldh a, [hTilesPerCycle]
	dec a
	ldh [hTilesPerCycle], a
	jr nz, .outerLoop
	jr DoneHBlankCopy

ContinueHBlankCopy:
	ld [hRequestedVTileSource], sp
	ld sp, hl
	ld [hRequestedVTileDest], sp
	scf
DoneHBlankCopy:
	ld sp, hSPBuffer
	pop hl
	ld sp, hl
	reti

WriteVCopyRegistersToHRAM:
	ld a, e
	ldh [hRequestedVTileSource], a
	ld a, d
	ldh [hRequestedVTileSource + 1], a
	ld a, l
	ldh [hRequestedVTileDest], a
	ld a, h
	ldh [hRequestedVTileDest + 1], a
	ld a, c
	ldh [hTilesPerCycle], a
	ret

DEF VRAM_WAIT_TRIES EQU 0 ; (256) the LCD is in modes 2 and 3 for about 12 looks of a line

VRAMWaitDI::
; vram_wait_di: wait until the LCD isn't reading VRAM (modes 0 and 1), with interrupts on while
; it is; then interrupts are off. Returns a = 0, z; preserves the other registers. After
; VRAM_WAIT_TRIES looks it stops waiting, so that an emulator that never shows those modes here
; can't hang in it.
	push bc
	ld b, VRAM_WAIT_TRIES
.wait
	ldh a, [rSTAT]
	and rSTAT_MODE_2 ; set in modes 2 and 3
	jr nz, .next
	di
	ldh a, [rSTAT]
	and rSTAT_MODE_2
	jr z, .done
	ei
.next
	dec b
	jr nz, .wait
	di
.done
	pop bc
	xor a
	ret
