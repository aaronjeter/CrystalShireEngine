"""Terrains (Dec 9, 2026; claude/terrains.md): the four Terrain moves, their effects on the
ground, the Surge abilities, Nature Power, the AI. Runs through test_doubles.py's runner:
    python3 test_terrain.py ROM.gbc ROM.sym STATE [case ...]
"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import test_doubles as td
from test_doubles import turns
from test_support_moves import STOP, STOPPING, has, hasnt
from test_support_moves_2 import AB, texts

PROTECTS = 'protects'


def w(v, r, label):
    m = v.live(r, label, 2)
    return m[0] << 8 | m[1]


def lost(recs, v, label):
    h = [w(v, r, label) for r in recs if 'end' not in r]
    return [a - b for a, b in zip(h, h[1:])]


def ratio(p, what, a, b, lo, hi):
    if not (a > 0 and lo <= b * 100 // a <= hi):
        p.append(f'{what}: {a} -> {b}')


def check_electric(recs, v):
    """Thunderbolt x1.3 from a user on the ground; 5 turns with the one it starts; a second
    Electric Terrain fails."""
    p = []
    t = texts(recs, v, True)
    d = lost(recs, v, 'wEnemyMonHP')
    has(p, 'turn 2', t[1], 'Snorlax used Elec Terrain', 'Electricity runs across the field!')
    has(p, 'turn 4', t[3], 'Elec Terrain', 'But it failed')
    has(p, 'turn 6', t[5], 'The electricity left the field.')
    hasnt(p, 'turns 2-5', ' | '.join(t[1:5]), 'left the field')
    ratio(p, 'Thunderbolt without and with the terrain', d[0], d[2], 125, 135)
    if d[6] != d[0]:
        p.append(f'Thunderbolt after the terrain: {d[6]} (before: {d[0]})')
    return p


def check_no_sleep(recs, v):
    p = []
    t = texts(recs, v, True)
    has(p, 'turn 1', t[0], 'Electricity runs', 'Enemy Parasect used Spore', PROTECTS + ' Snorlax!')
    has(p, 'turn 2', t[1], 'Snorlax used Rest', 'But it failed')
    hasnt(p, 'the battle', ' | '.join(t), 'fell asleep', 'went to sleep')
    return p


def check_flying_sleeps(recs, v):
    p = []
    t = ' | '.join(texts(recs, v, True))
    has(p, 'the battle', t, 'Electricity runs', 'Pidgeot fell asleep!')
    hasnt(p, 'the battle', t, PROTECTS)
    return p


def check_grassy(recs, v):
    """Grassy Terrain heals a battler on the ground 1/16 a turn and halves Earthquake."""
    p = []
    t = texts(recs, v, True)
    d = lost(recs, v, 'wBattleMonHP')
    heal = w(v, recs[0], 'wBattleMonMaxHP') // 16
    has(p, 'turn 2', t[1], 'Grass grew to cover the field!', 'The grass heals Snorlax!')
    hasnt(p, 'turn 1', t[0], 'The grass heals')
    hasnt(p, 'the battle', ' | '.join(t), 'heals Enemy')  # the foe is at full HP
    quake = d[2] + heal
    ratio(p, f'Earthquake without and with the terrain (heal {heal})', d[0], quake, 45, 55)
    return p


def check_boost(move, word):
    def f(recs, v):
        p = []
        d = lost(recs, v, 'wEnemyMonHP')
        has(p, 'turn 2', texts(recs, v, True)[1], word)
        ratio(p, f'{move} without and with the terrain', d[0], d[2], 125, 135)
        return p
    return f


def check_misty_status(move):
    def f(recs, v):
        p = []
        t = texts(recs, v, True)
        has(p, 'turn 1', t[0], 'Mist swirled around the field!', f'Enemy Blissey used {move}', PROTECTS + ' Snorlax!')
        hasnt(p, 'the battle', ' | '.join(t), 'poisoned', 'confused', 'paralyzed')
        if v.live(recs[1], 'wBattleMonStatus')[0]:
            p.append('the player has a status')
        return p
    return f


def check_misty_dragon(recs, v):
    p = []
    d = lost(recs, v, 'wBattleMonHP')
    ratio(p, 'DragonBreath without and with the terrain', d[0], d[2], 45, 55)
    hasnt(p, 'turns 3 on', ' | '.join(texts(recs, v, True)[2:]), 'paralyzed')
    return p


def check_psychic(recs, v):
    p = []
    t = texts(recs, v, True)
    d = lost(recs, v, 'wEnemyMonHP')
    mine = lost(recs, v, 'wBattleMonHP')
    has(p, 'turn 2', t[1], 'The field got weird!')
    has(p, 'turn 3', t[2], 'Enemy Snorlax used Quick Attack', PROTECTS + ' Snorlax!')
    if not mine[0] or mine[2]:
        p.append(f'Quick Attack damage by turn: {mine}')
    ratio(p, 'Psychic without and with the terrain', d[0], d[2], 125, 135)
    return p


def check_psychic_flying(recs, v):
    p = []
    mine = lost(recs, v, 'wBattleMonHP')
    hasnt(p, 'the battle', ' | '.join(texts(recs, v, True)), PROTECTS)
    if not (mine[1] and mine[2]):
        p.append(f'Quick Attack damage by turn: {mine}')
    return p


def check_surge(recs, v):
    """Misty Surge: the terrain is up from the start, for 5 turns."""
    p = []
    t = texts(recs, v, True)
    has(p, 'the start', ' | '.join(recs[0].get('log') or []) + ' | ' + t[0], 'Mist swirled around the field!')
    has(p, 'turn 1', t[0], 'Enemy Blissey used Toxic', PROTECTS + ' Snorlax!')
    has(p, 'turn 5', t[4], 'The mist disappeared.')
    has(p, 'turn 6', t[5], 'badly poisoned')
    return p


def check_nature_power(recs, v):
    """Grass against Pidgeot is x0.5; Electric on Electric Terrain is x2, and x1.3."""
    p = []
    d = lost(recs, v, 'wEnemyMonHP')
    if not (d[0] > 0 and 480 <= d[2] * 100 // d[0] <= 560):
        p.append(f'Nature Power before and on Electric Terrain: {d}')
    return p


def check_doubles_grassy(recs, v):
    p = []
    t = [x for _, x in turns(recs, v)]
    has(p, 'turn 1', t[0], 'Grass grew to cover the field!', 'The grass heals Snorlax!')
    hasnt(p, 'the battle', ' | '.join(t), 'heals Pidgeot')
    return p


def used(recs, name):
    return [f'used {name}' in ' | '.join(r.get('log') or []) for r in recs[1:]]


def check_ai_uses(recs, v):
    u = used(recs, 'Elec Terrain')
    return [] if u[:4] == [True, False, False, False] else [f'Elec Terrain on turns {u}']


def check_ai_never(name):
    def f(recs, v):
        u = used(recs, name)
        return [f'{name} on turns {u}'] if any(u[:4]) else []
    return f


def check_hidden_surge(text, want=True):
    """A Surge from the species' own hidden slot (no ability poked in): the terrain at the start."""
    def f(recs, v):
        p = []
        start = ' | '.join(recs[0].get('log') or []) + ' | ' + texts(recs, v, True)[0]
        (has if want else hasnt)(p, 'the start', start, text)
        return p
    return f


S = dict(cls='COOLTRAINERM', singles=True, result=STOP, fixed_damage=True)
HIT = dict(setup=lambda g: g.poke_rom(g.rom_addr('BattleCommand_CheckHit'), [0xC9]))
SPLASH = ('move', 2)
td.CASES.update({
    'electric': dict(S, abilities=AB('SNORLAX'),
        party=[('SNORLAX', 100, None, ['THUNDERBOLT', 'ELECTRIC_TERRAIN', 'SPLASH'])], trainer=[(100, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 1), ('move', 0), ('move', 1), SPLASH, SPLASH, ('move', 0), SPLASH], check=check_electric),
    'electric_no_sleep': dict(S, **HIT, abilities=AB('SNORLAX', 'PARASECT'), hp={0: 30},
        party=[('SNORLAX', 50, None, ['ELECTRIC_TERRAIN', 'REST', 'SPLASH'])], trainer=[(20, 'PARASECT', None, ['SPORE'])],
        actions=[('move', 0), ('move', 1), SPLASH], check=check_no_sleep),
    'electric_flying_sleeps': dict(S, **HIT, abilities=AB('PIDGEOT', 'PARASECT'),
        party=[('PIDGEOT', 50, None, ['ELECTRIC_TERRAIN', 'SPLASH'])], trainer=[(20, 'PARASECT', None, ['SPORE'])],
        actions=[('move', 0), ('move', 1), ('move', 1)], check=check_flying_sleeps),
    'grassy': dict(S, abilities=AB('SNORLAX', 'RHYDON'), hp={0: 100},
        party=[('SNORLAX', 80, None, ['SPLASH', 'GRASSY_TERRAIN'])], trainer=[(40, 'RHYDON', None, ['EARTHQUAKE'])],
        actions=[('move', 0), ('move', 1), ('move', 0), ('move', 0)], check=check_grassy),
    'grassy_boost': dict(S, abilities=AB('SNORLAX', 'LUGIA'),
        party=[('SNORLAX', 100, None, ['MAGICAL_LEAF', 'GRASSY_TERRAIN'])], trainer=[(100, 'LUGIA', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 1), ('move', 0), ('move', 0)], check=check_boost('Magical Leaf', 'Grass grew')),
    'misty_toxic': dict(S, **HIT, abilities=AB('SNORLAX', 'BLISSEY'),
        party=[('SNORLAX', 50, None, ['MISTY_TERRAIN', 'SPLASH'])], trainer=[(20, 'BLISSEY', None, ['TOXIC'])],
        actions=[('move', 0), ('move', 1), ('move', 1)], check=check_misty_status('Toxic')),
    'misty_confuse': dict(S, **HIT, abilities=AB('SNORLAX', 'BLISSEY'),
        party=[('SNORLAX', 50, None, ['MISTY_TERRAIN', 'SPLASH'])], trainer=[(20, 'BLISSEY', None, ['CONFUSE_RAY'])],
        actions=[('move', 0), ('move', 1), ('move', 1)], check=check_misty_status('Confuse Ray')),
    'misty_paralyze': dict(S, **HIT, abilities=AB('SNORLAX', 'BLISSEY'),
        party=[('SNORLAX', 50, None, ['MISTY_TERRAIN', 'SPLASH'])], trainer=[(20, 'BLISSEY', None, ['THUNDER_WAVE'])],
        actions=[('move', 0), ('move', 1), ('move', 1)], check=check_misty_status('Thunder Wave')),
    'misty_dragon': dict(S, abilities=AB('SNORLAX', 'DRAGONAIR'),
        party=[('SNORLAX', 80, None, ['SPLASH', 'MISTY_TERRAIN'])], trainer=[(50, 'DRAGONAIR', None, ['DRAGONBREATH'])],
        actions=[('move', 0), ('move', 1), ('move', 0), ('move', 0)], check=check_misty_dragon),
    'psychic': dict(S, abilities=AB('SNORLAX'),
        party=[('SNORLAX', 100, None, ['CONFUSION', 'PSYCHIC_TERRAIN', 'SPLASH'])], trainer=[(100, 'SNORLAX', None, ['QUICK_ATTACK'])],
        actions=[('move', 0), ('move', 1), ('move', 0), SPLASH], check=check_psychic),
    'psychic_flying': dict(S, abilities=AB('PIDGEOT', 'BLISSEY'),
        party=[('PIDGEOT', 80, None, ['PSYCHIC_TERRAIN', 'SPLASH'])], trainer=[(20, 'BLISSEY', None, ['QUICK_ATTACK'])],
        actions=[('move', 0), ('move', 1), ('move', 1), ('move', 1)], check=check_psychic_flying),
    'misty_surge': dict(S, **HIT, abilities=AB('BLISSEY', SNORLAX='ABILITY_MISTY_SURGE'),
        party=[('SNORLAX', 50, None, ['SPLASH'])], trainer=[(20, 'BLISSEY', None, ['TOXIC'])],
        actions=[('move', 0)] * 7, check=check_surge),
    # the Surges given to hidden slots in the move distribution, from the species' own data
    'hidden_electric_surge': dict(S, abilities=AB('BLISSEY'), ability_slots={0: 'ABILITY_SLOT_HIDDEN'},
        party=[('MANECTRIC', 50, None, ['SPLASH'])], trainer=[(20, 'BLISSEY', None, ['SPLASH'])],
        actions=[('move', 0)] * 2, check=check_hidden_surge('Electricity runs')),
    'hidden_grassy_surge': dict(S, abilities=AB('BLISSEY'), ability_slots={0: 'ABILITY_SLOT_HIDDEN'},
        party=[('MEGANIUM', 50, None, ['SPLASH'])], trainer=[(20, 'BLISSEY', None, ['SPLASH'])],
        actions=[('move', 0)] * 2, check=check_hidden_surge('Grass grew to')),
    'hidden_misty_surge': dict(S, abilities=AB('BLISSEY'), ability_slots={0: 'ABILITY_SLOT_HIDDEN'},
        party=[('PRIMARINA', 50, None, ['SPLASH'])], trainer=[(20, 'BLISSEY', None, ['SPLASH'])],
        actions=[('move', 0)] * 2, check=check_hidden_surge('Mist swirled')),
    'hidden_psychic_surge': dict(S, abilities=AB('BLISSEY'), ability_slots={0: 'ABILITY_SLOT_HIDDEN'},
        party=[('GRUMPIG', 50, None, ['SPLASH'])], trainer=[(20, 'BLISSEY', None, ['SPLASH'])],
        actions=[('move', 0)] * 2, check=check_hidden_surge('The field got')),
    'slot1_no_surge': dict(S, abilities=AB('BLISSEY'), ability_slots={0: 'ABILITY_SLOT_1'},
        party=[('MANECTRIC', 50, None, ['SPLASH'])], trainer=[(20, 'BLISSEY', None, ['SPLASH'])],
        actions=[('move', 0)] * 2, check=check_hidden_surge('Electricity runs', want=False)),
    'nature_power': dict(S, abilities=AB('SNORLAX', 'PIDGEOT'),
        party=[('SNORLAX', 40, None, ['NATURE_POWER', 'ELECTRIC_TERRAIN'])], trainer=[(100, 'PIDGEOT', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 1), ('move', 0), ('move', 0)], check=check_nature_power),
    'doubles_grassy': dict(cls='COOLTRAINERM', result=STOP, fixed_damage=True, hp={0: 30, 1: 30},
        abilities=AB('SNORLAX', 'PIDGEOT', 'BLISSEY', 'CHANSEY'),
        party=[('SNORLAX', 50, None, ['GRASSY_TERRAIN', 'SPLASH']), ('PIDGEOT', 50, None, ['SPLASH'])],
        trainer=[(30, 'BLISSEY', None, ['SPLASH']), (30, 'CHANSEY', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0), ('move', 1), ('move', 0), ('move', 1), ('move', 0)], check=check_doubles_grassy),
    'pictures': dict(S, abilities=AB('SNORLAX', 'BLISSEY'),  # for screenshots of the move menu's pictures
        party=[('SNORLAX', 50, None, ['GRASSY_TERRAIN', 'RAIN_DANCE', 'SPLASH', 'PSYCHIC_TERRAIN'])], trainer=[(100, 'BLISSEY', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 1), ('move', 3), SPLASH], check=lambda recs, v: []),
    'pictures_doubles': dict(cls='COOLTRAINERM', result=STOP, abilities=AB('SNORLAX', 'PIDGEOT', 'BLISSEY', 'CHANSEY'),
        party=[('SNORLAX', 50, None, ['MISTY_TERRAIN', 'SUNNY_DAY', 'SPLASH']), ('PIDGEOT', 50, None, ['SPLASH', 'ELECTRIC_TERRAIN'])],
        trainer=[(30, 'BLISSEY', None, ['SPLASH']), (30, 'CHANSEY', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0), ('move', 1), ('move', 0), ('move', 2), ('move', 1), ('move', 2), ('move', 0)], check=lambda recs, v: []),
    'ai_uses': dict(S, abilities=AB('SNORLAX', 'RAICHU'),
        party=[('SNORLAX', 50, None, ['SPLASH'])], trainer=[(30, 'RAICHU', None, ['ELECTRIC_TERRAIN', 'SPLASH'])],
        actions=[('move', 0)] * 5, check=check_ai_uses),
    'ai_no_use': dict(S, abilities=AB('SNORLAX', 'BLISSEY'),
        party=[('SNORLAX', 50, None, ['SPLASH'])], trainer=[(30, 'BLISSEY', None, ['ELECTRIC_TERRAIN', 'TACKLE'])],
        actions=[('move', 0)] * 5, check=check_ai_never('Elec Terrain')),
    'ai_status_blocked': dict(S, abilities=AB('BLISSEY', SNORLAX='ABILITY_MISTY_SURGE'),
        party=[('SNORLAX', 50, None, ['SPLASH'])], trainer=[(30, 'BLISSEY', None, ['THUNDER_WAVE', 'TACKLE'])],
        actions=[('move', 0)] * 5, check=check_ai_never('Thunder Wave')),
    'ai_no_priority': dict(S, abilities=AB('RATICATE', SNORLAX='ABILITY_PSYCHIC_SURGE'),
        party=[('SNORLAX', 50, None, ['SPLASH'])], trainer=[(30, 'RATICATE', None, ['QUICK_ATTACK', 'TACKLE'])],
        actions=[('move', 0)] * 5, check=check_ai_never('Quick Attack')),
})

ALL = ['electric', 'electric_no_sleep', 'electric_flying_sleeps', 'grassy', 'grassy_boost', 'misty_toxic',
       'misty_confuse', 'misty_paralyze', 'misty_dragon', 'psychic', 'psychic_flying', 'misty_surge',
       'nature_power', 'doubles_grassy', 'ai_uses', 'ai_no_use', 'ai_status_blocked', 'ai_no_priority',
       'hidden_electric_surge', 'hidden_grassy_surge', 'hidden_misty_surge', 'hidden_psychic_surge', 'slot1_no_surge']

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
