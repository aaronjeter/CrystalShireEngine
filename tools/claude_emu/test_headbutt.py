"""Headbutt trees (engine/events/treemons.asm): every tree of a map has the same Pokemon and the
same odds, whatever the player's ID.

    python3 test_headbutt.py ROM SYM STATE

- The tables: each adds up to 100; every map with a headbutt tree the player can reach has a
  table (but NO_TABLE), and every map with a table has such a tree.
- In the game: TreeMonEncounter called CALLS times for each of three player IDs.
"""
import os
import re
import sys

from battle_test import Game

ROM, SYM, STATE = sys.argv[1:4]
CSE = os.environ.get('CSE', '.')
sys.path.insert(0, os.path.join(CSE, 'tools'))
import progression_check as pc  # noqa: E402

CALLS = 200
NO_TABLE = {'DRAGONS_DEN_B1F'}  # four tree tiles, left without Pokemon on purpose
RESULTS = []


def check(name, ok, info=''):
    RESULTS.append(bool(ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def read(path):
    return open(os.path.join(CSE, path), encoding='latin-1').read()


def tables():
    out = {}
    names = []
    for line in read('game/data/wild/treemons.asm').split('\n'):
        m = re.match(r'(TreeMonSet_\w+):', line)
        if m:
            names.append(m[1])
            out[m[1]] = []
        m = re.match(r'\s*dbbw\s+(\d+),\s*\d+,\s*(\w+)', line)
        if m:
            for n in names:
                out[n].append((int(m[1]), m[2]))
        if re.match(r'\s*db\s+-1', line):
            names = []
    return out


def reachable_trees():
    """{map: headbutt tree tiles next to a tile some start can reach}"""
    w = pc.World(CSE)
    pc.setup_consts(w)
    s = pc.Scripts(w)
    solvers = [pc.Solver(w, s, st).solve() for st in ('johto', 'kanto', 'hoenn')]
    tree = {w.coll['COLL_HEADBUTT_TREE'], w.coll['COLL_HEADBUTT_TREE_1D']}
    out = {}
    for mc, mp in w.maps.items():
        wd, ht = 2 * mp['w'], 2 * mp['h']
        for y in range(ht):
            for x in range(wd):
                if not tree & set(w.tile_coll(mp, x, y) or []):
                    continue
                near = [(x + a, y + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= x + a < wd and 0 <= y + b < ht]
                if any(S.reached.get(mc) and S.reached[mc][v * wd + u] for S in solvers for u, v in near):
                    out[mc] = out.get(mc, 0) + 1
    return out


def case_tables():
    t = tables()
    bad = {k: sum(p for p, _ in v) for k, v in t.items() if sum(p for p, _ in v) != 100}
    check('every table adds up to 100', not bad, bad or '')
    maps = set(re.findall(r'treemon_map\s+(\w+),\s*TREEMON_SET_(?!ROCK)\w+', read('game/data/wild/treemon_maps.asm')))
    trees = reachable_trees()
    missing = set(trees) - maps - NO_TABLE
    check('every map with trees has a table', not missing, missing or f'{len(trees)} maps; without: {sorted(NO_TABLE)}')
    check('every map with a table has trees', not maps - set(trees), maps - set(trees) or '')


def case_odds():
    g = Game(ROM, SYM, STATE)
    g.frames(30)
    g.run_script('TestScript:\n\twarp ROUTE_31, 12, 10\n\tend\n')
    g.frames(300)
    bank, addr = g.sym['TreeMonEncounter']
    tmp, out = g.sym['wTempWildMonSpecies'][1], g.sym['wOTPartyMon1'][1]
    total = {}
    for pid in (0, 12345, 54321):
        g.wr('wPlayerID', [pid >> 8, pid & 0xff])
        g.run_script(f'''TestScript:
	callasm .code
	end
.code
	ld b, {CALLS}
	ld hl, ${out:04x}
.loop
	push bc
	push hl
	rst $08
	db {bank}
	dw ${addr:04x}
	pop hl
	pop bc
	ld a, [${tmp:04x}]
	ld [hli], a
	dec b
	jr nz, .loop
	ret
''')
        g.frames(120)
        got = g.rd('wOTPartyMon1', CALLS)
        hits = sum(1 for x in got if x)
        check(f'player ID {pid}: about half the headbutts find something', 0.38 < hits / CALLS < 0.62, f'{hits}/{CALLS}')
        for x in got:
            if x:
                total[x] = total.get(x, 0) + 1
    want = tables()['TreeMonSet_Route']
    n = sum(total.values())
    check('as many species as the table has', len(total) == len(want), total)
    shares = sorted((v / n for v in total.values()), reverse=True)
    target = sorted((p / 100 for p, _ in want), reverse=True)
    check('... in its proportions', all(abs(a - b) < 0.08 for a, b in zip(shares, target)), [round(x, 2) for x in shares])
    level = g.rd('wCurPartyLevel')
    check('the level: the wild level + 2', level in (0, g.rd('wWildLevel') + 2), level)


case_tables()
case_odds()
print(f'{sum(RESULTS)}/{len(RESULTS)} passed')
sys.exit(0 if all(RESULTS) else 1)
