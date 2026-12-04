"""The Pokedex's main screen: a grid of menu icons in their species' own colours (BG tiles
whose colours LCDBandColors changes from row to row), the selected Pokemon's panel, scrolling
by rows, and the way to and from the other Pokedex screens.

    python3 test_pokedex_list.py ROM SYM STATE [--shots DIR]
"""
import os
import re
import sys
import tempfile
from PIL import Image
import battle_test as bt
from battle_test import Game

ROM, SYM, STATE = sys.argv[1:4]
SHOTS = sys.argv[sys.argv.index('--shots') + 1] if '--shots' in sys.argv else None
CSE = os.environ.get('CSE', '.')
results = []
TMP = tempfile.mkdtemp()
COLS, ROWS, GRID_X, GRID_Y, PITCH = 5, 3, 3, 9, 3
ICON_TILE, DOT_TILE = 0x80, 0xd0
BLANK_TILE = DOT_TILE + 4
GRAY = (21 | 21 << 5 | 21 << 10, 12 | 12 << 5 | 12 << 10)


def check(name, ok, info=''):
    ok = bool(ok)
    results.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''))


def image(g):
    p = os.path.join(TMP, 's.png')
    g.shot(p, 1)
    return Image.open(p).convert('RGB')


def grid_pixels(g):
    return image(g).crop((16, 64, 144, 136)).tobytes()


def new(seen=0xff, caught=0xb6):
    """A game with the given byte pattern in every byte of the seen and caught flags
    (None: the save's own)."""
    g = Game(ROM, SYM, STATE)
    bt.LIB.GB_set_rendering_disabled(g.gb, False)
    if seen is not None:
        n = g.sym['wEndPokedexSeen'][1] - g.sym['wPokedexSeen'][1]
        g.wr('wPokedexSeen', [seen] * n)
        g.wr('wPokedexCaught', [caught] * n)
    return g


def open_dex(g):
    g.press('START', after=40)
    rows = [r for r in g.screen_text().split('\n') if r.strip()]
    target = [k for k, r in enumerate(rows) if 'dex' in r][0] + 1
    for _ in range(14):
        if g.rd('wMenuCursorY') == target:
            break
        g.press('D', hold=6, after=14)
    g.press('A', after=10)
    g.frames(240)


def order(g):
    """The list: species indexes in display order."""
    n = g.rd('wDexListingEnd') | g.rd('wDexListingEnd+1') << 8
    raw = g.rd('wPokedexOrder', 2 * n)
    return [raw[2 * i] | raw[2 * i + 1] << 8 for i in range(n)]


def flag(g, table, index):
    b = g.rd(f'{table}+{(index - 1) // 8}')
    return b >> ((index - 1) % 8) & 1


def follower_colors():
    """Each species index's two icon colours, from data/pokemon/follower_palettes.asm."""
    out = []
    for line in open(os.path.join(CSE, 'data/pokemon/follower_palettes.asm')):
        line = line.split(';')[0].strip()
        if not line.startswith('RGB'):
            continue
        n = [int(x) for x in re.findall(r'\d+', line)]
        out += [n[i] | n[i + 1] << 5 | n[i + 2] << 10 for i in range(0, len(n), 3)]
    return out  # 4 colours per species: normal light, dark, shiny light, dark


def row_colors(g, v):
    """Visible row v's colours as its wBandColors entry holds them: a pair per column."""
    ring = g.rd('wDexListRing')
    entry = (ring + v + ROWS - 1) % ROWS
    out = []
    for c in range(COLS):
        b = g.rd(f'wBandColors+{entry * 34 + 2 + c * 5}', 5)
        out.append((b[0], b[1] | b[2] << 8, b[3] | b[4] << 8))
    return out


def cell_tiles(g, v, c):
    tm = g.sym['wTilemap'][1]
    y, x = GRID_Y + PITCH * v, GRID_X + PITCH * c
    return [g.rd(tm + (y + dy) * 20 + x + dx) for dy in range(2) for dx in range(2)]


def check_grid(g, name, pals):
    """Every visible cell: its tiles and its colours against the list, the flags and the data."""
    lst = order(g)
    top = g.rd('wDexListTopRow')
    bad = []
    for v in range(ROWS):
        colors = row_colors(g, v)
        for c in range(COLS):
            i = (top + v) * COLS + c
            tiles = cell_tiles(g, v, c)
            if i >= len(lst):
                want = [BLANK_TILE] * 4
            elif not flag(g, 'wPokedexSeen', lst[i]):
                want = list(range(DOT_TILE, DOT_TILE + 4))
            else:
                t = ICON_TILE + ((top + v) % 4 * COLS + c) * 4
                want = list(range(t, t + 4))
                caught = flag(g, 'wPokedexCaught', lst[i])
                wc = tuple(pals[lst[i] * 4:lst[i] * 4 + 2]) if caught else GRAY
                if colors[c][1:] != wc or colors[c][0] != 0x80 | (2 + c) * 8 + 2:
                    bad.append((v, c, 'colours', [hex(x) for x in colors[c]], [hex(x) for x in wc]))
            if tiles != want:
                bad.append((v, c, 'tiles', tiles, want))
    check(name, not bad, str(bad[:3]))


def selected(g):
    return (g.rd('wDexListingScrollOffset') | g.rd('wDexListingScrollOffset+1') << 8) + g.rd('wDexListingCursor')


def lcd_state(g):
    target = g.rd('hFunctionTargetLo') | g.rd('hFunctionTargetHi') << 8
    return g.rd(0xFF41) & 0x78, g.rd(0xFFFF) & 2, target


def steady(g, key, frames=70):
    """Press a direction and watch every frame: each must show the grid as it was before or
    as it is afterwards. Returns the frames that show neither."""
    before = grid_pixels(g)
    seq = []
    g.hold(key, True)
    for i in range(frames):
        g.frames(1)
        if i == 3:
            g.hold(key, False)
        seq.append(grid_pixels(g))
    return [i for i, f in enumerate(seq) if f not in (before, seq[-1])]


def main():
    pals = follower_colors()
    g = new()
    before = lcd_state(g)
    open_dex(g)
    lst = order(g)
    rows = g.screen_text().split('\n')
    check('opens on the first Pokemon: its number and name in the panel',
          selected(g) == 0 and f'No.{lst[0]:03d}' in rows[2] and rows[3][8:].strip(), str(rows[1:4]))
    check_grid(g, 'the first three rows: icons in their blocks of tiles; own colours if caught, gray if only seen', pals)
    on = lcd_state(g)
    check('the colour changes are on (LYC interrupt, LCDBandColors)',
          on[0] == 0x40 and on[1] and on[2] == g.sym['LCDBandColors'][1], str(on))
    frames = {grid_pixels(g) for _ in range(40) if not g.frames(1)}
    check('the grid is steady over 40 frames', len(frames) == 1, f'{len(frames)} different frames')
    if SHOTS:
        g.shot(os.path.join(SHOTS, 'dex_list.png'), 2)

    # the three rows really show three sets of colours: a caught cell's pixels differ by row
    im = image(g)
    def cell(v, c):
        return im.crop(((GRID_X + PITCH * c) * 8, (GRID_Y + PITCH * v) * 8, (GRID_X + PITCH * c) * 8 + 16, (GRID_Y + PITCH * v) * 8 + 16))
    shown = [len(set(cell(v, c).getdata())) for v in range(ROWS) for c in range(COLS)]
    check('every cell with a seen Pokemon draws an icon (more than one colour)', all(n > 1 for n in shown), str(shown))

    # moving in the grid
    g.press('R', hold=4, after=30)
    check('Right: the next Pokemon', selected(g) == 1 and f'No.{lst[1]:03d}' in g.screen_text().split('\n')[2])
    g.press('D', hold=4, after=30)
    check('Down: the Pokemon below', selected(g) == 1 + COLS)
    g.press('L', hold=4, after=30)
    g.press('L', hold=4, after=30)
    check('Left from the first column: the end of the row above', selected(g) == COLS - 1 and g.rd('wDexListTopRow') == 0, selected(g))
    g.press('U', hold=4, after=30)
    check('Up on the first row: nothing', selected(g) == COLS - 1)
    for _ in range(COLS - 1):
        g.press('L', hold=4, after=20)
    g.press('L', hold=4, after=30)
    check('Left on the first Pokemon: nothing', selected(g) == 0)

    # scrolling: frame by frame
    odd = []
    for key in 'DDDDDD':
        odd += steady(g, key)
    check('six steps down (four of them scroll): every frame shows the old or the new grid', not odd and g.rd('wDexListTopRow') == 4, f'{odd} top {g.rd("wDexListTopRow")}')
    check_grid(g, 'after scrolling down: tiles and colours', pals)
    odd = []
    for key in 'UUUU':
        odd += steady(g, key)
    check('four steps up (two of them scroll): every frame shows the old or the new grid', not odd and g.rd('wDexListTopRow') == 2, f'{odd} top {g.rd("wDexListTopRow")}')
    check_grid(g, 'after scrolling up: tiles and colours', pals)

    # the picture and the types come when the cursor rests
    g.press('R', hold=2, after=2)
    blank = len(set(image(g).crop((0, 8, 56, 64)).getdata())) == 1
    g.frames(90)
    drawn = len(set(image(g).crop((0, 8, 56, 64)).getdata())) > 2
    check('the picture is blank right after a move and drawn once the cursor rests', blank and drawn, f'{blank} {drawn}')

    # holding Down
    top = g.rd('wDexListTopRow')
    g.hold('D', True)
    g.frames(120)
    g.hold('D', False)
    g.frames(80)
    moved = g.rd('wDexListTopRow') - top
    check('holding Down for two seconds scrolls at least 15 rows', moved >= 15, moved)
    check_grid(g, 'after holding Down: tiles and colours', pals)

    # the entry screen and back
    want = selected(g)
    g.press('A', after=150)
    check('A opens the entry: the colour changes are off', lcd_state(g) == before and 'HT' in g.screen_text(), str(lcd_state(g)))
    g.press('D', after=100)
    g.press('D', after=100)
    g.press('B', after=200)
    check('Down twice on the entry, then B: the grid is back, two Pokemon further on',
          selected(g) == want + 2 and lcd_state(g)[2] == g.sym['LCDBandColors'][1], f'{want} -> {selected(g)}')
    check_grid(g, 'back from the entry: tiles and colours', pals)

    # the option and search screens and back
    g.press('SEL', after=150)
    opt = 'MODE' in g.screen_text() and lcd_state(g) == before
    g.press('B', after=200)
    check('Select: the options; B: the grid again', opt and lcd_state(g)[0] == 0x40 and selected(g) == want + 2)
    g.press('START', after=150)
    srch = 'SEARCH' in g.screen_text().upper() and lcd_state(g) == before
    g.press('B', after=200)
    check('Start: the search; B: the grid again', srch and lcd_state(g)[0] == 0x40)

    # the end of the list
    for _ in range(40):
        g.hold('D', True)
        g.frames(60)
        g.hold('D', False)
        g.frames(4)
        if selected(g) >= len(lst) - COLS:
            break
    for _ in range(COLS):
        g.press('R', hold=4, after=20)
    g.frames(60)
    last_row = (len(lst) - 1) // COLS
    check('the end of the list: the last Pokemon, the last row at the bottom',
          selected(g) == len(lst) - 1 and g.rd('wDexListTopRow') == max(0, last_row - 2), f'{selected(g)} of {len(lst)}')
    check_grid(g, 'the end of the list: tiles and colours (blank cells past the end)', pals)
    g.press('D', hold=4, after=30)
    g.press('R', hold=4, after=30)
    check('Down and Right on the last Pokemon: nothing', selected(g) == len(lst) - 1)

    g.press('B', after=120)
    check('B closes the Pokedex: the LCD interrupt settings are back', lcd_state(g) == before, f'{before} {lcd_state(g)}')

    # the other orders
    for mode, presses in (('Old', 1), ('A to Z', 2)):
        g = new()
        open_dex(g)
        g.press('SEL', after=150)
        for _ in range(presses):
            g.press('D', after=20)
        g.press('A', after=300)
        lst = order(g)
        rows = g.screen_text().split('\n')
        check(f'{mode} mode: the grid in that order', g.rd('wCurDexMode') == presses and f'No.{lst[0]:03d}' in rows[2], str(rows[2:4]))
        check_grid(g, f'{mode} mode: tiles and colours', pals)

    # the save as it is: mostly unseen
    g = new(seen=None)
    open_dex(g)
    check_grid(g, "the save's own Pokedex: dots for unseen Pokemon", pals)
    if SHOTS:
        g.shot(os.path.join(SHOTS, 'dex_list_save.png'), 2)
    for _ in range(10):
        g.press('D', hold=4, after=10)
    g.frames(60)
    check_grid(g, "the save's own Pokedex, scrolled", pals)

    print(f'{sum(results)}/{len(results)} passed')
    sys.exit(0 if all(results) else 1)


if __name__ == '__main__':
    main()
