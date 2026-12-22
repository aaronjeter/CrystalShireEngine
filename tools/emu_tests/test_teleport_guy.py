"""Indigo Plateau's teleport guy sends you to Pallet Town (it's the Kanto League).

usage: test_teleport_guy.py ROM SYM STATE [--shots DIR]
"""
import sys
import test_region_travel as R

check = R.check


def main():
    g = R.setup(badges=8)
    R.set_flag(g, 'EVENT_TELEPORT_GUY', False)
    R.warp(g, 'INDIGO_PLATEAU_POKECENTER_1F', 1, 10, face='U')
    texts = R.talk(g, lambda g: g.rd('wScriptRunning') == 0 and not R.at(g, 'INDIGO_PLATEAU_POKECENTER_1F'), limit=40)
    g.frames(120)
    R.shot(g, 'pallet.png')
    check('asked about Pallet Town', R.said(texts, 'Pallet'))
    check('lands in Pallet Town by Red\'s house', R.at(g, 'PALLET_TOWN', 5, 6), R.here(g))
    bad = [n for n, ok in R.T.RESULTS if not ok]
    print(f'{len(R.T.RESULTS) - len(bad)}/{len(R.T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
