"""Item pictures (engine/items/item_pictures.asm): every item's table row, and the picture the
Pack shows for the item under the cursor (tiles in VRAM bank 1, the item's two colours in BG
palette 6), in the field and in battle; the shops' buy screen (picture, owned count, money);
the box shown when an item is found or received.

usage: test_item_pictures.py ROM SYM STATE [--shots DIR]
"""
import os
import re
import sys
import ctypes as C
from battle_test import Game, POCKET_LISTS, BLOCK_POCKET, item_pocket
from gb import LIB
from harness import vram

ROM, SYM, STATE = sys.argv[1:4]
SHOTS = sys.argv[sys.argv.index('--shots') + 1] if '--shots' in sys.argv else None
CSE = os.environ.get('CSE', os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
FAILS = []
PIC_TILES, FRAME_TILES = 9, 9
PAL = 6


def check(name, ok, info=''):
    print(('ok   ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''))
    if not ok:
        FAILS.append(name)


def rgb(r, g, b):
    v = r | g << 5 | b << 10
    return [v & 0xff, v >> 8]


def read(path):
    return open(os.path.join(CSE, path), 'rb').read()


def table():
    """item -> (picture file, light colour bytes, dark colour bytes), from the data files."""
    files = dict(re.findall(r'item_picture_file (\w+),\s+INCBIN "gfx/items/(\w+)\.2bpp\.lz"',
                            read('data/items/picture_files.asm').decode()))
    rows, order = {}, []
    for m in re.finditer(r'item_picture (\w+),\s*(\d+), (\d+), (\d+),\s+(\d+), (\d+), (\d+) ; (\w+)',
                         read('data/items/pictures.asm').decode()):
        c = [int(x) for x in m.groups()[1:7]]
        rows[m.group(8)] = (files[m.group(1)], rgb(*c[:3]), rgb(*c[3:]))
        order.append(m.group(8))
    return files, rows, order


def type_colors():
    s = read('data/items/pictures.asm').decode()
    s = s[s.index('ItemPictureTypeColors:'):]
    cs = [rgb(*map(int, m)) for m in re.findall(r'RGB (\d+), (\d+), (\d+)', s)]
    names = re.findall(r'; (\w+)\n', s[s.index('table_width'):])
    return {n: (cs[2 * i], cs[2 * i + 1]) for i, n in enumerate(names)}


def item_constants():
    out = []
    for l in read('constants/item_constants.asm').decode('latin-1').splitlines():
        if 'DEF NUM_ITEMS' in l:
            break
        m = re.match(r'\s+const\s+(\w+)', l)
        if m and m.group(1) != 'NO_ITEM':
            out.append(m.group(1))
    return out


def picture_2bpp(name):
    return read(f'gfx/items/{name}.2bpp')


def shown(g):
    """(the picture's 9 tiles, the frame's 5 tiles) in VRAM bank 1, and palette 6 as shown."""
    v = vram(g)
    base = 0x2000 + 0x0800
    size = C.c_size_t(); bank = C.c_uint16()
    p = LIB.GB_get_direct_access(g.gb, 8, C.byref(size), C.byref(bank))  # BG palettes
    pals = bytes((C.c_uint8 * size.value).from_address(p))
    return (v[base:base + PIC_TILES * 16], v[base + PIC_TILES * 16:base + (PIC_TILES + FRAME_TILES) * 16],
            [b & 0x7f if i % 2 else b for i, b in enumerate(pals[PAL * 8:PAL * 8 + 8])])  # bit 15 of a colour is unused


def expect_palette(c1, c2):
    return [0xff, 0x7f] + c1 + c2 + [0, 0]


def buffers(g, pal=PAL):
    """The palette as both palette buffers hold it (what the next full palette update shows)."""
    return [[b & 0x7f if i % 2 else b for i, b in enumerate(g.rd(f'{buf}+{pal * 8}', 8))] for buf in ('wBGPals1', 'wBGPals2')]


def matches(g, pic, c1, c2):
    tiles, frame, pal = shown(g)
    ok = (tiles == picture_2bpp(pic) and frame == read('gfx/pack/item_picture_frame.2bpp') and pal == expect_palette(c1, c2)
          and buffers(g) == [expect_palette(c1, c2)] * 2)
    return ok, f'tiles {tiles == picture_2bpp(pic)} frame {frame == read("gfx/pack/item_picture_frame.2bpp")} pal {pal}'


def new():
    g = Game(ROM, SYM, STATE)
    LIB.GB_set_rendering_disabled(g.gb, False)  # the screen comparisons need the picture drawn
    g.seed()
    g.clear_bag()
    return g


def give(g, items):
    g.run_script('\n'.join(f'\tgiveitem {i}, 2' for i in items) + '\n\tend')
    for _ in range(12):
        g.frames(20); g.press('B', after=10)


# Cursor presses are held 8 frames: the list reads the buttons only every few frames, so a
# shorter press can be missed.
def open_pack(g, pocket):
    p = g.const(pocket)
    g.wr('wLastPocket', p)
    g.wr(f'wPocketCursors+{p}', 1); g.wr(f'wPocketScrollPositions+{p}', 0)
    g.wr('wTMHMPocketCursor', 0); g.wr('wTMHMPocketScrollPosition', 0)
    g.press('START', after=30)
    g.press('D', hold=8, after=15)  # Pack: the second entry
    g.press('A', after=120)
    assert g.rd('wCurPocket') == p, (g.rd('wCurPocket'), p)


def close_pack(g):
    for _ in range(4):
        g.press('B', after=60)


def box_ok(g):
    """The tilemap and attribute map of the picture box as the screen has them."""
    v = vram(g)
    ok = True
    for row in range(4):
        for col in range(5):
            a = 0x1800 + (8 + row) * 32 + col
            tile, attr = v[a], v[0x2000 + a]
            inner = row < 3 and 1 <= col <= 3
            want_tile = (0x80 + row * 3 + col - 1) if inner else (0x89 + (0 if col == 0 else 1) if row < 3
                                                                  else 0x8b + (0 if col == 0 else 2 if col == 4 else 1))
            want_attr = 0x08 | (PAL if inner else 0)
            ok = ok and tile == want_tile and attr == want_attr
    return ok


def case_table(files, rows, order):
    consts = item_constants()
    check('every item constant has a row, in order', order == consts, f'{len(order)} rows, {len(consts)} items')
    missing = [f for f in set(files.values()) if not os.path.exists(os.path.join(CSE, f'gfx/items/{f}.png'))]
    check('every listed picture file exists', not missing, missing)
    sizes = {f: len(picture_2bpp(f)) for f in set(files.values())}
    check('every picture is 9 tiles', all(s == PIC_TILES * 16 for s in sizes.values()),
          [f for f, s in sizes.items() if s != PIC_TILES * 16])
    unused = set(files.values()) - {r[0] for r in rows.values()} - {'tm_hm', 'no_item'}
    check('no picture file is unused', not unused, unused)
    same = {}
    for it, r in rows.items():
        if r[0] != 'no_item':
            same.setdefault((r[0], tuple(r[1]), tuple(r[2])), []).append(it)
    dup = [v for v in same.values() if len(v) > 1]
    check('no two items look the same (picture and both colours)', not dup, dup)


POCKETS = [
    ('ITEM_POCKET', ['MAX_REPEL', 'FIRE_STONE', 'KANTOITE_X', 'MIRROR_SCALE']),
    ('MEDICINE_POCKET', ['POTION', 'SUPER_POTION', 'FULL_HEAL', 'SACRED_ASH']),
    ('BALL_POCKET', ['POKE_BALL', 'ULTRA_BALL', 'LOVE_BALL']),
    ('BERRY_POCKET', ['ORAN_BERRY', 'LUM_BERRY']),
    ('HELD_POCKET', ['LEFTOVERS', 'EXPERT_BELT', 'CHOICE_SCARF', 'LIFE_ORB']),
    ('TRAINING_POCKET', ['MINT', 'RARE_CANDY', 'EXP_CANDY_XL', 'PP_UP']),
    ('KEY_ITEM_POCKET', ['BICYCLE', 'SUPER_ROD', 'HATCHET', 'VS_SEEKER']),
    ('TREASURE_POCKET', ['NUGGET', 'GOLD_LEAF', 'HELIX_FOSSIL']),
]


def case_pack(rows):
    for pocket, items in POCKETS:
        g = new()
        if pocket == 'KEY_ITEM_POCKET':  # the save's own key items are replaced
            g.wr('wNumKeyItems', len(items))
            g.wr('wKeyItems', [g.const16(i) & 0xff for i in items] + [0xff])
        else:
            give(g, items)
        open_pack(g, pocket)
        check(f'{pocket}: the picture box (tiles in VRAM bank 1, the picture in palette {PAL})', box_ok(g))
        for i, it in enumerate(items):
            ok, info = matches(g, *rows[it])
            check(f'{pocket}: {it} shows {rows[it][0]} in its colours', ok, info)
            if SHOTS and i == 0:
                g.shot(os.path.join(SHOTS, f'pack_{pocket.lower()}.png'), 3)
            g.press('D', hold=8, after=30)
        tiles, frame, pal = shown(g)
        check(f'{pocket}: Cancel shows no picture', tiles == bytes(PIC_TILES * 16) and 'Cancel' in g.screen_text(), pal)
        g.press('U', hold=8, after=30)
        ok, info = matches(g, *rows[items[-1]])
        check(f'{pocket}: back up from Cancel shows {items[-1]} again', ok, info)
        close_pack(g)


def case_every_item(rows, order):
    """Every item's row as the Pack shows it: each pocket filled 16 items at a time."""
    g = new()
    key_block = g.const16('FIRST_KEY_ITEM') >> 8
    groups = {}
    for it in order:
        i = g.const16(it)
        p = 7 if i >> 8 == key_block else BLOCK_POCKET[i >> 8]
        groups.setdefault(p, []).append((it, i & 0xff))
    names = {g.const(n): n for n, _ in POCKETS}
    bad, count = [], 0
    for p, items in sorted(groups.items()):
        for k in range(0, len(items), 16):
            part = items[k:k + 16]
            g = new()
            if p == 7:
                g.wr('wNumKeyItems', len(part))
                g.wr('wKeyItems', [lo for _, lo in part] + [0xff])
            else:
                num, lst = POCKET_LISTS[p]
                g.wr(num, len(part))
                g.wr(lst, [b for _, lo in part for b in (lo, 1)] + [0xff])
            open_pack(g, names[p])
            for it, lo in part:
                ok, info = matches(g, *rows[it])
                count += 1
                if not ok:
                    bad.append((it, info))
                g.press('D', hold=8, after=45)
    check(f'every item ({count}) shows its row\'s picture and colours in the Pack', not bad and count == len(order), bad[:5])


def case_switch_pockets(rows):
    g = new()
    give(g, ['MAX_REPEL', 'POTION', 'LEFTOVERS'])
    open_pack(g, 'ITEM_POCKET')
    ok, info = matches(g, *rows['MAX_REPEL'])
    g.press('R', after=60)
    ok2, info2 = matches(g, *rows['POTION'])
    check('Right to the next pocket shows its first item', ok and ok2 and box_ok(g), info2)
    g.press('L', after=60)
    ok, info = matches(g, *rows['MAX_REPEL'])
    check('Left back shows the first pocket\'s item', ok and box_ok(g), info)
    # the Use/Give/Toss menu and the party menu, then back in the Pack
    g.press('A', after=40); g.press('B', after=40)
    ok, info = matches(g, *rows['MAX_REPEL'])
    check('the picture stays through the item\'s menu', ok and box_ok(g), info)
    g.press('R', after=60)
    g.press('A', after=40); g.press('A', after=150)   # Potion: Use: the party menu
    g.press('B', after=150)
    ok, info = matches(g, *rows['POTION'])
    check('the picture is back after the party menu', ok and box_ok(g), info + ' ' + ' '.join(g.screen_text().split())[:60])
    # the font and the Pack's own tiles are untouched by many picture loads
    before = vram(g)[0x0000:0x1800]
    for _ in range(40):
        g.press('D', hold=8, after=6); g.press('U', hold=8, after=6)
    g.frames(30)
    check('40 quick cursor moves leave VRAM bank 0\'s tiles alone', vram(g)[0x0000:0x1800] == before)
    ok, info = matches(g, *rows['POTION'])
    check('...and the right picture is shown at the end', ok, info)
    close_pack(g)


def tm_types():
    """TM/HM number -> its move's type name."""
    consts = read('constants/item_constants.asm').decode('latin-1')
    moves = re.findall(r'^\s+add_(?:tm|hm)\s+(\w+)', consts, re.M)
    names = re.findall(r'^\s+const\s+(\w+)', read('constants/move_constants.asm').decode('latin-1'), re.M)
    names = names[names.index('NO_MOVE') + 1:]
    kinds = re.findall(r'^\s+move \w+\s*,\s*\d+,\s*(\w+)', read('data/moves/moves.asm').decode('latin-1'), re.M)
    types = dict(zip(names, kinds))  # the move data is in the constants' order
    return [types[m] for m in moves]


KEYS = {'PSYCHIC_TYPE': 'PSYCHIC', 'CURSE_TYPE': 'UNKNOWN', 'BIRD': 'UNKNOWN'}


def case_tms():
    colors = type_colors()
    types = tm_types()
    g = new()
    nbytes = (g.const('NUM_TMHM_BITS') + 7) // 8
    g.wr('wTMsHMs', [0xff] * nbytes)
    open_pack(g, 'TM_HM_POCKET')
    check('TM pocket: the picture box', box_ok(g))
    seen = set()
    for i in range(12):
        num = g.rd('wCurItem')
        t = types[num - 1]
        key = KEYS.get(t, t)
        ok, info = matches(g, 'tm_hm', *colors[key])
        seen.add(key)
        check(f'TM pocket: entry {num} shows the disc in {key} colours', ok, info)
        if SHOTS and i == 0:
            g.shot(os.path.join(SHOTS, 'pack_tm_hm_pocket.png'), 3)
        g.press('D', hold=8, after=30)
    check('TM pocket: several types seen', len(seen) >= 4, seen)
    # only one TM: the cursor reaches Cancel
    close_pack(g)
    g = new()
    g.wr('wTMsHMs', [1] + [0] * (nbytes - 1))
    open_pack(g, 'TM_HM_POCKET')
    key = KEYS.get(types[0], types[0])
    ok, info = matches(g, 'tm_hm', *colors[key])
    g.press('D', hold=8, after=40)
    tiles, frame, pal = shown(g)
    check('TM pocket: Cancel shows no picture', ok and tiles == bytes(PIC_TILES * 16), info)
    g.press('U', hold=8, after=40)
    ok, info = matches(g, 'tm_hm', *colors[key])
    check('TM pocket: back up from Cancel shows the disc again', ok, info)
    close_pack(g)


def case_leave_pack(rows):
    # the picture uses the first tiles of vTiles4 (VRAM bank 1): no tileset may have tiles there
    d = os.path.join(CSE, 'gfx/tilesets')
    used = [f for f in os.listdir(d) if f.endswith('.2bpp.vtiles4') and os.path.getsize(os.path.join(d, f))]
    check('no tileset has graphics in vTiles4 (the picture\'s tiles)', not used, used)
    g = new()
    give(g, ['MAX_REPEL'])
    g.frames(60)
    before = list(g.buf)
    open_pack(g, 'ITEM_POCKET')
    close_pack(g)
    g.frames(60)
    diff = sum(1 for a, b in zip(g.buf, before) if a != b)
    check('leaving the Pack: the map screen is as before', diff == 0, f'{diff} pixels differ')


def battle_pack(g, name, rows):
    for _ in range(400):
        if 'Fight' in g.screen_text() or 'FIGHT' in g.screen_text():
            break
        g.press('A', after=10)
    g.frames(60)
    before_screen = list(g.buf)
    g.wr('wMenuCursorY', 2); g.wr('wMenuCursorX', 1)  # Pack
    g.press('A', after=150)
    item = None
    for it in ('POTION', 'POKE_BALL'):
        ok, info = matches(g, *rows[it])
        if ok:
            item = it
    check(f'{name}: the battle Pack shows the picture of the item under the cursor', item is not None and box_ok(g),
          ' '.join(g.screen_text().split())[:80])
    if SHOTS:
        g.shot(os.path.join(SHOTS, f'battle_pack_{name}.png'), 3)
    g.press('B', after=200)
    for _ in range(20):
        if 'Fight' in g.screen_text() or 'FIGHT' in g.screen_text():
            break
        g.frames(20)
    g.frames(60)
    # the menu's cursor has moved to Pack: compare everything above the text box rows
    top = 12 * 8 * 160
    diff = sum(1 for a, b in zip(g.buf[:top], before_screen[:top]) if a != b)
    low = sum(1 for a, b in zip(g.buf[top:], before_screen[top:]) if a != b)
    check(f'{name}: the battle screen is as before after leaving the Pack (but for the menu cursor)',
          diff == 0 and low <= 2 * 64, f'{diff} pixels differ above the text box, {low} in it')
    if SHOTS and diff:
        g.shot(os.path.join(SHOTS, f'battle_after_{name}.png'), 3)


def case_battle(rows):
    g = new()
    g.set_party([('SNORLAX', 50, None, ['TACKLE'])], [('POTION', 2), ('POKE_BALL', 2)])
    g.start_wild('RATTATA', 5)
    battle_pack(g, 'wild', rows)
    g = new()
    g.set_party([('SNORLAX', 50, None, ['TACKLE']), ('MILOTIC', 50, None, ['SURF']), ('PIKACHU', 50, None, ['TACKLE'])],
                [('POTION', 2), ('POKE_BALL', 2)])
    g.set_trainer('YOUNGSTER', 'Pics', [(5, 'RATTATA', None, ['TACKLE']), (5, 'PIDGEY', None, ['TACKLE']),
                                        (5, 'SENTRET', None, ['TACKLE'])], doubles=True)
    g.start_battle('YOUNGSTER')
    battle_pack(g, 'doubles', rows)


# ---------------------------------------------------------------- shops
SHOP_X, SHOP_Y = 1, 3


def shop_box_ok(g):
    """The picture's 3x3 tiles and attributes on a shop's buy screen, in its frame on the side
    bar (VRAM bank 1 tiles in palette 5), under the top bar (palette 4)."""
    v = vram(g)
    ok = True
    for row in range(3):
        for col in range(3):
            a = 0x1800 + (SHOP_Y + row) * 32 + SHOP_X + col
            ok = ok and v[a] == 0x80 + row * 3 + col and v[0x2000 + a] == 0x08 | PAL
    corner = 0x1800 + (SHOP_Y - 1) * 32 + SHOP_X - 1
    bar = [v[0x2000 + 0x1800 + y * 32] for y in (1, 7, 10, 11)]
    return (ok and v[corner] == 0x8f and v[0x2000 + corner] == 0x08 | 5 and bar == [0x08 | 5] * 4
            and v[0x1800 + 32] == 0x8e and v[0x2000 + 0x1800] & 7 == 4 and v[0x2000 + 0x1800 + 8 * 32] & 0x0f == 7)


def shop_matches(g, pic, c1, c2):
    tiles, frame, pal = shown(g)
    ok = tiles == picture_2bpp(pic) and pal == expect_palette(c1, c2) and buffers(g) == [expect_palette(c1, c2)] * 2
    return ok, f'tiles {tiles == picture_2bpp(pic)} pal {pal} buffers {buffers(g)}'


def row_text(g, y, x0=0, x1=7):
    return ''.join(DIGITS.get(t, '?') for t in g.rd(f'wTilemap+{y * 20 + x0}', x1 - x0))


DIGITS = {0x7f: ' ', 0xf1: 'x', 0xf0: '$', **{0xf6 + d: str(d) for d in range(10)}}


def owned(g):
    t = row_text(g, 9, 0, 5).strip()
    return int(t[1:]) if t.startswith('x') else None


def mart_items(label):
    s = read('data/items/marts.asm').decode()
    block = s[s.index(f'mart_list {label}\n'):]
    return re.findall(r'dw (\w+)', block[:block.index('end_mart_list')])


def open_mart(g, mart):
    g.run_script(f'\topentext\n\tpokemart MARTTYPE_STANDARD, {mart}\n\tclosetext\n\tend')
    g.frames(150)
    g.press('A', after=150)  # Buy


def case_mart(rows):
    items = mart_items('MartGoldenrod2F1')
    g = new()
    give(g, ['SUPER_POTION'])  # 2 of them
    g.wr('wMoney', [0x00, 0xb6, 0x08])  # 46600
    g.frames(60)
    before = list(g.buf)
    open_mart(g, 'MART_GOLDENROD_2F_1')
    check('Mart: the top bar, the side bar and the frame of the picture', shop_box_ok(g))
    check('Mart: "Owned" on the side bar, "Money" and the money in the top bar',
          'Owned' in g.screen_text() and 'Money' in g.screen_text() and row_text(g, 0, 13, 20).strip() == '$46600', row_text(g, 0, 13, 20))
    if SHOTS:
        g.shot(os.path.join(SHOTS, 'mart.png'), 3)
    bad = []
    for it in items:
        ok, info = shop_matches(g, *rows[it])
        want = 2 if it == 'SUPER_POTION' else 0
        if not ok or owned(g) != want:
            bad.append((it, info, owned(g)))
        g.press('D', hold=8, after=40)
    check(f'Mart: each of the {len(items)} items shows its picture and how many are owned', not bad, bad)
    tiles, frame, pal = shown(g)
    check('Mart: Cancel shows no picture and no count', tiles == bytes(PIC_TILES * 16) and owned(g) is None, row_text(g, 9, 0, 5))
    for _ in items[1:]:
        g.press('U', hold=8, after=40)
    ok, info = shop_matches(g, *rows['SUPER_POTION'])
    check('Mart: back up to the Super Potion', ok and owned(g) == 2, info)
    g.press('A', after=60)   # how many: 1
    g.press('A', after=60)   # the price: Yes/No
    g.press('A', after=120)  # Yes
    for _ in range(4):
        g.press('A', after=60)
    ok, info = shop_matches(g, *rows['SUPER_POTION'])
    check('Mart: after buying one, 3 are owned, the money went down and the picture is back',
          ok and owned(g) == 3 and row_text(g, 0, 13, 20).strip() == '$45900' and shop_box_ok(g), f'{owned(g)} {row_text(g, 0, 13, 20)} {info}')
    for _ in range(3):
        g.press('B', after=80)
    g.press('B', after=80)
    for _ in range(6):
        g.press('B', after=40)
    g.frames(90)
    diff = sum(1 for a, b in zip(g.buf, before) if a != b)
    check('Mart: the map screen is as before after leaving', diff == 0, f'{diff} pixels differ')


def case_mart_tms():
    colors = type_colors()
    types = tm_types()
    items = mart_items('MartGoldenrod5F1')
    consts = read('constants/item_constants.asm').decode('latin-1')
    moves = re.findall(r'^\s+add_(?:tm|hm)\s+(\w+)', consts, re.M)
    g = new()
    nbytes = (g.const('NUM_TMHM_BITS') + 7) // 8
    g.wr('wTMsHMs', [0] * nbytes)  # an owned TM isn't listed
    g.wr('wMoney', [0x0f, 0x42, 0x3f])
    open_mart(g, 'MART_GOLDENROD_5F_1')
    bad = []
    for i, it in enumerate(items):
        t = types[moves.index(it[3:])]
        ok, info = shop_matches(g, 'tm_hm', *colors[KEYS.get(t, t)])
        if not ok or owned(g) != 0:
            bad.append((it, info, owned(g)))
        g.press('D', hold=8, after=40)
    check(f'Mart: {len(items)} TMs show the disc in their type\'s colours, none owned', not bad, bad)


def case_bp_shop(rows):
    s = read('data/events/bp_shops.asm').decode()
    block = s[s.index('BPShopTier1:'):]
    items = re.findall(r'bp_item (\w+), (\d+)', block[:block.index('dw -1')])
    g = new()
    give(g, ['PP_UP'])
    g.wr('wBattlePoints', [0, 57])
    a = g.sym['BPShopSpecial'][1]
    base = g.sym['SpecialsPointers'][1]
    g.run_script(f'\topentext\n\tsetval BPSHOP_TIER1\n\tdb special_command\n\tdw {(a - base) // 3}\n\tclosetext\n\tend')
    g.frames(240)
    check('BP shop: the picture box, "Owned", "BP" and the balance',
          shop_box_ok(g) and 'Owned' in g.screen_text() and 'BP' in g.screen_text().split('\n')[0]
          and row_text(g, 0, 13, 20).strip() == '57', row_text(g, 0, 13, 20))
    if SHOTS:
        g.shot(os.path.join(SHOTS, 'bp_shop.png'), 3)
    bad = []
    for it, price in items:
        ok, info = shop_matches(g, *rows[it])
        if not ok or owned(g) != (2 if it == 'PP_UP' else 0):
            bad.append((it, info, owned(g)))
        g.press('D', hold=8, after=40)
    check(f'BP shop: each of the {len(items)} items shows its picture and how many are owned', not bad, bad)
    for _ in items:
        g.press('U', hold=8, after=40)
    g.press('A', after=150)  # Exp. Candy L: costs 1 BP. OK?
    g.press('A', after=150)  # Yes
    g.press('A', after=150)  # Here you go!
    for _ in range(10):  # until the list is back
        if 'Here you go' not in g.screen_text():
            break
        g.press('A', after=60)
    check('BP shop: after buying an Exp. Candy L, 1 is owned and 56 BP are left',
          owned(g) == 1 and row_text(g, 0, 13, 20).strip() == '56', f'{owned(g)} {row_text(g, 0, 13, 20)}')


# ---------------------------------------------------------------- the box when an item is found or received
POPUP_X, POPUP_Y = 15, 7
TEXT_MIDDLE = rgb(8, 19, 28) + rgb(5, 5, 16)  # gfx/font/bg_text.pal


def text_palette(g):
    size = C.c_size_t(); bank = C.c_uint16()
    p = LIB.GB_get_direct_access(g.gb, 8, C.byref(size), C.byref(bank))
    pal = bytes((C.c_uint8 * size.value).from_address(p))[56:64]
    return [b & 0x7f if i % 2 else b for i, b in enumerate(pal)]


def popup_shown(g):
    """The box's frame, the picture's tiles and their attributes in the tilemap."""
    t = lambda x, y: g.rd(f'wTilemap+{y * 20 + x}')
    a = lambda x, y: g.rd(f'wAttrmap+{y * 20 + x}')
    tiles = all(t(POPUP_X + 1 + c, POPUP_Y + 1 + r) == 0x80 + r * 3 + c and a(POPUP_X + 1 + c, POPUP_Y + 1 + r) == 0x0f
                for r in range(3) for c in range(3))
    return tiles and t(POPUP_X, POPUP_Y) == 0xba  # the frame's top left corner


def popup_matches(g, pic, c1, c2):
    tiles = vram(g)[0x2800:0x2800 + PIC_TILES * 16]
    pal = text_palette(g)
    # on screen: the picture's area holds only the palette's four colours, and more than white
    colours = {g.buf[y * 160 + x] for y in range((POPUP_Y + 1) * 8, (POPUP_Y + 4) * 8)
               for x in range((POPUP_X + 1) * 8, (POPUP_X + 4) * 8)}
    ok = (popup_shown(g) and tiles == picture_2bpp(pic) and pal == expect_palette(c1, c2) and 2 <= len(colours) <= 4
          and buffers(g, 7) == [expect_palette(c1, c2)] * 2)
    return ok, f'box {popup_shown(g)} tiles {tiles == picture_2bpp(pic)} pal {pal} colours {len(colours)}'


def wait_text(g, word, frames=400):
    for _ in range(frames // 5):
        if word in ' '.join(g.screen_text().split()):
            return True
        g.frames(5)
    return False


def gift(item, extra=''):
    g = new()
    g.frames(60)
    before = list(g.buf)
    g.run_script(f'TestScript:\n\topentext\n{extra}\tverbosegiveitem {item}\n\twritetext .t\n\twaitbutton\n'
                 '\tclosetext\n\tend\n.t\n\ttext "Use it well."\n\tdone')
    return g, before


def finish(g, before, name, own_colours=True):
    for _ in range(12):
        if g.rd('wScriptRunning') == 0:
            break
        g.press('A', after=60)
    g.frames(90)
    diff = sum(1 for a, b in zip(g.buf, before) if a != b)
    if not own_colours:  # a closed portrait leaves its colours in the text palette's unused middle
        check(f'{name}: afterwards the map screen is as before', diff == 0 and not popup_shown(g), f'{diff} pixels differ')
        return
    check(f'{name}: afterwards the map screen is as before and the text palette has its own colours',
          diff == 0 and text_palette(g)[2:6] == TEXT_MIDDLE and not popup_shown(g), f'{diff} pixels differ, {text_palette(g)}')


def case_popup_gift(rows):
    g, before = gift('SUPER_POTION')
    wait_text(g, 'received')
    g.frames(30)
    ok, info = popup_matches(g, *rows['SUPER_POTION'])
    check('gift: the box shows the item\'s picture while "received" is up', ok, info)
    if SHOTS:
        g.shot(os.path.join(SHOTS, 'popup_gift.png'), 3)
    for _ in range(6):
        if wait_text(g, 'put the', 10):
            break
        g.press('A', after=40)
    ok, info = popup_matches(g, *rows['SUPER_POTION'])
    check('gift: the box stays through "put the item in the pocket"', ok, info)
    for _ in range(6):
        if wait_text(g, 'Use it well', 10):
            break
        g.press('A', after=40)
    g.frames(20)
    check('gift: the box is gone when the dialogue goes on', not popup_shown(g) and wait_text(g, 'Use it well', 10),
          ' '.join(g.screen_text().split())[-40:])
    finish(g, before, 'gift')

    g, before = gift('EGG_TICKET')
    wait_text(g, 'received')
    g.frames(30)
    check('gift of an item without a picture: no box', not popup_shown(g))
    finish(g, before, 'gift without a picture')

    colors = type_colors()
    types = tm_types()
    moves = re.findall(r'^\s+add_(?:tm|hm)\s+(\w+)', read('constants/item_constants.asm').decode('latin-1'), re.M)
    t = types[moves.index('HEADBUTT')]
    g, before = gift('TM_HEADBUTT')
    wait_text(g, 'received')
    g.frames(30)
    ok, info = popup_matches(g, 'tm_hm', *colors[KEYS.get(t, t)])
    check('gift of a TM: the disc in its type\'s colours', ok, info)
    finish(g, before, 'gift of a TM')

    # a full pocket: 20 stacks of other Medicine items
    num, lst = POCKET_LISTS[1]
    g, before = gift('SUPER_POTION')
    lo = g.const16('SUPER_POTION') & 0xff
    size = g.const('MAX_MEDICINE')
    if size:
        others = [x for x in range(1, 2 * size) if x != lo][:size]
        g.wr(num, size)
        g.wr(lst, sum(([x, 99] for x in others), []) + [0xff])
        wait_text(g, 'received')
        g.frames(30)
        ok, info = popup_matches(g, *rows['SUPER_POTION'])
        for _ in range(8):
            if wait_text(g, 'Use it well', 10):
                break
            g.press('A', after=40)
        g.frames(20)
        check('gift with a full pocket: the box shows, then goes with the "full" text', ok and not popup_shown(g), info)
        finish(g, before, 'gift with a full pocket')


def ground_item(name, mapc, x, y, item, rows):
    """The item ball or hidden item at (x, y), taken from a side tile."""
    for dx, dy, face in [(0, 1, 'U'), (0, -1, 'D'), (1, 0, 'L'), (-1, 0, 'R')]:
        g = new()
        g.run_script(f'TestScript:\n\twarp {mapc}, {x + dx}, {y + dy}\n\tend')
        g.frames(240)
        g.press(face, hold=1, after=20)
        g.press('A', after=30)
        if not wait_text(g, 'found', 200):
            continue
        g.frames(40)
        ok, info = popup_matches(g, *rows[item])
        check(f'{name}: the box shows {item} with the "found" text', ok, info)
        if SHOTS:
            g.shot(os.path.join(SHOTS, f'popup_{name.replace(" ", "_")}.png'), 3)
        for _ in range(40):
            g.press('B', after=12)
        g.frames(60)
        check(f'{name}: afterwards no box, the text palette has its own colours',
              not popup_shown(g) and text_palette(g)[2:6] == TEXT_MIDDLE and g.rd('wScriptRunning') == 0, text_palette(g))
        return
    check(f'{name}: the item was found', False, 'no side worked')


def region(g, x, y, w, h):
    return [g.buf[r * 160 + c] for r in range(y * 8, (y + h) * 8) for c in range(x * 8, (x + w) * 8)]


def case_popup_portrait(rows):
    """A gift during a portrait dialogue: the portrait (or Pokemon picture) makes way for the
    box and comes back unchanged."""
    for name, opener, box in (('trainer portrait', 'opendialog FALKNER', (0, 8, 5, 4)),
                              ('Pokemon picture', 'openpokedialog CYNDAQUIL', (7, 4, 7, 7))):
        g = new()
        g.frames(60)
        before = list(g.buf)
        stack = g.rd16('wWindowStackPointer')
        g.run_script(f'TestScript:\n\t{opener}\n\twritetext .t0\n\twaitbutton\n\tverbosegiveitem SUPER_POTION\n'
                     '\twritetext .t\n\twaitbutton\n\tclosedialog\n\tend\n'
                     '.t0\n\ttext "Take this."\n\tdone\n.t\n\ttext "Use it well."\n\tdone')
        wait_text(g, 'Take this')
        g.frames(40)
        pic, pal, tiles = region(g, *box), text_palette(g), vram(g)[0x2800:0x2800 + 49 * 16]
        check(f'{name}: shown before the gift', pic != region_of(before, *box) and pal[2:6] != TEXT_MIDDLE, str(pal))
        g.press('A', after=40)
        wait_text(g, 'received')
        g.frames(30)
        ok, info = popup_matches(g, *rows['SUPER_POTION'])
        check(f'{name}: the box shows the item, and the picture has made way for the map',
              ok and region(g, *box) == region_of(before, *box), info)
        if SHOTS:
            g.shot(os.path.join(SHOTS, f'popup_{name.split()[0]}.png'), 3)
        for _ in range(6):
            if wait_text(g, 'Use it well', 10):
                break
            g.press('A', after=40)
        g.frames(40)
        check(f'{name}: back unchanged (pixels, colours, tiles) when the dialogue goes on',
              not popup_shown(g) and region(g, *box) == pic and text_palette(g) == pal
              and vram(g)[0x2800:0x2800 + 49 * 16] == tiles, str(text_palette(g)))
        finish(g, before, name, own_colours=False)
        check(f'{name}: no window left open', g.rd16('wWindowStackPointer') == stack)
    # the dialogue closes while the box is still up
    g = new()
    g.frames(60)
    before = list(g.buf)
    stack = g.rd16('wWindowStackPointer')
    b, a = g.sym['ShowItemPicturePopup']
    g.run_script(f'TestScript:\n\topendialog FALKNER\n\tgiveitem SUPER_POTION\n\tdb callasm_command\n\tdb {b}\n\tdw {a}\n\twritetext .t\n'
                 '\twaitbutton\n\tclosedialog\n\tend\n.t\n\ttext "Use it well."\n\tdone')
    wait_text(g, 'Use it well')
    g.frames(30)
    ok, info = popup_matches(g, *rows['SUPER_POTION'])
    check('portrait, box still up at closedialog: the box shows', ok, info)
    finish(g, before, 'portrait, box still up at closedialog', own_colours=False)
    check('portrait, box still up at closedialog: no window left open', g.rd16('wWindowStackPointer') == stack)


def region_of(buf, x, y, w, h):
    return [buf[r * 160 + c] for r in range(y * 8, (y + h) * 8) for c in range(x * 8, (x + w) * 8)]


POCKET_GIFTS = (('REPEL', 'Item Pocket', 'MAX_ITEMS'), ('SUPER_POTION', 'Medicine Pocket', 'MAX_MEDICINE'),
                ('ULTRA_BALL', 'Ball Pocket', None), ('ORAN_BERRY', 'Berry Pocket', None),
                ('LEFTOVERS', 'Held Item Pocket', 'MAX_HELD'), ('EXP_CANDY_XL', 'Training Pocket', 'MAX_TRAINING'),
                ('TM_HEADBUTT', 'TM Pocket', None), ('BICYCLE', 'Key Pocket', None),
                ('NUGGET', 'Treasure Pocket', 'MAX_TREASURES'))


def box_rows(g):
    return g.screen_text().split('\n')[13:17]


def case_pocket_texts():
    """The "put the item in the pocket" and "pocket is full" texts fit the text box for every
    pocket's name."""
    for item, pocket, size in POCKET_GIFTS:
        g, _ = gift(item)
        wait_text(g, 'received')
        for _ in range(8):
            if any(pocket + '.' in r for r in box_rows(g)):
                break
            g.press('A', after=50)
        rows = box_rows(g)
        ok = any(r[1:19].rstrip().endswith(' in') for r in rows) and any(r[1:19].strip() == pocket + '.' for r in rows)
        check(f'{item}: "... in / {pocket}." inside the text box', ok, [r for r in rows if r.strip()])
        if not size:
            continue
        g, _ = gift(item)
        p, lo = item_pocket(g, item)
        num, lst = POCKET_LISTS[p]
        n = g.const(size)
        others = [x for x in range(1, 2 * n) if x != lo][:n]
        g.wr(num, n)
        g.wr(lst, sum(([x, 99] for x in others), []) + [0xff])
        wait_text(g, 'received')
        for _ in range(8):
            if wait_text(g, 'is full', 10):
                break
            g.press('A', after=50)
        g.frames(40)
        rows = box_rows(g)
        ok = any(r[1:19].strip() == pocket for r in rows) and any(r[1:19].strip().startswith('is full') for r in rows)
        check(f'{item}: "{pocket} / is full" inside the text box', ok, [r for r in rows if r.strip()])


def case_popup_ground(rows):
    ground_item('item ball', 'ROUTE_46', 1, 15, 'EXP_CANDY_S', rows)
    ground_item('hidden item', 'ROCK_TUNNEL_1F', 21, 15, 'POWER_BELT', rows)


def case_popup_fruit(rows):
    g = new()
    g.frames(60)
    before = list(g.buf)
    trees = re.findall(r'dw (\w+)\s*;', read('data/items/fruit_trees.asm').decode())
    tree = trees.index('MINT') + 1
    nflags = (len(trees) + 7) // 8
    g.wr('wFruitTreeFlags', [0] * nflags)
    b, a = g.sym['FruitTreeScript']
    g.wr('wCurFruitTree', tree)
    g.run_script(f'TestScript:\n\tdb farsjump_command\n\tdb {b}\n\tdw {a}\n')
    shown = False
    for _ in range(20):
        if wait_text(g, 'Obtained', 10) or wait_text(g, 'obtained', 10):
            g.frames(40)
            shown, info = popup_matches(g, *rows['MINT'])
            break
        g.press('A', after=40)
    check('fruit tree: the box shows the Mint with the "obtained" text', shown, ' '.join(g.screen_text().split())[-60:])
    finish(g, before, 'fruit tree')


def case_popup_follower(rows):
    g = new()
    g.run_script('\tsetevent EVENT_TRAVEL_PROF_CALLED\n\tend')
    g.frames(30)
    item = g.const16('NUGGET')
    g.wr('wFollowerPickupItem', [item & 0xff, item >> 8])
    g.wr('hLastTalked', g.const('FOLLOWER_OBJECT'))
    b, a = g.sym['_FollowerScript']
    g.run_script(f'\tdb farsjump_command\n\tdb {b}\n\tdw {a}\n')
    shown, info = False, ''
    for _ in range(40):
        if wait_text(g, 'received', 20):
            g.frames(40)
            shown, info = popup_matches(g, *rows['NUGGET'])
            break
        g.press('A', after=10)
    check('follower\'s Pickup: the box shows the Nugget with the "received" text', shown,
          info + ' ' + ' '.join(g.screen_text().split())[-60:])
    for _ in range(12):
        if g.rd('wScriptRunning') == 0:
            break
        g.press('A', after=60)
    g.frames(60)
    check('follower\'s Pickup: afterwards no box', not popup_shown(g) and g.rd('wScriptRunning') == 0)


GIFT_SCRIPTS = [
    # (script label, setup lines, the item)
    ('GoldenrodBikeShopClerkScript', ['clearevent EVENT_GOT_BICYCLE'], 'BICYCLE'),
    ('MauvilleBikeShopClerkScript', ['clearevent EVENT_GOT_BICYCLE'], 'BICYCLE'),
    ('CeruleanBikeShopClerkScript', ['clearevent EVENT_GOT_BICYCLE'], 'BICYCLE'),
    ('CianwoodPharmacist', ['clearevent EVENT_GOT_SECRETPOTION_FROM_PHARMACY', 'setevent EVENT_JASMINE_EXPLAINED_AMPHYS_SICKNESS'],
     'SECRETPOTION'),
    ('CeladonCafeTrashcan', ['clearevent EVENT_FOUND_LEFTOVERS_IN_CELADON_CAFE'], 'LEFTOVERS'),
    ('DragonsDenB1FDragonFangScript', [], 'DRAGON_FANG'),
    ('PokemonFanClubClefairyGuyScript', ['clearevent EVENT_GOT_LOST_ITEM_FROM_FAN_CLUB', 'setevent EVENT_RETURNED_MACHINE_PART',
                                         'setevent EVENT_MET_COPYCAT_FOUND_OUT_ABOUT_LOST_ITEM'], 'LOST_ITEM'),
    ('RageCandyBarMerchantScript', ['clearevent EVENT_CLEARED_ROCKET_HIDEOUT'], 'RAGECANDYBAR'),
    ('PokefanM_DairyFarmer', ['setevent EVENT_HEALED_MOOMOO'], 'MOOMOO_MILK'),
    ('AideScript_GiveYouBalls', [], 'POKE_BALL'),
    # counters and machines: the first entry of their menu; the box goes before the menu is back
    ('GoldenrodGameCornerTMVendorScript', ['giveitem COIN_CASE', 'givecoins 5000'], 'RARE_CANDY'),
    ('MauvilleGameCornerTMVendorScript', ['giveitem COIN_CASE', 'givecoins 5000'], 'RARE_CANDY'),
    ('CeladonGameCornerPrizeRoomTMVendor', ['giveitem COIN_CASE', 'givecoins 5000'], 'TM_SUBSTITUTE'),
    ('CeladonDeptStore6FVendingMachine', [], 'FRESH_WATER'),
    ('GoldenrodVendingMachine', [], 'FRESH_WATER'),
    ('LilycoveDeptStore6FVendingMachine', [], 'FRESH_WATER'),
]
GIFT_LINES = 23  # showitempicture lines in the map scripts


def expected(rows, item):
    """(picture, light colour, dark colour) of an item or a TM."""
    if not item.startswith('TM_'):
        return rows[item]
    moves = re.findall(r'^\s+add_(?:tm|hm)\s+(\w+)', read('constants/item_constants.asm').decode('latin-1'), re.M)
    t = tm_types()[moves.index(item[3:])]
    return ('tm_hm',) + tuple(type_colors()[KEYS.get(t, t)])


def case_popup_scripts(rows):
    """Gifts with their own text: the box comes up in each script and is gone at its end."""
    import glob
    count = sum(open(f, encoding='latin-1').read().count('\tshowitempicture\n')
                for f in glob.glob(os.path.join(CSE, 'game', 'maps', '**', '*.asm'), recursive=True))
    check(f'{GIFT_LINES} showitempicture lines in the map scripts', count == GIFT_LINES, count)
    for label, setup, item in GIFT_SCRIPTS:
        g = new()
        g.wr('wNumKeyItems', 0); g.wr('wKeyItems', 0xff)
        g.wr('wMoney', [0x01, 0x86, 0xa0])
        b, a = g.sym[label]
        body = ''.join(f'\t{l}\n' for l in setup)
        g.run_script(f'TestScript:\n{body}\tdb farsjump_command\n\tdb {b}\n\tdw {a}\n')
        shown, info = False, ''
        for _ in range(30):
            g.frames(30)
            if popup_shown(g):
                g.frames(30)
                shown, info = popup_matches(g, *expected(rows, item))
                break
            g.press('A', after=20)
        check(f'{label}: the box shows {item}', shown, info + ' ' + ' '.join(g.screen_text().split())[-50:])
        for _ in range(40):  # B through the rest: it also leaves a menu that comes back
            if g.rd('wScriptRunning') == 0:
                break
            g.press('B', after=50)
            if 'Cancel' in g.screen_text() and popup_shown(g):
                check(f'{label}: the box is gone when the menu is back', False)
        g.frames(60)
        check(f'{label}: at the end no box, the text palette has its own colours',
              g.rd('wScriptRunning') == 0 and not popup_shown(g) and text_palette(g)[2:6] == TEXT_MIDDLE, text_palette(g))


def main():
    files, rows, order = table()
    case_table(files, rows, order)
    case_pack(rows)
    case_every_item(rows, order)
    case_switch_pockets(rows)
    case_tms()
    case_leave_pack(rows)
    case_battle(rows)
    case_mart(rows)
    case_mart_tms()
    case_bp_shop(rows)
    case_popup_gift(rows)
    case_pocket_texts()
    case_popup_portrait(rows)
    case_popup_ground(rows)
    case_popup_fruit(rows)
    case_popup_follower(rows)
    case_popup_scripts(rows)
    print(f'{len(FAILS)} failure(s)')
    sys.exit(1 if FAILS else 0)


if __name__ == '__main__':
    main()
