"""The stats screen's gradient (engine/gfx/menu_gradient.asm, LCDMenuGradient in home/lcd.asm).

python3 test_stats_gradient.py ROM.gbc ROM.sym STATE [colors screen vram white fainted anim input subpage off egg battle]

colors  the bands' colors in wLYOverrides: type colors above (two types, one type), the page's
        color below, on every page
screen  every line of the screen shows its band's color while the screen is idle; the interrupt
        is on in the stats screen and off again in the party menu
vram    with Field Colors off the same ROM has no gradient: tiles, maps and sprites must be the
        same with it on, on every page, the sub-pages, after a switch and back in the party menu,
        but for what keeps the pic's white (its tiles, its palette in the pic's box, its sprites)
white   white inside the pic's outline (engine/pokemon/stats_pic_white.asm): every pixel of the
        screen against the same ROM with Field Colors off, on every page
fainted the same for a Pokemon without an animation
anim    the same through the pic's opening animation, frame by frame
input   a short press during that animation is not lost; the moves page keeps its icons
subpage the moves sub-page: no white behind its text, and the page after it as before
off     Field Colors off: no interrupt, the top of the screen white
egg     an Egg's screen has no gradient
battle  the stats screen in a battle has it, and the battle field's gradient runs again after it
"""
import collections
import os
import re
import sys

import test_region_travel as R
import harness as H
from gb import LIB

check = R.check
ROM = sys.argv[1]
TOP_BANDS, BANDS = 32, 72
PALS_A = 0x8000
PAGE_PALS = (0, 2, 7)
WHITE_TILE = 22 * 4  # the first tile of the sprites for the pic's white, in VRAM bank 1
WHITE_TILES = slice(0x2000 + WHITE_TILE * 16, 0x2000 + (WHITE_TILE + 32) * 16)


def party(mons):
    g = R.setup(badges=8)
    g.wr('wPartyCount', 0)
    g.wr('wPartySpecies', 0xff)
    for line in mons:
        g.script('\t' + line, 60)
        for _ in range(6):
            g.press('B', after=20)
    return g


def field_colors(g, on):
    v = g.rd('wControlOptions')
    g.wr('wControlOptions', (v & ~1) | (0 if on else 1))


def open_stats(g, wait=260):
    g.press('START', after=60)
    g.press('A', after=60)
    g.press('A', after=40)
    g.press('A', after=wait)


def table(g):
    t = g.rd('wLYOverrides', BANDS * 2)
    t = [t[i] | t[i + 1] << 8 for i in range(0, BANDS * 2, 2)]
    # (the moves page: one band changes the sprites instead, and keeps the color above it)
    return [t[i - 1] if i and v == 0 else v for i, v in enumerate(t)]


def rgb(v):
    return v & 31, v >> 5 & 31, v >> 10 & 31


def running(g):
    lo, hi = g.sym['LCDMenuGradient'][1] & 0xff, g.sym['LCDMenuGradient'][1] >> 8
    return g.rd('hFunctionTargetLo') == lo and g.rd('hFunctionTargetHi') == hi and bool(g.rd(0xFFFF) & 2)


def type_colors():
    """The table StatsGradientTypeColors, read from the source, by type name."""
    src = open(os.environ['CSE'] + '/engine/gfx/menu_gradient.asm').read()
    return {m.group(4): (int(m.group(1)), int(m.group(2)), int(m.group(3)))
            for m in re.finditer(r'\tdb (\d+), (\d+), (\d+) ; (\w+)', src)}


def page_color(g):
    lo, hi = g.rd('wBGPals1', 2)
    return rgb(lo | hi << 8)


def lighter(c):
    return tuple(31 - (((31 - v) * 7 + 8) >> 4) for v in c)


def steps_even(vals):
    """A channel's values down the bands: one direction, a level at a time."""
    d = [b - a for a, b in zip(vals, vals[1:])]
    return all(x in (0, 1) for x in d) or all(x in (0, -1) for x in d)


def case_colors():
    tc = type_colors()
    for species, t1, t2 in (('CHARIZARD', 'FIRE', 'DRAGON'), ('ARCANINE', 'FIRE', None), ('GENGAR', 'GHOST', 'POISON')):
        g = party([f'givepoke {species}, 50'])
        open_stats(g)
        for page in range(4):
            t = table(g)
            top, bottom = t[:TOP_BANDS], t[TOP_BANDS:]
            label = f'{species}, page {page + 1}'
            check(f'{label}: the top band is the first type\'s color', rgb(top[0]) == tc[t1], rgb(top[0]))
            want = tc[t2] if t2 else (31, 31, 31)
            check(f'{label}: the last band above the divider is the second type\'s color (white with one type)',
                  rgb(top[-1]) == want, rgb(top[-1]))
            check(f'{label}: the top half\'s colors go to the top half\'s palettes, the others to the page\'s',
                  all(v & PALS_A for v in top) and not any(v & PALS_A for v in bottom))
            pc = page_color(g)
            check(f'{label}: the page\'s color at the bottom, a lighter one under the divider',
                  rgb(bottom[-1]) == pc and rgb(bottom[0]) == lighter(pc), (rgb(bottom[0]), rgb(bottom[-1]), pc))
            check(f'{label}: each channel changes a level at a time, in one direction',
                  all(steps_even([rgb(v)[ch] for v in half]) for half in (top, bottom) for ch in range(3)))
            g.press('R', after=120)


def line_colors(g):
    """Per screen line, the most common of the pixels that have a band's color (or white)."""
    t = table(g)
    f = lambda x: (x << 3) | (x >> 2)
    want = [(f(r) << 16) | (f(gr) << 8) | f(b) for r, gr, b in (rgb(v) for v in t)]
    cand = set(want) | {0xffffff}
    bad = []
    for y in range(144):
        c = collections.Counter(p & 0xffffff for p in g.buf[y * 160:(y + 1) * 160] if p & 0xffffff in cand)
        if c and c.most_common(1)[0][0] != want[y // 2]:
            bad.append(y)
    return bad


def case_screen():
    g = party(['givepoke CHARIZARD, 50', 'givepoke DEWGONG, 50'])
    LIB.GB_set_rendering_disabled(g.gb, False)
    check('no gradient interrupt on the map', not running(g))
    open_stats(g, wait=400)
    check('the gradient\'s interrupt is on in the stats screen', running(g))
    for page in range(4):
        bad = 0
        for _ in range(60):
            g.frames(1)
            bad += bool(line_colors(g))
        # (a VBlank that runs long holds a band's color back for a frame now and then)
        check(f'page {page + 1}: every line shows its band\'s color through 60 frames (one frame may slip)',
              bad <= 1, f'{bad} frames')
        g.press('R', after=120)
    g.press('D', after=400)
    bad = sum(bool(line_colors(g)) for _ in range(60) if not g.frames(1))
    check('after a switch to the next Pokemon: the same', running(g) and bad <= 1, f'{bad} frames')
    g.press('B', after=120)
    check('back in the party menu: the interrupt is off', not running(g))
    # (the party menu has its own colors by line there: test_menu_colors.py)
    g.press('B', after=200)
    check('and on the map, the bands\' colors are cleared', not running(g) and not any(g.rd('wLYOverrides', 144)))
    stat = g.rd(0xFF41)
    check('STAT is as it was (the HBlank source)', stat & 0x78 == 0x08, hex(stat))


def snapshots(g, on):
    # (The long waits are for the pic's animation to be over; and the map's tileset leaves what was in the scratch RAM in its unused tiles,
    # so that is made the same first.)
    g.load('stats_gradient.state')  # (the same two Pokemon both times: givepoke's are random)
    field_colors(g, on)
    out = {}

    def snap(name):
        g.frames(30)
        out[name] = (H.vram(g), bytes(b for s in H.oam(g) for b in s))
    open_stats(g, wait=700)
    for page in range(4):
        snap(f'page {page + 1}')
        if page == 1:  # the moves page's sub-page
            g.press('A', after=90)
            g.press('D', after=60)
            snap('the moves sub-page')
            g.press('B', after=600)
            snap('back from the moves sub-page')
        if page == 2:  # the stats page's DVs and EVs
            g.press('A', after=90)
            snap('the DVs')
            g.press('A', after=90)
            snap('the EVs')
            g.press('A', after=90)
        g.press('R', after=120)
    g.press('D', after=400)
    snap('the next Pokemon')
    g.press('U', after=400)
    snap('the first one again')
    g.press('B', after=150)
    snap('the party menu')
    g.wr('wDecompressScratch', [0] * 0x1000)
    g.press('B', after=150)
    g.press('B', after=150)
    snap('the map')
    return out, running(g)


def case_vram():
    g = party(['givepoke CHARIZARD, 50', 'givepoke DEWGONG, 50'])
    g.save('stats_gradient.state')
    a, _ = snapshots(g, True)
    b, _ = snapshots(g, False)
    for name in a:
        va, oa = a[name]
        vb, ob = b[name]
        va, vb = bytearray(va), bytearray(vb)
        for v in (va, vb):
            v[WHITE_TILES] = bytes(len(range(*WHITE_TILES.indices(len(v)))))
            if name not in ('the party menu', 'the map'):
                for i in range(7 * 7):
                    v[0x3800 + i // 7 * 32 + i % 7] &= ~7  # the box's palettes in the attribute map
        oa = b''.join(bytes(4) if oa[i + 2] >= WHITE_TILE and oa[i + 3] == 0x8f else oa[i:i + 4] for i in range(0, 160, 4))
        diff = [i for i in range(len(va)) if va[i] != vb[i]]
        check(f'{name}: VRAM as without the gradient', not diff, f'{len(diff)} bytes, first at {diff[:1]}')
        if name == 'the party menu':
            # (its icons move, and its own colors by line show it a frame later: test_menu_colors.py; the same sprites, wherever
            # each icon is in its movement)
            oa, ob = (sorted(o[i + 1] for i in range(0, 160, 4) if o[i]) for o in (oa, ob))
        check(f'{name}: sprites as without the gradient', oa == ob)


def flood(zero):
    """The pixels of `zero` (x, y) that the pic's edge can reach."""
    out, todo = set(), [(x, y) for x in range(56) for y in (0, 55)] + [(x, y) for y in range(56) for x in (0, 55)]
    while todo:
        p = todo.pop()
        if p in out or p not in zero:
            continue
        out.add(p)
        x, y = p
        todo += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    return out


def screen_color(c):
    r, g, b = ((v << 3) | (v >> 2) for v in c)
    return r << 16 | g << 8 | b


WHITE = 0xffffff


def case_fainted():
    g = party(['givepoke CHARIZARD, 50'])
    LIB.GB_set_rendering_disabled(g.gb, False)
    g.wr('wPartyMon1HP', [0, 0])
    open_stats(g, wait=300)
    px = [p & WHITE for p in g.buf]
    band = [screen_color(rgb(v)) for v in table(g)]
    zero = {(x, y) for y in range(56) for x in range(56) if px[y * 160 + x] in (WHITE, band[y // 2])}
    outside = flood(zero)
    wrong = sum(((x, y) in outside) != (px[y * 160 + x] != WHITE) for x, y in zero)
    check('a fainted Pokemon (no animation): the gradient outside the outline, white inside it',
          running(g) and outside and zero - outside and not wrong, f'{wrong} pixels')


def case_white():
    # Articuno needs the most sprites, Unown isn't mirrored, Gengar needs few
    for species in ('CHARIZARD', 'DEWGONG', 'ARTICUNO', 'UNOWN', 'GENGAR'):
        g = party([f'givepoke {species}, 50, LEFTOVERS'])
        LIB.GB_set_rendering_disabled(g.gb, False)
        g.save('stats_white.state')
        got = {}
        for on in (False, True):
            g.load('stats_white.state')
            field_colors(g, on)
            open_stats(g, wait=420)
            for page in range(4):
                g.frames(2)
                got[on, page] = [p & WHITE for p in g.buf], table(g), page_color(g)
                g.press('R', after=150)
        for page in range(4):
            off, _, pc = got[False, page]
            on, t, _ = got[True, page]
            outside = flood({(x, y) for y in range(56) for x in range(56) if off[y * 160 + x] == WHITE})
            bad = 0
            for y in range(144):
                band = screen_color(rgb(t[y // 2]))
                for x in range(160):
                    v = off[y * 160 + x]
                    if y >= 64:
                        want = band if v == screen_color(pc) else v
                    elif v != WHITE or (x < 56 and y < 56 and (x, y) not in outside):
                        want = v
                    else:
                        want = band
                    bad += on[y * 160 + x] != want
            check(f'{species}, page {page + 1}: the gradient outside the outline, white inside it', bad == 0, f'{bad} pixels')


def case_anim():
    species = ('CHARIZARD', 'LUGIA', 'GYARADOS', 'METAGROSS')
    g = party([f'givepoke {s}, 50' for s in ('PIDGEY',) + species])
    LIB.GB_set_rendering_disabled(g.gb, False)
    open_stats(g, wait=400)
    for name in species:
        g.press('D', after=16)
        bad, shown = [], 0
        for i in range(400):
            g.frames(1)
            px = [p & WHITE for p in g.buf[:160 * 56]]
            if not running(g) or all(p == WHITE for p in px[:160]):
                continue  # (still white, or lit from some line on)
            shown += 1
            band = [screen_color(rgb(v)) for v in table(g)[:28]]
            zero = {(x, y) for y in range(56) for x in range(56)
                    if px[y * 160 + x] == WHITE or px[y * 160 + x] in band[max(0, y // 2 - 1):y // 2 + 1]}
            outside = flood(zero)
            wrong = sum(((x, y) in outside) != (px[y * 160 + x] != WHITE) for x, y in zero if band[y // 2] != WHITE)
            if wrong > 8:
                bad.append((i, wrong))
        check(f'{name}: through its animation, the gradient outside the outline, white inside it',
              shown > 300 and not bad, f'{len(bad)} of {shown} frames {bad[:4]}')


def case_input():
    g = party(['givepoke CHARIZARD, 50', 'givepoke DEWGONG, 50'])
    open_stats(g, wait=55)
    g.save('stats_input.state')
    missed = []
    for d in range(150):
        g.load('stats_input.state')
        g.frames(d)
        page = g.rd('wStatsScreenFlags') & 3
        g.press('R', hold=2, after=30)
        if (g.rd('wStatsScreenFlags') & 3) != page + 1:
            missed.append(d)
    check('a press of 2 frames turns the page once, whenever it comes in the animation', not missed, missed)
    g.load('stats_input.state')
    g.press('R', after=40)
    icons = []
    for _ in range(250):
        g.frames(1)
        # (at a frame's end OAM has the icons: the pic's sprites come with the next VBlank)
        icons.append(sum(1 for s in H.oam(g) if s[0] >= 88 + 16))
    check('the moves page during the animation: all of its icons', set(icons) == {32}, sorted(set(icons)))


def case_subpage():
    g = party(['givepoke DEWGONG, 50, LEFTOVERS'])
    LIB.GB_set_rendering_disabled(g.gb, False)
    open_stats(g, wait=420)
    g.press('R', after=150)
    before = [p & WHITE for p in g.buf]
    g.press('A', after=0, hold=2)
    bad = 0
    for _ in range(60):
        g.frames(1)
        if g.rd('wTilemap') == 0x7f:  # the text is in the pic's place
            bad += any(p & WHITE == WHITE for p in g.buf[:160 * 48])
    check('the moves sub-page: no white behind its text', bad <= 1, f'{bad} frames')
    check('the moves sub-page: its icons', sum(1 for s in H.oam(g) if s[0] >= 88 + 16) == 32)
    g.press('B', after=700)
    after = [p & WHITE for p in g.buf]
    check('back from the moves sub-page: the page as it was', before == after,
          f'{sum(a != b for a, b in zip(before, after))} pixels')


def case_off():
    g = party(['givepoke CHARIZARD, 50'])
    LIB.GB_set_rendering_disabled(g.gb, False)
    field_colors(g, False)
    open_stats(g, wait=300)
    check('Field Colors off: no interrupt', not running(g))
    g.frames(2)
    top = collections.Counter(p & 0xffffff for p in g.buf[:160 * 8]).most_common(1)[0][0]
    check('Field Colors off: the top of the screen is white', top == 0xffffff, hex(top))


def case_egg():
    g = party(['giveegg TOGEPI, 5', 'givepoke CHARIZARD, 50'])
    LIB.GB_set_rendering_disabled(g.gb, False)
    open_stats(g, wait=300)
    check('an Egg: no gradient', not running(g))
    g.press('D', after=400)
    check('the Pokemon after it: the gradient', running(g) and not line_colors(g), line_colors(g)[:6])
    g.press('U', after=300)
    check('back on the Egg: no gradient again', not running(g))


def case_battle():
    import battle_test as bt
    g = bt.Game(ROM, sys.argv[2], sys.argv[3], ROM[:-4] + '.map')
    LIB.GB_set_rendering_disabled(g.gb, False)
    g.seed()
    g.clear_bag()
    g.set_party([('VENUSAUR', 50, 'LEFTOVERS', ['SPLASH'])])
    g.seed()
    g.start_wild('SNORLAX', 50, options=0x01)
    b = bt.Battle(g, [('move', 0)])

    class AtMenu(Exception):
        pass

    def menu():
        raise AtMenu
    b.at_menu = menu
    try:
        b.run(max_steps=200, end_presses=1)
    except AtMenu:
        pass
    g.frames(40)
    field = (g.rd('hFunctionTargetLo'), g.rd('hFunctionTargetHi'))
    check('in the battle: the field\'s gradient has the interrupt',
          field == (g.sym['LCDFieldGradient'][1] & 0xff, g.sym['LCDFieldGradient'][1] >> 8))
    g.press('R', after=20)
    g.press('A', after=60)
    g.press('A', after=30)
    g.press('D', after=10)
    g.press('A', after=300)
    check('the stats screen in a battle: its gradient', running(g) and not line_colors(g), line_colors(g)[:6])
    g.press('B', after=90)
    g.press('B', after=40)
    g.press('B', after=120)
    check('back in the battle: the field\'s gradient has the interrupt again',
          (g.rd('hFunctionTargetLo'), g.rd('hFunctionTargetHi')) == field and bool(g.rd(0xFFFF) & 2))


def main():
    names = sys.argv[4:] or ['colors', 'screen', 'vram', 'white', 'fainted', 'anim', 'input', 'subpage', 'off', 'egg', 'battle']
    for n in names:
        globals()['case_' + n]()
    bad = [n for n, ok in R.T.RESULTS if not ok]
    print(f'{len(R.T.RESULTS) - len(bad)}/{len(R.T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
