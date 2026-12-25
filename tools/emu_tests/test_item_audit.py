"""Overworld item audit (overworld-item-audit.md): real pickups and shop lists.

Pickups: warp next to the item (below it), turn up with a short tap, press A through the
"found" text, then `checkitem` the new item. Shops: open the mart / BP list with a script
and read the item names on screen.

usage: test_item_audit.py ROM SYM STATE [case ...]
"""
import sys
from battle_test import Game, SCENE_OFF

ROM, SYM, STATE = sys.argv[1:4]
RESULTS = []


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def game():
    g = Game(ROM, SYM, STATE)
    g.seed()
    g.clear_bag()
    return g


def has_item(g, item):
    g.run_script(f'TestScript:\n\tcheckitem {item}\n\tend')
    g.frames(30)
    return g.rd(g.sym['wScriptVar'][1])


def freeze_spawns(g, F={}):
    """Holds the map's wild spawns still: an aggressive one can start a battle before the Pack is checked."""
    if not F:
        F.update(olen=g.const('OBJECT_LENGTH'), flags2=g.const('OBJECT_FLAGS2'),
                 frozen=1 << g.const('FROZEN_F'), wild=g.const('OBJECTTYPE_WILDSPAWN'))
    for obj in range(1, 19):
        o = g.rd(f'wMapObjects+{obj * 16}', 16)
        if o[8] == F['wild'] and o[0] not in (0, 0xff):
            a = f"wObjectStructs+{o[0] * F['olen'] + F['flags2']}"
            g.wr(a, g.rd(a) | F['frozen'])


def pickup(name, mapc, x, y, item):
    """The item at (x, y), picked up from a side tile (below first; a wall tile can't be
    stood on, so each side is tried in turn)."""
    for dx, dy, face in [(0, 1, 'U'), (0, -1, 'D'), (1, 0, 'L'), (-1, 0, 'R')]:
        g = game()
        g.run_script(f'TestScript:\n\twarp {mapc}, {x + dx}, {y + dy}\n\tend')
        for _ in range(240):
            g.frames(1)
            freeze_spawns(g)
        g.press(face, hold=1, after=20)
        g.press('A', after=30)
        for _ in range(40):
            g.press('B', after=12)
            freeze_spawns(g)
        for _ in range(60):
            g.frames(1)
            freeze_spawns(g)
        if has_item(g, item) == 1:
            check(f'{name}: picked up {item}', True, f'from side {face}')
            return
    check(f'{name}: picked up {item}', False, 'no side worked')


def mart_list(name, script, want, scroll=0):
    """(scroll: presses down the list once it shows, collecting what each screen shows)"""
    g = game()
    g.run_script(f'TestScript:\n\topentext\n{script}\n\tclosetext\n\tend')
    rows = ''
    for i in range(60):  # the greeting, then A once on "Buy" to show the list
        g.frames(10)
        rows = g.screen_text().replace('\n', ' ')
        if all(w in rows for w in want) or scroll and 'Owned' in rows:
            break
        if 'BUY' in rows.upper() and 'SELL' in rows.upper():
            g.press('A', after=60)
        elif i % 6 == 5:
            g.press('A', after=10)
    seen = rows
    for _ in range(scroll):
        g.press('D', hold=8, after=40)
        seen += ' ' + g.screen_text().replace('\n', ' ')
    rows = seen
    missing = [w for w in want if w not in rows]
    check(f'{name}: list shows {want}', not missing, f'missing={missing} screen={rows[:300]}')


def case_pickups():
    pickup('Route 46 item ball (was X Speed)', 'ROUTE_46', 1, 15, 'EXP_CANDY_S')
    pickup('Ruins of Alph Kabuto room (was Oran Berry)', 'RUINS_OF_ALPH_KABUTO_ITEM_ROOM', 2, 6, 'SALAC_BERRY')
    pickup('Rock Tunnel 1F hidden (was X Defend)', 'ROCK_TUNNEL_1F', 21, 15, 'POWER_BELT')
    pickup('Silver Cave Room 1 item ball (was Escape Rope)', 'SILVER_CAVE_ROOM_1', 5, 30, 'EXP_CANDY_XL')


def case_shops():
    mart_list('Violet specialty counter', '\tpokemart MARTTYPE_STANDARD, MART_VIOLET', ['Sharp Beak', 'Zoom Lens', 'Everstone'])
    mart_list('Mauville specialty counter', '\tpokemart MARTTYPE_STANDARD, MART_MAUVILLE', ['Magnet', 'Cell Battery', 'Thunderstone'])


def case_bp_tier1():
    """BP Tier 1 (12 items now, Exp. Candy L first): the clerk's own script; scroll to the last item, Zoom Lens."""
    g = game()
    bank, addr = g.sym['LilycoveChallengeHallClerkScript']
    g.run_script(f'TestScript:\n\tdb farsjump_command\n\tdb {bank}\n\tdw ${addr:04x}')
    rows = ''
    for i in range(80):
        g.frames(10)
        rows = g.screen_text().replace('\n', ' ')
        if 'Exp. Candy L' in rows:
            break
        g.press('A', after=10)
    seen = set()
    for _ in range(30):  # past the end, so the last rows are read too (some presses land mid-redraw)
        rows = g.screen_text().replace('\n', ' ')
        for name in ['Ability Capsule', 'Power Herb', 'Metronome', 'Loaded Dice', 'Absorb Bulb', 'Cell Battery',
                     'Snowball', 'LuminousMoss', 'Safe Goggles', 'Zoom Lens']:
            if name in rows:
                seen.add(name)
        g.press('D', after=40)
    want = {'Power Herb', 'Metronome', 'Loaded Dice', 'Absorb Bulb', 'Cell Battery', 'Snowball', 'LuminousMoss',
            'Safe Goggles', 'Zoom Lens'}
    check('BP Tier 1 lists the 9 batch 4 items (scrolled to the 12th)', want <= seen, f'missing={sorted(want - seen)}')


def case_distribution():
    """The Dec 10 move distribution's sources (move-distribution.md, "Pickups")."""
    pickup('Union Cave B2F item ball (was Hyper Potion)', 'UNION_CAVE_B2F', 12, 19, 'TM_STEALTH_ROCK')
    pickup('Ilex Forest item ball (was Ether)', 'ILEX_FOREST', 27, 1, 'TM_STICKY_WEB')
    pickup('Route 119 North item ball (was PP Up)', 'ROUTE_119_NORTH', 7, 9, 'TM_DEFOG')
    pickup('Route 113 item ball (was Exp. Candy M)', 'ROUTE_113', 23, 4, 'HEAVY_BOOTS')
    terrains = ['TM76', 'TM77', 'TM78', 'TM79']
    mart_list('Celadon 3F TM counter', '\tpokemart MARTTYPE_STANDARD, MART_CELADON_3F', terrains, scroll=8)
    mart_list('Lilycove 3F TM counter', '\tpokemart MARTTYPE_STANDARD, MART_LILYCOVE_3F_TMS', terrains, scroll=8)
    mart_list('Fuchsia specialty counter', '\tpokemart MARTTYPE_STANDARD, MART_FUCHSIA', ['TM81'])


def case_bp_heavy_boots():
    """Heavy Boots, the 4th Tier 2 item (4 BP), bought at Saffron's second clerk with 5 BP."""
    from harness import warp_script
    g = game()
    g.run_script(warp_script('SAFFRON_CHALLENGE_HALL', 9, 9))
    g.frames(200)
    g.wr('wBattlePoints', [0, 5])
    g.press('U', hold=4, after=40)
    for _ in range(12):
        if 'Owned' in g.screen_text():
            break
        g.press('A', after=40)
    g.frames(30)
    for _ in range(3):
        g.press('D', hold=8, after=40)
    shown = g.screen_text().replace('\n', ' ')
    g.press('A', after=150)
    g.press('A', after=150)
    g.press('A', after=60)
    for _ in range(6):
        g.press('B', after=40)
    check('BP Tier 2: Heavy Boots listed', 'Heavy Boots' in shown, shown[:300])
    check('BP Tier 2: Heavy Boots bought for 4 BP', has_item(g, 'HEAVY_BOOTS') == 1 and g.rd('wBattlePoints', 2) == [0, 1],
          g.rd('wBattlePoints', 2))


CASES = [case_pickups, case_shops, case_bp_tier1, case_distribution, case_bp_heavy_boots]


def main():
    names = sys.argv[4:]
    for c in CASES:
        if not names or c.__name__ in names:
            c()
    bad = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(bad)}/{len(RESULTS)} passed' + (f'; failed: {bad}' if bad else ''))


if __name__ == '__main__':
    main()
