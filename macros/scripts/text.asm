; Dialogue text is Huffman-compressed (tools/huffman.py, engine/text/huffman.asm).
; A segment is the text up to "@", "<DONE>" or "<PROMPT>". Segments that start
; with `text`, and the ones inside compress_descriptions, are buffered as bytes
; and written as "<CTXT>" + code bits when that is smaller; other text stays raw.
; -DHUFFMAN_CORPUS prints each compressible segment ("HRAW <hex>") for training
; instead of writing it (the objects aren't usable);
; -DHUFFMAN_LOG prints each one with its stored bytes ("HSEG <raw> <stored>").

if !DEF(HUFFMAN_CORPUS)
INCLUDE "data/text/huffman_model.inc"
endc
DEF _hf_n = 0      ; bytes buffered for the current compressible segment
DEF _hf_start = 0  ; a `text` command has just started a segment
DEF _hf_descs = 0  ; inside compress_descriptions

MACRO compress_descriptions
; Compress the following descriptions too (text read only by PlaceString or the
; decoder's copy routines).
	DEF _hf_descs = 1
ENDM

MACRO end_compress_descriptions
	assert _hf_n == 0, "unterminated text before end_compress_descriptions"
	DEF _hf_descs = 0
ENDM

MACRO dialog_db
	pushc
	setcharmap main
	; a call that doesn't continue or start a compressible segment is written as is
	if _hf_n || _hf_descs
		DEF _hf_as_is = 0
	elif !STRCMP(STRSLICE("""\1""", 0, 1), "\"")
		DEF _hf_as_is = 1
	elif (\1) == TX_START
		DEF _hf_as_is = 0
	else
		DEF _hf_as_is = 1
	endc
	if _hf_as_is
		db \#
	else
		rept _NARG
			if !STRCMP(STRSLICE("""\1""", 0, 1), "\"")
				for _hf_i, CHARLEN(\1)
					for _hf_j, CHARSIZE(STRCHAR(\1, _hf_i))
						_hf_byte CHARVAL(STRCHAR(\1, _hf_i), _hf_j)
					endr
				endr
			elif !_hf_n && (\1) == TX_START
				db TX_START
				DEF _hf_start = 1
			elif (\1) == TX_START
				fail "unterminated text segment before this `text`"
			else
				_hf_byte \1
			endc
			shift
		endr
	endc
	popc
ENDM

MACRO _hf_byte
	if !_hf_n && !_hf_start && !_hf_descs
		db \1
	else
		if !_hf_n
			:
		endc
		DEF _hf_start = 0
		DEF _hfb_{d:_hf_n} = \1
		DEF _hf_n += 1
		if (\1) == '@' || (\1) == '<DONE>' || (\1) == '<PROMPT>'
			if DEF(HUFFMAN_CORPUS)
				REDEF _hf_raw EQUS ""
				for _hp, _hf_n
					REDEF _hf_raw EQUS "{_hf_raw}{02X:_hfb_{d:_hp}}"
				endr
				println "HRAW {_hf_raw}"
				DEF _hf_n = 0
			else
				_hf_emit
			endc
		endc
	endc
ENDM

MACRO _hf_emit
; Write the buffered segment: find the fewest bits by working backwards (a
; multi-letter token wins a tie, the shorter of two), then compare with raw.
	assert @ == :-, "text segment interrupted by other data"
	DEF _hfC_{d:_hf_n} = 0
	for _hp, _hf_n - 1, -1, -1
		if _hp
			DEF _hq = _hp - 1
			DEF _hf_pb = _hfb_{d:_hq}
		else
			DEF _hf_pb = ' '
		endc
		DEF _hf_ctx = _hfc_{02X:_hf_pb}
		DEF _hf_b = _hfb_{d:_hp}
		DEF _hq = _hp + 1
		; one character: its literal code, or escape + 8 bits
		DEF _hf_best = _hfn_{d:_hf_ctx}_FF + 8 + _hfC_{d:_hq}
		DEF _hf_tok = -1
		DEF _hf_span = 1
		if DEF(_hfl_{02X:_hf_b})
			DEF _hf_t = _hfl_{02X:_hf_b}
			if DEF(_hfn_{d:_hf_ctx}_{02X:_hf_t})
				DEF _hf_c = _hfn_{d:_hf_ctx}_{02X:_hf_t} + _hfC_{d:_hq}
				if _hf_c < _hf_best
					DEF _hf_best = _hf_c
					DEF _hf_tok = _hf_t
				endc
			endc
		endc
		; multi-letter tokens starting here
		DEF _hf_lit = 1
		REDEF _hf_key EQUS "{02X:_hf_b}"
		if DEF(_hfp_{_hf_key})
			DEF _hf_stop = _hf_n
		else
			DEF _hf_stop = _hp + 1
		endc
		for _hk, _hp + 1, _hf_stop
			DEF _hf_bk = _hfb_{d:_hk}
			REDEF _hf_key EQUS "{_hf_key}{02X:_hf_bk}"
			if DEF(_hfm_{_hf_key})
				DEF _hf_t = _hfm_{_hf_key}
				if DEF(_hfn_{d:_hf_ctx}_{02X:_hf_t})
					DEF _hq = _hk + 1
					DEF _hf_c = _hfn_{d:_hf_ctx}_{02X:_hf_t} + _hfC_{d:_hq}
					if _hf_c < _hf_best || (_hf_c == _hf_best && _hf_lit)
						DEF _hf_best = _hf_c
						DEF _hf_tok = _hf_t
						DEF _hf_span = _hk + 1 - _hp
						DEF _hf_lit = 0
					endc
				endc
			endc
			if !DEF(_hfp_{_hf_key})
				break
			endc
		endr
		DEF _hfC_{d:_hp} = _hf_best
		DEF _hfT_{d:_hp} = _hf_tok
		DEF _hfS_{d:_hp} = _hf_span
	endr
	if DEF(HUFFMAN_LOG)
		REDEF _hf_raw EQUS ""
		for _hp, _hf_n
			REDEF _hf_raw EQUS "{_hf_raw}{02X:_hfb_{d:_hp}}"
		endr
		REDEF _hf_out EQUS ""
	endc
	if 1 + (_hfC_0 + 7) / 8 < _hf_n
		_hf_db '<CTXT>'
		DEF _hf_acc = 0
		DEF _hf_bits = 0
		DEF _hp = 0
		rept _hf_n
			if _hp == _hf_n
				break
			endc
			if _hp
				DEF _hq = _hp - 1
				DEF _hf_pb = _hfb_{d:_hq}
			else
				DEF _hf_pb = ' '
			endc
			DEF _hf_ctx = _hfc_{02X:_hf_pb}
			DEF _hf_t = _hfT_{d:_hp}
			if _hf_t < 0
				DEF _hf_b = _hfb_{d:_hp}
				DEF _hf_len = _hfn_{d:_hf_ctx}_FF + 8
				DEF _hf_code = _hfk_{d:_hf_ctx}_FF << 8 | _hf_b
			else
				DEF _hf_len = _hfn_{d:_hf_ctx}_{02X:_hf_t}
				DEF _hf_code = _hfk_{d:_hf_ctx}_{02X:_hf_t}
			endc
			DEF _hf_acc = _hf_acc << _hf_len | _hf_code
			DEF _hf_bits += _hf_len
			rept _hf_bits / 8
				DEF _hf_bits -= 8
				_hf_db _hf_acc >> _hf_bits & $ff
			endr
			DEF _hf_acc &= (1 << _hf_bits) - 1
			DEF _hp += _hfS_{d:_hp}
		endr
		if _hf_bits
			_hf_db _hf_acc << (8 - _hf_bits) & $ff
		endc
	else
		for _hp, _hf_n
			_hf_db _hfb_{d:_hp}
		endr
	endc
	if DEF(HUFFMAN_LOG)
		println "HSEG {_hf_raw} {_hf_out}"
	endc
	DEF _hf_n = 0
ENDM

MACRO _hf_db
	db \1
	if DEF(HUFFMAN_LOG)
		DEF _hf_v = (\1) & $ff
		REDEF _hf_out EQUS "{_hf_out}{02X:_hf_v}"
	endc
ENDM

DEF text   EQUS "dialog_db TX_START,"    ; Start writing text.
DEF desc   EQUS "dialog_db"             ; Start a description or Pokédex entry (no control character).
DEF next   EQUS "dialog_db \"<NEXT>\","  ; Move a line down.
DEF line   EQUS "dialog_db \"<LINE>\","  ; Start writing at the bottom line.
DEF page   EQUS "dialog_db \"@\","       ; Start a new Pokédex page.
DEF para   EQUS "dialog_db \"<PARA>\","  ; Start a new paragraph.
DEF cont   EQUS "dialog_db \"<CONT>\","  ; Scroll to the next line.
DEF done   EQUS "dialog_db \"<DONE>\""   ; End a text box.
DEF prompt EQUS "dialog_db \"<PROMPT>\"" ; Prompt the player to end a text box (initiating some other event).

; TextCommands indexes (see home/text.asm)
	const_def

	const TX_START ; $00
MACRO text_start
	db TX_START
ENDM

	const TX_RAM ; $01
MACRO text_ram
	db TX_RAM
	dw \1
ENDM

	const TX_BCD ; $02
MACRO text_bcd
	db TX_BCD
	dw \1
	db \2
ENDM

	const TX_MOVE ; $03
MACRO text_move
	db TX_MOVE
	dw \1
ENDM

	const TX_BOX ; $04
MACRO text_box
	db TX_BOX
	dw \1
	db \2, \3
ENDM

	const TX_LOW ; $05
MACRO text_low
	db TX_LOW
ENDM

	const TX_PROMPT_BUTTON ; $06
MACRO text_promptbutton
	db TX_PROMPT_BUTTON
ENDM

	const TX_SCROLL ; $07
MACRO text_scroll
	db TX_SCROLL
ENDM

	const TX_START_ASM ; $08
MACRO text_asm
	db TX_START_ASM
ENDM

	const TX_DECIMAL ; $09
MACRO text_decimal
	db TX_DECIMAL
	dw \1 ; address
	dn \2, \3 ; bytes, digits
ENDM

	const TX_PAUSE ; $0a
MACRO text_pause
	db TX_PAUSE
ENDM

	const TX_SOUND_DEX_FANFARE_50_79 ; $0b
MACRO sound_dex_fanfare_50_79
	db TX_SOUND_DEX_FANFARE_50_79
ENDM

	const TX_DOTS ; $0c
MACRO text_dots
	db TX_DOTS
	db \1
ENDM

	const TX_WAIT_BUTTON ; $0d
MACRO text_waitbutton
	db TX_WAIT_BUTTON
ENDM

	const TX_SOUND_DEX_FANFARE_20_49 ; $0e
MACRO sound_dex_fanfare_20_49
	db TX_SOUND_DEX_FANFARE_20_49
ENDM

	const TX_SOUND_ITEM ; $0f
MACRO sound_item
	db TX_SOUND_ITEM
ENDM

	const TX_SOUND_CAUGHT_MON ; $10
MACRO sound_caught_mon
	db TX_SOUND_CAUGHT_MON
ENDM

	const TX_SOUND_DEX_FANFARE_80_109 ; $11
MACRO sound_dex_fanfare_80_109
	db TX_SOUND_DEX_FANFARE_80_109
ENDM

	const TX_SOUND_FANFARE ; $12
MACRO sound_fanfare
	db TX_SOUND_FANFARE
ENDM

	const TX_SOUND_SLOT_MACHINE_START ; $13
MACRO sound_slot_machine_start
	db TX_SOUND_SLOT_MACHINE_START
ENDM

	const TX_STRINGBUFFER ; $14
MACRO text_buffer
	db TX_STRINGBUFFER
	db \1
ENDM

	const TX_DAY ; $15
MACRO text_today
	db TX_DAY
ENDM

	const TX_FAR ; $16
MACRO text_far
	db TX_FAR
	dw \1
	db BANK(\1)
ENDM

DEF NUM_TEXT_CMDS EQU const_value

	const_next $50

	const TX_END ; $50
MACRO text_end
	db TX_END
ENDM
