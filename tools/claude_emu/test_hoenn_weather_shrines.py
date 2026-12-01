"""Kyogre's shrine (Cave of Origin depths) and Groudon's (Mt. Chimney chamber).

Like the other legendary shrines: Silver Leaf aligns a Pokemon's Hidden Power
with the shrine's type (colors kept), Gold Leaf gives that type's colors, and
Marvel Scale gives the legendary's blessing (MONCOLOR_KYOGRE / _GROUDON).

usage: test_hoenn_weather_shrines.py ROM SYM STATE [--shots DIR]
"""
import sys
import test_region_travel as R

check = R.check

SHRINES = {
    # map, where the player stands (facing the shrine), shrine type, blessing
    'KYOGRE': ('CAVE_OF_ORIGIN_DEPTHS', 15, 17, 'WATER', 'Tidal Blessing'),
    'GROUDON': ('MT_CHIMNEY_CHAMBER', 13, 7, 'GROUND', 'Earthen Blessing'),
}
OFFERINGS = ['SILVER_LEAF', 'GOLD_LEAF', 'MARVEL_SCALE']


def mon(g, field):
    return g.rd(f'wPartyMon1+{g.const(field)}')


def offer(legend, choice, shot_name=None):
    """Offer OFFERINGS[choice] to the first party Pokemon; returns (g, texts)."""
    mapc, x, y, _, _ = SHRINES[legend]
    g = R.setup(badges=8)
    # No overworld spawns: their scripts (WildSpawnScript, ShowEmoteScript) race the
    # harness's item-count scripts (R.count) and once ate items mid-count.
    g.wr('wStatusFlags', g.rd('wStatusFlags') | 1 << g.const('STATUSFLAGS_NO_WILD_ENCOUNTERS_F'))
    for item in OFFERINGS:
        g.script(f'\tgiveitem {item}, 1', 20)
    g.before = {item: R.count(g, item) for item in OFFERINGS}
    g.wr(f'wPartyMon1+{g.const("MON_COLOR")}', 0)
    R.warp(g, mapc, x, y, face='U')
    if shot_name:
        R.shot(g, shot_name)
    texts = []
    for _ in range(5):  # an overworld spawn can eat the first press
        g.press('U', hold=2, after=20)
        g.press('A', after=60)
        if g.rd('wScriptRunning'):
            break
    for _ in range(60):
        t = g.screen_text()
        texts.append(' '.join(t.split()))
        if not g.rd('wScriptRunning'):
            break
        if 'MARVEL SCALE' in t.upper() and 'GOLD LEAF' in t.upper() and choice is not None:
            for _ in range(choice):
                g.press('D', after=10)
            choice = None
        g.press('A', after=40)
    return g, texts


def main():
    for legend, (mapc, x, y, typ, blessing) in SHRINES.items():
        name = legend.capitalize()
        g, t = offer(legend, None, f'{legend.lower()}_shrine.png')
        check(f'{name}: the shrine is there and awaits an offering',
              R.said(t, 'The shrine is empty') and R.said(t, 'awaits an'), t[:4])

        g, t = offer(legend, 0)
        check(f'{name}: Silver Leaf aligns with {typ.capitalize()}, colors kept, leaf used',
              R.said(t, f'with {typ.capitalize()}!') and mon(g, 'MON_COLOR') == 0 and
              (mon(g, 'MON_ABILITY_SLOT') & g.const('MON_HIDDEN_POWER_MASK')) >> 2 == g.const(f'HP_TYPE_{typ}') + 1 and
              R.count(g, 'SILVER_LEAF') == g.before['SILVER_LEAF'] - 1, t[-5:])

        g, t = offer(legend, 1)
        check(f'{name}: Gold Leaf gives the {blessing} ({typ.capitalize()} colors)',
              R.said(t, blessing) and mon(g, 'MON_COLOR') == g.const(f'MONCOLOR_{typ}') and
              R.count(g, 'GOLD_LEAF') == g.before['GOLD_LEAF'] - 1, t[-5:])

        g, t = offer(legend, 2)
        check(f'{name}: Marvel Scale gives a Blessing from {name}',
              R.said(t, f'{name}!') and mon(g, 'MON_COLOR') == g.const(f'MONCOLOR_{legend}') and
              R.count(g, 'MARVEL_SCALE') == g.before['MARVEL_SCALE'] - 1, t[-5:])

        # the legendary is still there, reachable past the shrine
        R.warp(g, mapc, x, y)
        check(f'{name}: still on the map after the offering', R.at(g, mapc, x, y), R.here(g))

    bad = [n for n, ok in R.T.RESULTS if not ok]
    print(f'{len(R.T.RESULTS) - len(bad)}/{len(R.T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
