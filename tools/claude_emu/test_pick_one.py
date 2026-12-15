"""The pick-one screen (engine/menus/pick_one.asm), through the test room script
Testroom_Pick (its ball is hidden; the script runs directly): four picks in a row
(PICK_RETURN_ID), each followed by "Picked <name>." or "Cancelled."
  1. PICK_MONS, PICK_NO_CANCEL: Charmander, Cyndaquil, Torchic (Lv. 5)
  2. PICK_MONS: Bulbasaur 10, Squirtle 10, Pikachu 15, Eevee 20, Dratini 25, Larvitar 30
  3. PICK_ITEMS (cards): Leftovers, Amulet Coin, Rare Candy
  4. PICK_ITEMS (a row): Potion, Poke Ball, Fire Stone, Lucky Egg, Shiny Charm, Nugget

Then the ID locks (Pick_SetOption) against a forced garbage collection.

usage: test_pick_one.py ROM SYM STATE [locks]
"""
import os
import re
import sys
from harness import H
from battle_test import assemble_block, SCRIPT_ORG
from test_facility import check, RESULTS

ROM, SYM, STATE = sys.argv[1:4]
CURSOR_MON = '▶'


def charcode(ch):
    for l in open(os.environ.get('CSE', '/root/cse') + '/constants/charmap.asm', encoding='utf-8'):
        m = re.match(r'\s*charmap "(.+?)",\s*\$(\w\w)', l)
        if m and m.group(1) == ch:
            return int(m.group(2), 16)


ARROW, UP = charcode('▶'), charcode('▲')


def text(g):
    return g.screen_text().split('\n')


def press(g, key, after=30):
    g.press(key, hold=2, after=after)
    g.frames(20)


def tile(g, x, y):
    return g.rd(g.sym['wTilemap'][1] + y * 20 + x)


def start():
    g = H(ROM, None, SYM)
    g.load(STATE)
    g.run_script('\twarp TESTROOM, 14, 17\n\tend')
    g.frames(240)
    # the ball is hidden in the room: its script runs directly
    bank, addr = g.sym['Testroom_Pick']
    g.run_script(f'\tdb farscall_command\n\tdb {bank}\n\tdw {addr}\n\tend')
    g.frames(120)
    g.frames(60)
    return g


def mon_view(g):
    t = text(g)
    return t[5][9:].strip(), t[7][9:].strip(), t[14].strip(), t[16].strip()


def mon_cursor(g):
    return [x for x in range(20) if tile(g, x, 2) == ARROW]


def item_cursor(g):
    return [(x, y) for y in (5, 6) for x in range(20) if tile(g, x, y) == UP]


def result(g):
    """Finish a confirmation (or a cancel) and read the name picked ("Picked <name>.";
    None for "Cancelled."); then close it."""
    for _ in range(60):
        g.frames(10)
        t = ' '.join(text(g))
        m = re.search(r'Picked\s+(.+?)\.', t)
        if m or 'Cancelled.' in t:
            press(g, 'A', 120)
            g.frames(60)
            return ' '.join(m.group(1).split()) if m else None
    return 'no result text'


def choose(g):
    """A, then Yes."""
    press(g, 'A', 40)
    t = text(g)
    press(g, 'A', 60)
    return t


def const16(expr):
    lo, hi = assemble_block(f'\tdw {expr}', 0, SCRIPT_ORG)[:2]
    return lo | hi << 8


def locks():
    """Pick_SetOption locks each option's 8-bit ID: a garbage collection of the index
    table keeps it (and frees it once the lock is cleared)."""
    def entry(g, table, i):
        b = g.rd(f'{table}Entries+{(i - 1) * 2}', 2)
        return b[0] | b[1] << 8

    for mode, table, conv, first, names in (
            (0, 'wPokemonIndexTable', 'GetPokemonIDFromIndex', 'LOCKED_MON_ID_PICK_1', ('SHUCKLE', 'DELIBIRD')),
            (1, 'wItemIndexTable', 'GetItemIDFromIndex', 'LOCKED_ITEM_ID_PICK_1', ('NUGGET', 'FIRE_STONE'))):
        kind = 'items' if mode else 'mons'
        g = H(ROM, None, SYM)
        g.load(STATE)
        idx = [const16(n) for n in names]
        far = f"\trst ${g.sym['FarCall'][1]:02X}\n\tdb {{}}\n\tdw ${{:04X}}\n"
        code = f"\tld a, {mode}\n\tld [${g.sym['wPickMode'][1]:04X}], a\n"
        for c, i in enumerate(idx):
            code += (f"\tld c, {c}\n\tld hl, {i}\n\tcall ${g.sym[conv][1]:04X}\n\tld d, a\n\tld e, 5\n"
                     + far.format(*g.sym['Pick_SetOption']))
        callasm(g, code)
        ids = list(g.rd('wPickIDs', 2))
        lock = const16(first)
        check(f'locks ({kind}): the options hold the IDs of their indexes',
              all(ids) and [entry(g, table, i) for i in ids] == idx, ids)
        check(f'locks ({kind}): each ID is in its locked entry',
              list(g.rd(f'{table}LockedEntries+{lock}', 2)) == ids, list(g.rd(f'{table}LockedEntries+{lock}', 2)))
        # the table also keeps its 8 newest IDs: forget those, so only the locks hold them
        g.wr(f'{table}LastAllocated', [0] * 8)
        gc = far.format(*g.sym['ForceGarbageCollection'])
        callasm(g, gc)
        check(f'locks ({kind}): a garbage collection keeps them', [entry(g, table, i) for i in ids] == idx,
              [entry(g, table, i) for i in ids])
        g.wr(f'{table}LockedEntries+{lock}', [0, 0])
        callasm(g, gc)
        check(f'locks ({kind}): with the locks cleared it frees them (the lock was what held them)',
              [entry(g, table, i) for i in ids] == [0, 0], [entry(g, table, i) for i in ids])


def callasm(g, code):
    g.run_script(f'TestScript:\n\tcallasm .code\n\tend\n.code\n{code}\tret\n')
    g.frames(8)
    for _ in range(100):
        if not g.rd('wScriptRunning'):
            break
        g.frames(4)


def main():
    if 'locks' in sys.argv[4:]:
        locks()
        n = sum(ok for _, ok in RESULTS)
        print(f'{n}/{len(RESULTS)} passed')
        sys.exit(0 if n == len(RESULTS) else 1)
    g = start()
    # 1: three starters, no cancel
    name, lv, cat, prompt = mon_view(g)
    check('mons: the first starter shown', name == 'Charmander' and lv == 'Lv.5', (name, lv))
    check('mons: its Pokedex category', cat == 'Lizard', cat)
    check('mons: no cancel: only "A: Choose"', prompt == 'A: Choose', prompt)
    cur0 = mon_cursor(g)
    check('mons: the cursor left of the first icon', len(cur0) == 1, cur0)
    press(g, 'L')
    check('mons: left at the first stays', mon_cursor(g) == cur0)
    press(g, 'B', 60)
    check('mons: B does nothing with PICK_NO_CANCEL', mon_view(g)[0] == 'Charmander')
    press(g, 'R')
    check('mons: right: the second', mon_view(g)[0] == 'Cyndaquil' and mon_cursor(g) == [cur0[0] + 3], (mon_view(g), mon_cursor(g)))
    press(g, 'R')
    press(g, 'R')
    check('mons: right at the last stays', mon_view(g)[0] == 'Torchic', mon_view(g))
    press(g, 'L')
    press(g, 'A', 40)
    t = text(g)
    check('mons: A asks to confirm', t[14].strip() == 'Cyndaquil' and t[16].strip() == 'Is this OK?', (t[14], t[16]))
    press(g, 'D')
    press(g, 'A', 60)
    check('mons: No: back on the screen', mon_view(g)[0] == 'Cyndaquil' and mon_view(g)[3] == 'A: Choose', mon_view(g))
    choose(g)
    r = result(g)
    check('mons: Yes on the second: "Picked Cyndaquil."', r == 'Cyndaquil', r)
    # 2: six Pokemon, cancel allowed
    name, lv, cat, prompt = mon_view(g)
    check('mons (6): the first', name == 'Bulbasaur' and lv == 'Lv.10', (name, lv))
    check('mons (6): "A: Choose  B: Back"', prompt == 'A: Choose  B: Back', prompt)
    seen = [name]
    for _ in range(7):
        press(g, 'R')
        if mon_view(g)[0] != seen[-1]:
            seen.append(mon_view(g)[0])
    check('mons (6): all six in order, stopping at the last',
          seen == ['Bulbasaur', 'Squirtle', 'Pikachu', 'Eevee', 'Dratini', 'Larvitar'], seen)
    check('mons (6): the levels follow', mon_view(g)[1] == 'Lv.30', mon_view(g))
    cats = mon_view(g)[2]
    check('mons (6): Larvitar\'s category', cats == 'Rock Skin', cats)
    press(g, 'B', 60)
    r = result(g)
    check('mons (6): B cancels: "Cancelled."', r is None, r)
    # 3: three items, cards
    t = text(g)
    check('items (cards): the first item\'s name', t[8].strip() == 'Leftovers', t[8])
    check('items (cards): its description', t[14].strip().startswith('Restores HP'), t[14])
    c0 = item_cursor(g)
    check('items (cards): the cursor under the first card (row 6)', len(c0) == 1 and c0[0][1] == 6, c0)
    press(g, 'R')
    check('items (cards): right: Amulet Coin', text(g)[8].strip() == 'Amulet Coin' and item_cursor(g) == [(c0[0][0] + 5, 6)], item_cursor(g))
    press(g, 'R')
    choose(g)
    r = result(g)
    check('items (cards): Yes on the third: "Picked Rare Candy."', r == 'Rare Candy', r)
    # 4: six items, a row
    t = text(g)
    check('items (row): the first', t[8].strip() == 'Potion', t[8])
    c0 = item_cursor(g)
    check('items (row): the cursor under the first picture (row 5)', len(c0) == 1 and c0[0][1] == 5, c0)
    names = [text(g)[8].strip()]
    for _ in range(6):
        press(g, 'R')
        if text(g)[8].strip() != names[-1]:
            names.append(text(g)[8].strip())
    check('items (row): all six in order', names == ['Potion', 'Pok  Ball', 'Fire Stone', 'Lucky Egg', 'Shiny Charm', 'Nugget'], names)
    choose(g)
    r = result(g)
    check('items (row): Yes on the sixth: "Picked Nugget."', r == 'Nugget', r)
    check('back on the map afterwards', g.rd('wMapGroup') and 'Picked' not in g.screen_text())
    locks()
    n = sum(ok for _, ok in RESULTS)
    print(f'{n}/{len(RESULTS)} passed')
    sys.exit(0 if n == len(RESULTS) else 1)


if __name__ == '__main__':
    main()
