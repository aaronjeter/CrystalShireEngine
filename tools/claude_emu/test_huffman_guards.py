"""The Huffman markers in strings that aren't compressed text (home/text.asm).

A "<CTXT>" ($01) or "<HFCONT>" ($02) byte in a RAM string (a name, a buffer) is
placed as a plain tile: the string prints to its "@" and the routine returns.
Compressed text in ROM still prints.

usage: test_huffman_guards.py ROM SYM STATE
"""
import re
import sys
import test_facility as T

ROM, SYM, STATE = sys.argv[1:4]
check = T.check

ROW = 2  # tilemap row the strings are printed on
FILL = 0x7f  # " "
DONE = 0x5a  # written by the routine after PlaceString returns


def place_ram_string(g, string):
    """Print string (bytes, '@'-terminated) from wStringBuffer1 at (1, ROW) with
    PlaceString; return the row's tiles and whether the routine came back."""
    buf = g.sym['wStringBuffer1'][1]
    code_at = g.sym['wStringBuffer2'][1]
    flag = code_at + 15
    coord = g.sym['wTilemap'][1] + 20 * ROW + 1
    place = g.sym['PlaceString'][1]
    g.wr('wTilemap+%d' % (20 * ROW), [FILL] * 20)
    g.wr('wStringBuffer1', list(string))
    code = [0x11, buf & 0xff, buf >> 8,            # ld de, wStringBuffer1
            0x21, coord & 0xff, coord >> 8,        # ld hl, coord
            0xcd, place & 0xff, place >> 8,        # call PlaceString
            0x3e, DONE,                            # ld a, DONE
            0xea, flag & 0xff, flag >> 8,          # ld [flag], a
            0xc9]                                  # ret
    g.wr('wStringBuffer2', code + [0])
    g.script(f'\tdb callasm_command\n\tdb $00\n\tdw ${code_at:04x}', 120)
    return g.rd('wTilemap+%d' % (20 * ROW), 20), g.rd('wStringBuffer2+15') == DONE


def compressed_text(g):
    """A ROM label ending in "Text" whose text starts compressed (text, then <CTXT>)."""
    rom = open(ROM, 'rb').read()
    ctxt = g.const("'<CTXT>'")
    for line in open(SYM):
        m = re.match(r'^([0-9a-f]{2}):([0-9a-f]{4}) ([^.\s]*Text)$', line)
        if m:
            bank, addr = int(m.group(1), 16), int(m.group(2), 16)
            off = bank * 0x4000 + addr - 0x4000
            if addr >= 0x4000 and rom[off] == 0x00 and rom[off + 1] == ctxt:
                return m.group(3)


def main():
    g = T.G(ROM, None, SYM)
    g.load(STATE)
    g.frames(60)
    A, B, END = g.const("'A'"), g.const("'B'"), g.const("'@'")
    CTXT, HFCONT = g.const("'<CTXT>'"), g.const("'<HFCONT>'")
    for name, marker in (('<CTXT>', CTXT), ('<HFCONT>', HFCONT)):
        row, returned = place_ram_string(g, [A, marker, B, END])
        check(f'{name} in a RAM string: the routine returns', returned)
        check(f'{name} in a RAM string: "A", the marker tile, "B", nothing after',
              row[:5] == [FILL, A, marker, B, FILL] and row[5:] == [FILL] * 15, [row])
    # compressed text in ROM still prints (a "text" in a map script)
    g.load(STATE)
    g.frames(60)
    label = compressed_text(g)
    bk, ad = g.sym[label]
    g.script(f'\topentext\n\tdb farwritetext_command\n\tdb ${bk:02x}\n\tdw ${ad:04x}\n\twaitbutton\n\tclosetext', 400)
    tiles = g.rd('wTilemap+%d' % (20 * 14), 40)
    check('compressed text in ROM prints letters in the text box',
          sum(1 for t in tiles if 0x80 <= t <= 0xff and t != FILL) >= 8, [label, tiles])
    bad = sum(1 for _, ok in T.RESULTS if not ok)
    print(f'{len(T.RESULTS) - bad}/{len(T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
