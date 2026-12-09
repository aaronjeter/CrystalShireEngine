"""Ally hits and ally targets in double battles (Dec 8, 2026; claude/ally-hits.md): the moves
that hit everyone else (Earthquake, Surf...) hit the user's partner too, and a single-target
move can be aimed at the partner. Runs through test_doubles.py's runner:
    python3 test_ally_hits.py ROM.gbc ROM.sym STATE [case ...]
"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import test_doubles as td
import test_support_moves as ts
from test_doubles import P1, P2, E1, E2, WIN, LOSE, turns
from test_support_moves import STOP, STOPPING, all_text, has, hasnt, max_hp

NO = 'NO_ABILITY'


def AB(*species, **named):
    d = {s: NO for s in species}
    d.update(named)
    return d


def drops(recs, v, a, b):
    return {s: v.hp(recs[a], s) - v.hp(recs[b], s) for s in (P1, P2, E1, E2)}


def check_earthquake(recs, v):
    """Turn 1: P1's Earthquake hits E1, E2 and P2 (x0.75 each). Turn 2 (E1 has fainted... not
    here): the same again; the damage to each is the same both turns."""
    p = []
    t = turns(recs, v)
    (i1, txt1), (i2, txt2), (i3, _) = t[:3]
    d1, d2 = drops(recs, v, i1, i2), drops(recs, v, i2, i3)
    for s, n in ((P2, 'the ally'), (E1, 'E1'), (E2, 'E2')):
        if d1[s] <= 0:
            p.append(f'turn 1: Earthquake did {d1[s]} to {n}')
    if d1[P1] != 0:
        p.append(f'turn 1: the user lost {d1[P1]} HP')
    if txt1.count('used Earthquake') != 1:
        p.append(f'turn 1: "used Earthquake" {txt1.count("used Earthquake")} times: {txt1}')
    hasnt(p, 'turn 1', txt1, 'Enemy Snorlax fainted', 'affect Snorlax')
    return p


def t3(recs, v):
    t = turns(recs, v)
    return [i for i, _ in t], [x for _, x in t]


def check_no_ally_damage(word=None, foes=True):
    def f(recs, v):
        p = []
        idx, txt = t3(recs, v)
        d = drops(recs, v, idx[0], idx[1])
        if d[P2] != 0:
            p.append(f'the ally lost {d[P2]} HP')
        if foes and not (d[E1] > 0 and d[E2] > 0):
            p.append(f'the foes lost {d[E1]}, {d[E2]}')
        if word:
            has(p, 'turn 1', txt[0], word)
        return p
    return f


def check_volt_absorb(recs, v):
    p = []
    idx, txt = t3(recs, v)
    d = drops(recs, v, idx[0], idx[1])
    if d[P2] >= 0:
        p.append(f'the Volt Absorb ally did not heal: {d[P2]}')
    if not (d[E1] > 0 and d[E2] > 0):
        p.append(f'the foes lost {d[E1]}, {d[E2]}')
    return p


def check_ratio(recs, v):
    """Surf, Chansey (E2) every turn. Turn 1: E1 (faints), E2, ally. Turn 2: E2 and the ally
    (still x0.75; the ally faints). Turn 3: E2 alone, full damage."""
    p = []
    idx, txt = t3(recs, v)
    d = [drops(recs, v, idx[n], idx[n + 1])[E2] for n in range(3)]
    if d[0] != d[1]:
        p.append(f'Chansey took {d[0]} with three targets, {d[1]} with two')
    p += td.ratio_check('Chansey: Surf with two targets / one', d[1], d[2], 0.70, 0.80)
    if not v.empty(recs[idx[2]], P2):
        p.append('the ally did not faint on turn 2')
    return p


def check_enemy_eq(recs, v):
    p = []
    idx, txt = t3(recs, v)
    d = drops(recs, v, idx[0], idx[1])
    for s, n in ((P1, 'P1'), (P2, 'P2'), (E2, "the user's ally")):
        if d[s] <= 0:
            p.append(f'Earthquake did {d[s]} to {n}')
    if d[E1] != 0:
        p.append(f'the user lost {d[E1]}')
    has(p, 'turn 1', txt[0], 'Enemy Golem used Earthquake')
    return p


def check_berry(recs, v):
    p = []
    idx, txt = t3(recs, v)
    has(p, 'turn 1', txt[0], 'Blissey hung on with', 'Focus Sash')
    if v.hp(recs[idx[1]], P2) != 1:
        p.append(f'the ally has {v.hp(recs[idx[1]], P2)} HP (expected 1)')
    g = v.g
    if g.rd('wKnockedOffMons', 2) != [2, 0]:  # used items are back after the battle
        p.append(f'wKnockedOffMons {g.rd("wKnockedOffMons", 2)} (expected the ally: [2, 0])')
    return p


def check_status(recs, v):
    """Discharge (its paralysis chance forced): the ally is paralyzed, in the slot and the party."""
    p = []
    idx, txt = t3(recs, v)
    g = v.g
    size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    if not g.rd(f'wPartyMon1Status+{size}') & 0x40:
        p.append(f'the ally is not paralyzed in the party: {g.rd(f"wPartyMon1Status+{size}")}')
    has(p, 'turn 1', txt[0], '| Blissey paralyzed!')
    return p


def check_counter(recs, v):
    p = []
    idx, txt = t3(recs, v)
    d = drops(recs, v, idx[0], idx[1])
    if d[P1] != 0:
        p.append(f"the ally's Counter hit the user: {d[P1]}")
    if d[P2] <= 0:
        p.append('Earthquake missed the ally')
    return p


def check_explosion(recs, v):
    p = []
    txt = all_text(recs)
    has(p, 'explosion', txt, 'used Explosion', 'Blissey fainted', 'Golem fainted', 'Enemy Snorlax fainted',
        'Enemy Chansey fainted')
    return p


def ai_moves(recs, v, slot):
    """The move slot an enemy chose at each turn's first menu."""
    return [td.ai_choice(v, recs[i], slot)[0] for i, _ in turns(recs, v)]


def check_ai(want, slot=E1, n=2):
    def f(recs, v):
        got = ai_moves(recs, v, slot)[:n]
        return [] if all(m == want for m in got) else [f'the enemy chose move slots {got} (expected {want})']
    return f


def force_effect(g):
    """Secondary effects always happen."""
    g.poke_rom(g.rom_addr('BattleCommand_EffectChance'), [0xC9])


EQ = dict(cls='COOLTRAINERM', fixed_damage=True,
          trainer=[(50, 'SNORLAX', None, ['SPLASH']), (50, 'CHANSEY', None, ['SPLASH'])],
          actions=[('move', 0), ('move', 0)] * 2, result=STOP)

td.CASES.update({
    # Earthquake hits both foes and the partner
    'eq_hits_ally': dict(EQ, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'BLISSEY'),
        party=[('GOLEM', 50, None, ['EARTHQUAKE']), ('BLISSEY', 50, None, ['SPLASH'])],
        check=check_earthquake),
    'eq_flying_ally': dict(EQ, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'PIDGEOT'),
        party=[('GOLEM', 50, None, ['EARTHQUAKE']), ('PIDGEOT', 50, None, ['SPLASH'])],
        check=check_no_ally_damage('affect Pidgeot')),
    'eq_levitate_ally': dict(EQ, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', BLISSEY='ABILITY_LEVITATE'),
        party=[('GOLEM', 50, None, ['EARTHQUAKE']), ('BLISSEY', 50, None, ['SPLASH'])],
        check=check_no_ally_damage('affect Blissey')),
    'eq_telepathy_ally': dict(EQ, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', BLISSEY='ABILITY_TELEPATHY'),
        party=[('GOLEM', 50, None, ['EARTHQUAKE']), ('BLISSEY', 50, None, ['SPLASH'])],
        check=check_no_ally_damage('affect Blissey')),
    'eq_protect_ally': dict(EQ, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'BLISSEY'),
        party=[('GOLEM', 50, None, ['EARTHQUAKE']), ('BLISSEY', 50, None, ['PROTECT'])],
        check=check_no_ally_damage('Blissey Protected itself! | Golem')),
    'eq_wide_guard_ally': dict(EQ, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'HITMONTOP'),
        party=[('GOLEM', 50, None, ['EARTHQUAKE']), ('HITMONTOP', 50, None, ['WIDE_GUARD'])],
        check=check_no_ally_damage('is protected by Wide Guard!')),
    'discharge_volt_absorb': dict(EQ, abilities=AB('RAICHU', 'SNORLAX', 'CHANSEY', JOLTEON='ABILITY_VOLT_ABSORB'),
        party=[('RAICHU', 50, None, ['DISCHARGE']), ('JOLTEON', 50, None, ['SPLASH'])], hp={1: 20},
        check=check_volt_absorb),
    'discharge_paralyzes_ally': dict(EQ, abilities=AB('RAICHU', 'SNORLAX', 'CHANSEY', 'BLISSEY'), setup=force_effect,
        party=[('RAICHU', 50, None, ['DISCHARGE']), ('BLISSEY', 50, None, ['SPLASH'])],
        check=check_status),
    'surf_ratio': dict(
        cls='COOLTRAINERM', fixed_damage=True, abilities=AB('LAPRAS', 'MAGIKARP', 'SNORLAX', 'CHANSEY'),
        party=[('LAPRAS', 60, None, ['SURF']), ('SNORLAX', 50, None, ['SPLASH'])],
        trainer=[(8, 'SNORLAX', None, ['SPLASH']), (70, 'CHANSEY', None, ['SPLASH'])],
        hp={1: 60},
        actions=[('move', 0), ('move', 0), ('move', 0), ('move', 0), ('move', 0)],
        check=check_ratio, result=STOP),
    'eq_ally_sash': dict(
        cls='COOLTRAINERM', fixed_damage=True, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'BLISSEY'),
        party=[('GOLEM', 50, None, ['EARTHQUAKE']), ('BLISSEY', 5, 'FOCUS_SASH', ['SPLASH'])],
        trainer=[(50, 'SNORLAX', None, ['SPLASH']), (50, 'CHANSEY', 'LEFTOVERS', ['SPLASH'])],
        actions=[('move', 0), ('move', 0)], check=check_berry, result=STOP),
    'eq_ally_counter': dict(EQ, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'BLISSEY'),
        party=[('GOLEM', 50, None, ['EARTHQUAKE']), ('BLISSEY', 50, None, ['COUNTER'])],
        check=check_counter),
    'enemy_eq_ally': dict(
        cls='COOLTRAINERM', fixed_damage=True, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'BLISSEY'),
        party=[('SNORLAX', 50, None, ['SPLASH']), ('BLISSEY', 50, None, ['SPLASH'])],
        trainer=[(30, 'GOLEM', None, ['EARTHQUAKE']), (50, 'CHANSEY', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0)] * 2, check=check_enemy_eq, result=STOP),
    'explosion_all': dict(
        cls='COOLTRAINERM', abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'BLISSEY'),
        party=[('GOLEM', 80, None, ['EXPLOSION']), ('BLISSEY', 5, None, ['SPLASH']), ('SNORLAX', 50, None, ['SPLASH'])],
        trainer=[(20, 'SNORLAX', None, ['SPLASH']), (20, 'CHANSEY', None, ['SPLASH']), (20, 'CHANSEY', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0)] + [('move', 0)] * 3, check=check_explosion, result=STOP),
})

def check_tackle_ally(recs, v):
    p = []
    idx, txt = t3(recs, v)
    d = drops(recs, v, idx[0], idx[1])
    if d[P2] <= 0 or d[E1] or d[E2] or d[P1]:
        p.append(f'Tackle on the ally: HP lost {d}')
    has(p, 'turn 1', txt[0], 'Golem used Tackle')
    d = drops(recs, v, idx[1], idx[2])  # turn 2: on E2
    if d[E2] <= 0 or d[P2] or d[E1]:
        p.append(f'Tackle on E2: HP lost {d}')
    return p


def check_heal_foe(recs, v):
    p = []
    idx, txt = t3(recs, v)
    d = drops(recs, v, idx[0], idx[1])
    if d[E1] >= 0:
        p.append(f'Heal Pulse on E1: HP lost {d}')
    has(p, 'turn 1', txt[0], 'Enemy Snorlax HP was restored')
    d = drops(recs, v, idx[1], idx[2])  # turn 2: the default target is the ally
    if d[P2] >= 0:
        p.append(f'Heal Pulse on the ally: HP lost {d}')
    return p


def check_swagger(recs, v):
    p = []
    idx, txt = t3(recs, v)
    lv = v.stat_levels(recs[idx[1]], P2)[0]
    if lv != 9:
        p.append(f"the ally's Attack level is {lv} (expected 9)")
    has(p, 'turn 1', txt[0], 'Blissey became confused')
    return p


def check_roar(recs, v):
    p = []
    idx, txt = t3(recs, v)
    has(p, 'turn 1', txt[0], 'Golem used Roar', 'But it failed')
    return p


def check_leech_seed(recs, v):
    p = []
    idx, txt = t3(recs, v)
    has(p, 'turn 1', txt[0], 'Blissey was seeded')
    d = drops(recs, v, idx[1], idx[2])
    if not (d[P2] > 0 and d[P1] < 0):
        p.append(f'turn 2: HP lost {d}')
    if d[E1] or d[E2]:
        p.append(f'the foes: {d}')
    return p


def check_rollout_gone(recs, v):
    """Rollout aimed at the ally: it faints on turn 1; the locked move goes on against a foe."""
    p = []
    txt = all_text(recs)
    has(p, 'rollout', txt, 'Blissey fainted', 'Enemy Snorlax fainted', 'Enemy Chansey fainted')
    hasnt(p, 'rollout', txt, 'But it failed')
    return p


def check_heal_gone(recs, v):
    """Heal Pulse aimed at an ally that faints first: it fails and no foe is healed."""
    p = []
    idx, txt = t3(recs, v)
    has(p, 'turn 1', txt[0], 'Golem fainted', 'Blissey used Heal Pulse', 'But it failed')
    hasnt(p, 'turn 1', txt[0], 'HP was restored')
    return p


ALLY = dict(cls='COOLTRAINERM', fixed_damage=True,
            trainer=[(50, 'SNORLAX', None, ['SPLASH']), (50, 'CHANSEY', None, ['SPLASH'])], result=STOP)
td.CASES.update({
    'tackle_ally': dict(ALLY, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'BLISSEY'),
        party=[('GOLEM', 50, None, ['TACKLE']), ('BLISSEY', 50, None, ['SPLASH'])],
        actions=[('move', 0, 2), ('move', 0), ('move', 0, 1), ('move', 0)], check=check_tackle_ally),
    'heal_pulse_foe': dict(ALLY, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'BLISSEY'),
        party=[('BLISSEY', 50, None, ['HEAL_PULSE']), ('GOLEM', 50, None, ['SPLASH'])], hp={1: 30},
        setup=lambda g: g.wr16('wEnemyMonHP', 50),
        actions=[('move', 0, 0), ('move', 0), ('move', 0, 2), ('move', 0)], check=check_heal_foe),
    'swagger_ally': dict(ALLY, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'BLISSEY'),
        setup=lambda g: g.poke_rom(g.rom_addr('BattleCommand_CheckHit'), [0xC9]),
        party=[('GOLEM', 50, None, ['SWAGGER']), ('BLISSEY', 50, None, ['SPLASH'])],
        actions=[('move', 0, 2), ('move', 0), ('move', 0, 2), ('move', 0)], check=check_swagger),
    'rollout_ally_gone': dict(ALLY, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'BLISSEY'),
        setup=lambda g: g.poke_rom(g.rom_addr('BattleCommand_CheckHit'), [0xC9]),
        party=[('GOLEM', 60, None, ['ROLLOUT']), ('BLISSEY', 3, None, ['SPLASH'])],
        actions=[('move', 0, 2), ('move', 0)] + [('move', 0)] * 8, check=check_rollout_gone, result=WIN),
    'heal_pulse_ally_gone': dict(
        cls='COOLTRAINERM', abilities=AB('GOLEM', 'TAUROS', 'BLISSEY'),
        party=[('GOLEM', 3, None, ['SPLASH']), ('BLISSEY', 5, None, ['HEAL_PULSE'])],
        trainer=[(60, 'TAUROS', None, ['TACKLE']), (60, 'TAUROS', None, ['SPLASH'])],
        hp={0: 1}, setup=lambda g: g.wr16('wEnemyMonHP', 50), force_target={0: (E1, P1)},
        actions=[('move', 0), ('move', 0, 2)], check=check_heal_gone, result=STOP),
    'roar_ally': dict(ALLY, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'BLISSEY'),
        party=[('GOLEM', 50, None, ['ROAR']), ('BLISSEY', 50, None, ['SPLASH']), ('SNORLAX', 50, None, ['SPLASH'])],
        actions=[('move', 0, 2), ('move', 0), ('move', 0, 2), ('move', 0)], check=check_roar),
    'leech_seed_ally': dict(ALLY, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'BLISSEY'),
        setup=lambda g: g.poke_rom(g.rom_addr('BattleCommand_CheckHit'), [0xC9]),
        party=[('GOLEM', 50, None, ['LEECH_SEED', 'SPLASH']), ('BLISSEY', 50, None, ['SPLASH'])], hp={0: 60},
        actions=[('move', 0, 2), ('move', 0), ('move', 1), ('move', 0), ('move', 1), ('move', 0)],
        check=check_leech_seed),
})

AI = dict(cls='COOLTRAINERM', party=[('SNORLAX', 60, None, ['SPLASH']), ('SNORLAX', 60, None, ['SPLASH'])],
          actions=[('move', 0), ('move', 0)] * 3, result=STOP)
td.CASES.update({
    # the enemy AI: Earthquake would hurt its partner, so Rock Slide...
    'ai_avoids_ally': dict(AI, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY'),
        trainer=[(40, 'GOLEM', None, ['EARTHQUAKE', 'ROCK_SLIDE']), (40, 'CHANSEY', None, ['SPLASH'])],
        check=check_ai(1)),
    # ...but Earthquake next to a Flying partner, one with Levitate or Telepathy
    'ai_eq_flying_partner': dict(AI, abilities=AB('GOLEM', 'SNORLAX', 'PIDGEOT'),
        trainer=[(40, 'GOLEM', None, ['EARTHQUAKE', 'ROCK_SLIDE']), (40, 'PIDGEOT', None, ['SPLASH'])],
        check=check_ai(0)),
    'ai_eq_levitate_partner': dict(AI, abilities=AB('GOLEM', 'SNORLAX', CHANSEY='ABILITY_LEVITATE'),
        trainer=[(40, 'GOLEM', None, ['EARTHQUAKE', 'ROCK_SLIDE']), (40, 'CHANSEY', None, ['SPLASH'])],
        check=check_ai(0)),
    'ai_eq_telepathy_partner': dict(AI, abilities=AB('GOLEM', 'SNORLAX', CHANSEY='ABILITY_TELEPATHY'),
        trainer=[(40, 'GOLEM', None, ['EARTHQUAKE', 'ROCK_SLIDE']), (40, 'CHANSEY', None, ['SPLASH'])],
        check=check_ai(0)),
    # the second enemy knows its partner chose Protect
    'ai_eq_protect_partner': dict(AI, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY'),
        trainer=[(40, 'CHANSEY', None, ['PROTECT']), (40, 'GOLEM', None, ['EARTHQUAKE', 'ROCK_SLIDE'])],
        check=check_ai(0, E2, 1)),
    # Earthquake knocks a foe out and the partner survives it
    'ai_eq_knockout': dict(AI, abilities=AB('GOLEM', 'SNORLAX', 'CHANSEY', 'PIKACHU'),
        party=[('PIKACHU', 10, None, ['SPLASH']), ('SNORLAX', 60, None, ['SPLASH'])],
        trainer=[(30, 'GOLEM', None, ['EARTHQUAKE', 'SPLASH']), (60, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0)] * 2, check=check_ai(0, E1, 1)),
})

ALL = ['eq_hits_ally', 'eq_flying_ally', 'eq_levitate_ally', 'eq_telepathy_ally', 'eq_protect_ally',
       'eq_wide_guard_ally', 'discharge_volt_absorb', 'discharge_paralyzes_ally', 'surf_ratio', 'eq_ally_sash',
       'eq_ally_counter', 'enemy_eq_ally', 'explosion_all', 'ai_avoids_ally', 'ai_eq_flying_partner',
       'ai_eq_levitate_partner', 'ai_eq_telepathy_partner', 'ai_eq_protect_partner', 'ai_eq_knockout',
       'tackle_ally', 'heal_pulse_foe', 'swagger_ally', 'roar_ally', 'leech_seed_ally', 'rollout_ally_gone',
       'heal_pulse_ally_gone']

if __name__ == '__main__':
    rom, sym, state = sys.argv[1:4]
    names = [a for a in sys.argv[4:] if not a.startswith('--')] or ALL
    shots = '--shots' in sys.argv
    bad = 0
    for n in names:
        STOPPING[0] = td.CASES[n]['result'] == STOP
        try:
            problems, recs = td.run_case(rom, sym, state, n, shots_dir='/root/run/shots' if shots else None)
        except Exception as e:  # a stuck battle
            import traceback
            problems, recs = [f'{type(e).__name__}: {e}', traceback.format_exc()[-600:]], []
        print(('ok   ' if not problems else 'FAIL ') + n, problems, flush=True)
        if os.environ.get('SHOW'):
            _g = td.bt.Game(rom, sym, state); _g.rom_path = rom; v = td.View(_g)
            for i, r in enumerate(recs):
                if 'end' in r:
                    print(i, 'END', r.get('log'))
                    continue
                print(i, [v.hp(r, s) for s in range(4)], r.get('log'))
        bad += bool(problems)
    print(f'{len(names) - bad}/{len(names)} passed')
    sys.exit(1 if bad else 0)
