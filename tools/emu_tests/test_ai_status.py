"""Trainer AI: status moves, hazards and screens against a damaging move (ai-status-move-scoring.md).

A full-layer trainer (Falkner's class) is stopped at AIChooseMove with a status move and Wing
Attack; the cases read wEnemyAIMoveScores at AIPickLowestScore (lower is better) over SEEDS.

Will-O-Wisp and Frostbite win only when they halve the player's higher attacking stat (else a tie).

usage: test_ai_status.py ROM SYM STATE [case ...]
"""
import os
import sys
import tempfile
import battle_test as bt
from battle_test import Game
from gb import LIB

ROM, SYM, STATE = sys.argv[1:4]
RESULTS = []
SEEDS = [1, 77, 150, 203, 251]
ATTACK = 'WING_ATTACK'
HAZARDS = ['SPIKES', 'STEALTH_ROCK', 'TOXIC_SPIKES']
AILMENTS = ['TOXIC', 'WILLOWISP', 'FROSTBITE', 'LEECH_SEED']
SCREENS = ['REFLECT', 'LIGHT_SCREEN']
SLEEP = ['HYPNOSIS', 'YAWN']
MOVES = HAZARDS + AILMENTS + SCREENS + SLEEP
SAVE = os.path.join(tempfile.mkdtemp(), 'at_choose.state')


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def run_to(g, label, limit=60_000_000):
    bank, addr = g.sym[label]
    for i in range(limit):
        if i % 50_000 == 0:
            g.hold('B', i % 100_000 == 0)
        LIB.GB_run(g.gb)
        if g.pc() == addr and (addr < 0x4000 or g.rd(0xff9e) == bank):
            g.hold('B', False)
            return
    raise RuntimeError(f'{label} not reached')


class Scene:
    """A battle against Falkner's class stopped at the first AIChooseMove. The player's lead is
    `lead`; three Smeargle behind it hold the IDs of the moves under test."""

    def __init__(self, lead):
        g = self.g = Game(ROM, SYM, STATE)
        g.seed(1)
        g.clear_bag()
        groups = [MOVES[i:i + 4] for i in range(0, len(MOVES), 4)] + [[ATTACK]]
        g.set_party([(lead, 50, None, ['HARDEN'])] + [('SMEARGLE', 5, None, m) for m in groups])
        size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
        self.size = size
        self.helpers = len(groups)
        self.ids = {}
        for n, group in enumerate(groups):
            for move, i in zip(group, g.rd(f'wPartyMon1Moves+{(1 + n) * size}', 4)):
                self.ids[move] = i
        g.set_trainer('FALKNER', 'Test', [(50, 'SKARMORY', None, [ATTACK, 'HARDEN']), (50, 'PIDGEOT', None, [ATTACK])])
        g.seed(1)
        g.start_battle('FALKNER', 0x01 | bt.SCENE_OFF)
        run_to(g, 'AIChooseMove')
        g.save(SAVE + lead)
        self.lead = lead
        self.physical = g.rd16('wBattleMonAttack') >= g.rd16('wBattleMonSpclAtk')
        self.special = g.rd16('wBattleMonSpclAtk') >= g.rd16('wBattleMonAttack')

    def scores(self, move, turns=0, setup=None):
        """[(the status move's score, the attack's score)] over SEEDS."""
        g, out = self.g, []
        for seed in SEEDS:
            g.load(SAVE + self.lead)
            g.seed(seed * 257 + 11)
            g.wr('wEnemyMonMoves', [self.ids[move], self.ids[ATTACK], 0, 0])
            g.wr('wEnemyMonPP', [10, 10, 0, 0])
            g.wr('wEnemyTurnsTaken', turns)
            if setup:
                setup(self)
            run_to(g, 'AIPickLowestScore')
            out.append(tuple(g.rd('wEnemyAIMoveScores', 2)))
        return out


def wins(s):
    return all(a < b for a, b in s)


def loses(s):
    return all(a > b for a, b in s)


def ties(s):
    return all(a == b for a, b in s)


def stat_rule(sc, move, s):
    """(what Will-O-Wisp or Frostbite should do against the scene's lead, whether it does)."""
    right = sc.physical if move == 'WILLOWISP' else sc.special
    return ('beats the attack (it halves the higher stat)', wins(s)) if right else ('ties with the attack (the lower stat)', ties(s))


def player_half_hp(sc):
    sc.g.wr16('wBattleMonHP', sc.g.rd16('wBattleMonMaxHP') // 2)


def enemy_half_hp(sc):
    sc.g.wr16('wEnemyMonHP', sc.g.rd16('wEnemyMonMaxHP') // 2)


def player_one_hp(sc):
    sc.g.wr16('wBattleMonHP', 1)


def substitute(sc):
    g = sc.g
    g.wr('wPlayerSubStatus4', g.rd('wPlayerSubStatus4') | 1 << g.const('SUBSTATUS_SUBSTITUTE'))


def poisoned(sc):
    sc.g.wr('wBattleMonStatus', 1 << sc.g.const('PSN'))


def guts(sc):
    sc.g.wr('wBattleMonAbility', sc.g.const('ABILITY_GUTS'))


def last_mon(sc):
    for n in range(sc.helpers):
        sc.g.wr16(f'wPartyMon1HP+{(1 + n) * sc.size}', 0)


def case_first_turn():
    for lead in ('LICKITUNG', 'FEAROW'):
        sc = Scene(lead)
        for move in MOVES:
            s = sc.scores(move)
            if move in ('WILLOWISP', 'FROSTBITE'):
                what, ok = stat_rule(sc, move, s)
                check(f'first turn out, against {lead}: {move} {what}', ok, f'{s}')
            else:
                check(f'first turn out, against {lead}: {move} beats the attack', wins(s), f'{s}')


def case_later_turns():
    sc = Scene('LICKITUNG')
    for move in AILMENTS + SCREENS + SLEEP:
        s = sc.scores(move, turns=2)
        if move in ('WILLOWISP', 'FROSTBITE'):
            what, ok = stat_rule(sc, move, s)
            check(f'a later turn: {move} {what}', ok, f'{s}')
        else:
            check(f'a later turn: {move} beats the attack', wins(s), f'{s}')
    for move in HAZARDS:
        s = sc.scores(move, turns=2)
        check(f'a later turn: {move} ties with the attack', all(a == b for a, b in s), f'{s}')


def case_limits():
    sc = Scene('LICKITUNG')
    for move in AILMENTS:
        s = sc.scores(move, setup=player_half_hp)
        check(f'the player at half HP: {move} loses to the attack', loses(s), f'{s}')
    for move in AILMENTS + SLEEP:
        s = sc.scores(move, setup=substitute)
        check(f'the player behind a Substitute: {move} loses to the attack', loses(s), f'{s}')
    for move in ('TOXIC', 'WILLOWISP', 'FROSTBITE'):
        s = sc.scores(move, setup=guts)
        check(f'the player has Guts: {move} loses to the attack', loses(s), f'{s}')
    s = sc.scores('HYPNOSIS', setup=guts)
    check('the player has Guts: HYPNOSIS still beats the attack', wins(s), f'{s}')
    for move in ('TOXIC', 'WILLOWISP', 'HYPNOSIS', 'YAWN'):
        s = sc.scores(move, setup=poisoned)
        check(f'the player already poisoned: {move} loses to the attack', loses(s), f'{s}')
    for move in HAZARDS:
        s = sc.scores(move, setup=last_mon)
        check(f"the player's last Pokemon: {move} loses to the attack", loses(s), f'{s}')
    for move in SCREENS:
        s = sc.scores(move, setup=enemy_half_hp)
        check(f'the AI at half HP: {move} loses to the attack', loses(s), f'{s}')
    for move in ('STEALTH_ROCK', 'REFLECT', 'HYPNOSIS'):
        s = sc.scores(move, setup=player_one_hp)
        check(f'a knockout in reach: {move} loses to the attack', loses(s), f'{s}')


def case_stat_rule():
    """Will-O-Wisp and Frostbite against a physical lead (Fearow) and a special one (Alakazam)."""
    phys, spec = Scene('FEAROW'), Scene('ALAKAZAM')
    check('Fearow has the higher Attack, Alakazam the higher Special Attack',
          phys.physical and not phys.special and spec.special and not spec.physical)
    for turns, when in ((0, 'first turn out'), (2, 'a later turn')):
        for sc, move, want, name in ((phys, 'WILLOWISP', wins, 'beats'), (phys, 'FROSTBITE', ties, 'ties with'),
                                     (spec, 'WILLOWISP', ties, 'ties with'), (spec, 'FROSTBITE', wins, 'beats')):
            s = sc.scores(move, turns=turns)
            check(f'{when}, against {sc.lead}: {move} {name} the attack', want(s), f'{s}')


def case_leech_seed_grass():
    sc = Scene('MEGANIUM')
    s = sc.scores('LEECH_SEED')
    check('Leech Seed against a Grass type loses to the attack', loses(s), f'{s}')


CASES = {n[5:]: f for n, f in list(globals().items()) if n.startswith('case_')}


def main():
    for name in (sys.argv[4:] or CASES):
        CASES[name]()
    bad = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(bad)}/{len(RESULTS)} passed' + (f'; failed: {bad}' if bad else ''))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
