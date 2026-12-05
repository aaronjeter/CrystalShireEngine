"""The journal's screens: the mission list (two rows per mission) and the mission page.

usage: test_journal.py ROM SYM STATE
"""
import sys
from battle_test import Game

ROM, SYM, STATE = sys.argv[1:4]
RESULTS = []
W = 20
REGIONS = ['Johto', 'Kanto', 'Hoenn', 'World']
# JT_* tiles and JOURNALPAL_* palettes (engine/menus/journal.asm)
BOX_DONE, STRIPE_TOP, STRIPE_BOTTOM, SQUARE_DONE, SQUARE, DOT = range(6)
CURSOR, UP_ARROW, DOWN_ARROW = 0xed, 0xd8, 0xee  # charmap
PAL_TEXT, PAL_GRAY, PAL_BAND, PAL_BAR, PAL_REGION = 0, 1, 2, 3, 4


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


class Screen:
    def __init__(self, g):
        self.tiles = g.rd('wTilemap', W * 18)
        self.attrs = g.rd('wAttrmap', W * 18)
        self.text = g.screen_text().split('\n')

    def tile(self, x, y):
        return self.tiles[y * W + x]

    def attr(self, x, y):
        return self.attrs[y * W + x] & 7

    def row_attrs(self, y, x0=0, x1=W):
        return {self.attr(x, y) for x in range(x0, x1)}


def open_journal():
    g = Game(ROM, SYM, STATE)
    g.press('START', after=40)
    for _ in range(12):
        if 'Missions' in g.screen_text():
            break
        g.press('D', after=10)
    else:
        raise SystemExit('the Start menu has no Journal entry in this state')
    g.press('A', after=60)
    return g


def shown(g):
    """The missions on the list page: (mission, first row)."""
    scroll, count = g.rd('wJournalScroll'), g.rd('wJournalCount')
    missions = g.rd('wJournalList', 32)
    return [(missions[scroll + i], 2 + 2 * i) for i in range(min(5, count - scroll))]


def unread(g, mission):
    return g.rd('wJournalUnread', 4)[mission // 8] >> (mission % 8) & 1


def check_list(g, label):
    s = Screen(g)
    rows = shown(g)
    ok = True
    info = ''
    for mission, y in rows:
        state = g.rd('wJournalState', 32)[mission]
        region = s.text[y + 1][2:7].strip()
        squares = [s.tile(x, y + 1) for x in range(9, 16) if s.tile(x, y + 1) in (SQUARE, SQUARE_DONE)]
        done = state & 15
        good = (region in REGIONS
                and s.tile(0, y) == STRIPE_TOP and s.tile(0, y + 1) == STRIPE_BOTTOM
                and s.attr(0, y) == s.attr(0, y + 1) == PAL_REGION + REGIONS.index(region)
                and s.row_attrs(y + 1, 9, 16) == {PAL_REGION + REGIONS.index(region)}
                and s.row_attrs(y + 1, 2, 7) == {PAL_GRAY}
                and squares == [SQUARE_DONE] * done + [SQUARE] * (len(squares) - done)
                and len(squares) >= max(done, 1)
                and (s.tile(18, y) == DOT) == bool(unread(g, mission)))
        if not good:
            ok = False
            info = f'mission {mission} at row {y}: {s.text[y]!r} {s.text[y + 1]!r}'
    cursor_rows = [y for y in range(18) if s.tile(1, y) == CURSOR]
    want = 2 + 2 * (g.rd('wJournalCursor') - g.rd('wJournalScroll'))
    check(f'{label}: each mission has its stripe, region, squares and news dot', ok and bool(rows), info)
    check(f'{label}: one cursor, on the highlighted mission', cursor_rows == [want], cursor_rows)
    return s


def case_list():
    g = open_journal()
    s = check_list(g, 'list')
    check('list: black title bar with the name and the region filter',
          'Journal' in s.text[0] and 'All' in s.text[0] and s.row_attrs(0) == {PAL_BAR}, s.text[0])
    check('list: Active and Done tabs, Done grayed',
          'Active' in s.text[1] and 'Done' in s.text[1] and s.row_attrs(1, 10, 14) == {PAL_GRAY}
          and s.row_attrs(1, 2, 8) == {PAL_TEXT}, s.text[1])
    check('list: the preview box shows "Next:" and a hint',
          s.text[13].strip() == 'Next:' and s.text[14].strip() != '', s.text[13:16])
    count = g.rd('wJournalCount')
    if count > 5:
        check('list: a down arrow while missions are hidden below', s.tile(19, 11) == DOWN_ARROW)
        for _ in range(5):
            g.press('D', after=10)
        g.frames(20)
        s = check_list(g, 'scrolled list')
        check('scrolled list: scrolled by one, with an up arrow',
              g.rd('wJournalScroll') == 1 and s.tile(19, 2) == UP_ARROW, g.rd('wJournalScroll'))
    # the region filter
    g.press('R', after=30)
    s = check_list(g, 'Johto list')
    names = {s.text[y + 1][2:7].strip() for _, y in shown(g)}
    check('Johto list: only Johto missions, named in the bar', names == {'Johto'} and 'Johto' in s.text[0], names)
    # the other tab
    g.press('L', after=30)
    g.press('SEL', after=30)
    s = Screen(g)
    check('Done tab: Active grayed', g.rd('wJournalTab') == 1 and s.row_attrs(1, 2, 8) == {PAL_GRAY})
    if g.rd('wJournalCount'):
        check_list(g, 'Done list')
    else:
        check('Done tab: says there are none', 'No missions yet.' in s.text[3], s.text[3])


def case_mission_page():
    g = open_journal()
    s = Screen(g)
    mission = shown(g)[0][0]
    title = s.text[2][2:17].strip()
    region = s.text[3][2:7].strip()
    done = g.rd('wJournalState', 32)[mission] & 15
    g.press('A', after=40)
    s = Screen(g)
    check('mission page: the title in the black bar', s.text[0].strip() == title and s.row_attrs(0) == {PAL_BAR},
          s.text[0])
    squares = [s.tile(x, 1) for x in range(8, 15) if s.tile(x, 1) in (SQUARE, SQUARE_DONE)]
    check('mission page: the region band with its name and squares',
          s.text[1][1:6].strip() == region and s.row_attrs(1) == {PAL_BAND}
          and squares == [SQUARE_DONE] * done + [SQUARE] * (len(squares) - done), (s.text[1], squares))
    boxes = [(y, s.tile(1, y)) for y in range(3, 10) if s.tile(1, y) in (BOX_DONE, SQUARE)]
    ticked = [y for y, t in boxes if t == BOX_DONE]
    check('mission page: a box per step, the done ones ticked in gray',
          len(boxes) == len(squares) and len(ticked) == done
          and all(s.attr(1, y) == PAL_BAND and s.row_attrs(y, 3, 19) == {PAL_GRAY} for y in ticked), boxes)
    arrows = [y for y in range(3, 10) if s.tile(0, y) == CURSOR]
    hidden = [y for y, t in boxes if t == SQUARE and y not in arrows]
    check('mission page: the cursor on the current step, in black',
          len(arrows) == (1 if done < len(boxes) else 0)
          and all(s.tile(1, y) == SQUARE and s.attr(1, y) == PAL_TEXT for y in arrows), arrows)
    check('mission page: later steps are gray "???"',
          all(s.text[y][3:6] == '???' and s.attr(1, y) == PAL_GRAY for y in hidden), hidden)
    check('mission page: the description a row apart',
          s.text[12].strip() != '' and s.text[13].strip() == '' and s.text[15].strip() == '', s.text[12:17])
    check('mission page: opening it clears its news mark', not unread(g, mission))
    g.press('B', after=30)
    s = check_list(g, 'back on the list')
    check('back on the list: the title bar again', 'Journal' in s.text[0], s.text[0])


if __name__ == '__main__':
    cases = sys.argv[4:] or [n for n in dir() if n.startswith('case_')]
    for c in cases:
        globals()[c]()
    failed = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(failed)}/{len(RESULTS)} passed')
    sys.exit(1 if failed else 0)
