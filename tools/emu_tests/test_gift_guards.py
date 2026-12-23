"""Held-item gifts with a full Held pocket (it has fewer slots than there are held items):
the gift waits, and nothing is marked as given.
The Mt. Moon Feebas and the Safari Zone Mew with a full party and a storage that refuses:
not given, not paid for, not marked; with room they go to the box.

usage: test_gift_guards.py ROM SYM STATE
"""
import sys
import test_region_travel as R
from battle_test import POCKET_LISTS, item_pocket

check = R.check
NPCS = [('Route103NerdScript', 'SHARP_BEAK', 'EVENT_GOT_HOENN_SHARP_BEAK'),
        ('Route123TeacherScript', 'MIRACLE_SEED', 'EVENT_GOT_HOENN_MIRACLE_SEED'),
        ('Route115ShadesScript', 'BLACKGLASSES', 'EVENT_GOT_HOENN_BLACKGLASSES'),
        ('RustboroTwinScript', 'POLKADOT_BOW', 'EVENT_GOT_HOENN_POLKADOT_BOW')]


def fill_held(g, keep=()):
    """Every Held slot taken by one of some other item (none of `keep`)."""
    p, _ = item_pocket(g, 'LEFTOVERS')
    num, lst = POCKET_LISTS[p]
    skip = {item_pocket(g, k)[1] for k in keep}
    n = g.const('MAX_HELD')
    others = [x for x in range(1, g.const('NUM_HELD_POCKET') + 1) if x not in skip][:n]
    assert len(others) == n
    g.wr(num, n)
    g.wr(lst, sum(([x, 1] for x in others), []) + [0xff])


def empty_held(g):
    p, _ = item_pocket(g, 'LEFTOVERS')
    num, lst = POCKET_LISTS[p]
    g.wr(num, 0)
    g.wr(lst, 0xff)


def run_label(g, label, presses=14):
    b, a = g.sym[label]
    g.run_script(f'\tdb farsjump_command\n\tdb {b}\n\tdw {a}')
    texts = []
    for _ in range(presses):
        g.frames(40)
        texts.append(' '.join(g.screen_text().split()))
        if not g.rd('wScriptRunning'):
            break
        g.press('A', after=10)
    R.idle(g)
    return ' | '.join(texts)


def money(g):
    b = g.rd('wMoney', 3)
    return b[0] << 16 | b[1] << 8 | b[2]


def full_party(g):
    while g.rd('wPartyCount') < 6:
        g.script('\tgivepoke RATTATA, 5', 40)


def refuse_storage(g):
    """NewStorageBoxPointer returns carry at once: scf / ret."""
    bank, addr = g.sym['NewStorageBoxPointer']
    g.poke_rom(bank * 0x4000 + (addr - 0x4000), [0x37, 0xc9])


def mon_gifts():
    for refuse in (True, False):
        how = 'no room anywhere' if refuse else 'a full party, room in the box'
        g = R.setup(badges=8)
        full_party(g)
        if refuse:
            refuse_storage(g)
        R.set_flag(g, 'EVENT_BOUGHT_MT_MOON_FEEBAS', False)
        g.wr('wMoney', [0x00, 0x27, 0x10])  # 10000
        t = run_label(g, 'MtMoonFisherScript')
        bought = R.flag(g, 'EVENT_BOUGHT_MT_MOON_FEEBAS')
        check(f'Feebas, {how}: ' + ('not sold, no money taken' if refuse else 'sold for 1000'),
              (bought, money(g)) == ((False, 10000) if refuse else (True, 9000)),
              f'bought {bought}, money {money(g)}: {t[-160:]}')

        g = R.setup(badges=8)
        full_party(g)
        if refuse:
            refuse_storage(g)
        R.set_flag(g, 'EVENT_GOT_MEW', False)
        R.warp(g, 'SAFARI_ZONE_NORTH', 10, 10)
        t = run_label(g, 'SafariZoneNorthMew')
        check(f'Mew, {how}: ' + ('stays, not marked as given' if refuse else 'given and marked'),
              R.flag(g, 'EVENT_GOT_MEW') == (not refuse), t[-160:])


def main():
    mon_gifts()
    for label, item, flag in NPCS:
        g = R.setup(badges=8)
        R.set_flag(g, flag, False)
        fill_held(g, keep=[item])
        t = run_label(g, label)
        check(f'{item}: Held pocket full: not given, not marked as given',
              not R.flag(g, flag) and not R.has(g, item), t[-120:])
        empty_held(g)
        t = run_label(g, label)
        check(f'{item}: with room: given and marked', R.flag(g, flag) and R.has(g, item), t[-120:])

    # Birch's delivery (a Johto start): the parcel stays until the Shell Bell fits
    g = R.setup(badges=8, start='JOHTO')
    g.script('\tgiveitem BIRCH_PARCEL', 20)
    g.script('\tgiveitem FIELD_GUIDE', 20)  # (without one, the professor hands it over first)
    R.set_flag(g, 'EVENT_DELIVERED_BIRCH_PARCEL', False)
    fill_held(g, keep=['SHELL_BELL'])
    R.warp(g, 'BIRCHS_LAB', 5, 3, 'U')
    texts = R.talk(g, lambda g: g.rd('wScriptRunning') == 0, limit=12)
    check('Birch, Held pocket full: asks to make room, keeps the parcel waiting',
          R.said(texts, 'Make some room') and R.has(g, 'BIRCH_PARCEL') and
          not R.flag(g, 'EVENT_DELIVERED_BIRCH_PARCEL') and not R.has(g, 'SHELL_BELL'), str(texts[-3:]))
    empty_held(g)
    texts = R.talk(g, lambda g: R.flag(g, 'EVENT_DELIVERED_BIRCH_PARCEL') and 'this region' in g.screen_text(), limit=30)
    g.press('A', after=60)
    check('Birch, with room: takes the parcel and gives the Shell Bell',
          not R.has(g, 'BIRCH_PARCEL') and R.has(g, 'SHELL_BELL') and R.flag(g, 'EVENT_DELIVERED_BIRCH_PARCEL'),
          str(texts[-3:]))

    # The Battle Tower's 7-win pick: the lobby only checks that Leftovers fits, so a
    # pick that doesn't fit goes back to the menu
    g = R.setup(badges=8)
    fill_held(g, keep=['LIFE_ORB', 'EVIOLITE'])  # Leftovers is among them: it stacks
    had = R.count(g, 'LEFTOVERS')
    b, a = g.sym['BattleResortTowerRoomScript.ChoosePrize'] if 'BattleResortTowerRoomScript.ChoosePrize' in g.sym.d \
        else g.sym[[k for k in g.sym.d if k.endswith('.ChoosePrize')][0]]
    g.run_script(f'\topentext\n\tdb farsjump_command\n\tdb {b}\n\tdw {a}')
    g.frames(90)
    g.press('A', after=60)  # Life Orb: no room
    seen = []
    for _ in range(6):
        seen.append(' '.join(g.screen_text().split()))
        if 'Which item' in seen[-1] and len(seen) > 1:
            break
        g.press('A', after=50)
    check('Tower pick that does not fit: back to the menu, nothing given',
          not R.has(g, 'LIFE_ORB') and 'Which item' in ' '.join(seen), str(seen[-3:]))
    bad = [n for n, ok in R.T.RESULTS if not ok]
    print(f'{len(R.T.RESULTS) - len(bad)}/{len(R.T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
