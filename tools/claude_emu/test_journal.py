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
    current = [y for y, t in boxes if t == SQUARE and s.attr(1, y) == PAL_TEXT]
    hidden = [y for y, t in boxes if t == SQUARE and s.attr(1, y) == PAL_GRAY]
    check('mission page: the current step in black, with an empty box',
          len(current) == (1 if done < len(boxes) else 0) and all(s.text[y][3:6] != '???' for y in current), current)
    check('mission page: later steps are gray "???"', all(s.text[y][3:6] == '???' for y in hidden), hidden)
    check('mission page: the cursor starts by the title, with the description a row apart',
          s.tile(0, 0) == CURSOR and not any(s.tile(0, y) == CURSOR for y in range(3, 10))
          and s.text[12].strip() != '' and s.text[13].strip() == '' and s.text[15].strip() == '', s.text[12:17])
    check('mission page: opening it clears its news mark', not unread(g, mission))
    # Up/Down move the cursor between the title and the named steps; a step shows its hint
    description = s.text[12:17]
    named = [y for y, t in boxes if y not in hidden]
    rows_seen = set()
    hints = {}
    for key in 'DDDDDDDD' + 'UUUUUUUU':
        g.press(key, after=20)
        s = Screen(g)
        at = [y for y in range(3, 10) if s.tile(0, y) == CURSOR]
        rows_seen.update(at)
        if len(at) == 1 and s.tile(0, 0) != CURSOR:
            hints[at[0]] = s.text[12:17]
    check('mission page: the cursor visits every named step and no hidden one',
          rows_seen == set(named), (sorted(rows_seen), named))
    check('mission page: a hint for each visited step in place of the description',
          all(h != description and h[0].strip() for h in hints.values())
          and len({tuple(h) for h in hints.values()}) == len(hints) == len(named), hints)
    check('mission page: back up at the title, the description again',
          s.tile(0, 0) == CURSOR and s.text[12:17] == description
          and not any(s.tile(0, y) == CURSOR for y in range(3, 10)), s.text[12:17])
    g.press('B', after=30)
    s = check_list(g, 'back on the list')
    check('back on the list: the title bar again', 'Journal' in s.text[0], s.text[0])


def case_johto_beasts():
    """Johto's Beasts starts when the beasts leave the Burned Tower; a step per beast caught."""
    from test_kanto_rockets import farcall_code
    from test_region_travel import set_flag
    g = Game(ROM, SYM, STATE)
    beasts = ['RAIKOU', 'ENTEI', 'SUICUNE']

    def caught(name, on):
        n = g.const16(name) - 1
        a = f'wPokedexCaught+{n // 8}'
        v = g.rd(a)
        g.wr(a, v | 1 << (n % 8) if on else v & ~(1 << (n % 8)))

    def state():
        g.run_script(farcall_code(g, 'Journal_EvalMission', g.const('MISSION_JOHTO_BEASTS')))
        g.frames(4)
        s = g.rd('wScriptVar')
        return bool(s & 0x80), bool(s & 0x40), s & 0x0f

    for b in beasts:
        caught(b, False)
    set_flag(g, 'EVENT_RELEASED_THE_BEASTS', False)
    check("Johto's Beasts: hidden before the Burned Tower scene", state() == (False, False, 0), state())
    caught('ENTEI', True)
    check("Johto's Beasts: still hidden with a beast caught but none released", not state()[0], state())
    caught('ENTEI', False)
    set_flag(g, 'EVENT_RELEASED_THE_BEASTS')
    check("Johto's Beasts: starts once the beasts are released", state() == (True, False, 0), state())
    caught('SUICUNE', True)
    check("Johto's Beasts: one step for a beast caught", state() == (True, False, 1), state())
    caught('RAIKOU', True)
    caught('ENTEI', True)
    check("Johto's Beasts: done with all three caught", state() == (True, True, 3), state())
    # on the list, before Red Gyarados
    caught('ENTEI', False)
    g.press('START', after=40)
    for _ in range(12):
        if 'Missions' in g.screen_text():
            break
        g.press('D', after=10)
    g.press('A', after=60)
    g.press('R', after=30)  # Johto
    titles = []
    for _ in range(g.rd('wJournalCount')):
        s = Screen(g)
        y = 2 + 2 * (g.rd('wJournalCursor') - g.rd('wJournalScroll'))
        titles.append(s.text[y][2:17].strip())
        g.press('D', after=12)
    check("Johto's Beasts: listed under Johto", any('Beasts' in t for t in titles), titles)
    g.press('L', after=30)
    g.press('R', after=30)
    while 'Beasts' not in Screen(g).text[2 + 2 * (g.rd('wJournalCursor') - g.rd('wJournalScroll'))]:
        g.press('D', after=12)
    s = Screen(g)
    check("Johto's Beasts: the preview shows Entei's hint",
          s.text[14].strip() == 'Roams Johto. Try' and s.text[15].strip() == 'Mt. Mortar Summit.', s.text[13:16])
    # its page names every step, though only the first open one is current
    caught('RAIKOU', False)
    g.press('A', after=40)
    g.press('D', after=20)
    g.press('D', after=20)
    s = Screen(g)
    names = [s.text[y][3:19].strip() for y in (3, 4, 5)]
    check("Johto's Beasts: its page names all three, and the cursor reaches the second",
          names == ['Raikou', 'Entei', 'Suicune'] and [s.tile(0, y) == CURSOR for y in (3, 4, 5)] == [False, True, False]
          and s.text[12].strip() == 'Roams Johto. Try' and s.tile(1, 4) == SQUARE and s.row_attrs(4, 1, 19) == {PAL_TEXT} and s.tile(1, 5) == BOX_DONE, names)


def case_trio_starts():
    """Legendary Birds starts on entering a bird's room, The Regi Trio on reading a lair's writing;
    saves from before that was recorded count a fight, an opened lair or a catch."""
    from harness import warp_script
    from test_kanto_rockets import farcall_code, talk_script, read_texts
    from test_region_travel import flag, set_flag
    g = Game(ROM, SYM, STATE)
    set_flag(g, 'EVENT_TRAVEL_PROF_CALLED')  # no travel call outdoors
    birds = ['ARTICUNO', 'ZAPDOS', 'MOLTRES']
    regis = ['REGICE', 'REGISTEEL', 'REGIROCK']
    bird_flags = ['EVENT_SAW_LEGENDARY_BIRD', 'EVENT_GOT_ARTICUNO', 'EVENT_GOT_ZAPDOS', 'EVENT_GOT_MOLTRES']
    regi_flags = ['EVENT_READ_REGI_WRITING', 'EVENT_REGIROCK_WALL_OPEN', 'EVENT_REGICE_WALL_OPEN',
                  'EVENT_REGISTEEL_WALL_OPEN', 'EVENT_GOT_RIGIROCK', 'EVENT_GOT_REGICE', 'EVENT_GOT_REGISTEEL']

    def caught(name, on):
        n = g.const16(name) - 1
        a = f'wPokedexCaught+{n // 8}'
        v = g.rd(a)
        g.wr(a, v | 1 << (n % 8) if on else v & ~(1 << (n % 8)))

    def started(mission):
        g.run_script(farcall_code(g, 'Journal_EvalMission', g.const(mission)))
        g.frames(4)
        return bool(g.rd('wScriptVar') & 0x80)

    def wipe():
        for s in birds + regis:
            caught(s, False)
        for f in bird_flags + regi_flags:
            set_flag(g, f, False)

    check('trios: the two new flags are clear in the test save',
          not flag(g, 'EVENT_SAW_LEGENDARY_BIRD') and not flag(g, 'EVENT_READ_REGI_WRITING'))
    wipe()
    check('trios: both hidden with nothing seen, whatever the badges',
          not started('MISSION_LEGENDARY_BIRDS') and not started('MISSION_REGI_TRIO'))
    for f in bird_flags[1:]:
        set_flag(g, f)
        ok = started('MISSION_LEGENDARY_BIRDS') and not started('MISSION_REGI_TRIO')
        set_flag(g, f, False)
        check(f'birds: an older save starts on {f}', ok)
    caught('ZAPDOS', True)
    check('birds: an older save starts on a bird caught', started('MISSION_LEGENDARY_BIRDS'))
    for f in regi_flags[1:]:
        wipe()
        set_flag(g, f)
        check(f'Regis: an older save starts on {f}', started('MISSION_REGI_TRIO') and not started('MISSION_LEGENDARY_BIRDS'))
    wipe()
    caught('REGISTEEL', True)
    check('Regis: an older save starts on a Regi caught', started('MISSION_REGI_TRIO'))
    # in play
    for room in ROOM_SPOTS:
        wipe()
        g.run_script(warp_script(room, *ROOM_SPOTS[room]))
        g.frames(240)
        check(f'birds: entering {room} starts the mission',
              flag(g, 'EVENT_SAW_LEGENDARY_BIRD') and started('MISSION_LEGENDARY_BIRDS'))
    for regi in ('REGICE', 'REGISTEEL', 'REGIROCK'):
        wipe()
        talk_script(g, regi.capitalize() + 'WallScript', 2)
        texts = read_texts(g)
        check(f"Regis: reading {regi.capitalize()}'s writing starts the mission, the way still sealed",
              any('writing' in t for t in texts) and flag(g, 'EVENT_READ_REGI_WRITING')
              and not flag(g, f'EVENT_{regi}_WALL_OPEN') and started('MISSION_REGI_TRIO'), texts[:2])


MISSION_JOHTO_AIDES = 19  # constants/journal_constants.asm


def set_status(g, mission, status):
    """wJournalStatus: 2 bits per mission (JSTATUS_*)."""
    a = f'wJournalStatus+{mission // 4}'
    v = g.rd(a)
    sh = 2 * (mission % 4)
    g.wr(a, (v & ~(3 << sh) | status << sh) & 0xFF)


def case_aide_hints():
    """Each region's aides mission names its own early aide in the 10/25/40 hints."""
    from test_region_travel import set_flag
    places = {'Johto': 'the Route 31 gate.', 'Kanto': 'the Route 2 gate.', 'Hoenn': 'Petalburg Center.'}
    flags = ['EVENT_GOT_LUCKY_EGG_FROM_DEX_AIDE', 'EVENT_GOT_ABILITY_CAPSULE_FROM_DEX_AIDE',
             'EVENT_GOT_EVIOLITE_FROM_DEX_AIDE']
    for done, count in enumerate((10, 25, 40)):
        g = Game(ROM, SYM, STATE)
        for i, f in enumerate(flags):
            set_flag(g, f, i < done)
        if done == 0:  # nothing from an aide yet: the missions are offers, taken here (JSTATUS_TAKEN)
            for m in range(MISSION_JOHTO_AIDES, MISSION_JOHTO_AIDES + 3):
                set_status(g, m, 2)
        g.press('START', after=40)
        for _ in range(12):
            if 'Missions' in g.screen_text():
                break
            g.press('D', after=10)
        g.press('A', after=60)
        found = {}
        for _ in range(g.rd('wJournalCount')):
            s = Screen(g)
            y = 2 + 2 * (g.rd('wJournalCursor') - g.rd('wJournalScroll'))
            title = s.text[y][2:17].strip()
            if title.endswith(' Aides'):
                found[title.split()[0]] = (s.text[14].strip(), s.text[15].strip())
            g.press('D', after=12)
        want = {r: (f'Show {count} kinds ' + ('in' if r == 'Hoenn' else 'at'), places[r]) for r in found}
        check(f'aides: the {count} hint names each shown region\'s first aide', bool(found) and found == want, found)


# a floor tile in each bird's room, away from the bird
ROOM_SPOTS = {'SEAFOAM_ISLANDS_B1F': (19, 19), 'CINNABAR_VOLCANO_CRATER': (10, 15), 'ZAPDOS_ROOST': (6, 3)}


if __name__ == '__main__':
    cases = sys.argv[4:] or [n for n in dir() if n.startswith('case_')]
    for c in cases:
        globals()[c]()
    failed = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(failed)}/{len(RESULTS)} passed')
    sys.exit(1 if failed else 0)
