"""The Bug, Ice and Fighting recolor NPCs (Silver Leaf align / Gold Leaf type colors).

Azalea Town's bug maniac (Bug), Ice Path B3F's hiker (Ice), Dewford Hall's
Black Belt (Fighting).

usage: test_type_color_npcs.py ROM SYM STATE [--shots DIR]
"""
import sys
import test_region_travel as R

check = R.check

NPCS = {
    # map, where the player stands (facing up at the NPC), type, align word, Gold Leaf blessing, a line of the offer
    'BUG': ('AZALEA_TOWN', 7, 14, 'Bugs', 'Swarm Blessing', 'Bugsy says Bug'),
    'ICE': ('ICE_PATH_B3F', 10, 4, 'Ice', 'Frost Blessing', 'hiked'),
    'FIGHTING': ('DEWFORD_HALL', 6, 5, 'Fighting', 'Martial Blessing', 'Hoo-hah! I train'),
}
LEAVES = ['SILVER_LEAF', 'GOLD_LEAF']


def mon(g, field):
    return g.rd(f'wPartyMon1+{g.const(field)}')


def visit(typ, choice, leaves=True, shot_name=None):
    """Talk to the NPC; pick LEAVES[choice] (None: just read the offer)."""
    mapc, x, y = NPCS[typ][:3]
    g = R.setup(badges=8)
    # No overworld spawns: their scripts (WildSpawnScript, ShowEmoteScript) race the
    # harness's item-count scripts (R.count) and once ate items mid-count.
    g.wr('wStatusFlags', g.rd('wStatusFlags') | 1 << g.const('STATUSFLAGS_NO_WILD_ENCOUNTERS_F'))
    for item in LEAVES:
        if leaves:
            g.script(f'\tgiveitem {item}, 1', 20)
        else:
            while R.has(g, item):
                g.script(f'\ttakeitem {item}, 1', 10)
    g.before = {item: R.count(g, item) for item in LEAVES}
    g.wr(f'wPartyMon1+{g.const("MON_COLOR")}', 0)
    g.wr(f'wPartyMon1+{g.const("MON_DVS")}', [0x00, 0x00])
    R.warp(g, mapc, x, y, face='U')
    if shot_name:
        R.shot(g, shot_name)
    texts = []
    for _ in range(5):  # an overworld spawn or follower can eat the first press
        g.press('U', hold=2, after=20)
        g.press('A', after=60)
        if g.rd('wScriptRunning'):
            break
    for _ in range(80):
        t = g.screen_text()
        texts.append(' '.join(t.split()))
        if not g.rd('wScriptRunning'):
            break
        if choice is not None and 'Silver Leaf' in t and 'Gold Leaf' in t:
            for _ in range(choice):
                g.press('D', after=10)
            choice = None
        g.press('A', after=40)
    return g, texts


def main():
    for typ, (mapc, x, y, word, blessing, offer) in NPCS.items():
        name = typ.capitalize()
        g, t = visit(typ, None, shot_name=f'{typ.lower()}_npc.png')
        check(f'{name}: the NPC offers the service', R.said(t, offer), t[:3])

        g, t = visit(typ, 0)
        dvs = g.rd(f'wPartyMon1+{g.const("MON_DVS")}', 2)
        hp = (mon(g, 'MON_ABILITY_SLOT') & g.const('MON_HIDDEN_POWER_MASK')) >> 2
        check(f'{name}: Silver Leaf aligns with {word} (type stored, DVS_ALIGN), colors kept, leaf used',
              R.said(t, f'with {word}!') and mon(g, 'MON_COLOR') == 0 and
              hp == g.const(f'HP_TYPE_{typ}') + 1 and dvs == [0xba, 0xba] and
              R.count(g, 'SILVER_LEAF') == g.before['SILVER_LEAF'] - 1, f'{t[-4:]} hp={hp} dvs={dvs}')

        g, t = visit(typ, 1)
        check(f'{name}: Gold Leaf gives the {blessing} ({name} colors), leaf used',
              R.said(t, blessing) and mon(g, 'MON_COLOR') == g.const(f'MONCOLOR_{typ}') and
              (mon(g, 'MON_ABILITY_SLOT') & g.const('MON_HIDDEN_POWER_MASK')) >> 2 == g.const(f'HP_TYPE_{typ}') + 1 and
              g.rd(f'wPartyMon1+{g.const("MON_DVS")}', 2) == [0xff, 0xfd] and
              R.count(g, 'GOLD_LEAF') == g.before['GOLD_LEAF'] - 1, t[-4:])

        g, t = visit(typ, 1, leaves=False)
        check(f'{name}: no Gold Leaf: no change, the no-leaf line',
              mon(g, 'MON_COLOR') == 0 and not R.said(t, blessing) and R.said(t, 'No leaf?'), t[-4:])

    bad = [n for n, ok in R.T.RESULTS if not ok]
    print(f'{len(R.T.RESULTS) - len(bad)}/{len(R.T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
