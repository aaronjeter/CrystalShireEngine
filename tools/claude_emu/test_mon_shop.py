"""Pokemon shops (special MonShop, the monshop macros; the pick-one screen with
PICK_SHOP), through the test room's shop script Testroom_MonShop (its clerk at
(14, 16) is hidden; the script runs directly):
"Which shop?" Money / Coins / BP / Never mind; each visit adds 20000 money, 2000
coins or 50 BP first.
  money: Pikachu (scaled) 3000, Eevee 15 8000 (one-time), Dratini (scaled) 12000,
         Lapras 25 25000
  coins: Abra 180, Clefairy 500, Nidorina 1200, Dratini 2800, Scyther 5500, Porygon 9999
  BP:    Larvitar 40, Bagon 40, Beldum 40 (one-time)
Then the build checks for monshop_mon's price limits.

usage: test_mon_shop.py ROM SYM STATE
"""
import shutil
import subprocess
import sys
import tempfile
from battle_test import Game, CSE, RGB
from test_facility import check, RESULTS

ROM, SYM, STATE = sys.argv[1:4]


def species_index(g, mon_id):
    b = g.rd(f'wPokemonIndexTableEntries+{(mon_id - 1) * 2}', 2)
    return b[0] | b[1] << 8


def party(g):
    n = g.rd('wPartyCount')
    ids = g.rd('wPartySpecies', n) if n > 1 else [g.rd('wPartySpecies')] if n else []
    return [species_index(g, i) for i in ids]


def level(g, k):
    size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    return g.rd(f'wPartyMon1Level+{k * size}')


def money(g):
    b = g.rd('wMoney', 3)
    return b[0] << 16 | b[1] << 8 | b[2]


def coins(g):
    b = g.rd('wCoins', 2)
    return b[0] << 8 | b[1]


def bp(g):
    b = g.rd('wBattlePoints', 2)
    return b[0] << 8 | b[1]


def text(g):
    return g.screen_text()


def wait(g, words, n=60):
    for _ in range(n):
        g.frames(10)
        if words in text(g):
            return True
    return False


def start(party_mons=(('MEW', 30, None, ['TACKLE']),)):
    g = Game(ROM, SYM, STATE)
    g.seed()
    g.set_party(list(party_mons), ())
    g.run_script('\twarp TESTROOM, 14, 17\n\tend')
    g.frames(240)
    g.press('U', hold=2, after=20)
    return g


def open_shop(g, which):
    """Run the clerk's script (the clerk is hidden in the room; no one to face) and open
    shop 1 (money), 2 (coins) or 3 (BP)."""
    g.wr('hLastTalked', [0])
    bank, addr = g.sym['Testroom_MonShop']
    g.run_script(f'\tdb farscall_command\n\tdb {bank}\n\tdw {addr}\n\tend')
    g.frames(60)
    wait(g, 'Never mind')
    g.frames(20)
    for _ in range(which - 1):
        g.press('D', hold=2, after=12)
    g.press('A', hold=2, after=40)
    ok = wait(g, 'A: Buy')
    g.frames(40)
    return ok


def to(g, k):
    """Move the shop's cursor to entry k."""
    for _ in range(12):
        cur = g.rd('wPickCursor')
        if cur == k:
            return
        g.press('R' if cur < k else 'L', hold=2, after=20)


def buy(g, k):
    """Buy entry k: A, Yes, then through the gift card (no nickname) back to the shop.
    Returns the text after A (the confirm, or a message), plus any message after Yes."""
    to(g, k)
    g.frames(10)
    g.press('A', hold=2, after=40)
    g.frames(10)
    t = text(g)
    if 'Yes' not in t:
        g.press('A', hold=2, after=40)   # past the message
        g.frames(20)
        return t
    g.press('A', hold=2, after=60)   # Yes
    for _ in range(80):
        g.frames(20)
        if 'A: Buy' in text(g):
            g.frames(40)
            break
        if 'enough' in text(g):
            t += text(g)
            g.press('A', hold=2, after=40)   # past the message
            g.frames(20)
            break
        g.press('B', hold=2, after=10)   # past the card's texts, No to the nickname
    return t


def quit_shop(g):
    g.press('B', hold=2, after=60)
    ok = wait(g, 'Come again!')
    for _ in range(4):
        g.press('B', hold=2, after=20)
    g.frames(40)
    return ok


def main():
    # ---------------- money
    g = start()
    pikachu, eevee, dratini = (g.const16(s) for s in ('PIKACHU', 'EEVEE', 'DRATINI'))
    g.wr('wMoney', [0, 0, 0])
    ok = open_shop(g, 1)
    t = text(g)
    check('money: the shop opens on the pick screen', ok and g.rd('wPickCount') == 4, g.rd('wPickCount'))
    check('money: 20000 added on the way in; the balance shown', money(g) == 20000 and 'Money:' in t and '20000' in t,
          (money(g), t.split('\n')[14]))
    check('money: the first price under the types', '3000' in t.split('\n')[11], t.split('\n')[11])
    cap = g.rd('wPickParams', 4)
    check('money: fixed levels as given (Eevee 15, Lapras 25)', cap[1] == 15 and cap[3] == 25, cap)
    check('money: level-0 entries scaled alike (Pikachu, Dratini)', cap[0] == cap[2] and 2 <= cap[0] <= 97, cap)
    lv_scaled = cap[0]

    t = buy(g, 1)
    check('money: A asks "Eevee for <price>?"', 'Eevee' in t and 'for' in t and '8000?' in t, t.split('\n')[13:17])
    check('money: Eevee bought: 8000 paid', money(g) == 12000, money(g))
    check('money: Eevee joins the party at level 15', party(g)[-1] == eevee and level(g, len(party(g)) - 1) == 15,
          (party(g), level(g, len(party(g)) - 1)))
    check('money: the shop opens again on Eevee', 'A: Buy' in text(g) and g.rd('wPickCursor') == 1)
    check('money: Eevee is now sold out', 'Sold out' in text(g).split('\n')[11] and g.rd('wPickSoldOut') == 2,
          (text(g).split('\n')[11], g.rd('wPickSoldOut')))
    check('money: the balance shown is updated', '12000' in text(g).split('\n')[14], text(g).split('\n')[14])
    t = buy(g, 1)
    check('money: A on a sold-out entry: "Sold out."', 'Sold out.' in t and money(g) == 12000 and len(party(g)) == 2,
          (money(g), party(g)))

    buy(g, 0)
    check('money: Pikachu bought at the scaled level', money(g) == 9000 and party(g)[-1] == pikachu
          and level(g, 2) == lv_scaled, (money(g), party(g), level(g, 2), lv_scaled))
    t = buy(g, 3)
    check('money: Lapras (25000) with 9000: "Not enough money."', 'Not enough money.' in t and money(g) == 9000
          and len(party(g)) == 3, (t.split('\n')[13:17], money(g)))
    to(g, 2)
    g.press('A', hold=2, after=40)
    g.press('D', hold=2, after=12)
    g.press('A', hold=2, after=60)   # No
    g.frames(20)
    check('money: "No" buys nothing', money(g) == 9000 and len(party(g)) == 3 and 'A: Buy' in text(g))
    check('money: B quits ("Come again!")', quit_shop(g))
    check('money: back on the map', g.rd('wPickCount') is not None and 'A: Buy' not in text(g))

    # ---------------- coins: six entries, the second row layout
    g = start()
    g.wr('wCoins', [0, 0])
    open_shop(g, 2)
    t = text(g)
    check('coins: six entries', g.rd('wPickCount') == 6, g.rd('wPickCount'))
    check('coins: 2000 added; "Coins: 2000"', coins(g) == 2000 and 'Coins: 2000' in t, (coins(g), t.split('\n')[14]))
    check('coins: the price reads "180 Coins"', '180 Coins' in t.split('\n')[11], t.split('\n')[11])
    buy(g, 0)
    check('coins: Abra bought: 180 coins paid', coins(g) == 1820 and party(g)[-1] == g.const16('ABRA'), (coins(g), party(g)))
    t = buy(g, 4)
    check('coins: Scyther (5500): "Not enough coins."', 'Not enough coins.' in t and coins(g) == 1820, coins(g))
    quit_shop(g)

    # ---------------- BP
    g = start()
    g.wr('wBattlePoints', [0, 0])
    open_shop(g, 3)
    t = text(g)
    check('BP: 50 added; "BP: 50"; "40 BP"', bp(g) == 50 and 'BP: 50' in t and '40 BP' in t.split('\n')[11],
          (bp(g), t.split('\n')[11], t.split('\n')[14]))
    buy(g, 2)
    check('BP: Beldum bought: 40 BP paid', bp(g) == 10 and party(g)[-1] == g.const16('BELDUM'), (bp(g), party(g)))
    check('BP: Beldum sold out', g.rd('wPickSoldOut') == 4, g.rd('wPickSoldOut'))
    t = buy(g, 0)
    check('BP: Larvitar with 10: "Not enough BP."', 'Not enough BP.' in t and bp(g) == 10, bp(g))
    quit_shop(g)
    # the test stock's one-time flags are EVENT_TEMPORARY_UNTIL_MAP_RELOAD_*: in stock again
    g.run_script('\twarp TESTROOM, 14, 17\n\tend')
    g.frames(240)
    g.press('U', hold=2, after=20)
    open_shop(g, 3)
    check('BP: a one-time entry is back after the map reloads (its flag is temporary)', g.rd('wPickSoldOut') == 0,
          g.rd('wPickSoldOut'))
    quit_shop(g)

    # ---------------- a full party: to the PC
    g = start([('MEW', 30, None, ['TACKLE'])] * 6)
    g.wr('wMoney', [0, 0, 0])
    open_shop(g, 1)
    to(g, 0)
    g.press('A', hold=2, after=40)
    g.press('A', hold=2, after=60)
    sent = False
    for _ in range(80):
        g.frames(20)
        if 'sent to' in text(g):
            sent = 'Pikachu was' in text(g).replace('\n', ' ')
        if 'A: Buy' in text(g):
            break
        g.press('B', hold=2, after=10)
    check('full party: bought, paid, "Pikachu was sent to Bill\'s PC."', sent and money(g) == 17000 and len(party(g)) == 6,
          (money(g), len(party(g))))
    quit_shop(g)

    case_scaled_levels()
    case_build_errors()
    n = sum(ok for _, ok in RESULTS)
    print(f'{n}/{len(RESULTS)} passed')
    sys.exit(0 if n == len(RESULTS) else 1)


def set_event(g, name, on):
    n = g.const16(name)
    a = f'wEventFlags+{n // 8}'
    v = g.rd(a)
    g.wr(a, [v | 1 << (n % 8) if on else v & ~(1 << (n % 8))])


def case_scaled_levels():
    # level caps on: a level-0 entry is MONSHOP_CAP_GAP (3) under wLevelCap
    g = start()
    set_event(g, 'EVENT_LEVELCAPS_ENABLED', True)
    g.wr('wLevelCap', [40])
    open_shop(g, 1)
    lv = g.rd('wPickParams', 4)
    check('scaled: caps on, cap 40: level-0 entries at 37, fixed ones unchanged', lv == [37, 15, 37, 25], lv)
    quit_shop(g)
    g.wr('wLevelCap', [4])
    open_shop(g, 1)
    lv = g.rd('wPickParams', 4)
    check('scaled: cap 4: no lower than level 2', lv[0] == 2, lv)
    quit_shop(g)
    # level caps off: 3 under the cap they would set (wBaseLevel + 11, + 2 per League)
    set_event(g, 'EVENT_LEVELCAPS_ENABLED', False)
    g.wr('wLevelCap', [100])
    base = g.rd('wBaseLevel')
    open_shop(g, 1)
    lv = g.rd('wPickParams', 4)[0]
    check('scaled: caps off: 3 under wBaseLevel + 11 (+2 per League)',
          lv + 3 in [min(base + 11 + 2 * k, 100) for k in range(4)], (lv, base))
    quit_shop(g)


def builds(body):
    d = tempfile.mkdtemp()
    a, o = f'{d}/t.asm', f'{d}/t.o'
    open(a, 'w').write('SECTION "t", ROMX\n' + body + '\n')
    r = subprocess.run([f'{RGB}/rgbasm', '-Q8', '-P', 'includes.asm', '-o', o, a],
                       cwd=CSE, capture_output=True, text=True)
    shutil.rmtree(d)
    return r.returncode == 0, r.stderr


def case_build_errors():
    for cur, good, bad in (('MONSHOP_MONEY', 999999, 1000000), ('MONSHOP_COINS', 9999, 10000),
                           ('MONSHOP_BP', 65535, 65536)):
        ok, err = builds(f'\tmonshop_header {cur}\n\tmonshop_mon PIKACHU, 5, {good}\n\tmonshop_end')
        check(f'build: {cur} at {good} assembles', ok, err[-200:])
        ok, err = builds(f'\tmonshop_header {cur}\n\tmonshop_mon PIKACHU, 5, {bad}\n\tmonshop_end')
        check(f'build: {cur} at {bad} fails', not ok and 'out of range' in err, err[-200:])
    ok, err = builds('\tmonshop_header MONSHOP_MONEY\n\tmonshop_mon PIKACHU, 5, 0\n\tmonshop_end')
    check('build: a price of 0 fails', not ok and 'out of range' in err, err[-200:])


if __name__ == '__main__':
    main()
