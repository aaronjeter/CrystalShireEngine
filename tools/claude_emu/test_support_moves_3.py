"""The cheap group of support moves (Dec 10, 2026; claude/support-moves-3.md): Coaching,
Aromatic Mist, Howl, Life Dew, Jungle Healing, Lucky Chant, Feint, Struggle Bug, Parting Shot,
Memento. Through test_doubles.py's runner:
    python3 test_support_moves_3.py ROM.gbc ROM.sym STATE [case ...]
"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import test_doubles as td
from test_doubles import turns, P1, P2, E1, E2
from test_support_moves import STOP, STOPPING, has, hasnt
from test_support_moves_2 import AB, texts
from test_terrain import w

# (the log has no "'s"; a three-line text shows up as two overlapping entries)
FAILED = 'But it failed!'


def levels(v, r, slot):
    """Attack, Defense, Speed, Sp. Atk, Sp. Def levels of a battler (7 = unchanged)."""
    return list(v.stat_levels(r, slot)[:5])


def check_doubles_boosts(recs, v):
    """Coaching, Aromatic Mist (on the ally) and Howl (user and partner)."""
    p = []
    t = turns(recs, v)
    has(p, 'turn 1 (Coaching)', t[0][1], 'Pidgeot Attack went up!', 'Pidgeot Defense went up!')
    has(p, 'turn 2 (Aromatic Mist)', t[1][1], 'Pidgeot Spcl.Def went up!')
    has(p, 'turn 3 (Howl)', t[2][1], 'Snorlax Attack went up!', 'Pidgeot Attack went up!')
    r = recs[t[3][0]]
    if levels(v, r, P2) != [9, 8, 7, 7, 8]:
        p.append(f'Pidgeot levels {levels(v, r, P2)} (expected [9, 8, 7, 7, 8])')
    if levels(v, r, P1) != [8, 7, 7, 7, 7]:
        p.append(f'Snorlax levels {levels(v, r, P1)} (expected [8, 7, 7, 7, 7])')
    if levels(v, r, E1) != [7] * 5 or levels(v, r, E2) != [7] * 5:
        p.append(f'the foes levels {levels(v, r, E1)} {levels(v, r, E2)}')
    return p


def check_singles_fail(*moves):
    def f(recs, v):
        p = []
        t = texts(recs, v, True)
        for i, m in enumerate(moves):
            has(p, f'turn {i + 1} ({m})', t[i], f'used {m}', FAILED)
        hasnt(p, 'the battle', ' | '.join(t), ' went up!')
        return p
    return f


def check_howl_singles(recs, v):
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 1', t[0], 'Snorlax Attack went up!')
    return p


def check_life_dew(recs, v):
    """Each of the two regains 1/4; at full HP it fails."""
    p = []
    t = turns(recs, v)
    r0, r1 = recs[t[0][0]], recs[t[1][0]]
    for slot, name in ((P1, 'Snorlax'), (P2, 'Pidgeot')):
        mx = v.get(r0, slot, 'wBattleMonMaxHP', n=2)
        mx = mx[0] << 8 | mx[1]
        a, b = v.hp(r0, slot), v.hp(r1, slot)
        if b != min(mx, a + mx // 4):
            p.append(f'{name}: {a} -> {b} of {mx}')
    has(p, 'turn 1', t[0][1], 'Snorlax regained health!', 'Pidgeot regained health!')
    has(p, 'turn 6 (both full)', t[5][1], FAILED)
    return p


def check_jungle(recs, v):
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 1', t[0], 'badly poisoned!')
    has(p, 'turn 2', t[1], 'used Jungle Heal', 'Snorlax status was cured!', 'Snorlax regained health!')
    return p


def check_chant(recs, v):
    """15 turns of Slash under a Lucky Chant kept up: no critical hit; a second use fails."""
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 1', t[0], 'is safe from critical hits!')
    has(p, 'turn 2 (again)', t[1], FAILED)
    has(p, 'turn 5', t[4], 'Lucky Chant wore off.')
    hasnt(p, 'the battle', ' | '.join(t), 'critical hit!')
    return p


def check_no_chant(recs, v):
    """The control: 15 turns of Slash without it land a critical hit."""
    p = []
    has(p, 'the battle', ' | '.join(texts(recs, v, True)), 'critical hit!')
    return p


def check_feint(recs, v):
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 1', t[0], 'used Protect', 'fell for the feint!')
    a, b = w(v, recs[0], 'wEnemyMonHP'), w(v, recs[1], 'wEnemyMonHP')
    if not b < a:
        p.append(f'Feint did no damage through Protect: {a} -> {b}')
    if 'used Feint' not in t[0] or t[0].find('used Protect') > t[0].find('used Feint'):
        p.append('Feint went before Protect')
    return p


def check_struggle_bug(recs, v):
    p = []
    t = turns(recs, v)
    has(p, 'turn 1', t[0][1], 'used Struggle Bug')
    r = recs[t[1][0]]
    got = [levels(v, r, E1)[3], levels(v, r, E2)[3]]
    if got != [6, 6]:
        p.append(f"the foes' Sp. Atk levels {got} (expected [6, 6])")
    return p


def check_parting_shot(recs, v):
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 1', t[0], 'Enemy Blissey Attack fell!', 'Enemy Blissey Spcl.Atk fell!', 'Go! Pidgeot!')
    return p


def check_memento(recs, v):
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 1', t[0], 'Attack sharply fell!', 'Spcl.Atk sharply fell!', 'Snorlax fainted!')
    return p


def check_memento_protect(recs, v):
    p = []
    t = texts(recs, v, True)
    hasnt(p, 'turn 1', t[0], 'Snorlax fainted!', 'sharply fell!')
    return p


def check_ai_coaching(recs, v):
    """The enemy aims Coaching at its partner."""
    p = []
    t = turns(recs, v)
    has(p, 'turn 1', t[0][1], 'Enemy Machamp used Coaching!', 'Enemy Raticate Attack went up!')
    hasnt(p, 'turn 1', t[0][1], FAILED)
    return p


def check_ai_never(*moves, at_most=0):
    """The enemy doesn't pick the listed moves (or one of them at most `at_most` times)."""
    def f(recs, v):
        p = []
        t = ' | '.join(texts(recs, v, True))
        for m in moves:
            n = t.count(f'Enemy Machamp used {m}!')
            if n > at_most:
                p.append(f'the enemy used {m} {n} time(s): {t}')
        if t.count('Enemy Machamp used ') < 4:
            p.append(f'fewer than four enemy moves: {t}')
        return p
    return f


def check_chant_doubles(recs, v):
    """Two foes Slash for 12 turns under a Lucky Chant renewed every 5: no critical hit on either."""
    p = []
    t = ' | '.join(texts(recs, v, False))
    has(p, 'the battle', t, 'is safe from critical hits!')
    hasnt(p, 'the battle', t, 'critical hit!')
    if t.count('Enemy Raticate used Slash!') < 12:
        p.append(f"fewer than 12 Slashes: {t.count('Enemy Raticate used Slash!')}")
    return p


def check_no_chant_doubles(recs, v):
    p = []
    has(p, 'the battle', ' | '.join(texts(recs, v, False)), 'critical hit!')
    return p


def chant_turns(chant, n=12):
    """n doubles turns: Pidgeot's Lucky Chant every 5 turns (with chant), else Splash; Snorlax
    Splash. Two Splash slots each, used in turn (Splash has 10 PP here)."""
    out = []
    for i in range(n):
        out += [('move', 0 if chant and i % 5 == 0 else 1 + i % 2), ('move', i % 2)]
    return out


def check_ai_uses(move, *after):
    """The enemy uses the move at least once, and it works (the texts after it)."""
    def f(recs, v):
        p = []
        t = ' | '.join(texts(recs, v, False))
        has(p, 'the battle', t, f'Enemy Machamp used {move}!', *after)
        i = t.find(f'Enemy Machamp used {move}!')
        if i >= 0 and t[i:i + 80].find(FAILED) >= 0:
            p.append(f'{move} failed: {t[i:i + 80]}')
        return p
    return f


S = dict(cls='COOLTRAINERM', singles=True, result=STOP, fixed_damage=True)
D = dict(cls='COOLTRAINERM', result=STOP, fixed_damage=True)
NOFIX = dict(cls='COOLTRAINERM', singles=True, result=STOP)  # (fixed damage also turns critical hits off)
SP = ['SPLASH']
FOES = [(30, 'BLISSEY', None, SP), (30, 'CHANSEY', None, SP)]
td.CASES.update({
    'doubles_boosts': dict(D, abilities=AB('SNORLAX', 'PIDGEOT', 'BLISSEY', 'CHANSEY'),
        party=[('SNORLAX', 50, None, ['COACHING', 'AROMATIC_MIST', 'HOWL', 'SPLASH']), ('PIDGEOT', 50, None, SP)],
        trainer=FOES, actions=[('move', 0, 2), ('move', 0), ('move', 1, 2), ('move', 0), ('move', 2), ('move', 0),
                               ('move', 3), ('move', 0)], check=check_doubles_boosts),
    'singles_fail': dict(S, abilities=AB('SNORLAX', 'BLISSEY'),
        party=[('SNORLAX', 50, None, ['COACHING', 'AROMATIC_MIST'])], trainer=[(30, 'BLISSEY', None, SP)],
        actions=[('move', 0), ('move', 1), ('move', 0)], check=check_singles_fail('Coaching', 'AromaticMist')),
    'howl_singles': dict(S, abilities=AB('SNORLAX', 'BLISSEY'),
        party=[('SNORLAX', 50, None, ['HOWL'])], trainer=[(30, 'BLISSEY', None, SP)],
        actions=[('move', 0), ('move', 0)], check=check_howl_singles),
    'life_dew': dict(D, abilities=AB('SNORLAX', 'PIDGEOT', 'BLISSEY', 'CHANSEY'), hp={0: 30, 1: 30},
        party=[('SNORLAX', 50, None, ['LIFE_DEW']), ('PIDGEOT', 50, None, SP)],
        trainer=FOES, actions=[('move', 0), ('move', 0)] * 7, check=check_life_dew),
    'jungle_healing': dict(S, abilities=AB('SNORLAX', 'BLISSEY'),
        setup=lambda g: g.poke_rom(g.rom_addr('BattleCommand_CheckHit'), [0xC9]),
        party=[('SNORLAX', 50, None, ['SPLASH', 'JUNGLE_HEALING'])], trainer=[(60, 'BLISSEY', None, ['TOXIC'])],
        actions=[('move', 0), ('move', 1), ('move', 0)], check=check_jungle),
    'lucky_chant': dict(NOFIX, abilities=AB('PIDGEOT', 'RATICATE'),
        party=[('PIDGEOT', 80, None, ['LUCKY_CHANT', 'SPLASH'])], trainer=[(20, 'RATICATE', None, ['SLASH'])],
        actions=([('move', 0), ('move', 0)] + [('move', 1)] * 3 + ([('move', 0)] + [('move', 1)] * 4) * 2 + [('move', 1)]),
        check=check_chant),
    'no_lucky_chant': dict(NOFIX, abilities=AB('PIDGEOT', 'RATICATE'),
        party=[('PIDGEOT', 80, None, ['LUCKY_CHANT', 'SPLASH'])], trainer=[(20, 'RATICATE', None, ['SLASH'])],
        actions=[('move', 1)] * 16, check=check_no_chant),
    'feint': dict(S, abilities=AB('SNORLAX', 'BLISSEY'),
        party=[('SNORLAX', 50, None, ['FEINT'])], trainer=[(100, 'BLISSEY', None, ['PROTECT'])],
        actions=[('move', 0), ('move', 0)], check=check_feint),
    'struggle_bug': dict(D, abilities=AB('SNORLAX', 'PIDGEOT', 'BLISSEY', 'CHANSEY'),
        party=[('SNORLAX', 50, None, ['STRUGGLE_BUG']), ('PIDGEOT', 50, None, SP)],
        trainer=FOES, actions=[('move', 0), ('move', 0)] * 2, check=check_struggle_bug),
    'parting_shot': dict(S, abilities=AB('SNORLAX', 'PIDGEOT', 'BLISSEY'),
        party=[('SNORLAX', 50, None, ['PARTING_SHOT']), ('PIDGEOT', 50, None, SP)], trainer=[(30, 'BLISSEY', None, SP)],
        actions=[('move', 0), ('move', 0)], check=check_parting_shot),
    'memento': dict(S, abilities=AB('SNORLAX', 'PIDGEOT', 'BLISSEY'),
        party=[('SNORLAX', 50, None, ['MEMENTO']), ('PIDGEOT', 50, None, SP)], trainer=[(30, 'BLISSEY', None, SP)],
        actions=[('move', 0), ('move', 0)], check=check_memento),
    'memento_protect': dict(S, abilities=AB('SNORLAX', 'PIDGEOT', 'BLISSEY'),
        party=[('SNORLAX', 50, None, ['MEMENTO']), ('PIDGEOT', 50, None, SP)], trainer=[(30, 'BLISSEY', None, ['PROTECT'])],
        actions=[('move', 0), ('move', 0)], check=check_memento_protect),
    'ai_coaching': dict(D, abilities=AB('SNORLAX', 'PIDGEOT', 'MACHAMP', 'RATICATE'),
        party=[('SNORLAX', 50, None, SP), ('PIDGEOT', 50, None, SP)],
        trainer=[(30, 'MACHAMP', None, ['COACHING']), (30, 'RATICATE', None, ['TACKLE'])],
        actions=[('move', 0), ('move', 0)] * 2, check=check_ai_coaching),
    'ai_singles': dict(S, abilities=AB('SNORLAX', 'MACHAMP'),
        party=[('SNORLAX', 50, None, SP)], trainer=[(50, 'MACHAMP', None, ['COACHING', 'AROMATIC_MIST', 'LIFE_DEW', 'TACKLE'])],
        actions=[('move', 0)] * 6, check=check_ai_never('Coaching', 'AromaticMist', 'Life Dew')),
    'ai_last_mon': dict(S, abilities=AB('SNORLAX', 'MACHAMP'), setup=lambda g: g.wr('wEnemyMonHP', [0, 10]),
        party=[('SNORLAX', 50, None, SP)], trainer=[(50, 'MACHAMP', None, ['MEMENTO', 'PARTING_SHOT', 'SPLASH'])],
        actions=[('move', 0)] * 6, check=check_ai_never('Memento', 'Parting Shot')),
    'ai_jungle_full': dict(S, abilities=AB('SNORLAX', 'MACHAMP'),
        party=[('SNORLAX', 50, None, SP)], trainer=[(50, 'MACHAMP', None, ['JUNGLE_HEALING', 'SPLASH'])],
        actions=[('move', 0)] * 6, check=check_ai_never('Jungle Heal')),
    'ai_howl_max': dict(S, abilities=AB('SNORLAX', 'MACHAMP'), setup=lambda g: g.wr('wEnemyAtkLevel', 13),
        party=[('SNORLAX', 50, None, SP)], trainer=[(50, 'MACHAMP', None, ['HOWL', 'SPLASH'])],
        actions=[('move', 0)] * 6, check=check_ai_never('Howl', at_most=1)),  # (the level is poked in after the first pick)
    'ai_lucky_chant': dict(S, abilities=AB('SNORLAX', 'MACHAMP'),
        party=[('SNORLAX', 50, None, SP)], trainer=[(50, 'MACHAMP', None, ['LUCKY_CHANT', 'TACKLE'])],
        actions=[('move', 0)] * 5, check=check_ai_never('Lucky Chant', at_most=1)),
    # doubles: Lucky Chant covers both of the user's side; the AI with a partner
    'lucky_chant_doubles': dict(cls='COOLTRAINERM', result=STOP, abilities=AB('PIDGEOT', 'SNORLAX', 'RATICATE', 'RATICATE'),
        party=[('PIDGEOT', 80, None, ['LUCKY_CHANT', 'SPLASH', 'SPLASH']), ('SNORLAX', 80, None, SP * 2)],
        trainer=[(20, 'RATICATE', None, ['SLASH']), (20, 'RATICATE', None, ['SLASH'])],
        actions=chant_turns(True), check=check_chant_doubles),
    'no_lucky_chant_doubles': dict(cls='COOLTRAINERM', result=STOP, abilities=AB('PIDGEOT', 'SNORLAX', 'RATICATE', 'RATICATE'),
        party=[('PIDGEOT', 80, None, ['LUCKY_CHANT', 'SPLASH', 'SPLASH']), ('SNORLAX', 80, None, SP * 2)],
        trainer=[(20, 'RATICATE', None, ['SLASH']), (20, 'RATICATE', None, ['SLASH'])],
        actions=chant_turns(False), check=check_no_chant_doubles),
    'ai_d_aromatic': dict(D, abilities=AB('SNORLAX', 'PIDGEOT', 'MACHAMP', 'RATICATE'),
        party=[('SNORLAX', 50, None, SP), ('PIDGEOT', 50, None, SP)],
        trainer=[(30, 'MACHAMP', None, ['AROMATIC_MIST']), (30, 'RATICATE', None, ['TACKLE'])],
        actions=[('move', 0), ('move', 0)] * 2, check=check_ai_uses('AromaticMist', 'Enemy Raticate Spcl.Def went up!')),
    'ai_d_howl': dict(D, abilities=AB('SNORLAX', 'PIDGEOT', 'MACHAMP', 'RATICATE'),
        party=[('SNORLAX', 50, None, SP), ('PIDGEOT', 50, None, SP)],
        trainer=[(70, 'MACHAMP', None, ['HOWL', 'SPLASH']), (70, 'RATICATE', None, SP)],  # (safe to set up)
        actions=[('move', 0), ('move', 0)] * 4, check=check_ai_uses('Howl', 'Enemy Raticate Attack went up!')),
    'ai_d_heal_full': dict(D, abilities=AB('SNORLAX', 'PIDGEOT', 'MACHAMP', 'RATICATE'),
        party=[('SNORLAX', 50, None, SP), ('PIDGEOT', 50, None, SP)],
        trainer=[(50, 'MACHAMP', None, ['LIFE_DEW', 'JUNGLE_HEALING', 'SPLASH']), (50, 'RATICATE', None, SP)],
        actions=[('move', 0), ('move', 0)] * 5, check=check_ai_never('Life Dew', 'Jungle Heal')),
    'ai_d_parting_no_bench': dict(D, abilities=AB('SNORLAX', 'PIDGEOT', 'MACHAMP', 'RATICATE'),
        party=[('SNORLAX', 50, None, SP), ('PIDGEOT', 50, None, SP)],
        trainer=[(50, 'MACHAMP', None, ['PARTING_SHOT', 'MEMENTO', 'SPLASH']), (50, 'RATICATE', None, SP)],
        actions=[('move', 0), ('move', 0)] * 5, check=check_ai_never('Parting Shot', 'Memento')),
    'ai_d_parting_bench': dict(D, abilities=AB('SNORLAX', 'PIDGEOT', 'MACHAMP', 'RATICATE', 'BLISSEY'),
        party=[('SNORLAX', 50, None, SP), ('PIDGEOT', 50, None, SP)],
        trainer=[(50, 'MACHAMP', None, ['PARTING_SHOT']), (50, 'RATICATE', None, SP), (50, 'BLISSEY', None, SP)],
        actions=[('move', 0), ('move', 0)] * 3, check=check_ai_uses('Parting Shot', 'Spcl.Atk fell!')),
    'ai_d_lucky_chant': dict(D, abilities=AB('SNORLAX', 'PIDGEOT', 'MACHAMP', 'RATICATE'),
        party=[('SNORLAX', 50, None, SP), ('PIDGEOT', 50, None, SP)],
        trainer=[(50, 'MACHAMP', None, ['LUCKY_CHANT', 'TACKLE']), (50, 'RATICATE', None, SP)],
        actions=[('move', 0), ('move', 0)] * 5, check=check_ai_never('Lucky Chant', at_most=1)),
})
ALL = ['doubles_boosts', 'singles_fail', 'howl_singles', 'life_dew', 'jungle_healing', 'lucky_chant', 'no_lucky_chant',
       'feint', 'struggle_bug', 'parting_shot', 'memento', 'memento_protect', 'ai_coaching',
       'ai_singles', 'ai_last_mon', 'ai_jungle_full', 'ai_howl_max', 'ai_lucky_chant',
       'lucky_chant_doubles', 'no_lucky_chant_doubles', 'ai_d_aromatic', 'ai_d_howl', 'ai_d_heal_full',
       'ai_d_parting_no_bench', 'ai_d_parting_bench', 'ai_d_lucky_chant']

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
