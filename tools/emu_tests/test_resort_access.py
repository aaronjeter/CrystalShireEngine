"""Battle Tower / Battle Resort access and the Resort's visitors (Dec 8, 2026).

    python3 test_resort_access.py ROM SYM STATE [--shots DIR]

- the Tower receptionist: locked with no hard Challenge Hall, open with any one
- the Lilycove ferry clerk: refuses with none of the criteria; takes a player with
  a hard hall, the World Cup's criteria (16 badges + a League) or registered
- Passport_TowerOpen and Journal_TowerOpen agree with the receptionist
- the Resort's visitors: each conditional NPC shows only with its condition
"""
import os
import sys

from battle_test import Game

ROM, SYM, STATE = sys.argv[1:4]
SHOTS = sys.argv[sys.argv.index('--shots') + 1] if '--shots' in sys.argv else None
RESULTS = []
HARD = ['EVENT_FACILITY_HARD_JOHTO', 'EVENT_FACILITY_HARD_KANTO', 'EVENT_FACILITY_HARD_HOENN']
LEAGUES = ['EVENT_BEAT_JOHTO_LEAGUE', 'EVENT_BEAT_INDIGO_LEAGUE', 'EVENT_BEAT_HOENN_LEAGUE']
CUP = ['EVENT_WORLD_CUP_REGISTERED', 'EVENT_WORLD_CUP_QUALIFIED', 'EVENT_WORLD_CUP_CHAMPION']


def check(name, ok, info=''):
    RESULTS.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''), flush=True)


def far(g, label):
    b, a = g.sym[label]
    return b, a


def setup(g, events_on=(), events_off=(), badges=0):
    """Set and clear event flags and the badge count (a script on the current map)."""
    lines = [f'\tsetevent {e}' for e in events_on] + [f'\tclearevent {e}' for e in events_off]
    g.run_script('TestScript:\n' + '\n'.join(lines) + '\n\tend\n')
    g.frames(30)
    n = g.sym['wHoennBadges'][1] - g.sym['wBadges'][1] + 2
    bits = [0] * n
    for i in range(badges):
        bits[i // 8] |= 1 << (i % 8)
    g.wr('wBadges', bits)


def talk(g, label, presses=12):
    """Run an NPC's script; return every text screen seen (B answers yes/no with No)."""
    b, a = far(g, label)
    g.run_script(f'TestScript:\n\tdb farscall_command, {b}\n\tdw {a}\n\tend\n')
    seen = []
    for _ in range(presses):
        g.frames(50)
        t = g.screen_text()
        if t not in seen:
            seen.append(t)
        g.press('B', after=10)
    g.frames(60)
    return '\n'.join(seen)


def flag_value(g, label):
    """Run a function returning nz / carry; 1 if it did."""
    b, a = far(g, label)
    var = g.sym['wScriptVar'][1]
    g.run_script('TestScript:\n\tcallasm .code\n\tend\n.code\n'
                 f'\trst $08\n\tdb {b}\n\tdw {a}\n'
                 '\tld a, 0\n\tjr nc, .nc\n\tinc a\n.nc\n\tjr z, .z\n\tor 2\n.z\n'
                 f'\tld [{var}], a\n\tret\n')
    g.frames(30)
    return g.rd('wScriptVar')


def warp(g, mapc, x, y):
    g.run_script(f'TestScript:\n\twarp {mapc}, {x}, {y}\n\tend\n')
    g.frames(200)


def receptionist():
    for halls in ([], [HARD[0]], [HARD[1]], [HARD[2]], HARD):
        g = Game(ROM, SYM, STATE)
        warp(g, 'BATTLE_RESORT_TOWER', 13, 10)
        setup(g, halls, [h for h in HARD if h not in halls] + ['EVENT_GOT_SHINY_CHARM'])
        text = talk(g, 'BattleResortTowerReceptionistScript')
        locked = 'have cleared a' in text
        check(f'receptionist with {len(halls)} hard hall(s) {halls[:1]}: {"locked" if not halls else "open"}',
              locked == (not halls), text[-300:])
        tower = flag_value(g, 'Passport_TowerOpen') & 2  # nz
        journal = flag_value(g, 'Journal_TowerOpen') & 1  # carry
        check(f'  Passport and journal agree ({len(halls)} halls)',
              bool(tower) == bool(halls) and bool(journal) == bool(halls), (tower, journal))


def ferry():
    cases = [
        ('none', [], 0, False),
        ('a League, 15 badges', [LEAGUES[0]], 15, False),
        ('16 badges, no League', [], 16, False),
        ('one hard hall', [HARD[2]], 0, True),
        ('16 badges and a League', [LEAGUES[1]], 16, True),
        ('registered for the Cup', [CUP[0]], 0, True),
    ]
    for name, on, badges, ok in cases:
        g = Game(ROM, SYM, STATE)
        warp(g, 'LILYCOVE_HARBOR', 12, 9)
        setup(g, on, [e for e in HARD + LEAGUES + CUP if e not in on], badges)
        text = talk(g, 'LilycoveHarborAgentScript')
        takes = 'Would you' in text
        refuses = 'We only take' in text
        check(f'ferry, {name}: {"takes you" if ok else "refuses"}', takes == ok and refuses != ok, text[-300:])


VISITORS = [
    ('BLUE', ['EVENT_BEAT_BLUE']), ('DAISY', ['EVENT_BEAT_BLUE']), ('RED', ['EVENT_RED_IN_MT_SILVER']),
    ('LANCE', ['EVENT_BEAT_JOHTO_LEAGUE']), ('WILL', ['EVENT_BEAT_JOHTO_LEAGUE']),
    ('SILVER', ['EVENT_BEAT_RIVAL_SILVER_PASS']),
    ('GREEN', ['EVENT_BEAT_ELITE_4_GREEN', 'EVENT_FOUND_SILPH_GREEN']),
    ('WALLY', ['EVENT_FOUND_VICTORY_ROAD_WALLY']), ('MISTY', ['EVENT_BEAT_MISTY']),
    ('BROCK', ['EVENT_BEAT_BROCK']), ('FALKNER', ['EVENT_BEAT_FALKNER']),
    ('REPORTER', ['EVENT_WORLD_CUP_CHAMPION']),
]


def hidden(g, name):
    i = g.const16(f'EVENT_BATTLE_RESORT_{name}')
    return g.rd(f'wEventFlags+{i // 8}') >> (i % 8) & 1


def set_tower7(g, on):
    v = g.rd('wTowerState')
    bit = 1 << g.const('TOWER_PRIZE7_F')
    g.wr('wTowerState', (v | bit) if on else (v & ~bit))


def visitors():
    conds = sorted({e for _, es in VISITORS for e in es})
    # nothing done: every conditional visitor hidden
    g = Game(ROM, SYM, STATE)
    setup(g, [], conds)
    set_tower7(g, False)
    warp(g, 'BATTLE_RESORT', 24, 50)
    shown = [n for n, _ in VISITORS + [('TOWER_FAN', [])] if not hidden(g, n)]
    check('Resort with no progress: no conditional visitors', not shown, shown)
    # each condition alone
    for name, es in VISITORS:
        g = Game(ROM, SYM, STATE)
        setup(g, es, [c for c in conds if c not in es])
        set_tower7(g, False)
        warp(g, 'BATTLE_RESORT', 24, 50)
        shown = [n for n, e in VISITORS + [('TOWER_FAN', [])] if not hidden(g, n)]
        want = [n for n, e in VISITORS if set(e) <= set(es)]
        check(f'{"+".join(es)}: {", ".join(want)} only', shown == want, shown)
        if len(es) > 1:  # Green needs both
            for one in es:
                g = Game(ROM, SYM, STATE)
                setup(g, [one], [c for c in conds if c != one])
                warp(g, 'BATTLE_RESORT', 24, 50)
                check(f'  {one} alone: {name} hidden', hidden(g, name) == 1)
    g = Game(ROM, SYM, STATE)
    setup(g, [], conds)
    set_tower7(g, True)
    warp(g, 'BATTLE_RESORT', 24, 50)
    check('first 7-win Tower prize: the fan shows', not hidden(g, 'TOWER_FAN'))
    # everyone at once: all objects on the map, with their sprites
    g = Game(ROM, SYM, STATE)
    setup(g, conds, [])
    set_tower7(g, True)
    warp(g, 'BATTLE_RESORT', 24, 20)
    shown = [n for n, _ in VISITORS + [('TOWER_FAN', [])] if not hidden(g, n)]
    check('everything done: all 13 visitors', len(shown) == 13, shown)
    if SHOTS:
        from battle_test import LIB
        LIB.GB_set_rendering_disabled(g.gb, False)
        os.makedirs(SHOTS, exist_ok=True)
        for x, y, tag in ((24, 20, 'stadium'), (24, 40, 'plaza'), (14, 44, 'pond'), (40, 50, 'beach'), (8, 8, 'red')):
            warp(g, 'BATTLE_RESORT', x, y)
            g.shot(os.path.join(SHOTS, f'resort_{tag}.png'), 2)


receptionist()
ferry()
visitors()
print(f'{sum(RESULTS)}/{len(RESULTS)} passed')
