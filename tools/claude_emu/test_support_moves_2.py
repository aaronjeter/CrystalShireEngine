"""Quick Guard, Tailwind and Trick Room (Dec 8, 2026; claude/ally-hits.md), in single and
double battles, for the player and the AI. Runs through test_doubles.py's runner:
    python3 test_support_moves_2.py ROM.gbc ROM.sym STATE [case ...]
"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import test_doubles as td
import test_support_moves as ts
from test_doubles import P1, P2, E1, E2, turns
from test_support_moves import STOP, STOPPING, all_text, has, hasnt, before

NO = 'NO_ABILITY'


def AB(*species, **named):
    d = {s: NO for s in species}
    d.update(named)
    return d


def texts(recs, v, singles):
    """The text of each turn."""
    if singles:
        return [' | '.join(r.get('log') or []) for r in recs[1:]]
    return [x for _, x in turns(recs, v)]


def order(p, n, text, *names):
    """The battlers act in this order in turn n's text."""
    pos = [text.find(f'{x} used') for x in names]
    if -1 in pos or pos != sorted(pos):
        p.append(f'turn {n}: order {names} expected: {text[-260:]}')


def check_tailwind_singles(recs, v):
    p = []
    t = texts(recs, v, True)
    order(p, 1, t[0], 'Enemy Chansey', 'Snorlax')   # the turn it's used: Chansey is faster
    for n in (2, 3, 4):
        order(p, n, t[n - 1], 'Snorlax', 'Enemy Chansey')
    order(p, 5, t[4], 'Enemy Chansey', 'Snorlax')
    has(p, 'turn 1', t[0], 'A tailwind blows')
    has(p, 'turn 4', t[3], 'tailwind died down')
    has(p, 'turn 2', t[1], 'Snorlax used Tailwind', 'But it failed')
    return p


def check_trick_room_singles(recs, v):
    p = []
    t = texts(recs, v, True)
    order(p, 1, t[0], 'Enemy Chansey', 'Snorlax')
    for n in (2, 3, 4, 5):
        order(p, n, t[n - 1], 'Snorlax', 'Enemy Chansey')
    order(p, 6, t[5], 'Enemy Chansey', 'Snorlax')
    has(p, 'turn 1', t[0], 'twisted the dimensions')
    has(p, 'turn 5', t[4], 'back to normal')
    return p


def check_trick_room_twice(recs, v):
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 2', t[1], 'back to normal')
    order(p, 3, t[2], 'Enemy Chansey', 'Snorlax')
    return p


def check_trick_room_priority(recs, v):
    """In Trick Room, Quick Attack still goes before a slower battler's normal move."""
    p = []
    t = texts(recs, v, True)
    order(p, 2, t[1], 'Enemy Chansey', 'Snorlax')
    return p


def check_quick_guard(recs, v):
    p = []
    idx = [i for i, _ in turns(recs, v)]
    t = texts(recs, v, False)
    d1 = sum(v.hp(recs[idx[0]], s) - v.hp(recs[idx[1]], s) for s in (P1, P2))
    d2 = sum(v.hp(recs[idx[1]], s) - v.hp(recs[idx[2]], s) for s in (P1, P2))
    has(p, 'turn 1', t[0], 'guards its side from quick moves')
    if t[0].count('is protected by Quick Guard') != 1:
        p.append(f'turn 1: "protected by Quick Guard" {t[0].count("is protected by Quick Guard")} times')
    if not 0 < d1 < d2:  # Tackle goes through Quick Guard; Quick Attack only without it
        p.append(f'damage {d1} with Quick Guard (Tackle only), {d2} without')
    return p


def check_quick_guard_singles(recs, v):
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 1', t[0], 'is protected by Quick Guard')
    return p


def check_tailwind_doubles(recs, v):
    p = []
    t = texts(recs, v, False)
    order(p, 2, t[1], 'Snorlax', 'Enemy Chansey')
    order(p, 2, t[1], 'Slowbro', 'Enemy Chansey')
    return p


def check_trick_room_doubles(recs, v):
    p = []
    t = texts(recs, v, False)
    order(p, 1, t[0], 'Enemy Jolteon', 'Enemy Chansey', 'Snorlax', 'Slowbro')
    order(p, 2, t[1], 'Slowbro', 'Snorlax', 'Enemy Chansey', 'Enemy Jolteon')
    return p


def check_ai(first, never_after=True, turn=1):
    def f(recs, v):
        p = []
        moves = ts.td.ai_choice
        t = turns(recs, v)
        got = [td.ai_choice(v, recs[i], E1)[0] for i, _ in t]
        if got[turn - 1] != first:
            p.append(f'the enemy chose move slots {got} (expected {first} on turn {turn})')
        if never_after and first in got[turn:turn + 2]:
            p.append(f'the enemy used it again: {got}')
        return p
    return f


S = dict(cls='COOLTRAINERM', singles=True, result=STOP)
D = dict(cls='COOLTRAINERM', result=STOP)
td.CASES.update({
    'tailwind_singles': dict(S, abilities=AB('SNORLAX', 'CHANSEY'),
        party=[('SNORLAX', 50, None, ['TAILWIND', 'SPLASH'])], trainer=[(30, 'CHANSEY', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0), ('move', 1), ('move', 1), ('move', 1)], check=check_tailwind_singles),
    'trick_room_singles': dict(S, abilities=AB('SNORLAX', 'CHANSEY'),
        party=[('SNORLAX', 25, None, ['TRICK_ROOM', 'SPLASH'])], trainer=[(50, 'CHANSEY', None, ['SPLASH'])],
        actions=[('move', 0)] + [('move', 1)] * 5, check=check_trick_room_singles),
    'trick_room_twice': dict(S, abilities=AB('SNORLAX', 'CHANSEY'),
        party=[('SNORLAX', 25, None, ['TRICK_ROOM', 'SPLASH'])], trainer=[(50, 'CHANSEY', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0), ('move', 1)], check=check_trick_room_twice),
    'trick_room_priority': dict(S, abilities=AB('SNORLAX', 'CHANSEY'),
        party=[('SNORLAX', 25, None, ['TRICK_ROOM', 'SPLASH'])], trainer=[(50, 'CHANSEY', None, ['QUICK_ATTACK'])],
        actions=[('move', 0), ('move', 1)], check=check_trick_room_priority),
    'quick_guard': dict(D, abilities=AB('HITMONTOP', 'SNORLAX', 'RATICATE', 'RATTATA'), fixed_damage=True,
        party=[('HITMONTOP', 50, None, ['QUICK_GUARD', 'SPLASH']), ('SNORLAX', 50, None, ['SPLASH'])],
        trainer=[(30, 'RATICATE', None, ['QUICK_ATTACK']), (30, 'RATTATA', None, ['TACKLE'])],
        actions=[('move', 0), ('move', 0), ('move', 1), ('move', 0)],
        check=check_quick_guard),
    'quick_guard_singles': dict(S, abilities=AB('HITMONTOP', 'RATICATE'),
        party=[('HITMONTOP', 50, None, ['QUICK_GUARD'])], trainer=[(30, 'RATICATE', None, ['QUICK_ATTACK'])],
        actions=[('move', 0)], check=check_quick_guard_singles),
    'tailwind_doubles': dict(D, abilities=AB('SNORLAX', 'SLOWBRO', 'CHANSEY'),
        party=[('SNORLAX', 50, None, ['TAILWIND', 'SPLASH']), ('SLOWBRO', 40, None, ['SPLASH'])],
        trainer=[(30, 'CHANSEY', None, ['SPLASH']), (30, 'CHANSEY', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0), ('move', 1), ('move', 0)], check=check_tailwind_doubles),
    'trick_room_doubles': dict(D, abilities=AB('SNORLAX', 'SLOWBRO', 'CHANSEY', 'JOLTEON'),
        party=[('SNORLAX', 25, None, ['SPLASH']), ('SLOWBRO', 20, None, ['TRICK_ROOM', 'SPLASH'])],
        trainer=[(50, 'CHANSEY', None, ['SPLASH']), (50, 'JOLTEON', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0), ('move', 0), ('move', 1)], check=check_trick_room_doubles),
    # the AI: a slower enemy starts Trick Room once; a slower one sets up a tailwind once
    'ai_trick_room': dict(S, abilities=AB('SLOWBRO', 'JOLTEON'),
        party=[('JOLTEON', 50, None, ['SPLASH'])], trainer=[(50, 'SLOWBRO', None, ['TRICK_ROOM', 'POUND'])],
        actions=[('move', 0)] * 3, check=lambda recs, v: check_ai_singles(recs, 'Trick Room')),
    'ai_no_trick_room': dict(S, abilities=AB('SLOWBRO', 'JOLTEON'),
        party=[('SLOWBRO', 50, None, ['SPLASH'])], trainer=[(50, 'JOLTEON', None, ['TRICK_ROOM', 'POUND'])],
        actions=[('move', 0)] * 3, check=lambda recs, v: check_ai_singles(recs, 'Trick Room', never=True)),
    'ai_tailwind': dict(S, abilities=AB('SLOWBRO', 'JOLTEON'),
        party=[('JOLTEON', 50, None, ['SPLASH'])], trainer=[(50, 'SLOWBRO', None, ['TAILWIND', 'POUND'])],
        actions=[('move', 0)] * 3, check=lambda recs, v: check_ai_singles(recs, 'Tailwind')),
    'ai_quick_guard': dict(S, abilities=AB('SLOWBRO', 'JOLTEON'),
        party=[('JOLTEON', 50, None, ['QUICK_ATTACK', 'SPLASH'])],
        trainer=[(50, 'SLOWBRO', None, ['QUICK_GUARD', 'POUND'])],
        actions=[('move', 1), ('move', 0), ('move', 0), ('move', 0)],
        check=lambda recs, v: check_ai_quick_guard(recs)),
})


def check_ai_singles(recs, name, never=False):
    p = []
    t = [' | '.join(r.get('log') or []) for r in recs[1:]]
    used = [f'used {name}' in x for x in t]
    if never:
        if any(used):
            p.append(f'the enemy used {name}: {used}')
    elif not used[0] or any(used[1:3]):
        p.append(f'the enemy used {name} on turns {used} (expected the first only)')
    return p


def check_ai_quick_guard(recs):
    p = []
    t = [' | '.join(r.get('log') or []) for r in recs[1:]]
    used = ['used Quick Guard' in x for x in t]
    if used[0]:
        p.append('the enemy used Quick Guard before seeing a priority move')
    if not any(used[2:]):
        p.append(f'the enemy never used Quick Guard after Quick Attack: {used}')
    return p


ALL = ['tailwind_singles', 'trick_room_singles', 'trick_room_twice', 'trick_room_priority', 'quick_guard',
       'quick_guard_singles', 'tailwind_doubles', 'trick_room_doubles', 'ai_trick_room', 'ai_no_trick_room',
       'ai_tailwind', 'ai_quick_guard']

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
