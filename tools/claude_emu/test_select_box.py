"""The overworld's Select box: a band per registered item with its picture in its own colours
(the text palette's two middle colours, changed from band to band by an LYC interrupt).

    python3 test_select_box.py ROM SYM STATE [--shots DIR]
"""
import os
import sys
import hashlib
import tempfile
from PIL import Image
import test_item_pictures as T
from harness import warp_script

ROM, SYM, STATE = sys.argv[1:4]
SHOTS = sys.argv[sys.argv.index('--shots') + 1] if '--shots' in sys.argv else None
results = []
ITEMS = ['BICYCLE', 'HATCHET', 'LANTERN', 'SUPER_ROD']
TMP = tempfile.mkdtemp()


def check(name, ok, info=''):
    results.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''))


def image(g):
    p = os.path.join(TMP, 's.png')
    g.shot(p, 1)
    return Image.open(p).convert('RGB')


def register(g, items):
    """Put `items` (names or None) in the four slots; they must be in the Pack."""
    conv = g.sym['GetItemIDFromIndex'][1]
    reg, reg2 = g.sym['wRegisteredItem'][1], g.sym['wRegisteredItems2'][1]
    code = ''
    for it, ad in zip(items, [reg, reg2, reg2 + 1, reg2 + 2]):
        code += (f'\tld hl, {it}\n\tcall ${conv:04X}\n' if it else '\txor a\n') + f'\tld [${ad:04X}], a\n'
    g.run_script(f'\tdb callasm_command\n\tdb 0\n\tdw TestCode\n\tend\nTestCode:\n{code}\tret')
    g.frames(6)


def new(items, have=None):
    g = T.new()
    g.wr('wNumKeyItems', 0)
    g.wr('wKeyItems', [0xff])
    T.give(g, have or [i for i in items if i])
    g.run_script(warp_script('ROUTE_31', 17, 8))
    g.frames(200)
    register(g, items)
    return g


def open_box(g):
    g.press('SEL', after=10)
    for _ in range(60):
        g.frames(5)
        if 'ABC' in g.screen_text() or any(n in g.screen_text() for n in ('Bicycle', 'Hatchet')):
            break
    g.frames(30)


def lcd_state(g):
    target = g.rd('hFunctionTargetLo') | g.rd('hFunctionTargetHi') << 8
    return g.rd(0xFF41) & 0x78, g.rd(0xFFFF) & 2, target


def pack_pictures():
    """Each item's picture as the Pack shows it (24x24 crops)."""
    g = T.new()
    g.wr('wNumKeyItems', 0)
    g.wr('wKeyItems', [0xff])
    T.give(g, ITEMS)
    T.open_pack(g, 'KEY_ITEM_POCKET')
    out = {}
    for _ in range(len(ITEMS)):
        out[len(out)] = image(g).crop((8, 64, 32, 88))  # PACK_PICTURE_X, PACK_PICTURE_Y
        g.press('D', hold=8, after=30)
    return out


def main():
    # the key items pocket lists the items in the order they were given
    pack = pack_pictures()
    g = new(ITEMS)
    before = lcd_state(g)
    open_box(g)
    rows = g.screen_text().split('\n')
    check('four items: each band has its name on the middle row',
          all(n in rows[2 + 3 * i] for i, n in enumerate(('Bicycle', 'Hatchet', 'Lantern', 'Super Rod'))), str(rows[:13]))
    tm, am = g.sym['wTilemap'][1], g.sym['wAttrmap'][1]
    tiles = [[g.rd(tm + (1 + 3 * i + y) * 20 + 3 + x) for y in range(3) for x in range(3)] for i in range(4)]
    attrs = {g.rd(am + (1 + 3 * i + y) * 20 + 3 + x) for i in range(4) for y in range(3) for x in range(3)}
    check('four items: nine picture tiles per band, in VRAM bank 1 and the text palette',
          tiles == [list(range(0x80 + 9 * i, 0x89 + 9 * i)) for i in range(4)] and attrs == {0x0f}, f'{tiles} {attrs}')
    im = image(g)
    if SHOTS:
        g.shot(os.path.join(SHOTS, 'select_four.png'), 2)
    same = [list(im.crop((24, 8 + 24 * i, 48, 32 + 24 * i)).getdata()) == list(pack[i].getdata()) for i in range(4)]
    check('four items: each picture looks as it does in the Pack (its own two colours)', all(same), str(same))
    hashes = set()
    for _ in range(40):
        g.frames(1)
        hashes.add(hashlib.md5(image(g).crop((16, 0, 160, 112)).tobytes()).hexdigest())
    check('four items: the box is steady over 40 frames', len(hashes) == 1, f'{len(hashes)} different frames')
    on = lcd_state(g)
    check('while open: the LYC interrupt is on, with its own handler',
          on[0] == 0x40 and on[1] and on[2] == g.sym['LCDSelectBox'][1], str(on))
    g.press('B', after=60)
    after = lcd_state(g)
    check('B closes it: the LCD interrupt settings are back', after == before and not g.screen_text().strip(), f'{before} {after}')
    T.open_pack(g, 'KEY_ITEM_POCKET')
    check('afterwards the Pack still shows its picture', list(image(g).crop((8, 64, 32, 88)).getdata()) == list(pack[0].getdata()))

    # a direction uses its item
    g = new(ITEMS)
    open_box(g)
    g.press('U', after=120)
    check('Up uses the Bicycle', g.rd('wPlayerState') == g.const('PLAYER_BIKE') and lcd_state(g) == before,
          f'state {g.rd("wPlayerState")} {lcd_state(g)}')

    # two items: the other bands are empty
    g = new(['BICYCLE', None, None, 'SUPER_ROD'])
    open_box(g)
    rows = g.screen_text().split('\n')
    im = image(g)
    blank = [len(set(im.crop((24, 8 + 24 * i, 48, 32 + 24 * i)).getdata())) == 1 for i in (1, 2)]
    same = [list(im.crop((24, 8 + 24 * i, 48, 32 + 24 * i)).getdata()) == list(pack[k].getdata()) for i, k in ((0, 0), (3, 3))]
    check('two items: empty bands show only their arrow', all(blank) and not rows[5][7:19].strip() and not rows[8][7:19].strip(), str(rows[4:9]))
    check('two items: the first and the last band show their pictures', all(same), str(same))
    if SHOTS:
        g.shot(os.path.join(SHOTS, 'select_two.png'), 2)

    # an item without a picture: its name, no picture
    g = new(['BICYCLE', 'EGG_TICKET', None, None])
    open_box(g)
    rows = g.screen_text().split('\n')
    im = image(g)
    check('an item without a picture: the name only',
          'Egg Ticket' in rows[5] and len(set(im.crop((24, 32, 48, 56)).getdata())) == 1, rows[5])

    print(f'{sum(results)}/{len(results)} passed')
    sys.exit(0 if all(results) else 1)


if __name__ == '__main__':
    main()
