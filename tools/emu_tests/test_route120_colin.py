"""Route 120's Bird Keeper Colin and the Strength HM flag.

His trainer header used his trainer ID (ROUTE120_COLIN = 19) as its event flag, and
flag 19 is EVENT_GOT_HM04_STRENGTH: beating him set the Olivine Cafe sailor's flag (the
playtester's missing Strength HM), and owning Strength made him act beaten.

usage: test_route120_colin.py ROM SYM STATE
"""
import sys
import test_region_travel as R

check = R.check
COLIN = (30, 25)  # the tile in front of him (he stands at 29,25 facing right)


def visit(strength=False, beaten=False):
    g = R.setup(badges=8, start='HOENN')
    g.wr('wRepelEffect', 250)
    R.set_flag(g, 'EVENT_GOT_HM04_STRENGTH', strength)
    R.set_flag(g, 'EVENT_BEAT_ROUTE120_COLIN', beaten)
    R.warp(g, 'ROUTE_120', *COLIN, face='L')
    texts = R.talk(g, lambda g: g.rd('wBattleMode') or not g.rd('wScriptRunning'), limit=30)
    return g, texts


def main():
    g, t = visit(strength=True)
    check('Strength flag set, Colin not beaten: he still battles', g.rd('wBattleMode') != 0,
          f'mode={g.rd("wBattleMode")} {t[-2:]}')

    g, t = visit(beaten=True)
    check('Colin beaten (his own flag): no battle', not g.rd('wBattleMode'), t[-2:])

    # his header's flag is his own EVENT_BEAT_ flag, not the Strength flag
    b, a = g.sym['Route120ColinScript']
    rom = g.rom()
    off = b * 0x4000 + a - 0x4000 if a >= 0x4000 else a
    hdr = rom[off] | rom[off + 1] << 8
    check("Colin's trainer header uses EVENT_BEAT_ROUTE120_COLIN",
          hdr == g.const16('EVENT_BEAT_ROUTE120_COLIN') and hdr != g.const16('EVENT_GOT_HM04_STRENGTH'), hex(hdr))

    bad = [n for n, ok in R.T.RESULTS if not ok]
    print(f'{len(R.T.RESULTS) - len(bad)}/{len(R.T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
