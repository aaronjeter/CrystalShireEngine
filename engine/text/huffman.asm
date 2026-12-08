; Huffman text decoder (the encoder is in macros/scripts/text.asm; the model comes
; from tools/huffman.py). Based on Polished Crystal's paired Huffman text
; (vulcandth, Rangi42), with multi-letter word tokens.
;
; A compressed segment is "<CTXT>" and a bit stream. Each token is read with the
; code tree of the previous character: a literal (one character), an escape and
; 8 bits (one raw character), or a token of several characters. The segment ends
; with the token that ends in "@", "<DONE>" or "<PROMPT>".
;
; Reader state (HRAM): hHfSrcLo/Hi = next source byte, hHfBits = bits left in
; the current byte (shifted out from the top, above a 1 that marks the end),
; hHfBank = the source's bank. HfRefill (home/text.asm) reads the source.

DEF HF_FIRST_LITERAL EQU $7f
DEF HF_ESCAPE        EQU $ff

HfReadToken::
; Read one token, with the tree for the previous character a.
; Returns carry clear and the character in a, or carry set, the token's
; characters (0-terminated, in this bank) at hl and its last character in a.
	ld e, a
	ld d, 0
	ld hl, HfContexts
	add hl, de
	ld e, [hl]
	ld hl, HfTrees
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ldh a, [hHfSrcLo]
	ld e, a
	ldh a, [hHfSrcHi]
	ld d, a
	ldh a, [hHfBits]
	ld c, a
; Each code length has a count and the distance to the end of its symbols.
; a = the code read so far, less all the shorter codes.
	xor a
.read_bit
	sla c
	call z, HfRefill
	rla
	sub [hl]
	inc hl
	jr c, .found
	inc hl
	jr .read_bit

.found
	add [hl]
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	cp HF_ESCAPE
	jr nz, .got_token
	ld a, 1 ; shifts out after 8 bits
.escape
	sla c
	call z, HfRefill
	rla
	jr nc, .escape
	jr .character

.got_token
	sub HF_FIRST_LITERAL
	jr c, .multi
	add LOW(HfLiterals)
	ld l, a
	adc HIGH(HfLiterals)
	sub l
	ld h, a
	ld a, [hl]
.character
	call .save
	and a
	ret

.multi
	add HF_FIRST_LITERAL
	add a
	add LOW(HfStrings)
	ld l, a
	adc HIGH(HfStrings)
	sub l
	ld h, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call .save
	push hl
.last
	ld a, [hli]
	and a
	jr z, .got_last
	ld b, a
	jr .last
.got_last
	ld a, b
	pop hl
	scf
	ret

.save
	ld b, a
	ld a, e
	ldh [hHfSrcLo], a
	ld a, d
	ldh [hHfSrcHi], a
	ld a, c
	ldh [hHfBits], a
	ld a, b
	ret

HfCopyFarString::
; Copy the string at a:hl to de up to and including its "@", "<DONE>" or
; "<PROMPT>", decompressing it if needed (de = 0: don't write).
; Returns hl = the source after the string, de = after the copy, a = the
; terminator.
	ld b, a
	call GetFarByte
	cp '<CTXT>'
	jr z, .compressed
.raw
	ld a, b
	call GetFarByte
	inc hl
	call .put
	call .is_end
	jr nz, .raw
	ret

.compressed
	inc hl
	ld a, l
	ldh [hHfSrcLo], a
	ld a, h
	ldh [hHfSrcHi], a
	ld a, b
	ldh [hHfBank], a
	ld a, $80 ; no bits left
	ldh [hHfBits], a
	ld a, ' '
.token
	push de
	call HfReadToken
	pop de
	jr c, .several
	call .put
	call .is_end
	jr nz, .token
	ld b, a
	ldh a, [hHfSrcLo]
	ld l, a
	ldh a, [hHfSrcHi]
	ld h, a
	ld a, b
	ret

.several
	ld a, [hli]
	and a
	jr z, .next_token
	ld b, a
	call .put
	jr .several
.next_token
	ld a, b
	jr .token

.put
	inc d
	dec d
	ret z
	ld [de], a
	inc de
	ret

.is_end
	cp '@'
	ret z
	cp '<DONE>'
	ret z
	cp '<PROMPT>'
	ret

if !DEF(HUFFMAN_CORPUS)
INCLUDE "data/text/huffman_tables.asm"
endc
