"""Pokemon portraits (MonPortrait in engine/events/pokepic.asm; openmondialog,
recruit's RECRUIT_PORTRAIT): a framed 5x4 crop of the front pic on the text box,
like opendialog's trainer portrait, placed on what the pic has drawn.
  - the crop, from any pixel row: what the portrait shows in VRAM against the crop
    worked out here from the padded pic in SRAM (the first drawn pixel row, at most
    24; 5 columns centred on the drawn ones; or MonPortraitCrops' for Jupiter, Onix
    and Lugia), framed; its tiles and attributes; the frame
  - closedialog puts the map back
  - a recruit with RECRUIT_PORTRAIT (the test room's Bulbasaur) shows it

usage: test_mon_portrait.py ROM SYM STATE
"""
import sys
from battle_test import Game
from harness import vram
from test_facility import check, RESULTS

ROM, SYM, STATE = sys.argv[1:4]
PX, PY, COLS, ROWS = 0, 8, 5, 4
VT4 = 0x2000 + 0x800  # vTiles4 in VRAM bank 1, in the direct-access dump


def tilemap(g, x, y):
    return g.rd(g.sym['wTilemap'][1] + y * 20 + x)


def attrmap(g, x, y):
    return g.rd(g.sym['wAttrmap'][1] + y * 20 + x)


def area(g, fn):
    return [[fn(g, PX + c, PY + r) for c in range(COLS)] for r in range(ROWS)]


def special_num(g, name):
    return (g.sym[name + 'Special'][1] - g.sym['SpecialsPointers'][1]) // 3


def start():
    g = Game(ROM, SYM, STATE)
    g.run_script('\twarp TESTROOM, 6, 12\n\tend')
    g.frames(240)
    return g


def show(g, species):
    """openmondialog species + a text, waiting at the text."""
    g.run_script(f'TestScript:\n\topentext\n\tdb special_command\n\tdw {special_num(g, "ScriptMonPortrait")}\n'
                 f'\tdw {species}\n\twritetext .T\n\twaitbutton\n\tclosepokepic\n\tclosetext\n\tend\n'
                 '.T:\n\ttext "Hello!"\n\tdone')
    g.frames(150)


def crop(g):
    """The tilemap's crop: (column, row) of its first pic tile if the 5x4 area holds
    consecutive pic columns, else None. The crop is moved to the pic's start, so (0, 0)."""
    t = area(g, tilemap)
    first = t[0][0] - 0x80
    want = [[first + c * 7 + r + 0x80 for c in range(COLS)] for r in range(ROWS)]
    return divmod(first, 7) if t == want and 0 <= first < 49 else None


def tile_bytes(g, k):
    v = vram(g)
    return v[VT4 + k * 16:VT4 + k * 16 + 16]


OVERRIDES = {'JUPITER': (1, 8), 'ONIX': (0, 8), 'LUGIA': (0, 24)}


def padded_pic(g):
    """The padded 7x7 pic in SRAM (7 columns of 112 bytes: 56 pixel rows of 2)."""
    bank, addr = g.sym['sPaddedEnemyFrontPic']
    ram = g.cart_ram()
    return bytes(ram[bank * 0x2000 + addr - 0xA000:bank * 0x2000 + addr - 0xA000 + 784])


def expected(pic, species):
    """MonPortraitCrop in Python: (column, pixel row) and the framed crop's 5 columns."""
    if species in OVERRIDES:
        col, top = OVERRIDES[species]
    else:
        top = 0
        while top < 24 and not any(pic[c * 112 + top * 2] | pic[c * 112 + top * 2 + 1] for c in range(7)):
            top += 1
        drawn = [c for c in range(7) if any(pic[c * 112:(c + 1) * 112])]
        col = min(max((drawn[0] + drawn[-1]) // 2 - 2, 0), 2) if drawn else 1
        if not drawn:
            top = 0
    cols = []
    for i in range(COLS):
        b = bytearray(pic[(col + i) * 112 + top * 2:(col + i) * 112 + top * 2 + 64])
        b[0] = b[1] = b[62] = b[63] = 0xFF
        if i == 0:
            b = bytearray(x | 0x80 for x in b)
        if i == COLS - 1:
            b = bytearray(x | 0x01 for x in b)
        cols.append(bytes(b))
    return (col, top), cols


def shown(g):
    """The portrait's 5 columns of 4 tiles in VRAM (vTiles4, bank 1)."""
    v = vram(g)
    return [v[VT4 + i * 7 * 16:VT4 + i * 7 * 16 + 64] for i in range(COLS)]


def main():
    results = {}
    for species in ('PICHU', 'CHARMANDER', 'BULBASAUR', 'DRAGONITE', 'VENUS', 'MERCURY', 'MARS',
                    'JUPITER', 'ONIX', 'LUGIA'):
        g = start()
        show(g, species)
        (col, top), cols = expected(padded_pic(g), species)
        results[species] = (col, top)
        how = 'set in MonPortraitCrops' if species in OVERRIDES else 'found from the pic'
        check(f'{species}: the crop ({how}: column {col}, pixel row {top}) is what the portrait shows',
              crop(g) == (0, 0) and shown(g) == cols, (col, top))
    check('5x5 pics (Pichu): from their first drawn pixel row (below the 16 blank ones)',
          results['PICHU'][1] >= 16, results['PICHU'])
    check('a full 7x7 pic (Dragonite): from pixel row 0 or near', results['DRAGONITE'][1] < 8, results['DRAGONITE'])

    g = start()
    before = area(g, tilemap)
    show(g, 'PICHU')
    text_pal = g.const('PAL_BG_TEXT')
    attrs = {a for row in area(g, attrmap) for a in row}
    check('the crop\'s tiles: VRAM bank 1, the text palette', attrs == {text_pal | 1 << 3}, attrs)
    first = 0
    top = tile_bytes(g, first)
    left = b''.join(tile_bytes(g, first + r) for r in range(ROWS))
    right = b''.join(tile_bytes(g, first + (COLS - 1) * 7 + r) for r in range(ROWS))
    bottom = tile_bytes(g, first + ROWS - 1)
    check('the frame: its top line', top[0] == 0xFF and top[1] == 0xFF, top[:2].hex())
    check('the frame: its bottom line', bottom[14] == 0xFF and bottom[15] == 0xFF, bottom[14:].hex())
    check('the frame: its left and right lines on every pixel row',
          all(b & 0x80 for b in left) and all(b & 0x01 for b in right))
    check('the text box shows the text beside it', 'Hello!' in g.screen_text())
    g.press('A', hold=2, after=60)
    g.frames(60)
    check('closepokepic + closetext: the map is back where the portrait was', area(g, tilemap) == before)

    # a recruit with RECRUIT_PORTRAIT
    g = start()
    g.set_party([('MEW', 30, None, ['TACKLE'])], ())
    g.run_script('\twarp TESTROOM, 10, 10\n\tend')
    g.frames(240)
    g.press('U', hold=2, after=30)
    g.press('A', hold=2, after=60)
    for _ in range(40):
        g.frames(10)
        if 'Maybe later' in g.screen_text():
            break
    g.frames(20)
    c = crop(g)
    check('recruit with RECRUIT_PORTRAIT: Bulbasaur\'s portrait with its question', c is not None
          and 'Bulby' in g.screen_text(), c)
    g.press('A', hold=2, after=60)
    for _ in range(60):
        g.frames(10)
        if not g.rd('wScriptRunning'):
            break
        g.press('B', hold=2, after=10)
    check('recruit with RECRUIT_PORTRAIT: it joins, the portrait closed', g.rd('wPartyCount') == 2
          and crop(g) is None and not g.rd('wScriptRunning'))

    n = sum(ok for _, ok in RESULTS)
    print(f'{n}/{len(RESULTS)} passed')
    sys.exit(0 if n == len(RESULTS) else 1)


if __name__ == '__main__':
    main()
