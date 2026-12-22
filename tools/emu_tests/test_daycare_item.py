"""A held item at the Day-Care keeps its item ID: the item ID table's garbage
collection counts wBreedMon1Item and wBreedMon2Item as in use.

usage: test_daycare_item.py ROM SYM STATE
"""
import sys
import test_facility as T

ROM, SYM, STATE = sys.argv[1:4]
check = T.check


def call_id(g, code_hl, routine, store='wScriptVar'):
    bk, ad = g.sym[routine]
    keep = '\tld a, l\n' if routine == 'GetItemIndexFromID' else ''
    out = g.sym[store][1]
    g.run_script(f'''\tdb callasm_command
\tdb 0
\tdw IDCode
\tend
IDCode:
\tld hl, {code_hl}
\tld a, l
\tcall ${ad:04X}
{keep}\tld [${out:04X}], a
\tld a, h
\tld [${out + 1:04X}], a
\tret''')
    g.frames(8)
    return g.rd(store), g.rd(store, 2)


def main():
    g = T.G(ROM, None, SYM)
    g.load(STATE)
    g.frames(30)
    party = [g.rd(f'wPartyMon{i}Item') for i in range(1, 7)]
    items = [g.const16(n) for n in ('LUCKY_EGG', 'SHELL_BELL', 'QUICK_CLAW')]
    ok = True
    for slot, index in (('wBreedMon1Item', items[0]), ('wBreedMon2Item', items[1])):
        mine, _ = call_id(g, index, 'GetItemIDFromIndex')
        assert mine not in party, 'pick an item no party Pokemon holds'
        g.wr(slot, mine)
    ids = {s: g.rd(s) for s in ('wBreedMon1Item', 'wBreedMon2Item')}
    # fill the table with other items (every pocket's first ones), many times its size
    others = [p + k for p in (0x000, 0x100, 0x200, 0x300, 0x400, 0x500) for k in range(1, 26)]
    others = [i for i in others if i not in items]
    for i in others:
        call_id(g, i, 'GetItemIDFromIndex')
    for slot, index in (('wBreedMon1Item', items[0]), ('wBreedMon2Item', items[1])):
        got = call_id(g, ids[slot], 'GetItemIndexFromID', 'wStringBuffer5')[1]
        got = got[0] | got[1] << 8
        check(f'{slot}: still the same item after {len(others)} other items', got == index,
              f'{index:#x} -> {got:#x}')
    bad = [x for x, ok in T.RESULTS if not ok]
    print(f'{len(T.RESULTS) - len(bad)}/{len(T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
