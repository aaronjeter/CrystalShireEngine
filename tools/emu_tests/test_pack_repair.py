"""The Pack's lists are repaired when a save is loaded (Continue): entries with
a quantity of 0 or above 99, or an item outside the pocket, are dropped, and
a list ends at its count or its first -1.

usage: test_pack_repair.py ROM SYM STATE
"""
import sys, ctypes as C
import test_facility as T
from gb import LIB

ROM, SYM, STATE = sys.argv[1:4]
check = T.check


def pocket(g, num):
    n = g.rd(num)
    data = g.rd(f'{num}+1', 2 * n + 1) if n else [g.rd(f'{num}+1')]
    return [(data[2 * k], data[2 * k + 1]) for k in range(n)], data[-1]


def save_and_continue(g):
    g.press('START', after=40)
    for _ in range(9):
        if 'Save your' in g.screen_text():
            break
        g.press('D', after=12)
    g.press('A', after=60)
    for _ in range(12):
        g.press('A', after=60)
    g.frames(200)
    size, bank = C.c_size_t(), C.c_uint16()
    p = LIB.GB_get_direct_access(g.gb, 2, C.byref(size), C.byref(bank))
    sav = '/tmp/test_pack_repair.sav'
    open(sav, 'wb').write(bytes((C.c_uint8 * size.value).from_address(p)))
    g2 = T.G(ROM, sav, SYM)
    g2.frames(400)
    for _ in range(14):
        g2.press('A', after=50)
    g2.frames(200)
    return g2


def write_list(g, num, entries, count=None, end=True):
    data = [x for e in entries for x in e] + ([0xff] if end else [])
    g.wr(num, [len(entries) if count is None else count])
    g.wr(f'{num}+1', data)


def main():
    g = T.G(ROM, None, SYM)
    g.load(STATE)
    g.frames(30)
    nb = g.const('NUM_BERRY_POCKET')
    # berries: a Pecha ×0 among real ones, one ×150, one past the pocket's last berry
    write_list(g, 'wNumBerries', [(5, 10), (0, 0), (6, 3), (0, 150), (nb, 4), (0, 2)])
    # items: a NO_ITEM entry (low byte 0); the count says 4, a -1 after the third
    write_list(g, 'wNumItems', [(3, 7), (0, 5), (4, 1)], count=4, end=False)
    g.wr('wNumItems+7', [0xff])
    # medicine: the count says 3, but a -1 comes after the first entry
    write_list(g, 'wNumMedicine', [(1, 2)], count=3)
    g.wr('wNumMedicine+4', [9, 9])
    # balls: untouched
    balls = pocket(g, 'wNumBalls')
    g2 = save_and_continue(g)
    on_map = g2.rd('wMapGroup') == g.rd('wMapGroup') and g2.rd('wMapNumber') == g.rd('wMapNumber')
    check('Continue reaches the map', on_map)
    b = pocket(g2, 'wNumBerries')
    check('berries: ×0, ×150 and an item past the pocket dropped; the rest kept in order',
          b == ([(5, 10), (6, 3), (0, 2)], 0xff), str(b))
    i = pocket(g2, 'wNumItems')
    check('items: NO_ITEM dropped, the list ends at its -1', i == ([(3, 7), (4, 1)], 0xff), str(i))
    m = pocket(g2, 'wNumMedicine')
    check('medicine: the count is cut to the entries before the -1', m == ([(1, 2)], 0xff), str(m))
    check('balls: a good list is left as it is', pocket(g2, 'wNumBalls') == balls, str(balls))
    bad = [x for x, ok in T.RESULTS if not ok]
    print(f'{len(T.RESULTS) - len(bad)}/{len(T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
