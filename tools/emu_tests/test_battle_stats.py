"""The stats screen opened from a battle's party menu leaves the battle screen as it was.

python3 test_battle_stats.py ROM.gbc ROM.sym STATE [singles doubles triples]

In each battle: PKMN, the first Pokemon (it holds an item), Stats, every page, back to the battle
menu. The stats screen draws over the pics' tiles (its item and ball pictures over the last tiles
of the back pic), so the screen must be the same pixel for pixel afterwards.
"""
import sys

import numpy as np

import battle_test as bt
import test_doubles as td
from gb import LIB

ANIMS_ON = 0x01
PARTY = [('VENUSAUR', 50, 'LEFTOVERS', ['SPLASH']), ('PIKACHU', 50, 'LIGHT_BALL', ['SPLASH']),
         ('TOGEKISS', 50, 'LEFTOVERS', ['SPLASH']), ('DEWGONG', 50, 'LEFTOVERS', ['SPLASH'])]
FOES = [(30, 'BLISSEY', None, ['SPLASH']), (30, 'SNORLAX', None, ['SPLASH']), (30, 'CHANSEY', None, ['SPLASH'])]
PAGES = 4


class AtMenu(Exception):
    pass


def screen(g):
    return (np.frombuffer(bytes(g.buf), dtype=np.uint32).reshape(144, 160) & 0xffffff).copy()


def case(rom, sym, state, kind):
    g = bt.Game(rom, sym, state, rom[:-4] + '.map')
    LIB.GB_set_rendering_disabled(g.gb, False)
    g.seed()
    g.clear_bag()
    g.set_party(PARTY)
    g.seed()
    if kind == 'singles':
        g.start_wild('SNORLAX', 50, options=ANIMS_ON)
        b = bt.Battle(g, [('move', 0)])
    else:
        g.set_trainer('COOLTRAINERM', 'Stats', FOES, doubles='TRIPLES' if kind == 'triples' else True)
        g.seed()
        g.start_battle('COOLTRAINERM', ANIMS_ON)
        b = td.DoublesBattle(g, [('move', 0, 0)] * 3)

    def menu():
        raise AtMenu
    b.at_menu = menu
    try:
        b.run(max_steps=200, end_presses=1)
    except AtMenu:
        pass
    g.frames(40)
    before = screen(g)
    # PKMN, the first Pokemon, Stats
    g.press('R', after=20)
    g.press('A', after=60)
    g.press('A', after=30)
    g.press('D', after=10)
    g.press('A', after=90)
    stats = (screen(g) != before).mean() > 0.3
    for _ in range(PAGES):
        g.frames(60)
        g.press('R', after=30)
    # back: the party menu, its Pokemon's menu, the battle menu, the cursor on Fight
    g.press('B', after=90)
    g.press('B', after=40)
    g.press('B', after=120)
    g.press('L', after=30)
    d = screen(g) != before
    return stats, int(d.sum()), (np.nonzero(d.any(1))[0][[0, -1]].tolist() if d.any() else [])


def main():
    rom, sym, state = sys.argv[1:4]
    names = sys.argv[4:] or ['singles', 'doubles', 'triples']
    bad = 0
    for n in names:
        stats, pixels, lines = case(rom, sym, state, n)
        ok = stats and not pixels
        print(('ok   ' if ok else 'FAIL ') + f'{n}: the battle screen after the stats screen',
              [] if ok else [f'stats screen reached: {stats}', f'{pixels} pixels differ, lines {lines}'], flush=True)
        bad += not ok
    print(f'{len(names) - bad}/{len(names)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
