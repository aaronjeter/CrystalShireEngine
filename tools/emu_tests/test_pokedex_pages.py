"""The Pokédex entry screen's pages: presses made while a page loads still count, the pages
load within their time, and the Moves page's list stays right however many are looked at.

usage: test_pokedex_pages.py ROM SYM STATE [taps boxes moves speed]

taps: a second short press 5 to 45 frames after the first one, during the first page's
load, on the entry screen, into the area page and out of it: both must act.
boxes: closing the move details or the ability box doesn't act a second time on the page;
leaving the area page shows no frame of another page's tiles in the wrong colors.
moves: the Moves page of the first 30 Pokémon, one after the other with short waits: each
shows its header and first move (the list holds move indexes: move IDs made for earlier pages
are given away again by the time later ones are made).
speed: how long each page keeps the buttons from being read, in frames, against a limit.
"""
import ctypes as C
import sys

import test_pokedex_list as D
from gb import LIB

ONLY = sys.argv[4:]
RESULTS = []
LIB.GB_run.restype = C.c_uint
FRAME = 140448
ENTRY, DATA, MOVES, EVOLUTION, AREA = range(5)
LIMITS = dict(entry=18, data=9, moves=20, evolution=36, area=20, species=22)


def check(name, ok, info=''):
    RESULTS.append((name, bool(ok)))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def entry():
    """The first Pokémon's entry page, everything caught."""
    g = D.new(0xff, 0xff)
    D.open_dex(g)
    g.frames(60)
    g.press('A', after=150)
    return g


def page(g):
    return g.rd('wDexPage')


def to_page(g, want):
    for _ in range(8):
        if page(g) == want:
            return
        g.press('L' if page(g) > want else 'R', after=150)
    raise RuntimeError(f'page {page(g)}, not {want}')


def case_taps():
    g = entry()
    lost = []
    for gap in range(5, 46, 2):
        to_page(g, ENTRY)
        g.press('R', hold=2, after=gap - 2)
        g.press('R', hold=2, after=200)
        if page(g) != MOVES:
            lost.append((gap, page(g)))
    check('two short presses of Right, the second 5 to 45 frames after the first: two pages on, every time', not lost,
          f'{len(lost)} of 21 not: {lost[:6]}')
    lost = []
    for gap in range(5, 46, 4):
        to_page(g, MOVES)
        g.press('L', hold=2, after=gap - 2)
        g.press('L', hold=2, after=200)
        if page(g) != ENTRY:
            lost.append((gap, page(g)))
    check('the same with Left from the Moves page', not lost, str(lost[:6]))
    lost = []
    for gap in range(5, 46, 4):
        to_page(g, EVOLUTION)
        g.press('R', hold=2, after=gap - 2)   # the area page, which waits for buttons in a loop of its own
        g.press('R', hold=2, after=250)
        if page(g) != ENTRY:
            lost.append((gap, page(g)))
    check('into the area page and out of it', not lost, str(lost[:6]))
    to_page(g, ENTRY)
    first = g.rd('wCurPartySpecies')
    g.press('D', hold=2, after=4)
    g.press('D', hold=2, after=250)
    third = g.rd('wCurPartySpecies')
    g.press('U', hold=2, after=250)
    g.press('U', hold=2, after=250)
    check('two short presses of Down on the entry page: two Pokemon on, and two Ups back',
          third != first and g.rd('wCurPartySpecies') == first and page(g) == ENTRY, (first, third))
    g.press('R', hold=30, after=200)
    check('Right held through a page\'s load turns one page', page(g) == DATA, page(g))


def case_boxes():
    g = entry()
    to_page(g, MOVES)
    g.press('A', after=60)
    g.press('B', after=120)
    check('the move details closed with B: still on the Moves page', page(g) == MOVES and g.rd('wJumptableIndex') == entry_state(g),
          (page(g), g.rd('wJumptableIndex')))
    g.press('A', after=60)
    g.press('A', after=120)
    text = g.screen_text()
    check('closed with A: the list again, no box', page(g) == MOVES and 'Level-up' in text, text[:60])
    to_page(g, DATA)
    g.press('A', after=60)
    g.press('B', after=120)
    check('the ability box closed with B: still on the Data page', page(g) == DATA and g.rd('wJumptableIndex') == entry_state(g))
    to_page(g, AREA)
    g.press('A', after=120)
    check('A on the area page shows another region, and stays', page(g) == AREA)
    for key, name in (('L', 'Evolution'), ('R', 'entry')):
        to_page(g, AREA)
        g.frames(120)
        before = tuple(g.buf)
        frames = []
        g.press(key, hold=2, after=0)
        for _ in range(70):
            g.frames(1)
            frames.append(tuple(g.buf))
        last = frames[-1]
        blank = [f[0] for f in frames if len(set(f)) == 1]
        odd = [i for i, f in enumerate(frames) if f != before
               and sum(a != b and a not in blank for a, b in zip(f, last)) > len(f) // 50]
        check(f'from the area page to the {name} page: the map, a blank screen, then the page as it is drawn (nothing else)',
              blank and not odd and last != before, f'{len(odd)} other frames, first {odd[:4]}')
    to_page(g, AREA)
    g.press('B', after=200)
    check('B on the area page: back on the list', g.rd('wJumptableIndex') != entry_state(g))


STATE = {}


def entry_state(g):
    if 'entry' not in STATE:
        x = entry()
        STATE['entry'] = x.rd('wJumptableIndex')
    return STATE['entry']


def case_moves():
    g = entry()
    bad = []
    for n in range(30):
        g.press('R', after=40)
        g.press('R', after=70)
        text = g.screen_text().split('\n')
        names = [row[8:].strip() for row in text[2:17:2]]
        shown = page(g) == MOVES and 'Level-up' in text[2] and names[1] and not any('?' in x for x in names)
        if not shown:
            g.frames(240)
            bad.append((n, page(g), g.screen_text().split('\n')[2:6]))
            break
        g.press('L', after=40)
        g.press('L', after=70)
        g.press('D', after=90)
    check('the Moves pages of 30 Pokemon in a row: each shows its header and its first move\'s name', not bad, str(bad))
    g = entry()
    to_page(g, MOVES)
    count = g.rd('wDexMoveCount')
    empty = []
    for n in range(min(count, 60)):
        rows = g.screen_text().split('\n')
        if sum(1 for r in rows[2:17:2] if r[8:].strip()) < 5:
            empty.append(n)
        g.press('D', after=12)
    check('down through a list of 60 lines: names on the screen all the way', count > 60 and not empty, (count, empty[:5]))


def blocked(g, key, window=40):
    """Frames from a press until the buttons are read again (the longest time between two calls of JoyTextDelay)."""
    regs = LIB.GB_get_registers(g.gb).contents
    target = g.sym['JoyTextDelay'][1]
    g.press(key, hold=2, after=0)
    total = last = best = 0
    while total < FRAME * window or total - last > FRAME * 1.5:
        total += LIB.GB_run(g.gb)
        if regs[5] == target or total > FRAME * 400:
            best = max(best, total - last)
            last = total
            if total > FRAME * 400:
                break
    g.frames(60)
    return best / FRAME


def case_speed():
    g = entry()
    worst = dict.fromkeys(LIMITS, 0)
    for n in range(6):
        for name in ('data', 'moves', 'evolution', 'area', 'entry'):
            worst[name] = max(worst[name], blocked(g, 'R'))
        assert page(g) == ENTRY, page(g)
        worst['species'] = max(worst['species'], blocked(g, 'D'))
    for name, limit in LIMITS.items():
        check(f'{name}: the buttons are read again within {limit} frames (six Pokemon)', worst[name] <= limit, f'{worst[name]:.1f}')


CASES = dict(taps=case_taps, boxes=case_boxes, moves=case_moves, speed=case_speed)


def main():
    for name, case in CASES.items():
        if not ONLY or name in ONLY:
            case()
    bad = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(bad)}/{len(RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
