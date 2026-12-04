"""The Route 31 man takes Kenya back as a Spearow or, if it evolved, as a Fearow, and only
with the gate guard's friend as its original trainer.

    python3 test_kenya.py ROM SYM STATE
"""
import sys
from battle_test import Game
from harness import warp_script
from test_region_travel import flag, set_flag

ROM, SYM, STATE = sys.argv[1:4]
results = []
RANDY = [0x91, 0x80, 0x8d, 0x83, 0x98, 0x50]
OTHER = [0x80, 0x92, 0x87, 0x50, 0x50, 0x50]


def check(name, ok, info=''):
    results.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''))


def offer(species, ot):
    """Offer the second party Pokemon to the man; returns (handed over, party count, texts)."""
    g = Game(ROM, SYM, STATE)
    g.set_party([('SNORLAX', 50, None, ['TACKLE']), (species, 20, None, ['PECK'])])
    g.wr(g.sym['wPartyMon2OT'][1], ot)
    set_flag(g, 'EVENT_GOT_KENYA')
    g.run_script(warp_script('ROUTE_31', 17, 8))
    g.frames(200)
    g.press('U', hold=2, after=20)
    texts = []
    g.press('A', after=60)
    picked = False
    for _ in range(60):
        t = g.screen_text()
        texts.append(' '.join(t.split()))
        if flag(g, 'EVENT_GOT_TM50_NIGHTMARE') or 'my Kenya.' in texts[-1]:
            break
        if not picked and '0123456789' in t:  # the party menu (its own font)
            g.frames(40)
            g.press('R', hold=6, after=30)  # the party menu is a grid: the second slot is to the right
            picked = True
        g.press('A', after=40)
    return flag(g, 'EVENT_GAVE_KENYA'), g.rd('wPartyCount'), texts


def main():
    for species, ot, want, what in (('SPEAROW', RANDY, True, 'Spearow from the friend: taken'),
                                    ('FEAROW', RANDY, True, 'Fearow from the friend (Kenya evolved): taken'),
                                    ('FEAROW', OTHER, False, "someone else's Fearow: refused"),
                                    ('PIDGEY', RANDY, False, "the friend's name on another species: refused")):
        gave, count, texts = offer(species, ot)
        said_no = any('my Kenya.' in t and "not" in t for t in texts)
        check(what, gave == want and count == (1 if want else 2) and said_no != want, f'gave={gave} party={count} {texts[-3:]}')
    print(f'{sum(results)}/{len(results)} passed')
    sys.exit(0 if all(results) else 1)


if __name__ == '__main__':
    main()
