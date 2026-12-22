"""The intermediate challenge facilities (Challenge Halls) and the BP shop.

For the intermediate halls (Vermilion, Goldenrod, Mauville) and the hard ones
(Saffron, Route 40, Lilycove): closed until the region's previous facility is
cleared; then win the 3 double battles from the receptionist
(first clear: intermediate 3 BP, the held item, 3 Exp. Candy L, 2 Ability
Capsules, an Ability Patch; hard 5 BP, the held item, 3 Exp. Candy XL, 3
Ability Patches; the cleared flag), or lose the first. Then the BP
shops: Tier 1, an Exp. Candy L for 1 BP and "not enough BP" when short; Tier 2
(the hard halls' second clerk), an Ability Patch for 2 BP; Cosmetic (the
intermediate halls' second clerk), a Gold Leaf for 2 BP and a Mirror Scale for 1.

usage: test_facility_halls.py ROM SYM STATE
"""
import sys
import test_facility as T
import test_facility_intros as I
from harness import warp_script

ROM, SYM, STATE = sys.argv[1:4]
check = T.check

HALLS = [
    # name, map, cleared flag, held item, first-clear BP, the previous facility's flag (needed first)
    ('Kanto', 'VERMILION_CHALLENGE_HALL', 'EVENT_FACILITY_HALL_KANTO', 'WIDE_LENS', 3, 'EVENT_FACILITY_INTRO_KANTO', 'EXP_CANDY_L'),
    ('Johto', 'GOLDENROD_CHALLENGE_HALL', 'EVENT_FACILITY_HALL_JOHTO', 'BIG_ROOT', 3, 'EVENT_FACILITY_INTRO_JOHTO', 'EXP_CANDY_L'),
    ('Hoenn', 'MAUVILLE_CHALLENGE_HALL', 'EVENT_FACILITY_HALL_HOENN', 'BINDING_BAND', 3, 'EVENT_FACILITY_INTRO_HOENN', 'EXP_CANDY_L'),
    ('Kanto hard', 'SAFFRON_CHALLENGE_HALL', 'EVENT_FACILITY_HARD_KANTO', 'EXPERT_BELT', 5, 'EVENT_FACILITY_HALL_KANTO', 'EXP_CANDY_XL'),
    ('Johto hard', 'ROUTE_40_CHALLENGE_HALL', 'EVENT_FACILITY_HARD_JOHTO', 'ROCKY_HELMET', 5, 'EVENT_FACILITY_HALL_JOHTO', 'EXP_CANDY_XL'),
    ('Hoenn hard', 'LILYCOVE_CHALLENGE_HALL', 'EVENT_FACILITY_HARD_HOENN', 'SHELL_BELL', 5, 'EVENT_FACILITY_HALL_HOENN', 'EXP_CANDY_XL'),
]


def bp(g):
    return g.rd16('wBattlePoints')


def shop(g):
    """Buy an Exp. Candy L (1 BP) at the clerk with 1 BP, then try an Ability Capsule (1 BP) with 0."""
    g.run_script(warp_script('VERMILION_CHALLENGE_HALL', 9, 12))
    g.frames(200)
    g.script('\ttakeitem EXP_CANDY_L, 99', 20)
    g.wr('wBattlePoints', [0, 1])
    g.press('U', hold=10, after=40)
    for _ in range(12):  # the clerk's lines, until the shop list shows
        if 'Owned' in g.screen_text():  # the shop's left panel
            break
        g.press('A', after=40)
    g.frames(30)
    g.frames(60)
    g.press('A', after=150)  # Exp. Candy L: costs 1 BP. OK?
    g.press('A', after=150)  # Yes
    g.press('A', after=150)  # Here you go!
    for _ in range(10):  # until the list is back (the text can still be printing)
        if 'Here you go' not in g.screen_text():
            break
        g.press('A', after=60)
    after_candy = bp(g)
    for _ in range(2):  # PP Up
        g.press('D', hold=8, after=40)
    g.press('A', after=150)  # Ability Capsule
    g.press('A', after=150)  # Yes: not enough
    text = ' '.join(g.screen_text().split('\n')[13:17])
    g.press('A', after=60)
    for _ in range(6):
        g.press('B', after=40)
    g.frames(60)
    bought = after_candy == 0 and I.item_count(g, 'EXP_CANDY_L')
    return bought, 'enough BP' in text and bp(g) == 0 and not I.item_count(g, 'ABILITY_CAPSULE')


def shop2(g):
    """Buy an Ability Patch (2 BP, the last Tier 2 item) at Saffron's second clerk with 3 BP."""
    g.run_script(warp_script('SAFFRON_CHALLENGE_HALL', 9, 9))
    g.frames(200)
    g.script('\ttakeitem ABILITY_PATCH, 99', 20)
    g.wr('wBattlePoints', [0, 3])
    g.press('U', hold=4, after=40)
    for _ in range(12):
        if 'Owned' in g.screen_text():  # the shop's left panel
            break
        g.press('A', after=40)
    g.frames(30)
    for _ in range(13):  # Ability Patch, the last Tier 2 item (slow presses: none lost on a scroll)
        g.press('D', hold=8, after=40)
    g.press('A', after=150)
    g.press('A', after=150)
    g.press('A', after=60)
    for _ in range(6):
        g.press('B', after=40)
    return bp(g) == 1 and I.item_count(g, 'ABILITY_PATCH')


def shop_cosmetic(g, mapc):
    """With 3 BP at an intermediate hall's second clerk: a Gold Leaf (2 BP), then a Mirror Scale (1 BP)."""
    g.run_script(warp_script(mapc, 9, 9))
    g.frames(200)
    leaves = [I.item_count(g, 'GOLD_LEAF'), I.item_count(g, 'MIRROR_SCALE')]
    g.wr('wBattlePoints', [0, 3])
    g.press('U', hold=4, after=40)
    for _ in range(12):
        if 'Owned' in g.screen_text():  # the shop's left panel
            break
        g.press('A', after=40)
    g.frames(30)
    for down in (0, 2):  # Gold Leaf, then Mirror Scale (past the Marvel Scale)
        for _ in range(down):
            g.press('D', hold=8, after=40)
        g.press('A', after=150)  # costs N BP. OK?
        g.press('A', after=150)  # Yes
        g.press('A', after=150)  # Here you go!
        for _ in range(10):
            if 'Here you go' not in g.screen_text():
                break
            g.press('A', after=60)
    for _ in range(6):
        g.press('B', after=40)
    return bp(g) == 0 and [I.item_count(g, 'GOLD_LEAF'), I.item_count(g, 'MIRROR_SCALE')] == [leaves[0] + 1, leaves[1] + 1]


def main():
    for name, mapc, fl, item, gain, need, candy in HALLS:
        g, before, battles, results = I.play(mapc, 2, 12, 'UA', (2, 12), win=True, locked=True)
        check(f'{name}: closed until the previous facility is cleared', battles == 0 and not I.flag(g, fl))
        g, before, battles, results = I.play(mapc, 2, 12, 'UA', (2, 12), win=True, flags=[need])
        check(f'{name}: 3 double battles, all won', battles == 3 and results == [0, 0, 0], str(results))
        caps, patches = (2, 1) if gain == 3 else (0, 3)
        check(f'{name}: the cleared flag, {gain} BP, {item}, 3 {candy}, {caps} Capsules, {patches} Patches',
              I.flag(g, fl) and bp(g) >= gain and I.item_count(g, item) and I.exactly(g, candy, 3) and
              I.item_count(g, 'ABILITY_CAPSULE') == caps and I.exactly(g, 'ABILITY_PATCH', patches), f'BP {bp(g)}')
        check(f'{name}: the party is back as it was, no prize money',
              T.party_block(g) == before and g.rd('wMoney', 3) == g.money)
        g, before, battles, results = I.play(mapc, 2, 12, 'UA', (2, 12), win=False, flags=[need])
        check(f'{name}: a loss ends the run, no flag', battles == 1 and results == [1] and not I.flag(g, fl))
    g = T.G(ROM, None, SYM)
    g.load(STATE)
    bought, refused = shop(g)
    check('BP shop: an Exp. Candy L for 1 BP', bought, f'BP {bp(g)}')
    check('BP shop: not enough BP (0) for an Ability Capsule', refused)
    g = T.G(ROM, None, SYM)
    g.load(STATE)
    check('Tier 2 BP shop: an Ability Patch for 2 BP', shop2(g), f'BP {bp(g)}')
    for name, mapc in (('Kanto', 'VERMILION_CHALLENGE_HALL'), ('Johto', 'GOLDENROD_CHALLENGE_HALL'),
                       ('Hoenn', 'MAUVILLE_CHALLENGE_HALL')):
        g = T.G(ROM, None, SYM)
        g.load(STATE)
        check(f'{name} cosmetic BP shop: a Gold Leaf for 2 BP, a Mirror Scale for 1', shop_cosmetic(g, mapc),
              f'BP {bp(g)}')
    bad = [n for n, ok in T.RESULTS if not ok]
    print(f'{len(T.RESULTS) - len(bad)}/{len(T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
