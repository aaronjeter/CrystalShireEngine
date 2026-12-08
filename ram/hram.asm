SECTION "HRAM", HRAM

hROMBankBackup:: db
hBuffer::
hFarByte::
hTempBank:: db
hSRAMBank:: db

hRTCDayHi::   db
hRTCDayLo::   db
hRTCHours::   db
hRTCMinutes:: db
hRTCSeconds:: db

hMetatileCountWidth:: db
hMetatileCountHeight:: db

hHours:: db
	ds 1
hMinutes:: db
	ds 1
hSeconds:: db
	ds 1

hVBlankCounter:: db

hMapBorderBlock:: db
hMapWidthPlus6:: db
hHfBits:: db ; Huffman text: bits left in the current source byte

hROMBank:: db
hVBlank:: db
hMapEntryMethod:: db

hMenuReturn:: db
hHfBank:: db ; Huffman text: the source's bank

hJoypadReleased:: db
hJoypadPressed::  db
hJoypadDown::     db
hJoypadSum::      db
hJoyReleased::    db
hJoyPressed::     db
hJoyDown::        db
hJoyLast::        db

hInMenu:: db

hPrinter:: db
hGraphicStartTile:: db
hMoveMon:: db

UNION
hMapObjectIndex:: db
hObjectStructIndex:: db
NEXTU
hConnectionStripLength:: db
hConnectedMapWidth:: db
ENDU

hEnemyMonSpeed:: dw

UNION
; math-related values

UNION
; inputs to Multiply
	ds 1
hMultiplicand:: ds 3
hMultiplier::   db
NEXTU
; result of Multiply
hProduct::      ds 4
NEXTU
; inputs to Divide
hDividend::     ds 4
hDivisor::      db
NEXTU
; results of Divide
hQuotient::     ds 4
hRemainder::    db
ENDU

hMathBuffer:: ds 5

NEXTU
; PrintNum scratch space
hPrintNumBuffer:: ds 10

NEXTU
; Mystery Gift
hMGExchangedByte:: db
hMGExchangedWord:: dw
hMGNumBits:: db
hMGChecksum:: dw
	ds 1
hMGUnusedMsgLength:: db
hMGRole:: db
hMGStatusFlags:: db
ENDU

UNION
hUsedSpriteIndex:: db
hUsedSpriteTile::  db
NEXTU
hCurSpriteXCoord::   db
hCurSpriteYCoord::   db
hCurSpriteXPixel::   db
hCurSpriteYPixel::   db
hCurSpriteTile::     db
hCurSpriteOAMFlags:: db
ENDU

UNION
hMoneyTemp:: ds 3
NEXTU
hMGJoypadPressed::  db
hMGJoypadReleased:: db
hMGPrevTIMA::       db
ENDU

hLCDCPointer::     db
hLYOverrideStart:: db
hLYOverrideEnd::   db

hHfBuf::                     ds 2 ; Huffman text: the character being printed, "<HFCONT>"
hSerialConnectionStatus::    db
hHfSrcLo::                   db ; Huffman text: next source byte (low)
hSerialSend::                db
hSerialReceive::             db

hSCX::           db
hSCY::           db
hWX::            db
hWY::            db
hTilesPerCycle:: db
hBGMapMode::     db
hBGMapHalf:: ; used in newbox
hBGMapThird::    db
hBGMapAddress::  dw

hOAMUpdate:: db

hSPBuffer::  dw

hBGMapUpdate::    db
hBGMapTileCount:: db

hTemp:: db ; ffdd

hMapAnims::      db
hTileAnimFrame:: db

hLastTalked:: db

hRandomAdd:: db
hRandomSub:: db

hUnusedBackup:: db

hBattleTurn::
; Which trainer's turn is it? 0: player, 1: opponent trainer
	db

hCGBPalUpdate:: db
hCGB::          db
hHfSrcHi::      db ; Huffman text: next source byte (high)

hDMATransfer:: db
hMobile:: db
hSystemBooted:: db

hClockResetTrigger:: db

hFarCallSavedA:: db
hFarCallSavedHL::
hFarCallSavedL:: db
hFarCallSavedH:: db

hLCDInterruptFunction::
hFunctionInstruction:: db ; $c3 jp or $d9 reti
hFunctionTarget::
hFunctionTargetLo:: db
hFunctionTargetHi:: db

hDelayFrameLY:: db

hRequested2bpp::        db
hRequested1bpp::        db
hRequestedVTileDest::   dw
hRequestedVTileSource:: dw
hRequestOpaque1bpp::    db

hTilesetGFXBank:: db

hWeatherFadeProgress:: db ; border fade progress (0-255) while the palette WRAM bank is selected

hDoublesScreen:: db ; DOUBLES_SCREEN_* bits: the double battle screen is shown (engine/battle/doubles_screen.asm)

	ds 2

ENDSECTION
