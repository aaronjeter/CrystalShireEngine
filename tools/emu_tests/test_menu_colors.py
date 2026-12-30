"""Colors by line in menus (engine/gfx/menu_colors.asm, LCDMenuColors): the party menu's shaded
cards and background, the Passport's metal border and its sheen, the journal's chosen mission
and the fade down a mission's page (engine/menus/journal_colors.asm).

usage: test_menu_colors.py ROM SYM STATE [journal party passport idle tiles battle modes small after medals]

Every pixel of a screen is checked against the same screen with Field Colors off, recolored
by the entries in RAM as the interrupt applies them; the entries against the rules they are
made by. The interrupt is off on other screens and with Field Colors off, and the tiles in
VRAM are the same with it as without.
"""
import ctypes as C
import sys

import battle_test as bt
from battle_test import Game
from gb import LIB

ROM, SYM, STATE = sys.argv[1:4]
ONLY = sys.argv[4:]
RESULTS = []
PARTY = [('GYARADOS', 42, 'LEFTOVERS', ['SURF']), ('MAREEP', 12, None, ['TACKLE']), ('GENGAR', 44, None, ['LICK']),
         ('CHARIZARD', 50, 'CHARCOAL', ['EMBER']), ('SKARMORY', 35, None, ['PECK']), ('UMBREON', 26, None, ['BITE'])]
CARD_BG = (3, 12, 13)
BAR_NAVY = (4, 6, 13)
LEAGUES = ('EVENT_BEAT_JOHTO_LEAGUE', 'EVENT_BEAT_INDIGO_LEAGUE', 'EVENT_BEAT_HOENN_LEAGUE')
# engine/gfx/menu_colors.asm, PassportColors.Metals: the border's dark and light colors where the sheen is brightest
METALS = {0: ((8, 14, 27), (24, 28, 31)), 1: ((27, 15, 8), (31, 24, 18)), 2: ((24, 25, 28), (31, 31, 31)),
          3: ((31, 26, 6), (31, 31, 22))}
BRIGHTEST = 40  # the screen line


def check(name, ok, info=''):
    RESULTS.append((name, bool(ok)))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info != '' and not ok else ''), flush=True)


def new(colors=True, hurt=True, party=PARTY, items=()):
    g = Game(ROM, SYM, STATE)
    g.seed()
    LIB.GB_set_rendering_disabled(g.gb, False)
    g.clear_bag()
    g.set_party(party, items=items) if items else g.set_party(party)
    if hurt and len(party) == 6:
        g.wr('wPartyMon3HP', [0, 31])
        g.wr('wPartyMon5HP', [0, 0])
    g.wr('wStatusFlags', g.rd('wStatusFlags') | 1 << g.const('STATUSFLAGS_NO_WILD_ENCOUNTERS_F'))
    v = g.rd('wControlOptions')
    g.wr('wControlOptions', (v & ~1) if colors else (v | 1))
    return g


def start_menu(g, word, wait=200):
    g.press('START', after=40)
    rows = [r for r in g.screen_text().split('\n') if r.strip()]
    target = [k for k, r in enumerate(rows) if word in r][0] + 1
    for _ in range(14):
        if g.rd('wMenuCursorY') == target:
            break
        g.press('D', hold=6, after=14)
    g.press('A', after=10)
    g.frames(wait)


def running(g, handler='LCDMenuColors'):
    f = g.sym[handler][1]
    return (g.rd('hFunctionTargetLo'), g.rd('hFunctionTargetHi')) == (f & 0xff, f >> 8) and bool(g.rd(0xffff) & 2)


def mem(g, which):
    size, bank = C.c_size_t(), C.c_uint16()
    p = LIB.GB_get_direct_access(g.gb, which, C.byref(size), C.byref(bank))
    return bytes((C.c_uint8 * size.value).from_address(p))


def rgb(v):
    return v & 31, v >> 5 & 31, v >> 10 & 31


def shown(c):
    return tuple(v << 3 | v >> 2 for v in c)


def pixels(g):
    return [(p >> 16 & 255, p >> 8 & 255, p & 255) for p in g.buf]


def entries(g):
    """Per screen line: the palette, the color in it, and its new value (r, g, b)."""
    index, low, high = (g.rd(label, 144) for label in ('wLYOverrides', 'wLYOverridesBackup', 'wBattleAnimTileDict'))
    return [((index[y] & 0x3f) >> 3, (index[y] & 7) >> 1, rgb(low[y] | high[y] << 8)) for y in range(144)]


def by_line(g):
    """Each line's BG colors {(palette, color): (r, g, b)} on a frame with every entry applied. Read at a frame's end:
    the palettes are the top line's then."""
    pals = mem(g, 8)
    state = {(p, c): rgb(pals[p * 8 + c * 2] | pals[p * 8 + c * 2 + 1] << 8) for p in range(8) for c in range(4)}
    e = entries(g)
    out = []
    for y in range(144):
        if y:
            p, c, v = e[y - 1]
            state[(p, c)] = v
        out.append(dict(state))
    return out


def same_but(g, plain, expect, name, mask=lambda x, y: False):
    """The screen is `plain` (the one with Field Colors off) with expect(x, y, color, line colors) in place of each
    pixel. A frame on which an entry wasn't applied (a VBlank that ran long) gets another try."""
    for _ in range(6):
        g.frames(1)
        lines, got = by_line(g), pixels(g)
        bad = []
        for y in range(144):
            for x in range(160):
                if mask(x, y):
                    continue
                want = expect(x, y, plain[y * 160 + x], lines[y])
                if got[y * 160 + x] != (plain[y * 160 + x] if want is None else shown(want)):
                    bad.append((x, y))
        if not bad:
            break
    check(name, not bad, f'{len(bad)} pixels, first {bad[:5]}')


# The party menu ------------------------------------------------------------------------------

def card_of(x, y):
    return (y // 40) * 2 + (x >= 80) if y < 120 else None


def party_expect(fills):
    def expect(x, y, color, line):
        i = card_of(x, y)
        if i is None:
            return line[(6, 0)] if color == shown(BAR_NAVY) else None
        if color == shown(fills[i]):
            return line[(i, 0)]
        if color == shown(CARD_BG):
            return line[(i, 2)]
        return None
    return expect


def icon(x, y):
    """The party icons move: not compared."""
    return y < 120 and x % 80 < 24 and 4 <= y % 40 < 28


def fills_of(g):
    """Each card's own color, from the rule in PartyCards_WritePals."""
    normal, lead, fainted, selected, held = (20, 24, 30), (25, 21, 28), (25, 25, 25), (30, 26, 10), (14, 28, 28)
    cursor, moved, count = g.rd('wMenuCursorY') - 1, g.rd('wSwitchMon') - 1, g.rd('wPartyCount')
    out = []
    for i in range(6):
        hp = g.rd(f'wPartyMon{i + 1}HP', 2)
        egg = g.rd(f'wPartySpecies+{i}') == EGG
        own = normal if i >= count else fainted if hp == [0, 0] and not egg else lead if i == 0 else normal
        out.append(selected if i == cursor else held if i == moved else own)
    return out


EGG = 0xfd


def party_pair(steps):
    """The same presses with Field Colors on and off; the two games after each step."""
    games = [new(True), new(False)]
    for g in games:
        start_menu(g, 'mon')
    yield games
    for key, wait in steps:
        for g in games:
            g.press(key, after=wait)
        yield games


def card_rules(g, name):
    e = entries(g)
    ok_light = ok_down = ok_bg = True
    for i in range(6):
        top = (i // 2) * 40
        mine = [(y, v) for y, (p, c, v) in enumerate(e) if p == i and c == 0 and top <= (y + 1) % 144 < top + 36]
        vals = [v for _, v in sorted(mine, key=lambda t: (t[0] + 1) % 144)]
        ok_light &= len(vals) >= 14 and vals[0] == vals[3] and sum(vals[0]) > sum(vals[-1])
        ok_down &= all(a[ch] >= b[ch] for a, b in zip(vals, vals[1:]) for ch in range(3))
        under = [v for y, (p, c, v) in enumerate(e) if p == i and c == 0 and top + 36 <= y + 1 < top + 40]
        ok_light &= under == [vals[0]]
        ok_bg &= any(p == i and c == 2 for p, c, v in e)
    check(f'{name}: each card goes from a light shade at its top (its first lines alike) to a darker one', ok_light)
    check(f'{name}: no channel gets lighter on the way down', ok_down)
    check(f'{name}: every card\'s palette has the background\'s color too', ok_bg)
    # (but under a card, where it is set for the card's top line again)
    bg = [v for y, (p, c, v) in sorted(enumerate(e), key=lambda t: (t[0] + 1) % 144)
          if c == 2 and p < 6 and (y + 1) % 144 < 120 and (y + 1) % 40 < 36]
    check(f'{name}: the background\'s color changes a level at a time', len(set(bg)) >= 5 and all(
        sum(abs(a[ch] - b[ch]) for ch in range(3)) <= 1 for a, b in zip(bg, bg[1:])), sorted(set(bg)))


def case_party():
    steps = [('D', 60), ('R', 60), ('A', 80), ('B', 120), ('START', 120), ('B', 120), ('A', 80), ('A', 500), ('B', 300),
             ('B', 80), ('B', 300)]
    names = ['opened', 'the cursor down', 'the cursor right', 'a Pokemon\'s menu open', 'that menu closed', 'the info popup',
             'the popup closed', 'the menu again', 'the stats screen', 'back from the stats screen', 'the menu closed', 'on the map']
    fills = None
    for name, (g, plain) in zip(names, party_pair(steps)):
        if name != 'a Pokemon\'s menu open':  # (its cursor is that menu's)
            fills = fills_of(g)
        if name in ('the menu again', 'the menu closed'):
            continue
        if name == 'the info popup':
            check('the info popup: no colors by line', not running(g))
            same_but(g, pixels(plain), lambda *a: None, 'the info popup: the screen with Field Colors off')
        elif name == 'the stats screen':
            check('the stats screen: its own gradient has the interrupt', running(g, 'LCDMenuGradient') and not running(g))
        elif name == 'on the map':
            check('on the map: the interrupt is off and wLYOverrides clear',
                  not running(g) and not g.rd(0xffff) & 2 and not any(g.rd('wLYOverrides', 144)) and not g.rd('wMenuColorsArmed'))
            same_but(g, pixels(plain), lambda *a: None, 'on the map: the screen with Field Colors off')
        else:
            check(f'{name}: the interrupt is on; not with Field Colors off', running(g) and not running(plain))
            same_but(g, pixels(plain), party_expect(fills), f'{name}: the screen with Field Colors off, but for the entries\' colors', icon)
            if name in ('opened', 'the cursor right'):
                card_rules(g, name)


def case_idle():
    g = new()
    start_menu(g, 'mon')
    first, odd, worst = None, 0, 0
    for _ in range(300):
        g.frames(1)
        f = [p for i, p in enumerate(g.buf) if not icon(i % 160, i // 160)]
        first = first or f
        lines = {i // 160 for i, (a, b) in enumerate(zip(f, first)) if a != b}
        odd += bool(lines)
        worst = max(worst, len(lines))
    # (a VBlank that runs long keeps the top lines' entries from being applied: those lines stay lighter)
    check('party menu: 300 frames the same, but for a few with lines too light', odd <= 6, f'{odd} frames, up to {worst} lines')
    g = new()
    start_menu(g, 'Passport')
    g.frames(1)
    first, odd = list(g.buf), 0
    for _ in range(300):
        g.frames(1)
        odd += list(g.buf) != first
    check('Passport: 300 frames the same, but for a few', odd <= 3, f'{odd} frames')


def case_tiles():
    """The cards are drawn again by HBlank DMA while the interrupt runs: the tiles in VRAM are the same as without."""
    out = []
    for colors in (True, False):
        g = new(colors)
        start_menu(g, 'mon')
        for key, wait in (('D', 60), ('A', 80), ('B', 160), ('START', 160), ('B', 160), ('R', 60), ('SEL', 60), ('D', 60), ('A', 300)):
            g.press(key, after=wait)
        vram = mem(g, 3)
        out.append((vram[:0x1800], vram[0x2000:0x3800], g.rd('wPartySpecies', 6)))
    check('after menus, the popup and a swap: the same tiles in both VRAM banks as with Field Colors off',
          out[0][:2] == out[1][:2], [sum(a != b for a, b in zip(x, y)) for x, y in zip(out[0][:2], out[1][:2])])
    check('(the swap happened)', out[0][2] == out[1][2] and out[0][2] != [g.const(s) & 0xff for s, *_ in PARTY], out[0][2])


def both(party=PARTY, items=(), **kw):
    return [new(True, party=party, items=items, **kw), new(False, party=party, items=items, **kw)]


def party_screen(g, plain, name, mask=icon, fills=None):
    check(f'{name}: the interrupt is on; not with Field Colors off', running(g) and not running(plain))
    same_but(g, pixels(plain), party_expect(fills or fills_of(g)), f'{name}: the screen with Field Colors off, but for the entries\' colors', mask)


def tiles_same(g, plain, name):
    a, b = mem(g, 3), mem(plain, 3)
    diff = [i for i in list(range(0x1800)) + list(range(0x2000, 0x3800)) if a[i] != b[i]]
    check(f'{name}: the same tiles in both VRAM banks as with Field Colors off', not diff, f'{len(diff)} bytes, first {[hex(i) for i in diff[:4]]}')


def to_battle_menu(b):
    for _ in range(60):
        t = b.settle()
        if 'Fight' in t[14] and 'Run' in t[16]:
            return
        b.g.press('B', hold=2, after=2)
    raise RuntimeError('no battle menu')


def lcd_state(g):
    return g.rd('hFunctionTargetLo') | g.rd('hFunctionTargetHi') << 8, g.rd(0xffff) & 2


def case_battle():
    """The party menu in a wild battle: a switch, a Potion, and the battle's own interrupt back afterwards."""
    games = both(items=[('POTION', 3)])
    battles = []
    for g in games:
        g.start_wild('PIDGEY', 5, options=0x01)
        b = bt.Battle(g, [])
        to_battle_menu(b)
        battles.append(b)
    g, plain = games
    field = lcd_state(g)
    check('battle: the field\'s gradient has the interrupt at the menu', field[1] and not running(g), field)
    for x, b in zip(games, battles):
        b.menu_pick(1, 2)
        b.settle()
        x.frames(40)
    party_screen(g, plain, 'battle, the party menu')
    for x in games:
        x.press('D', after=40)
        x.press('START', after=160)
    check('battle, the info popup: no colors by line', not running(g))
    same_but(g, pixels(plain), lambda *a: None, 'battle, the info popup: the screen with Field Colors off')
    for x in games:
        x.press('B', after=160)
    party_screen(g, plain, 'battle, the popup closed')
    for x, b in zip(games, battles):
        x.press('B', after=4)
        to_battle_menu(b)
    check('battle, the menu closed: the field\'s gradient has the interrupt again', lcd_state(g) == field, (lcd_state(g), field))
    tiles_same(g, plain, 'battle, the menu closed')
    logs = []
    for x in games:
        x.seed()
        b = bt.Battle(x, [('switch', 3), ('item', 'POTION', 2), ('move', 0), ('move', 0), ('move', 0)])
        recs = b.run(max_steps=300, end_presses=30)
        text = [t for r in recs for t in r['log']]
        logs.append((len(recs), [x.rd(f'wPartyMon{i}HP', 2) for i in range(1, 7)], [t for t in text if 'Go!' in t or 'ecover' in t or 'fainted' in t]))
    check('battle: a switch, a Potion and the win through the menus, the same as with Field Colors off',
          logs[0] == logs[1] and any('Go!' in t for t in logs[0][2]) and any('fainted' in t for t in logs[0][2]), logs[0])
    check('battle, afterwards on the map: the interrupt is off', not running(g) and not lcd_state(g)[1] and not g.rd('wMenuColorsArmed'), lcd_state(g))
    tiles_same(g, plain, 'battle, afterwards')


def pack_use(g, pocket, presses=2):
    """The Pack on `pocket`, its first item, the first choice of its menu (a TM's takes more)."""
    g.wr('wLastPocket', [pocket])
    start_menu(g, 'Pack', wait=160)
    for _ in range(presses):
        g.press('A', after=160)


def case_modes():
    """The party menu's other uses: a TM, a stone, an item to give, a Rare Candy, a swap, the nickname screen."""
    pockets = dict(tm=6, item=0, med=1, train=5)
    for name, item, pocket in (('a TM', 'TM_HEADBUTT', 'tm'), ('a stone', 'FIRE_STONE', 'item'), ('a Potion', 'POTION', 'med')):
        games = both(items=[(item, 1)])
        for x in games:
            pack_use(x, pockets[pocket], 5 if pocket == 'tm' else 2)
        g, plain = games
        party_screen(g, plain, f'{name} from the Pack')
        for x in games:
            x.press('B', after=200)
        check(f'{name}: back in the Pack, no colors by line', not running(g))
        same_but(g, pixels(plain), lambda *a: None, f'{name}: the Pack\'s screen with Field Colors off')
        for x in games:
            x.press('B', after=200)
            x.press('B', after=200)
        check(f'{name}: on the map, the interrupt is off', not running(g) and not g.rd(0xffff) & 2 and not g.rd('wMenuColorsArmed'))
    # a Rare Candy on Mareep (level 14 to 15: it evolves), then the party menu again
    party = [(s, 14 if s == 'MAREEP' else l, i, m) for s, l, i, m in PARTY]
    games = both(party=party, items=[('RARE_CANDY', 1)])
    for x in games:
        pack_use(x, pockets['train'])
        x.press('R', after=40)
        x.press('A', after=200)
    g, plain = games
    party_screen(g, plain, 'a Rare Candy, the new stats over the cards')
    for x in games:
        for _ in range(45):
            x.press('A', after=60)
        for _ in range(3):
            x.press('B', after=200)
    check('a Rare Candy: Mareep grew a level and evolved, with and without',
          g.rd('wPartyMon2Level') == plain.rd('wPartyMon2Level') == 15 and g.rd('wPartySpecies', 6) == plain.rd('wPartySpecies', 6)
          and g.rd('wPartySpecies+1') != g.const('MAREEP') & 0xff, (g.rd('wPartyMon2Level'), g.rd('wPartySpecies', 6)))
    check('a Rare Candy: on the map afterwards, the interrupt is off', not running(g) and not g.rd(0xffff) & 2)
    tiles_same(g, plain, 'a Rare Candy, afterwards')
    for x in games:
        start_menu(x, 'mon')
    party_screen(g, plain, 'the party menu after the evolution')
    # a card picked up, moved and put down
    for x in games:
        x.press('SEL', after=60)
    party_screen(g, plain, 'a card picked up')
    for x in games:
        x.press('D', after=60)
    party_screen(g, plain, 'the picked-up card\'s place two down')
    for x in games:
        x.press('A', after=300)
    party_screen(g, plain, 'the cards swapped')
    # the nickname screen and back
    for x in games:
        x.press('A', after=80)
        x.press('D', after=20)
        x.press('D', after=20)
        x.press('A', after=200)
    check('the nickname screen: no colors by line', not running(g) and 'ickname' in g.screen_text() + plain.screen_text(), g.screen_text()[:60])
    for x in games:
        x.press('START', after=40)
        x.press('A', after=300)
    party_screen(g, plain, 'back from the nickname screen')


def case_small():
    """One Pokemon, three, and an Egg among them."""
    for n, egg in ((1, None), (3, None), (4, 1), (6, 0)):
        games = both(party=PARTY[:n], hurt=False)
        for x in games:
            if egg is not None:
                x.wr(f'wPartySpecies+{egg}', EGG)
            start_menu(x, 'mon')
        g, plain = games
        name = f'{n} Pokemon' + ('' if egg is None else f', an Egg in place {egg + 1}')
        party_screen(g, plain, name)
        for x in games:
            x.press('D', after=60)
            x.press('R', after=60)
        party_screen(g, plain, f'{name}, the cursor moved')


def battle_start(g):
    g.seed()
    g.start_wild('PIDGEY', 5, options=0x01)
    shots = []
    for _ in range(700):
        g.frames(1)
        shots.append(tuple(g.buf[::37]))
    vram = mem(g, 3)
    return shots, vram[:0x1800] + vram[0x2000:0x3800]


def case_after():
    """What follows the two screens: a wild battle's start (its wipe and the field's gradient use the same RAM) frame by
    frame against the same start without having opened them."""
    base = new()
    base.frames(500)
    want, want_vram = battle_start(base)
    for name, word, keys in (('the party menu', 'mon', [('D', 60), ('START', 160), ('B', 160), ('B', 300)]),
                             ('the Passport', 'Passport', [('R', 80), ('B', 300)])):
        runs = []
        for g in (new(), new(False)):
            start_menu(g, word)
            for key, wait in keys + [('B', 200)]:
                g.press(key, after=wait)
            check(f'after {name}: the interrupt is off', not running(g) and not g.rd(0xffff) & 2)
            runs.append(battle_start(g))
        diff = [i for i, (a, b) in enumerate(zip(runs[0][0], want)) if a != b]
        check(f'after {name}: a wild battle starts frame for frame as without it', not diff, f'{len(diff)} frames, first {diff[:3]}')
        check(f'after {name}: and with the tiles it has with Field Colors off', runs[0][1] == runs[1][1])


# The Passport --------------------------------------------------------------------------------

def set_leagues(g, n):
    for i, e in enumerate(LEAGUES):
        flag = g.const16(e)
        v = g.rd(f'wEventFlags+{flag // 8}')
        g.wr(f'wEventFlags+{flag // 8}', (v | 1 << flag % 8) if i < n else (v & ~(1 << flag % 8)))


def passport_expect(g):
    attrs = g.rd('wAttrmap', 360)
    white, light, dark = shown((31, 31, 31)), shown((18, 24, 31)), shown((4, 8, 20))

    def expect(x, y, color, line):
        pal = attrs[(y // 8) * 20 + x // 8] & 7
        if color == white:
            return line[(pal, 0)]
        if pal == 0 and color == light:
            return line[(0, 1)]
        if pal == 0 and color == dark:
            return line[(0, 2)]
        return None
    return expect


def case_passport():
    for leagues in (3, 2, 1, 0):
        g, plain = new(), new(False)
        for x in (g, plain):
            set_leagues(x, max(leagues, 1))
            start_menu(x, 'Passport')
            if not leagues:  # (with none the start menu may not offer it: the page is drawn again)
                set_leagues(x, 0)
                x.press('R', after=80)
                x.press('L', after=80)
        name = f'{leagues} Leagues'
        check(f'{name}: the interrupt is on; not with Field Colors off', running(g) and not running(plain))
        e = entries(g)
        dark, light = METALS[leagues]
        check(f'{name}: the border\'s metal, at its brightest', e[BRIGHTEST - 1] == (0, 2, dark) and e[BRIGHTEST] == (0, 1, light),
              (e[BRIGHTEST - 1], e[BRIGHTEST]))
        page = [v for p, c, v in e if (p, c) == (0, 0)]
        check(f'{name}: the page has a sheen, from white', (31, 31, 31) in page and len(set(page)) >= 4, sorted(set(page)))
        check(f'{name}: the first lines\' colors are the last line\'s', len({v for y, (p, c, v) in enumerate(e) if (y < 15 or y > 141) and (p, c) == (0, 2)}) == 1)
        same_but(g, pixels(plain), passport_expect(g), f'{name}: the screen with Field Colors off, but for the entries\' colors')
        if leagues == 3:
            for page_number in range(2, 6):
                for x in (g, plain):
                    x.press('R', after=80)
                same_but(g, pixels(plain), passport_expect(g), f'page {page_number}: the same')
            for x in (g, plain):
                x.press('B', after=300)
            check('closed: the interrupt is off and wLYOverrides clear', not running(g) and not any(g.rd('wLYOverrides', 144)))
            same_but(g, pixels(plain), lambda *a: None, 'closed: the screen with Field Colors off')


def set_flag(g, name, on=True):
    flag = g.const16(name)
    v = g.rd(f'wEventFlags+{flag // 8}')
    g.wr(f'wEventFlags+{flag // 8}', (v | 1 << flag % 8) if on else (v & ~(1 << flag % 8)))


MEDALS = ('EVENT_WORLD_CUP_CHAMPION', 'EVENT_BEAT_JOHTO_LEAGUE_REMATCH', 'EVENT_BEAT_HOENN_LEAGUE_REMATCH',
          'EVENT_FACILITY_INTRO_JOHTO', 'EVENT_FACILITY_INTRO_KANTO', 'EVENT_FACILITY_INTRO_HOENN',
          'EVENT_FACILITY_HALL_JOHTO', 'EVENT_FACILITY_HALL_KANTO', 'EVENT_FACILITY_HARD_JOHTO')


def case_medals():
    """Pages full of medals (three palettes of them), the Battle Tower's, and the Title Defense list as it scrolls."""
    games = both()
    for x in games:
        set_leagues(x, 3)
        for f in MEDALS:
            set_flag(x, f)
        x.wr('wJohtoBadges', 0xff)
        x.wr('wKantoBadges', 0x0f)
        x.wr('wTowerState', 0xff)
        start_menu(x, 'Passport')
    g, plain = games
    seen = set()
    for page in range(1, 6):
        attrs = {a & 7 for a in g.rd('wAttrmap', 360)}
        seen |= attrs
        same_but(g, pixels(plain), passport_expect(g), f'medals, page {page} (palettes {sorted(attrs)}): the screen with Field Colors off, but for the entries\' colors')
        if page == 4:
            for step in range(3):
                for x in games:
                    x.press('D', hold=4, after=60)
                same_but(g, pixels(plain), passport_expect(g), f'medals, page 4 scrolled {step + 1}: the same')
        for x in games:
            x.press('R', after=80)
    check('medals: gold, silver and bronze ones were on those pages', {1, 3, 4} <= seen, sorted(seen))


# The journal ---------------------------------------------------------------------------------

JOURNAL_PAGE_PALS = (0, 1, 4, 5, 6, 7)  # text, gray, a region's rows: white is their color 0 only
REGION_RGB = {4: (22, 16, 28), 5: (12, 17, 24), 6: (31, 18, 6), 7: (8, 22, 10)}


def journal_expect(g):
    attrs = g.rd('wAttrmap', 360)
    white = shown((31, 31, 31))

    def expect(x, y, color, line):
        pal = attrs[(y // 8) * 20 + x // 8] & 7
        return line[(pal, 0)] if color == white and pal in JOURNAL_PAGE_PALS else None
    return expect


def journal_step(games, key, name):
    """A press in both games; on every frame until the new page is up, the colored game shows the page before or the
    page after, whole."""
    g = games[0]
    before = pixels(g)
    seen = []
    for x in games:
        x.press(key, hold=2, after=0)
    for _ in range(40):
        for x in games:
            x.frames(1)
        seen.append(pixels(g))
    after = seen[-1]
    odd = [i for i, f in enumerate(seen) if f != before and f != after]
    back = [i for i in range(1, len(seen)) if seen[i] == before != after and seen[i - 1] == after]
    check(f'{name}: every frame is the page before or the page after, whole', after != before and not odd and not back,
          f'{len(odd)} other frames, first {odd[:3]}; back {back[:3]}')


def case_journal():
    """The journal: the chosen mission's rows shaded in its region's color, a mission page's fade under its band."""
    games = [new(), new(False)]
    g, plain = games
    for x in games:
        first = x.const('MISSION_JOHTO_AIDES')
        for m in range(first, first + 3):  # three offered missions: gray rows
            a, shift = f'wJournalStatus+{m // 4}', 2 * (m % 4)
            x.wr(a, x.rd(a) & ~(3 << shift) | 1 << shift)
        start_menu(x, 'Journal', wait=120)
    check('journal: the interrupt is on; not with Field Colors off', running(g) and not running(plain))
    same_but(g, pixels(plain), journal_expect(g), 'journal, the list: the screen with Field Colors off, but for the entries\' colors')

    def row_rules(name):
        row = g.rd('wJournalCursor') - g.rd('wJournalScroll')
        top = 16 + 16 * row
        pal = g.rd('wAttrmap', 360)[(2 + 2 * row) * 20] & 7
        lines = by_line(g)
        shades = [lines[y][(pal, 0)] for y in range(top, top + 16)]
        attrs = g.rd('wAttrmap', 360)
        others = {lines[y][(p, 0)] for y in range(16, 144) for p in set(attrs[y // 8 * 20:y // 8 * 20 + 20])
                  if p in JOURNAL_PAGE_PALS and not top <= y < top + 16}
        region = REGION_RGB.get(pal, (20, 20, 20))
        want = [tuple(31 - ((31 - c) * (15 + 35 * (i // 2) // 7) + 50) // 100 for c in region) for i in range(16)]
        check(f'{name}: the chosen rows go from 15% to 50% of the region\'s color, a level every two lines; every other row is white',
              shades == want and others == {(31, 31, 31)}, (pal, shades[::2], others))
        gray = [lines[y][(1, 0)] for y in range(top + 8, top + 16)]
        check(f'{name}: the region\'s name is on a shade of its rows', all(c in shades for c in gray), gray)

    row_rules('journal, the first mission')
    grays = 0
    for i in range(1, g.rd('wJournalCount')):
        journal_step(games, 'D', f'journal, down {i}')
        same_but(g, pixels(plain), journal_expect(g), f'journal, down {i}: the screen with Field Colors off, but for the entries\' colors')
        row_rules(f'journal, down {i}')
        grays += g.rd('wAttrmap', 360)[(2 + 2 * (g.rd('wJournalCursor') - g.rd('wJournalScroll'))) * 20] & 7 == 1
    check('journal: three of the missions were offered ones, in gray', grays == 3, grays)
    journal_step(games, 'U', 'journal, up')
    journal_step(games, 'A', 'journal, a mission opened')
    same_but(g, pixels(plain), journal_expect(g), 'journal, a mission\'s page: the screen with Field Colors off, but for the entries\' colors')
    lines = by_line(g)
    fade = [lines[y][(0, 0)] for y in range(16, 88)]
    band = lines[15][(2, 0)]
    want = [tuple(31 - ((31 - c) * (55 + (-55 * (i // 2)) // 35) + 50) // 100 for c in band) for i in range(72)]
    check('journal, a mission\'s page: from 55% of the band\'s color to white above the text box; the box is white',
          fade == want and fade[-1] == (31, 31, 31) and all(lines[y][(0, 0)] == (31, 31, 31) for y in range(88, 144)), (band, fade[::8]))
    journal_step(games, 'D', 'journal, a step chosen')
    same_but(g, pixels(plain), journal_expect(g), 'journal, a step chosen: the screen with Field Colors off, but for the entries\' colors')
    journal_step(games, 'B', 'journal, back on the list')
    same_but(g, pixels(plain), journal_expect(g), 'journal, back on the list: the same')
    journal_step(games, 'R', 'journal, a region\'s list')
    same_but(g, pixels(plain), journal_expect(g), 'journal, a region\'s list: the same')
    row_rules('journal, a region\'s list')
    journal_step(games, 'SEL', 'journal, the other tab')
    same_but(g, pixels(plain), journal_expect(g), 'journal, the other tab: the same')
    for x in games:
        x.press('B', after=120)
    check('journal, closed: the interrupt is off', not running(g) and not g.rd(0xffff) & 2)
    same_but(g, pixels(plain), lambda *a: None, 'journal, closed: the Start menu as with Field Colors off')
    for x in games:
        x.press('B', after=120)
    tiles_same(g, plain, 'journal, closed')
    pals = mem(g, 8), mem(plain, 8)
    check('journal, closed: the same palettes on the map as with Field Colors off', pals[0] == pals[1])


CASES = dict(journal=case_journal, party=case_party, passport=case_passport, idle=case_idle, tiles=case_tiles, battle=case_battle, modes=case_modes,
             small=case_small, after=case_after, medals=case_medals)


def main():
    for name in ONLY or CASES:
        CASES[name]()
    bad = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(bad)}/{len(RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
