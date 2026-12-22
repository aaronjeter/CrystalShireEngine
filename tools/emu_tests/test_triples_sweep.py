"""Every move effect once in a triple battle (step 5 of triples and raids): no battle may get
stuck, and the battlers must agree with their party structs at every menu.

    python3 test_triples_sweep.py ROM.gbc ROM.sym STATE [MOVE ...]      (JOBS=n: n processes)

One move per effect (the first in data/moves/moves.asm), twelve a battle, known by both sides.
Each is used at a foe and, in a second battle, at an ally two slots away. This checks that
nothing breaks, not that each effect does the right thing. Transform and Mimic-like moves can
trip the PP check (the battler's moves aren't its party's).
"""
import os
import re
import sys
from multiprocessing import Pool

import battle_test as bt
import test_triples as tt
from test_triples import E1, E2, E3, P1, P2, P3

TARGETS = [(E3, P3, P1), (P3, E1, E2), (E2, P1, P2)]  # P1's, P2's, P3's target in each battle


def moves_by_effect():
    out = {}
    for l in open(f'{bt.CSE}/data/moves/moves.asm', encoding='latin-1'):
        m = re.match(r'\s+move (EFFECT_\w+)[^;]*;\s*(\w+)', l)
        if m and m[2] != 'STRUGGLE':
            out.setdefault(m[1], m[2])
    return out


def battle(job):
    rom, sym, state, moves, targets = job
    sets = [(moves[i::3] + ['SPLASH'])[:4] for i in range(3)]
    mons = ['SNORLAX', 'MILTANK', 'BLISSEY', 'SNORLAX', 'MILTANK', 'BLISSEY']
    party = [(sp, 80, None, sets[i] if i < 3 else ['TACKLE', 'SPLASH']) for i, sp in enumerate(mons)]
    trainer = [(60, sp, None, sets[2 - i] if i < 3 else ['TACKLE']) for i, sp in enumerate(mons)]
    n = max(len(s) for s in sets)
    actions = [('move', t % n, targets[i]) for t in range(n + 1) for i in range(3)]
    try:
        r = tt.Run(rom, sym, state, party, trainer, actions, max_menus=3 * (n + 1), cls='COOLTRAINERM')
    except Exception as e:
        return moves, targets, [f'{type(e).__name__}: {e}'[:300]], ''
    problems = [r.error] if r.error else []
    problems += [str(p) for p in bt.check_slots(r.recs, rom, r.g.sym)]
    return moves, targets, problems, r.log()


def main():
    rom, sym, state = sys.argv[1:4]
    moves = sys.argv[4:] or list(moves_by_effect().values())
    jobs = [(rom, sym, state, moves[i:i + 12], t) for i in range(0, len(moves), 12) for t in TARGETS]
    print(f'{len(moves)} moves, {len(jobs)} battles', flush=True)
    bad = 0
    with Pool(int(os.environ.get('JOBS', os.cpu_count() or 2))) as p:
        for ms, t, problems, log in p.imap_unordered(battle, jobs):
            bad += bool(problems)
            print(('PASS ' if not problems else 'FAIL ') + f'{t} ' + ' '.join(ms), flush=True)
            for x in problems[:6]:
                print('    ', x[:400])
            if problems or os.environ.get('SHOW'):
                print('     log:', log[-1500:] if not os.environ.get('SHOW') else log)
    print(f'{len(jobs) - bad}/{len(jobs)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
