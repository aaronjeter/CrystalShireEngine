"""Snow (the old hail without its damage), Snowscape and Aurora Veil (Dec 8, 2026;
claude/snow.md), for the player and the AI. Runs through test_doubles.py's runner:
    python3 test_snow.py ROM.gbc ROM.sym STATE [case ...]
"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import test_doubles as td
from test_doubles import P1, P2, turns
from test_support_moves import STOP, STOPPING, has, hasnt
from test_support_moves_2 import AB, texts

SNOW = 4   # WEATHER_SNOW
VEIL = 0x80  # SCREENS_AURORA_VEIL


def hp(v, r):
    m = v.live(r, 'wBattleMonHP', 2)
    return m[0] << 8 | m[1]


def lost(recs, v):
    """The player's HP lost in each turn."""
    h = [hp(v, r) for r in recs if 'end' not in r]
    return [a - b for a, b in zip(h, h[1:])]


def check_snow(recs, v):
    """Snowscape: 10 turns with the one it's used; nobody takes damage."""
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 1', t[0], 'Snorlax used Snowscape', 'It started to snow!')
    has(p, 'turn 2', t[1], 'Snowscape', 'But it failed')
    for n in range(1, 9):
        has(p, f'turn {n + 1}', t[n], 'Snow continues to fall.')
    has(p, 'turn 10', t[9], 'The snow stopped.')
    hasnt(p, 'the battle', ' | '.join(t), 'pelted', 'Hail', 'hail')
    if any(lost(recs, v)):
        p.append(f'HP lost: {lost(recs, v)}')
    for i, r in enumerate(recs[1:10]):
        if v.live(r, 'wBattleWeather')[0] != SNOW:
            p.append(f'weather at menu {i + 2}: {v.live(r, "wBattleWeather")[0]}')
    return p


def check_ice_def(recs, v):
    """Tackle does about 2/3 to an Ice type in snow (Defense x1.5)."""
    d = lost(recs, v)
    if not (d[0] > 0 and d[2] > 0 and d[2] * 100 // d[0] in range(60, 72)):
        return [f'damage before {d[0]}, in snow {d[2]} (all: {d})']
    return []


def check_no_snow(recs, v):
    p = []
    has(p, 'turn 1', texts(recs, v, True)[0], 'Snorlax used Aurora Veil', 'But it failed')
    return p


def check_veil(turns_up, word='Tackle'):
    """Turn 1 no veil; turn 2 Snowscape; turn 3 Aurora Veil (the foe moves first): half damage
    while it is up, turns_up turns with the one it's used; a second one fails."""
    def f(recs, v):
        p = []
        t = texts(recs, v, True)
        d = lost(recs, v)
        has(p, 'turn 3', t[2], 'Snorlax used Aurora Veil', 'Aurora Veil made your team tougher!')
        has(p, 'turn 4', t[3], 'Snorlax used Aurora Veil', 'But it failed')
        end = 2 + turns_up  # the turn whose end it wears off at
        has(p, f'turn {end}', t[end - 1], 'Aurora Veil ended!')
        full, half = d[0], d[3]
        if not (full > 0 and half * 100 // full in range(45, 60)):
            p.append(f'{word}: {full} without, {half} with the veil (all: {d})')
        if any(x not in (0, half) for x in d[3:end]) or d[end] not in (0, full):  # 0: a miss
            p.append(f'damage by turn: {d}, veil ends after turn {end}')
        return p
    return f


def check_brick_break(recs, v):
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 2', t[1], 'Aurora Veil made', 'Brick Break', 'It shattered the barrier!')
    if v.live(recs[2], 'wPlayerScreens')[0] & VEIL:
        p.append('the veil is still up')
    hasnt(p, 'later', ' | '.join(t[2:]), 'Aurora Veil ended')
    return p


def check_snow_warning(recs, v):
    p = []
    has(p, 'turn 1', ' | '.join(recs[0].get('log') or []) + texts(recs, v, True)[0], 'It started to snow!')
    if v.live(recs[0], 'wBattleWeather')[0] != SNOW:
        p.append('no snow at the first menu')
    return p


def check_veil_doubles(recs, v):
    """The veil covers both of the side's battlers: each Tackle does about half."""
    p = []
    t = turns(recs, v)
    def total(i):
        return sum(x[0] << 8 | x[1] for x in (v.get(recs[i], s, 'wBattleMonHP', n=2) for s in (P1, P2)))
    h = [total(i) for i, _ in t]
    d = [a - b for a, b in zip(h, h[1:])]
    has(p, 'turn 3', t[2][1], 'Aurora Veil made your team tougher!')
    full = max(d[:3]) // 2
    half = [x for x in d[3:6] if x]
    if not full or not half or any(x * 100 // full not in list(range(45, 60)) + list(range(90, 120)) for x in half):
        p.append(f'damage to the side by turn: {d} (a hit without the veil: {full})')
    if ' | '.join(x for _, x in t).count('Aurora Veil ended!') > 1:
        p.append('the veil ended twice')
    return p


def used(recs, name):
    return [f'used {name}' in ' | '.join(r.get('log') or []) for r in recs[1:]]


def check_ai_veil(recs, v):
    """An Ice-type enemy with Snowscape and Aurora Veil: snow first, then the veil, then neither."""
    p = []
    snow, veil = used(recs, 'Snowscape'), used(recs, 'Aurora Veil')
    if snow[:4] != [True, False, False, False] or veil[:4] != [False, True, False, False]:
        p.append(f'Snowscape on turns {snow}, Aurora Veil on turns {veil}')
    has(p, 'turn 2', texts(recs, v, True)[1], 'Aurora Veil made the foes tougher!')
    return p


def check_ai_no_snow(recs, v):
    """A non-Ice enemy without Blizzard or Aurora Veil doesn't use Snowscape against an Ice type."""
    snow = used(recs, 'Snowscape')
    return [f'the enemy used Snowscape: {snow}'] if any(snow) else []


S = dict(cls='COOLTRAINERM', singles=True, result=STOP, fixed_damage=True)
VEIL_MOVES = ['SPLASH', 'SNOWSCAPE', 'AURORA_VEIL']
VEIL_ACTIONS = [('move', 0), ('move', 1), ('move', 2), ('move', 2)] + [('move', 0)] * 5
td.CASES.update({
    'snow': dict(S, abilities=AB('SNORLAX', 'CHANSEY'),
        party=[('SNORLAX', 50, None, ['SNOWSCAPE', 'SPLASH'])], trainer=[(30, 'CHANSEY', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0)] + [('move', 1)] * 9, check=check_snow),
    'snow_ice_def': dict(S, abilities=AB('DEWGONG', 'RATICATE'),
        party=[('DEWGONG', 50, None, ['SPLASH', 'SNOWSCAPE'])], trainer=[(50, 'RATICATE', None, ['TACKLE'])],
        actions=[('move', 0), ('move', 1), ('move', 0), ('move', 0)], check=check_ice_def),
    'veil_no_snow': dict(S, abilities=AB('SNORLAX', 'CHANSEY'),
        party=[('SNORLAX', 50, None, ['AURORA_VEIL'])], trainer=[(30, 'CHANSEY', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0)], check=check_no_snow),
    'veil_physical': dict(S, abilities=AB('SNORLAX', 'RATICATE'),
        party=[('SNORLAX', 80, None, VEIL_MOVES)], trainer=[(50, 'RATICATE', None, ['TACKLE'])],
        actions=VEIL_ACTIONS, check=check_veil(5)),
    'veil_special': dict(S, abilities=AB('SNORLAX', 'RATICATE'),
        party=[('SNORLAX', 80, None, VEIL_MOVES)], trainer=[(50, 'RATICATE', None, ['SWIFT'])],
        actions=VEIL_ACTIONS, check=check_veil(5, 'Swift')),
    'veil_light_clay': dict(S, abilities=AB('SNORLAX', 'RATICATE'),
        party=[('SNORLAX', 80, 'LIGHT_CLAY', VEIL_MOVES)], trainer=[(50, 'RATICATE', None, ['TACKLE'])],
        actions=VEIL_ACTIONS + [('move', 0)] * 3, check=check_veil(8)),
    'veil_brick_break': dict(S, abilities=AB('SNORLAX', 'MACHOP'),
        party=[('SNORLAX', 50, None, ['SNOWSCAPE', 'AURORA_VEIL', 'SPLASH'])], trainer=[(10, 'MACHOP', None, ['BRICK_BREAK'])],
        actions=[('move', 0), ('move', 1), ('move', 2), ('move', 2), ('move', 2)], check=check_brick_break),
    'veil_doubles': dict(cls='COOLTRAINERM', result=STOP, fixed_damage=True, abilities=AB('SNORLAX', 'RATICATE'),
        party=[('SNORLAX', 80, None, VEIL_MOVES), ('SNORLAX', 80, None, ['SPLASH'])],
        trainer=[(50, 'RATICATE', None, ['TACKLE']), (50, 'RATICATE', None, ['TACKLE'])],
        actions=[('move', 0), ('move', 0), ('move', 1), ('move', 0), ('move', 2), ('move', 0)] + [('move', 0)] * 8,
        check=check_veil_doubles),
    'snow_warning': dict(S, abilities=AB('CHANSEY', SNORLAX='ABILITY_SNOW_WARNING'),
        party=[('SNORLAX', 50, None, ['SPLASH'])], trainer=[(30, 'CHANSEY', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0)], check=check_snow_warning),
    'ai_veil': dict(S, abilities=AB('SNORLAX', 'DEWGONG'),
        party=[('SNORLAX', 50, None, ['SPLASH'])], trainer=[(50, 'DEWGONG', None, ['SNOWSCAPE', 'AURORA_VEIL', 'SPLASH'])],
        actions=[('move', 0)] * 5, check=check_ai_veil),
    'ai_no_snow': dict(S, abilities=AB('DEWGONG', 'SNORLAX'),
        party=[('DEWGONG', 50, None, ['SPLASH'])], trainer=[(50, 'SNORLAX', None, ['SNOWSCAPE', 'TACKLE'])],
        actions=[('move', 0)] * 5, check=check_ai_no_snow),
})

ALL = ['snow', 'snow_ice_def', 'veil_no_snow', 'veil_physical', 'veil_special', 'veil_light_clay',
       'veil_brick_break', 'veil_doubles', 'snow_warning', 'ai_veil', 'ai_no_snow']

if __name__ == '__main__':
    rom, sym, state = sys.argv[1:4]
    names = sys.argv[4:] or ALL
    bad = 0
    for n in names:
        STOPPING[0] = td.CASES[n]['result'] == STOP
        try:
            problems, recs = td.run_case(rom, sym, state, n)
        except Exception as e:  # a stuck battle
            problems, recs = [f'{type(e).__name__}: {e}'], []
        print(('ok   ' if not problems else 'FAIL ') + n, problems, flush=True)
        if os.environ.get('SHOW'):
            for i, r in enumerate(recs):
                print(i, r.get('log'))
        bad += bool(problems)
    print(f'{len(names) - bad}/{len(names)} passed')
    sys.exit(1 if bad else 0)
