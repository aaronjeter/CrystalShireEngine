"""The support moves (Dec 6, 2026; claude/support-moves.md): Helping Hand, Follow Me, Rage Powder,
Wide Guard, Heal Pulse and Fake Out, in double and single battles, for the player and the AI.
Runs through test_doubles.py's runner:
    python3 test_support_moves.py ROM.gbc ROM.sym STATE [case ...]
"""
import os
import re
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import test_doubles as td
from test_doubles import P1, P2, E1, E2, WIN, LOSE, turns, want, sp_turn_text

NO = 'NO_ABILITY'
STOP = 15  # result of a case stopped when its actions run out (the battle isn't played to the end)


class _Stop(Exception):
    pass


STOPPING = [False]
_orig_at_menu = td.DoublesBattle.at_menu
_orig_run = td.DoublesBattle.run


def _at_menu(self):
    if STOPPING[0] and not self.actions:  # record this menu, then stop
        rec = td.bt.record(self.g)
        rec['log'] = self.log
        self.log = []
        self.records.append(rec)
        raise _Stop
    _orig_at_menu(self)


def _run(self, *a, **k):
    try:
        return _orig_run(self, *a, **k)
    except _Stop:
        self.records.append({'end': True, 'log': self.log, 'result': STOP})
        return self.records


td.DoublesBattle.at_menu = _at_menu
td.DoublesBattle.run = _run


def all_text(recs):
    return ' | '.join(' | '.join(r.get('log') or []) for r in recs)


def has(p, what, text, *words):
    for w in words:
        if w not in text:
            p.append(f'{what}: no "{w}": {text[-300:]}')


def hasnt(p, what, text, *words):
    for w in words:
        if w in text:
            p.append(f'{what}: "{w}" appeared: {text[-300:]}')


def before(p, what, text, a, b):
    i, j = text.find(a), text.find(b)
    if i < 0 or j < 0 or i > j:
        p.append(f'{what}: "{a}" not before "{b}": {text[-300:]}')


def max_hp(v, r, slot):
    m = v.get(r, slot, 'wBattleMonMaxHP', n=2)
    return m[0] << 8 | m[1]


# ---------------------------------------------------------------- Fake Out

def check_fake_out_singles(recs, v):
    p, t = [], [sp_turn_text(recs, n) for n in range(5)]
    has(p, 'turn 1', t[0], 'used Fake Out', 'flinched')
    before(p, 'turn 1', t[0], 'used Fake Out', 'flinched')
    hasnt(p, 'turn 1', t[0], 'Snorlax used Tackle')
    has(p, 'turn 2 (second use)', t[1], 'But it failed')
    # turns 3-4: switch out and back in; turn 5: Fake Out works again
    has(p, 'turn 5 (back in)', t[4], 'used Fake Out', 'flinched')
    return p


def check_fake_out_enemy(recs, v):
    p, t = [], [sp_turn_text(recs, n) for n in range(3)]
    has(p, 'turn 1', t[0], 'Enemy Persian used Fake Out', 'flinched')
    for n in (1, 2):
        hasnt(p, f'turn {n + 1}', t[n], 'used Fake Out')
    return p


def check_fake_out_doubles(recs, v):
    t, p = turns(recs, v), []
    t1 = t[0][1]
    # P2's Fake Out on E1 goes before the much faster foes' moves; E1 flinches
    has(p, 'turn 1', t1, 'used Fake Out', 'flinched')
    before(p, 'turn 1', t1, 'used Fake Out', 'Enemy Jolteon used')
    hasnt(p, 'turn 1', t1, 'Enemy Electrode used')  # E1 (Electrode) flinched
    has(p, 'turn 2', t[1][1], 'But it failed')
    return p


# ---------------------------------------------------------------- Helping Hand

def check_helping_hand(recs, v):
    t, p = turns(recs, v), []
    (i1, t1), (i2, t2), (i3, _) = t[:3]
    has(p, 'turn 1', t1, 'is ready to help')
    before(p, 'turn 1 (Helping Hand before a faster Quick Attack)', t1, 'used Helping Hand', 'used Quick Attack')
    d1 = v.hp(recs[i1], E1) - v.hp(recs[i2], E1)
    d2 = v.hp(recs[i2], E1) - v.hp(recs[i3], E1)
    p += td.ratio_check('Horn Attack helped / not helped', d1, d2, 1.40, 1.60)
    hasnt(p, 'turn 2', t2, 'is ready to help')
    return p


def check_helping_hand_fails(recs, v):
    p, t = [], sp_turn_text(recs, 0)
    has(p, 'singles', t, 'used Helping Hand', 'But it failed')
    return p


def check_helping_hand_alone(recs, v):
    t, p = turns(recs, v), []
    has(p, 'turn 1 (partner fainted)', t[0][1], 'used Helping Hand', 'But it failed')
    return p


# ---------------------------------------------------------------- Follow Me, Rage Powder

def check_follow_me_enemy(recs, v):
    t, p = turns(recs, v), []
    (i1, t1), (i2, _) = t[:2]
    has(p, 'turn 1', t1, 'center of attention')
    want(p, 'E2 HP (both attacks aimed at it)', v.hp(recs[i2], E2), v.hp(recs[i1], E2))
    if not v.hp(recs[i2], E1) < v.hp(recs[i1], E1):
        p.append('E1 (Follow Me) was not hit')
    return p


def check_follow_me_spread(recs, v):
    t, p = turns(recs, v), []
    (i1, t1), (i2, _) = t[:2]
    has(p, 'turn 1', t1, 'center of attention')
    if not v.hp(recs[i2], E2) < v.hp(recs[i1], E2):
        p.append('Rock Slide (a spread move) did not hit E2 past Follow Me')
    return p


def check_rage_powder(recs, v):
    t, p = turns(recs, v), []
    (i1, t1), (i2, _) = t[:2]
    has(p, 'turn 1', t1, 'center of attention')
    # P1 (Venusaur, Grass) hits E2 as aimed; P2 (Machamp) is drawn to E1
    if not v.hp(recs[i2], E2) < v.hp(recs[i1], E2):
        p.append('the Grass type\'s Vine Whip did not reach E2')
    if not v.hp(recs[i2], E1) < v.hp(recs[i1], E1):
        p.append('Machamp\'s Karate Chop was not drawn to E1')
    return p


def check_rage_powder_goggles(recs, v):
    t, p = turns(recs, v), []
    (i1, t1), (i2, _) = t[:2]
    # both player battlers hold... P1 Safety Goggles: reaches E2; P2 drawn to E1
    if not v.hp(recs[i2], E2) < v.hp(recs[i1], E2):
        p.append('the Safety Goggles holder\'s attack did not reach E2')
    if not v.hp(recs[i2], E1) < v.hp(recs[i1], E1):
        p.append('P2\'s attack was not drawn to E1')
    return p


def check_follow_me_player(recs, v):
    t, p = turns(recs, v), []
    (i1, t1), (i2, _) = t[:2]
    has(p, 'turn 1', t1, 'center of attention')
    want(p, 'P2 HP (the foes aimed at it)', v.hp(recs[i2], P2), v.hp(recs[i1], P2))
    if not v.hp(recs[i2], P1) < v.hp(recs[i1], P1):
        p.append('P1 (Follow Me) was not hit')
    return p


def check_follow_me_fails(recs, v):
    p, t = [], sp_turn_text(recs, 0)
    has(p, 'singles', t, 'used Follow Me', 'But it failed')
    return p


def check_follow_me_lightning_rod(recs, v):
    t, p = turns(recs, v), []
    (i1, t1), (i2, _) = t[:2]
    # Follow Me (E1) wins over Lightning Rod (E2): Thunderbolt aimed at E2 hits E1
    has(p, 'turn 1', t1, 'center of attention')
    if not v.hp(recs[i2], E1) < v.hp(recs[i1], E1):
        p.append('Thunderbolt was not drawn to the Follow Me user')
    hasnt(p, 'turn 1', t1, 'Spcl.Atk rose')
    return p


# ---------------------------------------------------------------- Wide Guard

def check_wide_guard(recs, v):
    t, p = turns(recs, v), []
    (i1, t1), (i2, t2), (i3, _) = t[:3]
    has(p, 'turn 1', t1, 'guards its side', 'protected by')
    for s in (P1, P2):
        want(p, f'{"P1" if s == P1 else "P2"} HP after the guarded Rock Slide and Earthquake',
             v.hp(recs[i2], s), v.hp(recs[i1], s))
    hasnt(p, 'turn 2', t2, 'protected by')
    if not v.hp(recs[i3], P2) < v.hp(recs[i2], P2):
        p.append('turn 2: the spread moves did not hit without Wide Guard')
    return p


def check_wide_guard_single_target(recs, v):
    t, p = turns(recs, v), []
    (i1, t1), (i2, _) = t[:2]
    has(p, 'turn 1', t1, 'guards its side')
    if not v.hp(recs[i2], P2) < v.hp(recs[i1], P2):
        p.append('Wide Guard stopped a single-target Tackle')
    return p


def check_wide_guard_singles(recs, v):
    p, t = [], sp_turn_text(recs, 0)
    has(p, 'singles', t, 'guards its side', 'protected by')
    hp = [(lambda h: h[0] << 8 | h[1])(v.live(r, 'wBattleMonHP', 2)) for r in recs[:2]]
    want(p, 'HP after the guarded Earthquake', hp[1], hp[0])
    return p


# ---------------------------------------------------------------- Heal Pulse

def check_heal_pulse(recs, v):
    t, p = turns(recs, v), []
    (i1, t1), (i2, t2), (i3, t3) = t[:3]
    m = max_hp(v, recs[i1], P2)
    has(p, 'turn 1', t1, 'HP was restored')
    want(p, 'P2 HP after Heal Pulse', v.hp(recs[i2], P2), min(m, v.hp(recs[i1], P2) + m // 2))
    want(p, 'P2 HP after the second Heal Pulse (to full)', v.hp(recs[i3], P2), m)
    has(p, 'turn 3 (full HP)', t[2][1], 'But it failed')
    return p


def check_heal_pulse_fails(recs, v):
    p, t = [], sp_turn_text(recs, 0)
    has(p, 'singles', t, 'used Heal Pulse', 'But it failed')
    return p


def check_heal_pulse_enemy(recs, v):
    t, p = turns(recs, v), []
    text = ' | '.join(x for _, x in t[:4])
    has(p, 'turns 1-4', text, 'Enemy Chansey used Heal Pulse', 'HP was restored')
    return p


# ---------------------------------------------------------------- the AI

def check_ai_wide_guard(recs, v):
    t, p = turns(recs, v), []
    # turn 1: no spread move seen yet: no Wide Guard; turn 2+: the player's Rock Slide was seen
    hasnt(p, 'turn 1', t[0][1], 'Enemy Hitmontop used Wide Guard')
    text = ' | '.join(x for _, x in t[1:4])
    has(p, 'turns 2-4', text, 'Enemy Hitmontop used Wide Guard')
    return p


def check_ai_helping_hand(recs, v):
    t, p = turns(recs, v), []
    text = ' | '.join(x for _, x in t[:3])
    has(p, 'turns 1-3', text, 'Enemy Togekiss used Helping Hand', 'is ready to help')
    return p


def check_ai_follow_me(recs, v):
    t, p = turns(recs, v), []
    text = ' | '.join(x for _, x in t[:3])
    has(p, 'turns 1-3 (a low-HP partner)', text, 'Enemy Clefable used Follow Me')
    return p


def check_ai_singles_support(recs, v):
    p = []
    text = ' | '.join(sp_turn_text(recs, n) for n in range(4))
    hasnt(p, 'singles (doubles-only moves)', text, 'used Helping Hand', 'used Follow Me', 'used Heal Pulse')
    return p


AB = lambda *names: {n: NO for n in names}

td.CASES.update({
    # --- Fake Out
    'fake_out_singles': dict(
        cls='COOLTRAINERM', singles=True, abilities=AB('PERSIAN', 'PIKACHU', 'SNORLAX'),
        party=[('PERSIAN', 50, None, ['FAKE_OUT', 'SLASH']), ('PIKACHU', 50, None, ['SPLASH'])],
        trainer=[(60, 'SNORLAX', None, ['TACKLE'])],
        actions=[('move', 0), ('move', 0), ('switch', 1), ('switch', 0), ('move', 0)],
        check=check_fake_out_singles, result=STOP),
    'fake_out_enemy': dict(
        cls='COOLTRAINERM', singles=True, abilities=AB('PERSIAN', 'SNORLAX'),
        party=[('SNORLAX', 60, None, ['SPLASH', 'BODY_SLAM'])],
        trainer=[(30, 'PERSIAN', None, ['FAKE_OUT', 'SLASH'])],
        actions=[('move', 0)] * 3,
        check=check_fake_out_enemy, result=STOP),
    'fake_out_doubles': dict(
        cls='COOLTRAINERM', abilities=AB('MACHAMP', 'PERSIAN', 'ELECTRODE', 'JOLTEON'),
        party=[('MACHAMP', 60, None, ['SPLASH', 'KARATE_CHOP']), ('PERSIAN', 50, None, ['FAKE_OUT', 'SLASH'])],
        trainer=[(60, 'ELECTRODE', None, ['TACKLE']), (60, 'JOLTEON', None, ['TACKLE'])],
        actions=[('move', 0), ('move', 0, 0), ('move', 0), ('move', 0, 0)],
        check=check_fake_out_doubles, result=STOP),
    # --- Helping Hand
    'helping_hand': dict(
        cls='COOLTRAINERM', abilities=AB('TOGEKISS', 'NIDOKING', 'SNORLAX', 'JOLTEON'),
        party=[('TOGEKISS', 50, None, ['HELPING_HAND', 'SPLASH']), ('NIDOKING', 50, None, ['HORN_ATTACK', 'SPLASH'])],
        trainer=[(60, 'SNORLAX', None, ['SPLASH']), (60, 'JOLTEON', None, ['QUICK_ATTACK'])],
        fixed_damage=True,
        actions=[('move', 0), ('move', 0, 0), ('move', 1), ('move', 0, 0)],
        check=check_helping_hand, result=STOP),
    'helping_hand_singles': dict(
        cls='COOLTRAINERM', singles=True, abilities=AB('TOGEKISS', 'SNORLAX'),
        party=[('TOGEKISS', 60, None, ['HELPING_HAND', 'SWIFT'])],
        trainer=[(30, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0)],
        check=check_helping_hand_fails, result=STOP),
    'helping_hand_alone': dict(  # 1v2: no partner
        cls='COOLTRAINERM', abilities=AB('TOGEKISS', 'PIKACHU', 'SNORLAX'),
        party=[('TOGEKISS', 70, None, ['HELPING_HAND', 'SWIFT']), ('PIKACHU', 50, None, ['SPLASH'])], faint=[1],
        trainer=[(30, 'SNORLAX', None, ['SPLASH']), (30, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0)],
        check=check_helping_hand_alone, result=STOP),
    # --- Follow Me, Rage Powder
    'follow_me_enemy': dict(  # E1 Follow Me; both player battlers aim single-target moves at E2
        cls='COOLTRAINERM', abilities=AB('CLEFABLE', 'SNORLAX', 'MACHAMP', 'NIDOKING'),
        party=[('MACHAMP', 50, None, ['KARATE_CHOP', 'SPLASH']), ('NIDOKING', 50, None, ['HORN_ATTACK', 'SPLASH'])],
        trainer=[(60, 'CLEFABLE', None, ['FOLLOW_ME']), (60, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0, 1), ('move', 0, 1)],
        check=check_follow_me_enemy, result=STOP),
    'follow_me_spread': dict(  # a spread move still hits both foes
        cls='COOLTRAINERM', abilities=AB('CLEFABLE', 'SNORLAX', 'GOLEM', 'PIKACHU'),
        party=[('GOLEM', 50, None, ['ROCK_SLIDE', 'SPLASH']), ('PIKACHU', 50, None, ['SPLASH'])],
        trainer=[(60, 'CLEFABLE', None, ['FOLLOW_ME']), (60, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0)],
        check=check_follow_me_spread, result=STOP),
    'rage_powder_grass': dict(  # Rage Powder doesn't draw the Grass type
        cls='COOLTRAINERM', abilities=AB('BUTTERFREE', 'SNORLAX', 'VENUSAUR', 'MACHAMP'),
        party=[('VENUSAUR', 50, None, ['VINE_WHIP', 'SPLASH']), ('MACHAMP', 50, None, ['KARATE_CHOP', 'SPLASH'])],
        trainer=[(60, 'BUTTERFREE', None, ['RAGE_POWDER']), (60, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0, 1), ('move', 0, 1)],
        check=check_rage_powder, result=STOP),
    'rage_powder_goggles': dict(  # nor a Safety Goggles holder
        cls='COOLTRAINERM', abilities=AB('BUTTERFREE', 'SNORLAX', 'MACHAMP', 'NIDOKING'),
        party=[('MACHAMP', 50, 'SAFETY_GOGGLES', ['KARATE_CHOP', 'SPLASH']), ('NIDOKING', 50, None, ['HORN_ATTACK', 'SPLASH'])],
        trainer=[(60, 'BUTTERFREE', None, ['RAGE_POWDER']), (60, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0, 1), ('move', 0, 1)],
        check=check_rage_powder_goggles, result=STOP),
    'follow_me_player': dict(  # P1 Follow Me; both foes' attacks pinned at P2 hit P1
        cls='COOLTRAINERM', abilities=AB('CLEFABLE', 'SNORLAX', 'MACHAMP', 'NIDOKING'),
        party=[('CLEFABLE', 60, None, ['FOLLOW_ME', 'SPLASH']), ('SNORLAX', 60, None, ['SPLASH'])],
        trainer=[(40, 'MACHAMP', None, ['KARATE_CHOP']), (40, 'NIDOKING', None, ['HORN_ATTACK'])],
        force_target={0: (E1, P2), 1: (E2, P2)},
        actions=[('move', 0), ('move', 0)],
        check=check_follow_me_player, result=STOP),
    'follow_me_singles': dict(
        cls='COOLTRAINERM', singles=True, abilities=AB('CLEFABLE', 'SNORLAX'),
        party=[('CLEFABLE', 60, None, ['FOLLOW_ME', 'MOONBLAST'])],
        trainer=[(30, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0)],
        check=check_follow_me_fails, result=STOP),
    'follow_me_lightning_rod': dict(
        cls='COOLTRAINERM', abilities={'CLEFABLE': NO, 'RAICHU': 'ABILITY_LIGHTNING_ROD', 'PIKACHU': NO, 'SNORLAX': NO},
        party=[('PIKACHU', 50, None, ['THUNDERBOLT', 'SPLASH']), ('SNORLAX', 50, None, ['SPLASH'])],
        trainer=[(60, 'CLEFABLE', None, ['FOLLOW_ME']), (60, 'RAICHU', None, ['SPLASH'])],
        actions=[('move', 0, 1), ('move', 0)],
        check=check_follow_me_lightning_rod, result=STOP),
    # --- Wide Guard
    'wide_guard': dict(  # P1 Wide Guard: the foes' Rock Slide and Earthquake miss both
        cls='COOLTRAINERM', abilities=AB('HITMONTOP', 'SNORLAX', 'GOLEM', 'RHYDON'),
        party=[('HITMONTOP', 60, None, ['WIDE_GUARD', 'SPLASH']), ('SNORLAX', 60, None, ['SPLASH'])],
        trainer=[(40, 'GOLEM', None, ['ROCK_SLIDE']), (40, 'RHYDON', None, ['EARTHQUAKE'])],
        actions=[('move', 0), ('move', 0), ('move', 1), ('move', 0)],
        check=check_wide_guard, result=STOP),
    'wide_guard_single_target': dict(  # it doesn't stop a single-target move
        cls='COOLTRAINERM', abilities=AB('HITMONTOP', 'SNORLAX', 'TAUROS'),
        party=[('HITMONTOP', 60, None, ['WIDE_GUARD', 'SPLASH']), ('SNORLAX', 60, None, ['SPLASH'])],
        trainer=[(40, 'TAUROS', None, ['TACKLE']), (40, 'TAUROS', None, ['TACKLE'])],
        force_target={0: (E1, P2), 1: (E2, P2)},
        actions=[('move', 0), ('move', 0)],
        check=check_wide_guard_single_target, result=STOP),
    'wide_guard_singles': dict(
        cls='COOLTRAINERM', singles=True, abilities=AB('HITMONTOP', 'RHYDON'),
        party=[('HITMONTOP', 60, None, ['WIDE_GUARD', 'HI_JUMP_KICK'])],
        trainer=[(40, 'RHYDON', None, ['EARTHQUAKE'])],
        actions=[('move', 0)],
        check=check_wide_guard_singles, result=STOP),
    # --- Heal Pulse
    'heal_pulse': dict(  # P1 heals P2 (half its max HP), again (to full), then fails at full HP
        cls='COOLTRAINERM', abilities=AB('CHANSEY', 'SNORLAX'),
        party=[('CHANSEY', 60, None, ['HEAL_PULSE', 'SPLASH']), ('SNORLAX', 60, None, ['SPLASH'])],
        hp={1: 20},
        trainer=[(30, 'SNORLAX', None, ['SPLASH']), (30, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0, 2), ('move', 0)] * 3,  # (the ally is the menu's default; the harness sets the cursor)
        check=check_heal_pulse, result=STOP),
    'heal_pulse_singles': dict(  # on the foe, whose HP is full: it fails
        cls='COOLTRAINERM', singles=True, abilities=AB('CHANSEY', 'SNORLAX'),
        party=[('CHANSEY', 60, None, ['HEAL_PULSE', 'SEISMIC_TOSS'])], hp={0: 40},
        trainer=[(20, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0)],
        check=check_heal_pulse_fails, result=STOP),
    'heal_pulse_enemy': dict(  # the player hurts E2 badly; E1 heals it
        cls='COOLTRAINERM', abilities=AB('CHANSEY', 'SNORLAX', 'MACHAMP'),
        party=[('MACHAMP', 45, None, ['KARATE_CHOP', 'SPLASH']), ('SNORLAX', 60, None, ['SPLASH'])],
        trainer=[(40, 'CHANSEY', None, ['HEAL_PULSE', 'POUND']), (40, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0, 1), ('move', 0)] + [('move', 1), ('move', 0)] * 3,
        check=check_heal_pulse_enemy, result=STOP),
    # --- the AI
    'ai_wide_guard': dict(  # the player's Rock Slide is seen on turn 1; then the AI guards
        cls='COOLTRAINERM', abilities=AB('HITMONTOP', 'SNORLAX', 'GOLEM'),
        party=[('GOLEM', 50, None, ['ROCK_SLIDE', 'SPLASH']), ('SNORLAX', 60, None, ['SPLASH'])],
        trainer=[(60, 'HITMONTOP', None, ['WIDE_GUARD', 'TACKLE']), (60, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0), ('move', 0)] * 4,
        check=check_ai_wide_guard, result=STOP),
    'ai_helping_hand': dict(  # a partner with a strong attack
        cls='COOLTRAINERM', abilities=AB('TOGEKISS', 'MACHAMP', 'SNORLAX'),
        party=[('SNORLAX', 90, None, ['SPLASH']), ('SNORLAX', 90, None, ['SPLASH'])],
        trainer=[(50, 'TOGEKISS', None, ['HELPING_HAND', 'POUND']), (50, 'MACHAMP', None, ['CROSS_CHOP'])],
        actions=[('move', 0), ('move', 0)] * 3,
        check=check_ai_helping_hand, result=STOP),
    'ai_follow_me': dict(  # the partner is below half HP
        cls='COOLTRAINERM', abilities=AB('CLEFABLE', 'SNORLAX', 'MACHAMP'),
        party=[('MACHAMP', 45, None, ['KARATE_CHOP', 'SPLASH']), ('SNORLAX', 60, None, ['SPLASH'])],
        trainer=[(60, 'CLEFABLE', None, ['FOLLOW_ME', 'POUND']), (40, 'SNORLAX', None, ['SPLASH'])],
        actions=[('move', 0, 1), ('move', 0)] + [('move', 1), ('move', 0)] * 2,
        check=check_ai_follow_me, result=STOP),
    'ai_singles_support': dict(  # singles: the AI never wastes a turn on the doubles-only moves
        cls='COOLTRAINERM', singles=True, abilities=AB('TOGEKISS', 'SNORLAX'),
        party=[('SNORLAX', 70, None, ['SPLASH'])],
        trainer=[(40, 'TOGEKISS', None, ['HELPING_HAND', 'FOLLOW_ME', 'HEAL_PULSE', 'POUND'])],
        actions=[('move', 0)] * 4,
        check=check_ai_singles_support, result=STOP),
})

ALL = ['fake_out_singles', 'fake_out_enemy', 'fake_out_doubles', 'helping_hand', 'helping_hand_singles',
       'helping_hand_alone', 'follow_me_enemy', 'follow_me_spread', 'rage_powder_grass', 'rage_powder_goggles',
       'follow_me_player', 'follow_me_singles', 'follow_me_lightning_rod', 'wide_guard', 'wide_guard_single_target',
       'wide_guard_singles', 'heal_pulse', 'heal_pulse_singles', 'heal_pulse_enemy', 'ai_wide_guard',
       'ai_helping_hand', 'ai_follow_me', 'ai_singles_support']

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
        bad += bool(problems)
    print(f'{len(names) - bad}/{len(names)} passed')
    sys.exit(1 if bad else 0)
