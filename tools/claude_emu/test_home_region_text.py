"""Lines that name the player's home follow the starting region (EVENT_START_JOHTO/KANTO/HOENN):
Brock's intro, the Route 38 gate officer, the Petalburg Center teacher.

usage: test_home_region_text.py ROM SYM STATE
"""
import sys

import test_region_travel as R

RESULTS = []
STARTS = ('JOHTO', 'KANTO', 'HOENN')


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def game(start):
    g = R.setup()
    for s in STARTS:
        R.set_flag(g, f'EVENT_START_{s}', s == start)
    g.wr('wStatusFlags', g.rd('wStatusFlags') | 1 << g.const('STATUSFLAGS_NO_WILD_ENCOUNTERS_F'))
    return g


def texts_from(g, mapname, x, y, face, stop):
    R.warp(g, mapname, x, y, face=face)
    seen = []
    stops = stop if isinstance(stop, tuple) else (stop,)
    R.talk(g, lambda g: any(x in t for t in seen for x in stops), texts=seen, limit=25)
    return ' '.join(seen)


def main():
    home = {'JOHTO': 'Johto', 'KANTO': 'Pallet Town', 'HOENN': 'Hoenn'}
    town = {'JOHTO': ('New Bark Town', 'Elm'), 'KANTO': ('Pallet Town', 'Oak'), 'HOENN': ('Littleroot Town', 'Birch')}
    for s in STARTS:
        t = texts_from(game(s), 'PEWTER_GYM', 5, 2, 'U', 'Come on!')
        check(f'Brock, {s} start: "a challenger from {home[s]}."', f'from {home[s]}.' in t, t[:160])
        t = texts_from(game(s), 'ROUTE_38_ECRUTEAK_GATE', 5, 3, 'U', 'come a long')
        check(f'Route 38 officer, {s} start: {town[s][0]}, Prof.{town[s][1]}',
              f'{town[s][0]}?' in t and f'Prof.{town[s][1]} lives' in t, t[:200])
        t = texts_from(game(s), 'PETALBURG_POKECENTER', 2, 5, 'L', ('home!', 'mom!'))
        want = 'Littleroot' if s == 'HOENN' else 'long way from home'
        check(f'Petalburg teacher, {s} start', want in t and ('long way' in t) != (s == 'HOENN'), t[:160])
    fails = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(fails)}/{len(RESULTS)} passed')
    sys.exit(1 if fails else 0)


main()
