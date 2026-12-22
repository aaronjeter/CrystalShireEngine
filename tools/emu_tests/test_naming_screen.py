"""The naming screen's letter case: lower case after the first letter.

    python3 test_naming_screen.py ROM SYM STATE

Opens the rival's naming screen from a script and types on the keyboard (the cursor starts
on the first key, "A"/"a"; the key to its right is "B"/"b").
"""
import sys

from battle_test import Game

ROM, SYM, STATE = sys.argv[1:4]
FAILS = []
UPPER, LOWER = 0, 1


def check(name, ok, info=''):
    print(('PASS ' if ok else 'FAIL ') + name + ('' if ok else f'  [{info}]'))
    if not ok:
        FAILS.append(name)


def open_screen():
    g = Game(ROM, SYM, STATE)
    g.frames(30)
    b, a = g.sym['NameRival']
    g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb {b}\n\tdw {a}\n\tend')
    g.frames(240)
    return g


def state(g):
    """(letter case, the typed character codes)"""
    n = g.rd('wNamingScreenCurNameLength')
    ptr = g.rd('wNamingScreenDestinationPointer', 2)
    addr = ptr[0] | ptr[1] << 8
    return g.rd('wNamingScreenLetterCase'), [g.rd(addr + i) for i in range(n)]


def keys(g, seq):
    for k in seq:
        g.press(k, after=30)


def main():
    up_a, up_b = 0x80, 0x81  # "A", "B"
    lo_a, lo_b = 0xa0, 0xa1  # "a", "b"

    g = open_screen()
    check('opens in upper case with an empty name', state(g) == (UPPER, []), state(g))
    keys(g, ['A'])
    check('after the first letter the keyboard is lower case', state(g) == (LOWER, [up_a]), state(g))
    keys(g, ['A', 'R', 'A'])
    check('typing on without Select gives "Aab"', state(g) == (LOWER, [up_a, lo_a, lo_b]), state(g))
    keys(g, ['B', 'B'])
    check('deleting down to one letter stays lower case', state(g) == (LOWER, [up_a]), state(g))
    keys(g, ['B'])
    check('deleting the only letter returns to upper case', state(g) == (UPPER, []), state(g))
    keys(g, ['B'])
    check('B on an empty name changes nothing', state(g) == (UPPER, []), state(g))
    keys(g, ['R', 'A', 'L', 'A'])
    check('typing again gives "Cb" (the cursor was left on the second key)', state(g) == (LOWER, [up_b + 1, lo_b]), state(g))

    g = open_screen()
    keys(g, ['SEL', 'A', 'A'])
    check('lower case chosen before typing stays: "aa"', state(g) == (LOWER, [lo_a, lo_a]), state(g))
    keys(g, ['B', 'B'])
    check('...and deleting back to empty returns to upper case', state(g) == (UPPER, []), state(g))
    keys(g, ['SEL', 'B'])
    check('Select then B on an empty name keeps lower case', state(g) == (LOWER, []), state(g))

    g = open_screen()
    keys(g, ['A', 'SEL', 'A'])
    check('Select still toggles by hand: "AA"', state(g) == (UPPER, [up_a, up_a]), state(g))
    keys(g, ['A'])
    check('no automatic change after the first letter: "AAA"', state(g) == (UPPER, [up_a, up_a, up_a]), state(g))

    print(f'{12 - len(FAILS)}/12 passed')
    sys.exit(1 if FAILS else 0)


if __name__ == '__main__':
    main()
