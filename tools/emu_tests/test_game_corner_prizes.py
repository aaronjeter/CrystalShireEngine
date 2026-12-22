"""The Game Corner prize counters (Goldenrod, Celadon, Mauville): item and Pokemon
shops paid in coins (itemshop, monshop; engine/events/mon_shop.asm). The player talks
to each clerk over the counter. Then the Department Stores' drink machines, the same
shop paid in money (VendingMachineScript).

usage: test_game_corner_prizes.py ROM SYM STATE [--shots DIR]
"""
import os
import sys
import test_mon_shop as S
from gb import LIB
from test_facility import check, RESULTS

SHOTS = sys.argv[sys.argv.index('--shots') + 1] if '--shots' in sys.argv else None
text, coins, party, wait = S.text, S.coins, S.party, S.wait

GOLDENROD, CELADON, MAUVILLE = 'GOLDENROD_GAME_CORNER', 'CELADON_GAME_CORNER_PRIZE_ROOM', 'MAUVILLE_GAME_CORNER'
# map, where the player stands (facing up), the stock: (item or species, price); every Pokemon's
# level is scaled (MONSHOP_CAP_GAP, 3, under the level cap)
ITEMS = [
    (GOLDENROD, 16, 4, [('RARE_CANDY', 500), ('PP_UP', 500), ('TM_THIEF', 500),
                         ('TM_THUNDER', 2000), ('TM_BLIZZARD', 2000), ('TM_FIRE_BLAST', 2000)]),
    (CELADON, 2, 2, [('RARE_CANDY', 500), ('PP_UP', 500), ('TM_THIEF', 500),
                      ('TM_SUBSTITUTE', 500), ('TM_GIGA_DRAIN', 1500), ('TM_HYPER_BEAM', 1500)]),
    (MAUVILLE, 13, 20, [('RARE_CANDY', 500), ('FOCUS_BAND', 1000), ('TM_THIEF', 500),
                         ('TM_FIRE_FANG', 500), ('TM_ICE_FANG', 500), ('TM_THUNDER_FANG', 500)]),
]
MONS = [
    (GOLDENROD, 18, 4, [('SHROOMISH', 500), ('TRAPINCH', 500), ('SWABLU', 500),
                         ('RALTS', 1000), ('FEEBAS', 1000), ('PORYGON', 1000)]),
    (GOLDENROD, 19, 4, [('TROPIUS', 1500), ('CHIMECHO', 1500), ('ABSOL', 1500),
                         ('MAWILE', 1500), ('KANGASKHAN', 2000), ('LARVITAR', 3000)]),
    (CELADON, 4, 2, [('MAREEP', 500), ('PHANPY', 500), ('ARON', 500),
                      ('TYROGUE', 500), ('EEVEE', 1000), ('PORYGON', 1000)]),
    (CELADON, 0, 2, [('GLIGAR', 1500), ('SKARMORY', 1500), ('AIPOM', 1500),
                      ('SCYTHER', 2000), ('HERACROSS', 2000), ('DRATINI', 3000)]),
    (MAUVILLE, 18, 20, [('TEDDIURSA', 500), ('SNEASEL', 500), ('HOUNDOUR', 500),
                         ('ELEKID', 1000), ('MAGBY', 1000), ('PORYGON', 1000)]),
    (MAUVILLE, 19, 20, [('MUNCHLAX', 1500), ('MILTANK', 2000), ('PINSIR', 2000),
                         ('LAPRAS', 3000), ('BAGON', 3000), ('BELDUM', 3000)]),
]


def shot(g, name):
    if SHOTS:
        LIB.GB_set_rendering_disabled(g.gb, False)
        g.frames(4)
        g.shot(os.path.join(SHOTS, name + '.png'), 2)


def has(g, item):
    g.run_script(f'\tcheckitem {item}\n\tend')
    g.frames(20)
    return g.rd('wScriptVar') != 0


def empty(g, items):
    for item in items:
        for _ in range(100):
            if not has(g, item):
                break
            g.run_script(f'\ttakeitem {item}\n\tend')
            g.frames(10)


def visit(place, x, y, n, mons=1, case=True, setup=None, cap=30):
    """Stand at the counter with n coins and talk: the shop, or the clerk's refusal."""
    g = S.Game(S.ROM, S.SYM, S.STATE)
    g.seed()
    g.set_party([('MEW', 30, None, ['TACKLE'])] * mons, ())
    if case and not has(g, 'COIN_CASE'):
        g.run_script('\tgiveitem COIN_CASE\n\tend')
        g.frames(20)
    if not case:
        empty(g, ['COIN_CASE'])
    if setup:
        setup(g)
    g.wr('wCoins', [n >> 8, n & 0xff])
    g.run_script(f'\twarp {place}, {x}, {y}\n\tend')
    g.frames(240)
    S.set_event(g, 'EVENT_LEVELCAPS_ENABLED', True)
    g.wr('wLevelCap', [cap])
    g.press('U', hold=2, after=20)
    for _ in range(20):
        g.press('A', hold=2, after=30)
        if 'A: Buy' in text(g) or 'Owned' in text(g) or g.rd('wPickFlags') == 4 and 'Coins: ' in text(g):
            break
        if 'a Coin Case' in text(g):
            break
    g.frames(60)
    return g


def leave(g):
    """B, then through the clerk's goodbye: True once the player is back on the map."""
    g.press('B', hold=2, after=60)
    bye = wait(g, 'coins')
    for _ in range(12):
        if not g.rd('wScriptRunning'):
            break
        g.press('B', hold=2, after=20)
    return bye and not g.rd('wScriptRunning')


def prices(g):
    b = g.rd('wPickPrices', 18)
    return [b[3 * i] << 16 | b[3 * i + 1] << 8 | b[3 * i + 2] for i in range(g.rd('wPickCount'))]


def item_index(g, i):
    b = g.rd(f'wItemIndexTableEntries+{(i - 1) * 2}', 2)
    return b[0] | b[1] << 8


def press_item(g, k):
    """A on item k and Yes if asked: (the question, the answer to it)."""
    S.to(g, k)
    g.press('A', hold=2, after=50)
    q = text(g)
    if 'Yes' not in q:
        g.press('A', hold=2, after=40)
        return q, ''
    shot(g, f'confirm_{k}')
    g.press('A', hold=2, after=50)
    a = text(g)
    shot(g, f'answer_{k}')
    g.press('A', hold=2, after=60)
    return q, a


def case_items():
    for place, x, y, stock in ITEMS:
        tms = [i for i, _ in stock if i.startswith('TM_')]
        g = visit(place, x, y, 9000, setup=lambda g: empty(g, [i for i, _ in stock]))
        n = g.rd('wPickCount')
        ids = [item_index(g, i) for i in g.rd('wPickIDs', 6)[:n]]
        check(f'{place}: the items and prices', ids == [g.const16(i) for i, _ in stock] and prices(g) == [p for _, p in stock],
              (ids, prices(g)))
        check(f'{place}: the price under the name, the balance below', 'Coins: 9000' in text(g).split('\n')[11]
              and f'{stock[0][1]} Coins' in text(g).split('\n')[9], text(g).split('\n')[:11])
        shot(g, f'items_{place.lower()}')
        left = 9000
        for k, (item, price) in enumerate(stock):
            q, a = press_item(g, k)
            left -= price
            check(f'{place}: {item} asks, is paid for, the screen stays', f'for {price} Coins?' in q and 'Here you go!' in a
                  and coins(g) == left and f'Coins: {left}' in text(g).split('\n')[11], (q.split('\n')[13:17], a.split('\n')[13:17], coins(g)))
        check(f'{place}: TMs are marked Owned now, the others not',
              g.rd('wPickSoldOut') == sum(1 << k for k, (i, _) in enumerate(stock) if i in tms) and 'Owned' in text(g).split('\n')[9],
              (g.rd('wPickSoldOut'), text(g).split('\n')[9]))
        shot(g, f'owned_{place.lower()}')
        q, _ = press_item(g, len(stock) - 1)
        check(f'{place}: an owned TM isn\'t sold again', 'You already have' in q and coins(g) == left, q.split('\n')[13:17])
        check(f'{place}: B leaves', leave(g))
        check(f'{place}: everything bought is in the Pack', all(has(g, i) for i, _ in stock))

    place, x, y, stock = ITEMS[0]
    g = visit(place, x, y, 499, setup=lambda g: empty(g, ['RARE_CANDY']))
    q, a = press_item(g, 0)
    check('499 coins: "Not enough coins.", nothing paid', 'Not enough coins.' in a and coins(g) == 499, a.split('\n')[13:17])
    leave(g)
    check('499 coins: no Rare Candy', not has(g, 'RARE_CANDY'))
    g = visit(place, x, y, 500, setup=lambda g: empty(g, ['RARE_CANDY']))
    S.to(g, 0)
    g.press('A', hold=2, after=50)
    g.press('B', hold=2, after=50)
    check('"No" keeps the coins and the shop open', coins(g) == 500 and 'Coins: 500' in text(g))
    press_item(g, 0)
    check('exactly 500 coins buy it', coins(g) == 0)
    leave(g)
    def candies(g):
        empty(g, ['RARE_CANDY'])
        g.run_script('\tgiveitem RARE_CANDY, 99\n\tend')
        g.frames(20)
    g = visit(place, x, y, 1000, setup=candies)
    q, a = press_item(g, 0)
    check('99 Rare Candies: a refusal costs nothing, a second stack is paid for',
          coins(g) == (1000 if 'No room' in a else 500), (a.split('\n')[13:17], coins(g)))
    leave(g)


def case_mons():
    for place, x, y, stock in MONS:
        g = visit(place, x, y, 9000)
        n = g.rd('wPickCount')
        ids = [S.species_index(g, i) for i in g.rd('wPickIDs', 6)[:n]]
        want = [g.const16(s) for s, _ in stock]
        check(f'{place} ({x}, {y}): the Pokemon, levels and prices', ids == want and g.rd('wPickParams', 6)[:n] == [27] * 6
              and prices(g) == [p for _, p in stock], (ids, g.rd('wPickParams', 6)[:n], prices(g)))
        shot(g, f'mons_{place.lower()}_{x}')
        S.buy(g, 5)
        check(f'{place} ({x}, {y}): {stock[5][0]} bought', coins(g) == 9000 - stock[5][1] and party(g)[-1] == want[5]
              and S.level(g, 1) == 27, (coins(g), party(g)))
        check(f'{place} ({x}, {y}): B leaves', leave(g))
    for cap in (15, 60):
        g = visit(*MONS[1][:3], 9000, cap=cap)
        check(f'level cap {cap}: the prizes are at {cap - 3}', g.rd('wPickParams', 6) == [cap - 3] * 6, g.rd('wPickParams', 6))
        S.buy(g, 5)
        check(f'level cap {cap}: Larvitar joins at {cap - 3}', S.level(g, 1) == cap - 3, S.level(g, 1))
    place, x, y, stock = MONS[0]
    g = visit(place, x, y, 500, mons=6)
    S.buy(g, 0)
    check('a full party: Shroomish is paid for and goes to the PC', coins(g) == 0 and len(party(g)) == 6, (coins(g), len(party(g))))
    leave(g)


def case_coin_case():
    for place, x, y, _ in ITEMS + MONS:
        g = visit(place, x, y, 9000, case=False)
        check(f'{place} ({x}, {y}): no Coin Case, no shop', 'a Coin Case' in text(g), text(g).split('\n')[13:17])


def case_vending():
    drinks = [('FRESH_WATER', 200, 'Fresh Water'), ('SODA_POP', 300, 'Soda Pop'), ('LEMONADE', 350, 'Lemonade')]
    names = [i for i, _, _ in drinks]
    for place in ('GOLDENROD_DEPT_STORE_6F', 'CELADON_DEPT_STORE_6F', 'LILYCOVE_DEPT_STORE_6F'):
        def setup(g):
            empty(g, names)
            g.wr('wMoney', [0, 1000 >> 8, 1000 & 0xff])
        g = S.Game(S.ROM, S.SYM, S.STATE)
        g.seed()
        g.set_party([('MEW', 30, None, ['TACKLE'])], ())
        setup(g)
        g.run_script(f'\twarp {place}, 11, 2\n\tend')
        g.frames(240)
        g.press('U', hold=2, after=20)
        for _ in range(12):
            g.press('A', hold=2, after=40)
            if 'Money: ' in text(g):
                break
        g.frames(60)
        ids = [item_index(g, i) for i in g.rd('wPickIDs', 3)]
        check(f'{place}: the drinks and prices', g.rd('wPickCount') == 3 and ids == [g.const16(i) for i in names]
              and prices(g) == [200, 300, 350], (ids, prices(g)))
        shot(g, f'vending_{place.lower()}')
        left = 1000
        for k, (item, price, name) in enumerate(drinks):
            q, a = press_item(g, k)
            left -= price
            check(f'{place}: {name} pops out', f'Clang! {name}' in a and 'popped out!' in a and S.money(g) == left
                  and f'{left}' in text(g).split('\n')[11], (q.split('\n')[13:17], a.split('\n')[13:17], S.money(g)))
        q, a = press_item(g, 0)
        check(f'{place}: 150 left: "Not enough money."', 'Not enough money.' in a and S.money(g) == 150, a.split('\n')[13:17])
        g.press('B', hold=2, after=120)
        check(f'{place}: B leaves, the drinks in the Pack', not g.rd('wScriptRunning') and all(has(g, i) for i in names))


if __name__ == '__main__':
    case_items()
    case_mons()
    case_coin_case()
    case_vending()
    n = sum(ok for _, ok in RESULTS)
    print(f'{n}/{len(RESULTS)} passed')
    sys.exit(0 if n == len(RESULTS) else 1)
