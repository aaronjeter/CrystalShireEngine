"""Polish, Dec 15: the Auto Run option (Options page 3, with Field Colors, Free Move and Turn to Talk), the battle Pack opening on Balls
after a ball that didn't catch, and item balls showing their next text over the jingle.

usage: test_polish.py ROM SYM STATE [run] [options] [ball] [item]
"""
import sys
from battle_test import Game, Battle, BALL_POCKET
from test_facility import check, RESULTS
import test_nuzlocke as nz

ROM, SYM, STATE = sys.argv[1:4]
AUTO_RUN = 1 << 1
NO_FIELD_GRADIENT = 1 << 0
FREE_MOVE = 1 << 2
NO_TURN_TO_TALK = 1 << 3
MEDICINE_POCKET = 1
ARROW = 0xed  # the menu cursor's tile


def steps(auto, b):
    """Tiles covered in 80 frames with Left held in the test room's bottom row."""
    g = Game(ROM, SYM, STATE)
    g.run_script('TestScript:\n\twarp TESTROOM, 14, 17\n\tend')
    g.frames(240)
    g.wr('wControlOptions', AUTO_RUN if auto else 0)
    x0 = g.rd('wXCoord')
    if b:
        g.hold('B', True)
    g.hold('L', True)
    g.frames(80)
    return x0 - g.rd('wXCoord')


def case_run():
    walk, run = steps(False, False), steps(False, True)
    check('run: Auto Run off: walks without B, runs with B', walk >= 4 and run >= walk + 3, (walk, run))
    a_run, a_walk = steps(True, False), steps(True, True)
    check('run: Auto Run on: runs without B', a_run == run, (a_run, run))
    check('run: Auto Run on: B walks', a_walk == walk, (a_walk, walk))


def case_options():
    g = Game(ROM, SYM, STATE)
    g.wr('wControlOptions', 0)
    g.frames(30); g.press('START', after=30)
    g.press('U', after=6)            # Option: the last entry (the cursor wraps)
    g.press('A', after=60)
    rows = lambda: g.screen_text().split('\n')
    check('options: page 1 first', 'Text Speed' in rows()[2], rows()[2])
    g.press('U', after=20)           # wraps to the last page's Cancel
    t = rows()
    check('options: Up from the top: page 3 (Auto Run, Field Colors, Free Move, Turn to Talk, Cancel)', 'Auto Run' in t[2]
          and 'Field Colors' in t[4] and 'Free Move' in t[6] and 'Turn to Talk' in t[8] and 'Cancel' in t[10]
          and 'Diagonals' not in g.screen_text(), t[2:11])
    check('options: page 3 shows Auto Run Off, Field Colors On, Free Move Off, Turn to Talk On', ':Off' in t[3] and ':On' in t[5]
          and ':Off' in t[7] and ':On' in t[9], t[3:10])
    g.press('U', after=10)           # Turn to Talk
    g.press('R', after=10)
    check('options: Right turns Turn to Talk off', g.rd('wControlOptions') == NO_TURN_TO_TALK and ':Off' in rows()[9], rows()[9])
    g.press('L', after=10)
    check('options: Left turns it on again', g.rd('wControlOptions') == 0 and ':On' in rows()[9], rows()[9])
    g.press('U', after=10)           # Free Move
    g.press('R', after=10)
    check('options: Right turns Free Move on', g.rd('wControlOptions') == FREE_MOVE and ':On' in rows()[7], rows()[7])
    g.press('L', after=10)
    check('options: Left turns it off again', g.rd('wControlOptions') == 0 and ':Off' in rows()[7], rows()[7])
    g.press('U', after=10)           # Field Colors
    g.press('R', after=10)
    check('options: Right turns Field Colors off', g.rd('wControlOptions') == NO_FIELD_GRADIENT and ':Off' in rows()[5], rows()[5])
    g.press('L', after=10)
    check('options: Left turns them on again', g.rd('wControlOptions') == 0 and ':On' in rows()[5], rows()[5])
    g.press('U', after=10)           # Auto Run
    g.press('R', after=10)
    check('options: Right turns Auto Run on', g.rd('wControlOptions') == AUTO_RUN and ':On' in rows()[3], rows()[3])
    g.press('L', after=10)
    check('options: Left turns it off again', g.rd('wControlOptions') == 0 and ':Off' in rows()[3], rows()[3])
    g.press('R', after=10)
    g.press('U', after=20)           # page 2's Cancel
    t = g.screen_text()
    check('options: Up from Auto Run: page 2', 'Diagonals' in t and 'Auto Run' not in t, rows()[14])
    g.press('D', after=20)
    check('options: Down from page 2: page 3, still On', 'Auto Run' in rows()[2] and ':On' in rows()[3], rows()[2:4])
    for _ in range(4):
        g.press('D', after=10)
    g.press('D', after=20)           # past Cancel: page 1
    check('options: Down from the last Cancel: page 1', 'Text Speed' in rows()[2], rows()[2])
    for _ in range(8):
        g.press('D', after=12)
    check('options: Down through page 1: page 2', 'Battles' in rows()[2], rows()[2])
    for _ in range(8):
        g.press('D', after=12)
    for _ in range(4):
        g.press('D', after=10)       # Cancel on page 3
    g.press('A', after=60)
    check('options: A on page 3\'s Cancel leaves; the setting is kept', 'Auto Run' not in g.screen_text()
          and g.rd('wControlOptions') == AUTO_RUN, g.rd('wControlOptions'))


def open_pack(g):
    b = Battle(g, [])
    b.menu_pick(2, 1)
    t = b.settle()
    for _ in range(3):
        if not t or not ('Fight' in t[14] and 'Run' in t[16]):
            break
        g.press('A', after=4)
        t = b.settle()
    return b


def close_pack(g, b):
    g.press('B', after=4)
    b.settle()


def throw(g, idx):
    """The ball at entry idx of the Balls pocket; True if the battle menu is back."""
    b = Battle(g, [])
    b.open_pocket(BALL_POCKET, idx)
    g.press('A', after=4)
    t = b.settle()
    for _ in range(3):
        if not t or 'Use' in '\n'.join(t):
            break
        g.press('A', after=4)
        t = b.settle()
    if t and 'Use' in '\n'.join(t):
        g.press('A', after=4)
    for _ in range(600):
        g.frames(4)
        if not g.in_battle():
            return False
        if nz.at_menu(g):
            g.frames(30)
            return True
        g.press('B', hold=2, after=2)
    return False


def case_ball():
    g = nz.setup(nz=False, items=(('POKE_BALL', 5), ('GREAT_BALL', 5), ('POTION', 2)))
    nz.start(g, 'SNORLAX', 60)
    b = open_pack(g)
    check('ball: the battle Pack opens on Medicine', g.rd('wCurPocket') == MEDICINE_POCKET, g.rd('wCurPocket'))
    close_pack(g, b)
    back = throw(g, 1)
    great = [q for lo, q in nz.pocket_entries(g, BALL_POCKET)][1]
    check('ball: a Great Ball thrown, not caught', back and great == 4, (back, great))
    b = open_pack(g)
    cur = g.rd(f'wPocketCursors+{BALL_POCKET}')
    rows = g.screen_text().split('\n')
    r = [i for i, l in enumerate(rows) if 'Great Ball' in l]
    line = bool(r) and ARROW in list(g.rd(g.sym['wTilemap'][1] + r[0] * 20, 20))
    check('ball: the Pack opens on Balls again, the cursor on the Great Ball', g.rd('wCurPocket') == BALL_POCKET
          and cur == 2 and line, (g.rd('wCurPocket'), cur, line))
    g.press('L', after=4)
    b.settle()
    check('ball: Left goes to Medicine', g.rd('wCurPocket') == MEDICINE_POCKET, g.rd('wCurPocket'))
    close_pack(g, b)
    b = open_pack(g)
    check('ball: left from Medicine: it opens on Medicine again', g.rd('wCurPocket') == MEDICINE_POCKET, g.rd('wCurPocket'))
    close_pack(g, b)
    throw(g, 0)
    # run, then a new battle
    for _ in range(40):
        if not g.in_battle():
            break
        if nz.at_menu(g):
            Battle(g, []).menu_pick(2, 2)
        g.frames(30)
        g.press('B', hold=2, after=10)
    g.frames(120)
    check('ball: ran away', not g.in_battle())
    nz.start(g, 'SNORLAX', 60)
    b = open_pack(g)
    check('ball: a new battle opens on Medicine', g.rd('wCurPocket') == MEDICINE_POCKET, g.rd('wCurPocket'))


def item_frames():
    """Frames from the end of Route 46's item ball's "found" text to the next text."""
    for dx, dy, face in [(0, 1, 'U'), (0, -1, 'D'), (1, 0, 'L'), (-1, 0, 'R')]:
        g = Game(ROM, SYM, STATE)
        g.seed(); g.clear_bag()
        g.run_script(f'TestScript:\n\twarp ROUTE_46, {1 + dx}, {15 + dy}\n\tend')
        g.frames(240)
        g.press(face, hold=1, after=20)
        g.press('A', hold=2, after=0)
        found = None
        for f in range(600):
            g.frames(1)
            t = ' '.join(' '.join(g.screen_text().split('\n')[12:18]).split())
            if found is None and 'found' in t and t.endswith('!'):
                found = f
            if found is not None and 'found' not in t:
                return f - found
    return None


def case_item():
    n = item_frames()
    check('item: an item ball\'s next text comes after a short pause, over the jingle (241 frames before)',
          n is not None and 30 <= n < 60, n)


def main():
    cases = {'run': case_run, 'options': case_options, 'ball': case_ball, 'item': case_item}
    for name in (sys.argv[4:] or cases):
        cases[name]()
    n = sum(ok for _, ok in RESULTS)
    print(f'{n}/{len(RESULTS)} passed')
    sys.exit(0 if n == len(RESULTS) else 1)


if __name__ == '__main__':
    main()
