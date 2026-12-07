"""The journal's rewards and counters (claude/journal-extensions.md, parts 2 and 3).

Rewards: the battle halls' 5 BP, paid by themselves with the banner (also on an old save
where the halls were cleared before rewards existed); A Togepi Egg's 3 Rare Candies from
Elm's aide, and from Oak's aide (who comes back to the Pewter Pokémon Center for it, waits
while the Pack is full, then leaves); the Parcels' Ability Patch from the home professor
once both parcels are delivered. A reward waiting keeps the mission on the Active tab with
every square filled and "Reward:" in its preview.

Counters (the debug ROM's test mission, started by counter 7): wild knockouts, catches of a
species and of a type, trainer wins in a map group and a script counter (journalcount);
nothing counts before the mission starts or once its steps are done; the page shows "n/X";
the mission's script reward runs from JournalRewardScript, and a money reward (the table
patched) pays.

usage: test_journal_rewards.py ROM SYM STATE [DEBUG_ROM DEBUG_SYM DEBUG_STATE] [case ...]
"""
import sys

import battle_test as bt
from battle_test import Game, Battle, SCENE_OFF
from harness import warp_script
import test_region_travel as R
import test_journal_offers as O

ROM, SYM, STATE = sys.argv[1:4]
rest = sys.argv[4:]
if len(rest) >= 3 and rest[0].endswith('.gbc'):
    DROM, DSYM, DSTATE = rest[:3]
    rest = rest[3:]
else:
    DROM = DSYM = DSTATE = None
ONLY = rest
RESULTS = O.RESULTS


def check(name, ok, info=''):
    O.check(name, bool(ok), info)


M = O.M
NONE, OFFERED, TAKEN, COLLECTED = 0, 1, 2, 3
STARTED, DONE, OFFERED_F, REWARD_F = 0x80, 0x40, 0x20, 0x10
OPTS = 0x01 | SCENE_OFF


def status(g, m):
    return O.status(g, m)


def set_status(g, m, v):
    a = f'wJournalStatus+{m // 4}'
    sh = 2 * (m % 4)
    g.wr(a, g.rd(a) & ~(3 << sh) | v << sh)


def pending(g):
    g.wr('wMapNameSignFlags', g.rd('wMapNameSignFlags') | 1 << 2)  # JOURNAL_CHECK_PENDING


def bp(g):
    hi, lo = g.rd('wBattlePoints', 2)
    return hi << 8 | lo


def mission_state(g, m):
    """wJournalState[m] as the journal fills it (open the journal, read, close)."""
    O.open_journal(g)
    st = g.rd('wJournalState', 32)[m]
    O.close_menus(g)
    return st


def item_count(g, item):
    return bt.item_count(g, item)


def fill_pocket_of(g, item):
    """Fill item's pocket with stacks of 99 of it: no room for more."""
    p, lo = bt.item_pocket(g, item)
    num, lst = bt.POCKET_LISTS[p]
    cap = g.const({0: 'MAX_ITEMS', 1: 'MAX_MEDICINE', 2: 'MAX_BALLS', 3: 'MAX_BERRIES', 4: 'MAX_HELD',
                   5: 'MAX_TRAINING', 8: 'MAX_TREASURES'}[p])
    g.wr(num, cap)
    g.wr(lst, [lo, 99] * cap + [0xff])


def empty_pocket_of(g, item):
    p, lo = bt.item_pocket(g, item)
    num, lst = bt.POCKET_LISTS[p]
    g.wr(num, 0)
    g.wr(lst, 0xff)


# ---------------------------------------------------------------- the halls' BP

HALLS = {'JOHTO': ['EVENT_FACILITY_INTRO_JOHTO', 'EVENT_FACILITY_HALL_JOHTO', 'EVENT_FACILITY_HARD_JOHTO'],
         'KANTO': ['EVENT_FACILITY_INTRO_KANTO', 'EVENT_FACILITY_HALL_KANTO', 'EVENT_FACILITY_HARD_KANTO']}


def case_halls():
    g = R.setup(badges=1)
    g.frames(60)
    O.wait_banner(g, 200)
    O.wait_banner_gone(g)
    m = M['JOHTO_HALLS']
    for f in HALLS['JOHTO'] + HALLS['KANTO']:
        R.set_flag(g, f, False)
    set_status(g, m, NONE)
    b0 = bp(g)
    for f in HALLS['JOHTO'][:2]:
        R.set_flag(g, f)
    pending(g)
    O.wait_banner(g, 300)
    O.wait_banner_gone(g)
    check('halls: two of three halls: no BP yet', bp(g) == b0 and status(g, m) == NONE, (b0, bp(g)))
    R.set_flag(g, HALLS['JOHTO'][2])
    pending(g)
    b = O.wait_banner(g, 600)
    check('halls: the last hall: 5 BP, paid by itself, with the banner',
          bp(g) == b0 + 5 and status(g, m) == COLLECTED and b is not None and 'Journal updated' in b[1], (b0, bp(g), b))
    O.wait_banner_gone(g)
    pending(g)
    g.frames(200)
    check('halls: paid once', bp(g) == b0 + 5, bp(g))
    st = mission_state(g, m)
    check('halls: the mission is done once paid', st & DONE and not st & REWARD_F, hex(st))
    check('halls: Kanto\'s not cleared: not paid', status(g, M['KANTO_HALLS']) == NONE)


def case_halls_old_save():
    """Halls cleared before rewards existed: the progress is announced already, the BP still
    come (with the banner) the next time the player is free."""
    g = R.setup(badges=1)
    m = M['JOHTO_HALLS']
    for f in HALLS['JOHTO']:
        R.set_flag(g, f)
    set_status(g, m, COLLECTED)
    pending(g)
    O.wait_banner(g, 300)
    O.wait_banner_gone(g)
    set_status(g, m, NONE)  # the old save: no reward collected
    b0 = bp(g)
    pending(g)
    b = O.wait_banner(g, 600)
    check('halls (old save): paid without new progress, with the banner',
          bp(g) == b0 + 5 and status(g, m) == COLLECTED and b is not None, (b0, bp(g), b))


# ---------------------------------------------------------------- A Togepi Egg

def togepi_ready(g, aide_flag):
    R.set_flag(g, aide_flag)
    R.set_flag(g, 'EVENT_TOGEPI_HATCHED')
    set_status(g, M['TOGEPI_EGG'], TAKEN)


def case_togepi_elm():
    g = R.setup(badges=1)
    m = M['TOGEPI_EGG']
    R.set_flag(g, 'EVENT_GOT_TOGEPI_EGG_FROM_ELMS_AIDE')
    R.set_flag(g, 'EVENT_TOGEPI_HATCHED', False)
    set_status(g, m, TAKEN)
    st = mission_state(g, m)
    check('togepi: not hatched: in progress, no reward yet', st & STARTED and not st & (DONE | REWARD_F), hex(st))
    R.set_flag(g, 'EVENT_TOGEPI_HATCHED')
    st = mission_state(g, m)
    check('togepi: hatched: the reward waits (not done)', st & REWARD_F and not st & DONE, hex(st))
    # the preview, on the Active tab
    O.open_journal(g)
    found = O.find_row(g, m)
    t = g.screen_text()
    check('togepi: listed on Active, "Reward:" with the reward and who to see',
          found and 'Reward:' in t and '3 Rare Candies' in t and 'See the aide.' in t, t.split('\n')[12:17])
    O.close_menus(g)
    empty_pocket_of(g, 'RARE_CANDY')
    R.set_flag(g, 'EVENT_ELMS_AIDE_IN_LAB', False)
    R.warp(g, 'ELMS_LAB', 2, 10, 'U')
    seen = O.converse(g, [])
    check('togepi: Elm\'s aide hands over 3 Rare Candies', item_count(g, 'RARE_CANDY') == 3 and
          status(g, m) == COLLECTED, (item_count(g, 'RARE_CANDY'), status(g, m), seen[-6:]))
    check('togepi: the aide thanks the player first', any('help' in s for s in seen), seen[-8:])
    g.frames(30)
    seen = O.converse(g, [])
    check('togepi: talking again: the usual line, no more candies', item_count(g, 'RARE_CANDY') == 3, seen[-4:])
    st = mission_state(g, m)
    check('togepi: collected: done', st & DONE and not st & REWARD_F, hex(st))


def togepi_aide_case(tag, start, badges, got, hidden, pc):
    """Oak's or Birch's aide: comes back to the Pokémon Center once the Egg hatched, waits
    while the Pack is full, pays when there's room, then leaves for good."""
    g = R.setup(badges=0, start=start)
    m = M['TOGEPI_EGG']
    g.wr('wBadges', badges)
    R.set_flag(g, got)
    set_status(g, m, TAKEN)
    R.warp(g, pc, 4, 4, 'U')
    check(f'{tag}: not hatched: the aide is gone', R.flag(g, hidden) == 1)
    R.set_flag(g, 'EVENT_TOGEPI_HATCHED')
    R.warp(g, pc, 4, 4, 'U')
    check(f'{tag}: hatched: the aide is back', R.flag(g, hidden) == 0)
    fill_pocket_of(g, 'RARE_CANDY')
    n0 = item_count(g, 'RARE_CANDY')
    seen = O.converse(g, [])
    check(f'{tag}: the Pack full: no candies, the reward still waits, the aide stays',
          item_count(g, 'RARE_CANDY') == n0 and status(g, m) == TAKEN and R.flag(g, hidden) == 0,
          (status(g, m), seen[-4:]))
    empty_pocket_of(g, 'RARE_CANDY')
    g.frames(30)
    seen = O.converse(g, [])
    R.idle(g)
    check(f'{tag}: room: 3 Rare Candies, collected, then the aide leaves',
          item_count(g, 'RARE_CANDY') == 3 and status(g, m) == COLLECTED and R.flag(g, hidden) == 1,
          (item_count(g, 'RARE_CANDY'), status(g, m), seen[-6:]))
    R.warp(g, pc, 4, 4, 'U')
    check(f'{tag}: collected: the aide stays gone', R.flag(g, hidden) == 1)


def case_togepi_pewter():
    togepi_aide_case('pewter', 'KANTO', [0, 1, 0], 'EVENT_GOT_TOGEPI_EGG_FROM_OAKS_AIDE',
                     'EVENT_OAKS_AIDE_IN_PEWTER_POKECENTER', 'PEWTER_POKECENTER_1F')


def case_togepi_rustboro():
    togepi_aide_case('rustboro', 'HOENN', [0, 0, 1], 'EVENT_GOT_TOGEPI_EGG_FROM_BIRCHS_AIDE',
                     'EVENT_BIRCHS_AIDE_IN_RUSTBORO_POKECENTER', 'RUSTBORO_POKECENTER')


# ---------------------------------------------------------------- Parcels

def parcels_case(tag, start, lab, pos, delivered):
    """The home professor gives the Ability Patch once both other parcels are delivered."""
    g = R.setup(badges=4, start=start)
    if start:
        R.set_flag(g, 'EVENT_START_JOHTO', False)
    m = M['PARCELS']
    for f in ('EVENT_TRAVEL_PROF_CALLED', 'EVENT_GOT_TRAVEL_PARCELS', delivered[0]):
        R.set_flag(g, f)
    R.set_flag(g, delivered[1], False)
    set_status(g, m, TAKEN)
    empty_pocket_of(g, 'ABILITY_PATCH')
    R.warp(g, lab, *pos, 'U')
    O.converse(g, [])
    check(f'parcels ({tag}): one delivered: no reward yet', item_count(g, 'ABILITY_PATCH') == 0 and
          status(g, m) == TAKEN)
    R.set_flag(g, delivered[1])
    st = mission_state(g, m)
    check(f'parcels ({tag}): both delivered: the reward waits', st & REWARD_F and not st & DONE, hex(st))
    R.warp(g, lab, *pos, 'U')
    seen = O.converse(g, [])
    check(f'parcels ({tag}): the home professor gives an Ability Patch',
          item_count(g, 'ABILITY_PATCH') == 1 and status(g, m) == COLLECTED, seen[-6:])
    O.converse(g, [])
    check(f'parcels ({tag}): only once', item_count(g, 'ABILITY_PATCH') == 1)
    st = mission_state(g, m)
    check(f'parcels ({tag}): done', st & DONE, hex(st))


def case_parcels():
    parcels_case('Elm', None, 'ELMS_LAB', (5, 3), ('EVENT_DELIVERED_OAK_PARCEL', 'EVENT_DELIVERED_BIRCH_PARCEL'))


def case_parcels_oak():
    parcels_case('Oak', 'KANTO', 'OAKS_LAB', (4, 3), ('EVENT_DELIVERED_ELM_PARCEL', 'EVENT_DELIVERED_BIRCH_PARCEL'))


def case_parcels_birch():
    parcels_case('Birch', 'HOENN', 'BIRCHS_LAB', (5, 3), ('EVENT_DELIVERED_ELM_PARCEL', 'EVENT_DELIVERED_OAK_PARCEL'))


# ---------------------------------------------------------------- counters (debug ROM)

def counters(g):
    return list(g.rd('wJournalCounters', 8))


def set_counter(g, i, v):
    a = f'wJournalCounters+{i}'
    g.wr(a, v)


def wild_ko(g, species='PIDGEY'):
    g.start_wild(species, 2, OPTS)
    Battle(g, [('move', 0)] * 4).run()
    g.frames(60)


def catch(g, species):
    bt.fill_pocket(g, 'MASTER_BALL', 1)
    g.start_wild(species, 2, OPTS)
    Battle(g, [('item', 'MASTER_BALL', None)]).run()
    g.frames(60)


def trainer_win(g):
    g.set_trainer('YOUNGSTER', 'TEST', [(3, 'RATTATA', None, ['TACKLE'])])
    g.start_battle('YOUNGSTER', OPTS)
    Battle(g, [('move', 0)] * 4).run()
    g.frames(60)


def free(g, frames=200):
    """Let the overworld check run (and any banner pass)."""
    pending(g)
    for _ in range(frames // 20):
        g.frames(20)
        g.press('B', hold=2, after=4)


def script_count(g, n=1):
    for _ in range(n):
        bk, ad = g.sym['JournalCount']  # journalcount 4 (the special's number isn't known here)
        g.run_script(f'TestScript:\n\tsetval 4\n\tdb callasm_command\n\tdb ${bk:02x}\n\tdw ${ad:04x}\n\tend\n')
        g.frames(30)


def case_counters():
    if not DROM:
        print('SKIP counters: no debug ROM given')
        return
    g = Game(DROM, DSYM, DSTATE)
    g.seed()
    bt.LIB.GB_set_rendering_disabled(g.gb, False)
    g.clear_bag()
    g.set_party([('SNORLAX', 50, None, ['TACKLE'])])
    m = g.const('NUM_MISSIONS')  # the debug ROM's MISSION_DEBUG_COUNTERS (the assembler here has no _DEBUG)
    g.run_script(warp_script('ROUTE_29', 50, 8))
    g.frames(200)
    g.wr('wJournalCounters', [0] * 8)
    free(g)
    wild_ko(g)
    script_count(g)
    check('counters: before the mission starts nothing counts', counters(g)[:5] == [0] * 5, counters(g))
    set_counter(g, 7, 1)
    free(g)
    st = mission_state(g, m)
    check('counters: counter 7 starts the test mission', st & STARTED and not st & DONE, hex(st))
    wild_ko(g)
    check('counters: a wild knockout counts', counters(g)[0] == 1, counters(g))
    trainer_win(g)
    c = counters(g)
    check('counters: a trainer win on Route 29 counts; its knockout is not a wild one', c[3] == 1 and c[0] == 1, c)
    catch(g, 'RATTATA')
    c = counters(g)
    check('counters: catching a Rattata: the species and the Normal type count', c[1] == 1 and c[2] == 1, c)
    script_count(g, 2)
    check('counters: journalcount 4 twice', counters(g)[4] == 2, counters(g))
    # the mission page: "n/X"
    free(g)
    O.open_journal(g)
    O.find_row(g, m)
    pv = g.screen_text()
    g.press('A', after=60)
    page = g.screen_text().split('\n')
    O.close_menus(g)
    check('counters: the page shows each count against its goal',
          page[3].rstrip().endswith('1/2') and page[4].rstrip().endswith('1/1') and page[5].rstrip().endswith('1/2')
          and page[6].rstrip().endswith('1/2') and page[7].rstrip().endswith('2/3'), page[2:9])
    check('counters: the preview shows the next step\'s count', 'Next: 1/2' in pv, pv.split('\n')[12:16])
    # finish every step
    wild_ko(g)
    catch(g, 'PIDGEY')
    trainer_win(g)
    script_count(g)
    c = counters(g)
    check('counters: every goal reached', c[0] >= 2 and c[1] >= 1 and c[2] >= 2 and c[3] >= 2 and c[4] >= 3, c)
    free(g)
    st = mission_state(g, m)
    check('counters: all steps: the reward waits', st & REWARD_F and not st & DONE, hex(st))
    before = counters(g)
    wild_ko(g)
    script_count(g)
    check('counters: steps done: nothing counts any more', counters(g) == before, (before, counters(g)))
    # the script reward
    bk, ad = g.sym['JournalRewardScript']
    g.run_script(f'TestScript:\n\topentext\n\tsetval {m}\n\tdb farscall_command\n\tdb ${bk:02x}\n\tdw ${ad:04x}'
                 '\n\tclosetext\n\tend\n')
    seen = []
    for _ in range(20):
        g.frames(20)
        seen.append(' '.join(g.screen_text().split()))
        g.press('A', after=20)
    check('counters: the script reward ran from JournalRewardScript', any('reward script ran' in s for s in seen),
          seen[:8])
    check('counters: collected', O.status(g, m) == COLLECTED)
    # a money reward: patch the table's kind
    e = g.rom_addr('JournalRewards')
    rom = g.rom()
    while rom[e] != m:
        e += 9  # JOURNAL_REWARD_LENGTH
    g.poke_rom(e + 1, [g.const('JREWARD_MONEY')])
    g.poke_rom(e + 2, [0x34, 0x12])  # 0x1234 = 4660
    set_status(g, m, NONE)
    money0 = int.from_bytes(bytes(g.rd('wMoney', 3)), 'big')
    g.run_script(f'TestScript:\n\topentext\n\tsetval {m}\n\tdb farscall_command\n\tdb ${bk:02x}\n\tdw ${ad:04x}'
                 '\n\tclosetext\n\tend\n')
    seen = []
    for _ in range(20):
        g.frames(20)
        seen.append(' '.join(g.screen_text().split()))
        g.press('A', after=20)
    money = int.from_bytes(bytes(g.rd('wMoney', 3)), 'big')
    check('counters: a money reward pays its amount, with its name', money == min(money0 + 4660, 999999) and
          any('received' in s for s in seen), (money0, money, seen[:6]))


CASES = [case_halls, case_halls_old_save, case_togepi_elm, case_togepi_pewter, case_togepi_rustboro, case_parcels,
         case_parcels_oak, case_parcels_birch, case_counters]

if __name__ == '__main__':
    for c in CASES:
        if not ONLY or c.__name__ in ONLY:
            try:
                c()
            except Exception as ex:  # noqa
                import traceback
                traceback.print_exc()
                check(c.__name__ + ': ran', False, repr(ex))
    n = sum(ok for _, ok in RESULTS)
    print(f'{n}/{len(RESULTS)} passed')
