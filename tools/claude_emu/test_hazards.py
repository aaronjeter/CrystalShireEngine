"""Entry hazards (Dec 10, 2026; claude/hazards.md): Spikes in layers, Toxic Spikes, Stealth
Rock, Sticky Web, Heavy-Duty Boots, Rapid Spin, Defog, the AI. Through test_doubles.py's runner:
    python3 test_hazards.py ROM.gbc ROM.sym STATE [case ...]
"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import test_doubles as td
from test_support_moves import STOP, STOPPING, has, hasnt
from test_support_moves_2 import AB, texts
from test_terrain import w, used, check_ai_never

# (the log has no "'s", and a three-line text shows up as two overlapping entries)
SPIKES, ROCKS, WEB = ' hurt by Spikes!', ' hurt by stones!', 'was caught in a Sticky Web!'


def hp_part(p, what, v, r, num, den):
    """The player's battler is at max HP less max * num // den (at least 1 a part)."""
    hp, mx = w(v, r, 'wBattleMonHP'), w(v, r, 'wBattleMonMaxHP')
    if hp != mx - max(1, mx * num // den):
        p.append(f'{what}: {hp}/{mx}, expected {num}/{den} lost')


def check_layers(recs, v):
    """1, 2, 3 layers: 1/8, 1/6, 1/4; a fourth Spikes fails."""
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 1', t[0], 'Spikes scattered')
    has(p, 'turn 2', t[1], 'Blissey' + SPIKES, 'Spikes scattered')
    hp_part(p, 'Blissey on 1 layer', v, recs[2], 1, 8)
    has(p, 'turn 3', t[2], 'Snorlax' + SPIKES, 'Spikes scattered')
    hp_part(p, 'Snorlax on 2 layers', v, recs[3], 1, 6)
    has(p, 'turn 4', t[3], 'But it failed!')
    hasnt(p, 'turn 4 (Pidgeot flies)', t[3], 'Pidgeot' + SPIKES)
    has(p, 'turn 5', t[4], 'Machamp' + SPIKES)
    hp_part(p, 'Machamp on 3 layers', v, recs[5], 1, 4)
    return p


def check_rock(recs, v):
    """Stealth Rock: 1/8 for a Normal type, 1/4 for a Flying type, 1/16 for a Fighting type."""
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 1', t[0], 'Pointed stones float around')
    has(p, 'turn 2', t[1], 'Pidgeot' + ROCKS, 'But it failed!')
    hp_part(p, 'Pidgeot', v, recs[2], 1, 4)
    has(p, 'turn 3', t[2], 'Machamp' + ROCKS)
    hp_part(p, 'Machamp', v, recs[3], 1, 16)
    has(p, 'turn 4', t[3], 'Snorlax' + ROCKS)
    hp_part(p, 'Snorlax', v, recs[4], 1, 8)
    return p


def check_toxic(recs, v):
    """One layer poisons, two poison badly, a Poison type takes them away; not a Flying type."""
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 1', t[0], 'Poison spikes scattered around')
    has(p, 'turn 2', t[1], 'Blissey was poisoned!')
    has(p, 'turn 3', t[2], 'Snorlax badly poisoned!')
    hasnt(p, 'turn 4 (Pidgeot flies)', t[3], 'poisoned!')
    has(p, 'turn 5', t[4], 'absorbed the Toxic Spikes!')
    has(p, 'turn 6 (one new layer)', t[5], 'Machamp was poisoned!')
    return p


def check_web(recs, v):
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 1', t[0], 'A sticky web spread around')
    has(p, 'turn 2', t[1], WEB, 'Blissey Speed fell!')
    hasnt(p, 'turn 3 (Pidgeot flies)', t[2], WEB)
    return p


def check_none(who, *words):
    def f(recs, v):
        p = []
        t = texts(recs, v, True)
        hasnt(p, 'turn 2', t[1], *[f'{who}{x}' for x in words])
        hp, mx = w(v, recs[2], 'wBattleMonHP'), w(v, recs[2], 'wBattleMonMaxHP')
        if hp != mx:
            p.append(f'{who}: {hp}/{mx}')
        return p
    return f


def check_spin(recs, v):
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 2', t[1], 'Speed went up!', 'blew away the hazards!')
    has(p, 'turn 3', t[2], 'Blissey' + SPIKES)
    hp_part(p, 'Blissey on the one new layer', v, recs[3], 1, 8)
    return p


def check_defog(recs, v):
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 2', t[1], 'The hazards were blown away!', 'Enemy Shuckle Evasion fell!')
    return p


def check_defog_screens(recs, v):
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 2', t[1], 'side lost its barriers!')
    hasnt(p, 'turn 2', t[1], 'The hazards were blown away!')
    return p


def check_defog_protect(recs, v):
    """A protected target stops Defog: nothing is cleared and its evasion stays."""
    p = []
    t = texts(recs, v, True)
    if t[0].count('Protected itself!') != 2:  # Protect's own text, then the blocked Defog's
        p.append('turn 1: Defog was not blocked: ' + t[0])
    hasnt(p, 'turn 1', t[0], 'The hazards were blown away!', 'Evasion fell!')
    return p


def check_enemy_enters(recs, v):
    """The enemy's next Pokemon comes in on the player's Stealth Rock and Spikes."""
    p = []
    t = ' | '.join(texts(recs, v, True))
    has(p, 'the battle', t, 'Enemy Blissey' + ROCKS, 'Enemy Blissey' + SPIKES)
    r = [x for x in recs if 'end' not in x][-1]
    hp, mx = w(v, r, 'wEnemyMonHP'), w(v, r, 'wEnemyMonMaxHP')
    if hp != mx - mx // 8 - mx // 8:
        p.append(f'Enemy Blissey: {hp}/{mx}')
    return p


def check_doubles(recs, v):
    p = []
    t = ' | '.join(x for _, x in td.turns(recs, v))
    has(p, 'the battle', t, 'Spikes scattered', 'Blissey' + SPIKES)
    hasnt(p, 'the battle', t, 'Pidgeot' + SPIKES)
    return p


S = dict(cls='COOLTRAINERM', singles=True, result=STOP, fixed_damage=True)
SP = ['SPLASH']
td.CASES.update({
    'layers': dict(S, abilities=AB('SNORLAX', 'BLISSEY', 'PIDGEOT', 'MACHAMP', 'SHUCKLE'),
        party=[('SNORLAX', 50, None, SP), ('BLISSEY', 50, None, SP), ('PIDGEOT', 50, None, SP), ('MACHAMP', 50, None, SP)],
        trainer=[(30, 'SHUCKLE', None, ['SPIKES'])],
        actions=[('move', 0), ('switch', 1), ('switch', 0), ('switch', 2), ('switch', 3), ('move', 0)], check=check_layers),
    'stealth_rock': dict(S, abilities=AB('SNORLAX', 'PIDGEOT', 'MACHAMP', 'SHUCKLE'),
        party=[('SNORLAX', 50, None, SP), ('PIDGEOT', 50, None, SP), ('MACHAMP', 50, None, SP)],
        trainer=[(30, 'SHUCKLE', None, ['STEALTH_ROCK'])],
        actions=[('move', 0), ('switch', 1), ('switch', 2), ('switch', 0), ('move', 0)], check=check_rock),
    'toxic_spikes': dict(S, abilities=AB('SNORLAX', 'BLISSEY', 'PIDGEOT', 'ARBOK', 'SHUCKLE'),
        party=[('SNORLAX', 50, None, SP), ('BLISSEY', 50, None, SP), ('PIDGEOT', 50, None, SP), ('ARBOK', 50, None, SP),
               ('MACHAMP', 50, None, SP)],
        trainer=[(30, 'SHUCKLE', None, ['TOXIC_SPIKES'])],
        actions=[('move', 0), ('switch', 1), ('switch', 0), ('switch', 2), ('switch', 3), ('switch', 4), ('move', 0)],
        check=check_toxic),
    'sticky_web': dict(S, abilities=AB('SNORLAX', 'BLISSEY', 'PIDGEOT', 'SHUCKLE'),
        party=[('SNORLAX', 50, None, SP), ('BLISSEY', 50, None, SP), ('PIDGEOT', 50, None, SP)],
        trainer=[(30, 'SHUCKLE', None, ['STICKY_WEB'])],
        actions=[('move', 0), ('switch', 1), ('switch', 2), ('move', 0)], check=check_web),
    'boots': dict(S, abilities=AB('SNORLAX', 'BLISSEY', 'SHUCKLE'),
        party=[('SNORLAX', 50, None, SP), ('BLISSEY', 50, 'HEAVY_BOOTS', SP)],
        trainer=[(30, 'SHUCKLE', None, ['STEALTH_ROCK'])],
        actions=[('move', 0), ('switch', 1), ('move', 0)], check=check_none('Blissey', ROCKS)),
    'magic_guard': dict(S, abilities=AB('SNORLAX', 'SHUCKLE', BLISSEY='ABILITY_MAGIC_GUARD'),
        party=[('SNORLAX', 50, None, SP), ('BLISSEY', 50, None, SP)],
        trainer=[(30, 'SHUCKLE', None, ['STEALTH_ROCK'])],
        actions=[('move', 0), ('switch', 1), ('move', 0)], check=check_none('Blissey', ROCKS)),
    'rapid_spin': dict(S, abilities=AB('SNORLAX', 'BLISSEY', 'SHUCKLE'),
        party=[('SNORLAX', 50, None, ['SPLASH', 'RAPID_SPIN']), ('BLISSEY', 50, None, SP)],
        trainer=[(30, 'SHUCKLE', None, ['SPIKES'])],
        actions=[('move', 0), ('move', 1), ('switch', 1), ('move', 0)], check=check_spin),
    'defog': dict(S, abilities=AB('SNORLAX', 'BLISSEY', 'SHUCKLE'),
        party=[('SNORLAX', 50, None, ['SPLASH', 'DEFOG']), ('BLISSEY', 50, None, SP)],
        trainer=[(30, 'SHUCKLE', None, ['STEALTH_ROCK'])],
        actions=[('move', 0), ('move', 1), ('move', 0)], check=check_defog),
    'defog_screens': dict(S, abilities=AB('SNORLAX', 'SHUCKLE'),
        party=[('SNORLAX', 50, None, ['SPLASH', 'DEFOG'])], trainer=[(30, 'SHUCKLE', None, ['REFLECT'])],
        actions=[('move', 0), ('move', 1), ('move', 0)], check=check_defog_screens),
    'defog_protect': dict(S, abilities=AB('SNORLAX', 'SHUCKLE'), setup=lambda g: g.wr('wSideHazards', 1),
        party=[('SNORLAX', 50, None, ['DEFOG', 'SPLASH'])], trainer=[(30, 'SHUCKLE', None, ['PROTECT'])],
        actions=[('move', 0), ('move', 1), ('move', 1)], check=check_defog_protect),
    'enemy_enters': dict(cls='COOLTRAINERM', singles=True, result=STOP, abilities=AB('SNORLAX', 'RATTATA', 'BLISSEY'),
        party=[('SNORLAX', 80, None, ['STEALTH_ROCK', 'SPIKES', 'BODY_SLAM', 'SPLASH'])],
        trainer=[(5, 'RATTATA', None, SP), (30, 'BLISSEY', None, SP)],
        actions=[('move', 0), ('move', 1), ('move', 2), ('move', 3), ('move', 3)], check=check_enemy_enters),
    'doubles': dict(cls='COOLTRAINERM', result=STOP, fixed_damage=True,
        abilities=AB('SNORLAX', 'PIDGEOT', 'BLISSEY', 'SHUCKLE'),
        party=[('SNORLAX', 50, None, SP), ('PIDGEOT', 50, None, SP), ('BLISSEY', 50, None, SP)],
        trainer=[(30, 'SHUCKLE', None, ['SPIKES']), (30, 'SHUCKLE', None, ['SPIKES'])],
        actions=[('move', 0), ('move', 0), ('switch', 2), ('move', 0), ('move', 0), ('move', 0)], check=check_doubles),
    'ai_last_mon': dict(S, abilities=AB('SNORLAX', 'SHUCKLE'),
        party=[('SNORLAX', 50, None, SP)], trainer=[(30, 'SHUCKLE', None, ['SPIKES', 'TACKLE'])],
        actions=[('move', 0)] * 5, check=check_ai_never('Spikes')),
})
ALL = ['layers', 'stealth_rock', 'toxic_spikes', 'sticky_web', 'boots', 'magic_guard', 'rapid_spin', 'defog',
       'defog_screens', 'defog_protect', 'enemy_enters', 'doubles', 'ai_last_mon']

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
