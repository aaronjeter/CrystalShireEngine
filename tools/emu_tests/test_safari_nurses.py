"""The healing nurses in the Safari Zone houses (north, south, east).

Each heals the party: the first Pokémon at 1 HP and poisoned comes back to
full HP with no status.

usage: test_safari_nurses.py ROM SYM STATE [--shots DIR]
"""
import sys
import test_region_travel as R

check = R.check

NURSES = [
    # map, where the player stands, facing
    ('SAFARI_HOUSE_NORTH', 1, 3, 'L'),
    ('SAFARI_HOUSE_SOUTH', 8, 4, 'R'),
    ('SAFARI_HOUSE_EAST', 3, 2, 'U'),
]
BEATEN = ['EVENT_BEAT_SAFARI_ELI', 'EVENT_BEAT_SAFARI_RANDAL', 'EVENT_BEAT_SAFARI_MONICA',
          'EVENT_BEAT_SAFARI_RACHAEL']


def main():
    for mapc, x, y, face in NURSES:
        g = R.setup(badges=8)
        for ev in BEATEN:  # the houses' trainers would interrupt
            g.script(f'\tsetevent {ev}', 20)
        g.wr('wPartyMon1HP', [0, 1])
        g.wr(f'wPartyMon1+{g.const("MON_STATUS")}', 1 << 3)  # poisoned
        R.warp(g, mapc, x, y, face=face)
        R.shot(g, f'{mapc.lower()}.png')
        texts = []
        for _ in range(5):  # an eaten press
            g.press(face, hold=2, after=20)
            g.press('A', after=60)
            if g.rd('wScriptRunning'):
                break
        for _ in range(20):
            texts.append(' '.join(g.screen_text().split()))
            if not g.rd('wScriptRunning'):
                break
            g.press('A', after=60)
        g.frames(120)
        hp, maxhp = (int.from_bytes(bytes(g.rd(v, 2)), 'big') for v in ('wPartyMon1HP', 'wPartyMon1MaxHP'))
        status = g.rd(f'wPartyMon1+{g.const("MON_STATUS")}')
        check(f'{mapc}: the nurse heals the party', R.said(texts, 'heal up') and hp == maxhp and not status,
              f'hp {hp}/{maxhp} status {status}')
    bad = [n for n, ok in R.T.RESULTS if not ok]
    print(f'{len(R.T.RESULTS) - len(bad)}/{len(R.T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
