"""The journal's offers and pin (claude/journal-extensions.md, part 1).

Offers: the Aides (each region's aides ask first), A Togepi Egg (turning the aide down) and
Parcels (the professor's errand: turning the parcels down still gives the ticket and the Vs
Seeker; the professor asks again later). Pin: Start on the list, the pin icon, the pinned
mission listed first, the journal opening on its page, and the sign banner with its title
(after a step of it, and on arriving in another region).

usage: test_journal_offers.py ROM SYM STATE [case ...]
"""
import sys

import test_region_travel as R

ROM, SYM, STATE = sys.argv[1:4]
ONLY = sys.argv[4:]
RESULTS = []

MISSIONS = ['JOHTO_CHALLENGE', 'KANTO_CHALLENGE', 'HOENN_CHALLENGE', 'WORLD_CUP', 'MYSTERY_EGG', 'TOGEPI_EGG',
            'ROCKETS_SIGNAL', 'JANES_TRAIL', 'RED_GYARADOS', 'BELL_TOWER', 'WHIRL_ISLANDS', 'LEGENDARY_BIRDS',
            'MEWTWO', 'REGI_TRIO', 'WEATHER_DUO', 'METEOR_PEAK', 'DESERT_SHRINE', 'PARCELS', 'FAST_SHIP',
            'JOHTO_AIDES', 'KANTO_AIDES', 'HOENN_AIDES', 'JOHTO_HALLS', 'KANTO_HALLS', 'HOENN_HALLS',
            'BATTLE_TOWER', 'LEAGUE_REMATCHES', 'TITLE_DEFENSE', 'KANTO_ROCKETS', 'JOHTO_BEASTS']
M = {n: i for i, n in enumerate(MISSIONS)}
NONE, OFFERED, TAKEN = 0, 1, 2
JT_PIN = 6
STARTED, DONE, OFFERED_F = 0x80, 0x40, 0x20


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def status(g, mission):
    return g.rd(f'wJournalStatus+{mission // 4}') >> (2 * (mission % 4)) & 3


def flat(g):
    return ' '.join(g.screen_text().split())


def yesno_shown(g):
    t = g.screen_text()
    return 'YES' in t.upper() and 'NO' in t.upper() and ('YES' in t or 'Yes' in t)


def converse(g, answers, limit=80):
    """Press A through a conversation; at each Yes/No box answer the next of `answers`
    (True: A on YES, False: B). Returns the screens seen."""
    seen, answers = [], list(answers)
    g.press('A', after=40)
    for _ in range(limit):
        g.frames(10)
        seen.append(flat(g))
        if g.rd('wScriptRunning') == 0 and not g.screen_text().strip():
            break
        if yesno_shown(g) and answers:
            g.press('A' if answers.pop(0) else 'B', hold=3, after=40)
            continue
        if g.rd('wScriptRunning') == 0 and 'YES' not in g.screen_text():
            g.frames(20)
            if g.rd('wScriptRunning') == 0:
                break
        g.press('A', hold=2, after=30)
    return seen


def has_item(g, name):
    """The item's 8-bit ID in any pocket list ("wNumItems"..., by the harness's helper)."""
    return g.count_item(name) if hasattr(g, 'count_item') else None


def open_journal(g):
    g.press('START', after=40)
    for _ in range(12):
        if 'Missions' in g.screen_text() or 'Journal' in g.screen_text().split('\n')[0]:
            break
        g.press('D', after=10)
    g.press('A', after=60)


def journal_rows(g):
    """(mission, row text, region row text) on the list page."""
    scroll, count = g.rd('wJournalScroll'), g.rd('wJournalCount')
    lst = g.rd('wJournalList', 32)
    t = g.screen_text().split('\n')
    return [(lst[scroll + i], t[2 + 2 * i], t[3 + 2 * i]) for i in range(min(5, count - scroll))]


def close_menus(g):
    """Leave the journal and the Start menu."""
    for _ in range(4):
        g.press('B', after=40)
    g.frames(30)


def find_row(g, mission):
    """Move the list's cursor to `mission` (pressing Down); True if found."""
    for _ in range(g.rd('wJournalCount') + 1):
        if g.rd('wJournalList', 32)[g.rd('wJournalCursor')] == mission:
            return True
        g.press('D', after=12)
    return False


# ---------------------------------------------------------------- the Aides

def case_aides():
    g = R.setup(badges=1)
    for f in ('EVENT_GOT_LUCKY_EGG_FROM_DEX_AIDE', 'EVENT_GOT_ABILITY_CAPSULE_FROM_DEX_AIDE',
              'EVENT_GOT_EVIOLITE_FROM_DEX_AIDE'):
        R.set_flag(g, f, False)
    m = M['JOHTO_AIDES']
    g.frames(30)
    check('aides: not in the journal before the aide asks',
          not g.rd('wJournalState', 32)[m] if False else status(g, m) == NONE)
    R.warp(g, 'ROUTE_31_VIOLET_GATE', 3, 3, face='U')
    seen = converse(g, [False])
    check('aides: the aide asks first', any('help' in s and 'research' in s for s in seen), seen[-6:])
    check('aides: turned down: offered', status(g, m) == OFFERED, status(g, m))
    check('aides: no reward talk after a no', not any('kinds' in s for s in seen), seen[-4:])
    g.frames(60)
    open_journal(g)
    found = find_row(g, m)
    t = g.screen_text().split('\n')
    y = 2 + 2 * (g.rd('wJournalCursor') - g.rd('wJournalScroll'))
    attrs = g.rd('wAttrmap', 20 * 18)
    check('aides: on the Active list, grayed, "Offered" for its region',
          found and 'Johto Aides' in t[y] and 'Offered' in t[y + 1]
          and {attrs[(y) * 20 + x] & 7 for x in range(2, 14)} == {1}, (t[y], t[y + 1]))
    check('aides: the preview says where to take it', 'Offered' in t[13] and 'Route 31' in ' '.join(t[14:17]),
          t[13:17])
    close_menus(g)
    seen = converse(g, [True])
    check('aides: asked again, taken', status(g, m) == TAKEN, status(g, m))
    check('aides: then the usual reward talk', any('kinds' in s or '10' in s for s in seen), seen[-5:])
    # a second talk: no question
    seen = converse(g, [])
    check('aides: taken: no question the next time', not any('help' in s and 'research' in s for s in seen),
          seen[-4:])


def case_aides_old_save():
    g = R.setup(badges=1)
    R.set_flag(g, 'EVENT_GOT_LUCKY_EGG_FROM_DEX_AIDE', True)
    g.frames(30)
    R.warp(g, 'ROUTE_31_VIOLET_GATE', 3, 3, face='U')
    seen = converse(g, [])
    check('aides (old save, a reward already given): no question', not any('research' in s for s in seen),
          seen[-4:])


# ---------------------------------------------------------------- A Togepi Egg

def run_label(g, label):
    b, a = g.sym[label]
    g.run_script(f'\tdb farsjump_command\n\tdb ${b:02x}\n\tdw ${a:04x}\n')


def case_togepi():
    g = R.setup(badges=1)
    m = M['TOGEPI_EGG']
    for f in ('EVENT_GOT_TOGEPI_EGG_FROM_ELMS_AIDE', 'EVENT_REFUSED_TO_TAKE_EGG_FROM_ELMS_AIDE',
              'EVENT_GOT_TOGEPI_EGG_FROM_OAKS_AIDE', 'EVENT_GOT_TOGEPI_EGG_FROM_BIRCHS_AIDE'):
        R.set_flag(g, f, False)
    R.set_flag(g, 'EVENT_ELMS_AIDE_IN_VIOLET_POKEMON_CENTER', False)
    R.warp(g, 'VIOLET_POKECENTER_1F', 4, 4, face='U')
    seen = converse(g, [False])
    check('Togepi: turning the aide down: offered', status(g, m) == OFFERED, (status(g, m), seen[-3:]))
    g.frames(60)
    open_journal(g)
    found = find_row(g, m)
    t = g.screen_text().split('\n')
    check('Togepi: listed as offered, with the hint', found and 'Offered' in t[13] and 'aide' in ' '.join(t[14:17]),
          t[13:17])


# ---------------------------------------------------------------- Parcels

def case_parcels():
    g = R.setup(badges=4)
    m = M['PARCELS']
    for f in ('EVENT_GOT_TRAVEL_PARCELS', 'EVENT_DELIVERED_ELM_PARCEL', 'EVENT_DELIVERED_OAK_PARCEL',
              'EVENT_DELIVERED_BIRCH_PARCEL'):
        R.set_flag(g, f, False)
    R.set_flag(g, 'EVENT_TRAVEL_PROF_CALLED', True)
    R.warp(g, 'ELMS_LAB', 5, 3, face='U')
    seen = converse(g, [False], limit=120)
    check('parcels: turned down: offered', status(g, m) == OFFERED, status(g, m))
    check('parcels: the ticket and the Vs Seeker come anyway',
          R.flag(g, 'EVENT_GOT_TRAVEL_PARCELS') and any('S.S.' in s or 'TICKET' in s.upper() for s in seen)
          and any('Vs' in s or 'VS' in s.upper() for s in seen), seen[-8:])
    check('parcels: no parcel given', not any('PARCEL' in s.upper() and 'received' in s.lower() for s in seen))
    g.frames(30)
    seen = converse(g, [True], limit=120)
    check('parcels: the professor asks again; taken', status(g, m) == TAKEN and any('mind' in s for s in seen),
          (status(g, m), seen[-6:]))
    check('parcels: the parcels now', any('PARCEL' in s.upper() for s in seen), seen[-6:])
    g.frames(60)
    state = None
    open_journal(g)
    if find_row(g, m):
        state = g.rd('wJournalState', 32)[m]
    check('parcels: the mission is active with its first step done', state is not None
          and state & STARTED and not state & OFFERED_F and state & 15 == 1, state)


# ---------------------------------------------------------------- the pin

def case_pin():
    g = R.setup(badges=1)
    g.frames(30)
    open_journal(g)
    lst = g.rd('wJournalList', 32)[:g.rd('wJournalCount')]
    if len(lst) < 2:
        check('pin: the test save has two missions in progress', False, lst)
        return
    second = lst[1]
    g.press('D', after=12)
    g.press('START', after=40)
    check('pin: Start pins the highlighted mission', g.rd('wJournalPinned') == second + 1, g.rd('wJournalPinned'))
    lst2 = g.rd('wJournalList', 32)[:g.rd('wJournalCount')]
    check('pin: listed first', lst2[0] == second and sorted(lst2) == sorted(lst), (lst, lst2))
    tiles = g.rd('wTilemap', 20 * 18)
    check('pin: the pin icon at the end of its title row', tiles[2 * 20 + 17] == JT_PIN
          and sum(t == JT_PIN for t in tiles) == 1, tiles[2 * 20 + 14:2 * 20 + 20])
    close_menus(g)
    open_journal(g)
    g.frames(20)
    check('pin: the journal opens on the pinned mission\'s page', g.rd('wJournalMission') == second
          and g.rd('wJournalStepCursor') == 0xFF, (g.rd('wJournalMission'), g.screen_text().split('\n')[0]))
    g.press('B', after=40)
    check('pin: B goes to the list', 'Active' in g.screen_text().split('\n')[1])
    g.press('START', after=40)
    check('pin: Start again unpins it', g.rd('wJournalPinned') == 0, g.rd('wJournalPinned'))
    g.press('B', after=40)
    check('pin: B leaves the journal', g.rd('wJournalPinned') == 0 and 'Journal' not in g.screen_text().split('\n')[0])


def wait_banner(g, frames=600):
    """Frames until the journal banner is up; returns (pin flag, wStringBuffer1 text) or None."""
    from harness import CHARS
    for _ in range(frames // 4):
        g.frames(4)
        f = g.rd('wMapNameSignFlags')
        if f & (1 << 3):  # JOURNAL_BANNER
            g.frames(30)  # the sign's text is written as its graphics load
            f = f | g.rd('wMapNameSignFlags')
            buf = g.rd('wStringBuffer1', 20)
            text = ''
            for c in buf:
                if c == 0x50:
                    break
                text += '▶' if c == 0xED else CHARS.get(c, '?')
            return bool(f & (1 << 5)), text
    return None


def wait_banner_gone(g, frames=900):
    for _ in range(frames // 4):
        g.frames(4)
        if not g.rd('wMapNameSignFlags') & (1 << 3 | 1 << 4 | 1 << 5):
            return


ROCKET_STEPS = ['EVENT_CLEARED_ROCKET_HIDEOUT', 'EVENT_STARTED_RADIO_ROCKETS', 'EVENT_RECEIVED_CARD_KEY',
                'EVENT_CLEARED_RADIO_TOWER']


def rocket_step(g):
    """Set Rocket's Signal's first open step (it's in progress in the test save)."""
    R.set_flag(g, 'EVENT_DECIDED_TO_HELP_LANCE', True)
    for f in ROCKET_STEPS:
        if not R.flag(g, f):
            R.set_flag(g, f, True)
            return f


def first_active(g):
    """A mission in progress in the test save (by opening the journal), or None."""
    open_journal(g)
    lst = g.rd('wJournalList', 32)[:g.rd('wJournalCount')]
    close_menus(g)
    return lst[0] if lst else None


def case_pin_banner_region():
    g = R.setup(badges=1)
    m = first_active(g)
    g.wr('wJournalPinned', m + 1)
    # Johto: the last region seen. A town: a wandering wild Pokemon on a route can walk
    # into the player and start a battle, which keeps the next warp from running
    R.warp(g, 'NEW_BARK_TOWN', 6, 8)
    g.frames(200)
    g.wr('wJournalLastRegion', 1)  # JOHTO_REGION + 1
    R.warp(g, 'PALLET_TOWN', 5, 6)
    b = wait_banner(g, 900)
    title = None
    check('pin banner: arriving in Kanto shows the pinned title after the sign',
          b is not None and b[0] and b[1].startswith('▶') and len(b[1]) > 3, b)
    wait_banner_gone(g)
    R.warp(g, 'VIRIDIAN_CITY', 20, 10)
    b2 = wait_banner(g, 600)
    check('pin banner: not again within the region', b2 is None, b2)


def case_pin_banner_step():
    for pinned, want_pin in ((M['ROCKETS_SIGNAL'], True), (M['HOENN_CHALLENGE'], False)):
        g = R.setup(badges=1)
        R.set_flag(g, 'EVENT_DECIDED_TO_HELP_LANCE', True)
        g.wr('wMapNameSignFlags', g.rd('wMapNameSignFlags') | 1 << 2)  # JOURNAL_CHECK_PENDING
        wait_banner(g, 300)
        wait_banner_gone(g)
        g.wr('wJournalPinned', pinned + 1)
        step = rocket_step(g)
        g.wr('wMapNameSignFlags', g.rd('wMapNameSignFlags') | 1 << 2)
        b = wait_banner(g, 600)
        if want_pin:
            check('pin banner: a step of the pinned mission shows its title', b is not None and b[0]
                  and b[1].startswith('▶Rocket') and b[1].endswith('Signal'), (step, b))
        else:
            check('pin banner: another mission\'s step: "Journal updated!"', b is not None and not b[0]
                  and 'Journal updated' in b[1], (step, b))


CASES = [case_aides, case_aides_old_save, case_togepi, case_parcels, case_pin, case_pin_banner_region,
         case_pin_banner_step]

if __name__ == '__main__':
    for c in CASES:
        if not ONLY or c.__name__ in ONLY:
            c()
    bad = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(bad)}/{len(RESULTS)} passed')
    sys.exit(1 if bad else 0)
