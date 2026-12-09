"""Rampage moves (Thrash, Petal Dance, Outrage, Uproar) no longer confuse the user when they
end, and Petal Dance and Uproar hit both foes (Dec 9, 2026; claude/rampage-moves.md).
    python3 test_rampage.py ROM.gbc ROM.sym STATE [case ...]
"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import test_doubles as td
from test_doubles import P2, E1, E2, turns
from test_support_moves import STOP, STOPPING, has, hasnt
from test_support_moves_2 import AB, texts

CONFUSED = 7  # SUBSTATUS_CONFUSED, in wPlayerSubStatus3 / wEnemySubStatus3


def check_no_confusion(move, who='', label='wPlayerSubStatus3'):
    """The rampage runs 2-3 turns, ends, and the user isn't confused; it can then pick again."""
    def f(recs, v):
        p = []
        t = texts(recs, v, True)
        all_text = ' | '.join(t)
        n = all_text.count(f'{who}Snorlax used {move}')
        if not (2 <= n <= 3 or who and n >= 2):  # the enemy has nothing else to use
            p.append(f'{move} used {n} times')
        hasnt(p, 'the battle', all_text, 'confused', 'hurt itself')
        for i, r in enumerate(recs):
            if 'end' not in r and v.live(r, label)[0] & 1 << CONFUSED:
                p.append(f'confused at menu {i + 1}')
        if label.startswith('wPlayer') and 'Snorlax used Splash' not in all_text:
            p.append('never got to choose Splash after the rampage')
        return p
    return f


def check_both_foes(move):
  def f(recs, v):
    """Every turn of the rampage hits both foes, never the partner."""
    p = []
    t = turns(recs, v)
    def hp(i, s):
        return v.hp(recs[i], s)
    idx = [i for i, _ in t]
    uses = 0
    for (a, text), b in zip(t, idx[1:]):
        n = text.count(f'Venusaur used {move}')  # the locked turns have no menu of their own
        uses += n
        d1, d2, dp = hp(a, E1) - hp(b, E1), hp(a, E2) - hp(b, E2), hp(a, P2) - hp(b, P2)
        if dp:
            p.append(f'the partner lost {dp} HP')
        if n and not (d1 > 0 and d2 > 0 and d1 % n == 0 and d2 % n == 0):
            p.append(f'{n} uses did {d1} and {d2} to the foes')
        if not n and (d1 or d2):
            p.append(f'damage without {move} ({d1}, {d2})')
    if uses < 2:  # the menu comes back after a rampage, and the next action starts another
        p.append(f'{move} used {uses} times')
    hasnt(p, 'the battle', ' | '.join(x for _, x in t), 'confused')
    return p
  return f


def check_petal_dance_one_left(recs, v):
    """One foe faints to the first hit; the rampage goes on against the other."""
    p = []
    txt = ' | '.join(x for _, x in turns(recs, v))
    has(p, 'the battle', txt, 'Enemy Rattata fainted')
    if txt.count('Venusaur used Petal Dance') < 2:
        p.append('the rampage stopped after the faint')
    hasnt(p, 'the battle', txt, 'confused', 'But it failed')
    return p


S = dict(cls='COOLTRAINERM', singles=True, result=STOP, fixed_damage=True)
D = dict(cls='COOLTRAINERM', result=STOP, fixed_damage=True)
def single(move):
    return dict(S, abilities=AB('SNORLAX', 'BLISSEY'),
                party=[('SNORLAX', 20, None, [move, 'SPLASH'])], trainer=[(100, 'BLISSEY', None, ['SPLASH'])],
                actions=[('move', 0)] + [('move', 1)] * 5, check=check_no_confusion(move.replace('_', ' ').title()))

td.CASES.update({
    'thrash': single('THRASH'),
    'outrage': single('OUTRAGE'),
    'uproar': single('UPROAR'),
    'petal_dance': single('PETAL_DANCE'),
    'enemy_thrash': dict(S, abilities=AB('BLISSEY', 'SNORLAX'),
        party=[('BLISSEY', 100, None, ['SPLASH'])], trainer=[(20, 'SNORLAX', None, ['THRASH'])],
        actions=[('move', 0)] * 6, check=check_no_confusion('Thrash', 'Enemy ', 'wEnemySubStatus3')),
    'petal_dance_doubles': dict(D, abilities=AB('VENUSAUR', 'SNORLAX', 'BLISSEY', 'CHANSEY'),
        party=[('VENUSAUR', 20, None, ['PETAL_DANCE', 'SPLASH']), ('SNORLAX', 50, None, ['SPLASH'])],
        trainer=[(100, 'BLISSEY', None, ['SPLASH']), (100, 'CHANSEY', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0)] + [('move', 1), ('move', 0)] * 4, check=check_both_foes('Petal Dance')),
    'uproar_doubles': dict(D, abilities=AB('VENUSAUR', 'SNORLAX', 'BLISSEY', 'CHANSEY'),
        party=[('VENUSAUR', 20, None, ['UPROAR', 'SPLASH']), ('SNORLAX', 50, None, ['SPLASH'])],
        trainer=[(100, 'BLISSEY', None, ['SPLASH']), (100, 'CHANSEY', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0)] + [('move', 1), ('move', 0)] * 4, check=check_both_foes('Uproar')),
    'petal_dance_one_left': dict(D, abilities=AB('VENUSAUR', 'SNORLAX', 'BLISSEY', 'RATTATA'),
        party=[('VENUSAUR', 25, None, ['PETAL_DANCE', 'SPLASH']), ('SNORLAX', 50, None, ['SPLASH'])],
        trainer=[(66, 'BLISSEY', None, ['SPLASH']), (3, 'RATTATA', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0)] + [('move', 1), ('move', 0)] * 4, check=check_petal_dance_one_left),
})

ALL = ['thrash', 'outrage', 'uproar', 'petal_dance', 'enemy_thrash', 'petal_dance_doubles', 'uproar_doubles', 'petal_dance_one_left']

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
