"""The `wildcard` party line (macros/data.asm, engine/battle/trainer_wildcard.asm): a
party slot that is one random entry of a random list, at the wildcard's level.

usage: test_wildcard.py ROM SYM STATE
"""
import os
import re
import sys
from battle_test import Game
import test_scaled_trainers as S

ROM, SYM, STATE = sys.argv[1:4]
CSE = os.environ.get('CSE', '/root/cse_pc')
check = S.check
CLS = 'COOLTRAINERM'


def read_lists():
    """{list: [(species, [moves], has item)]} from data/trainers/random_parties.asm"""
    out, cur = {}, None
    for line in open(os.path.join(CSE, 'data/trainers/random_parties.asm'), encoding='utf-8'):
        line = line.split(';')[0]
        m = re.match(r'\s*random_list\s+(\w+)', line)
        if m:
            cur = out.setdefault(m.group(1), [])
        m = re.match(r'\s*mon\s+\d+,\s*(\w+)', line)
        if m and cur is not None:
            cur.append([m.group(1), [], False, int(re.match(r'\s*mon\s+(\d+)', line).group(1))])
        m = re.match(r'\s*moves\s+(.*)', line)
        if m and cur:
            cur[-1][1] = [x.strip() for x in m.group(1).split(',')]
        if re.match(r'\s*item\s', line) and cur:
            cur[-1][2] = True
    return out


LISTS = read_lists()


def load(lines, options='', badges=0, base=10, seed=None, hard=False, patch=None):
    g = Game(ROM, SYM, STATE)
    g.seed(*([seed] if seed is not None else []))
    g.wr('wBadges', S.badge_bits(badges))
    g.set_trainer_lines(CLS, 'Test', lines, options)
    g.wr('wBaseLevel', base)
    g.wr('wHardMode', 0 if hard else 1)
    if patch:
        patch(g)
    g.run_script(f'''TestScript:
	winlosstext .win, .win
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	loadtrainer {CLS}, 1
	startbattle
	reloadmapafterbattle
	end
.win
	text "X"
	done''')
    for _ in range(600):
        g.frames(2)
        if g.in_battle() and g.rd('wOTPartyCount'):
            break
    g.frames(4)
    g.party = S.ot_party(g)
    return g


def seeds(n):
    return [0x1234 + 0x0b0d * i & 0xffff for i in range(n)]


def main():
    psy = [e[0] for e in LISTS['PSYCHIC_EASY']]

    # a fixed Pokemon that is also in the list, then three wildcards
    lines = ['mon 2, ABRA'] + ['wildcard 0, POOL, PSYCHIC_EASY'] * 3
    teams = [S.names(load(lines, seed=s).party) for s in seeds(20)]
    check('1 fixed + 3 wildcards: four Pokemon, the fixed one first', all(len(t) == 4 and t[0] == 'ABRA' for t in teams), teams[:3])
    check('the wildcards come from the list', all(x in psy for t in teams for x in t[1:]))
    check('no species twice on a team, and never the fixed one again', all(len(set(t)) == 4 for t in teams), [t for t in teams if len(set(t)) < 4])
    drawn = {x for t in teams for x in t[1:]}
    check('different loads draw different Pokemon', len(drawn) >= 7 and len({tuple(t) for t in teams}) >= 15, f'{len(drawn)} species, {len({tuple(t) for t in teams})} teams')

    # levels come from the wildcard line (the list's entries are level 7)
    g = load(['mon 0, PIDGEY', 'wildcard 3, POOL, PSYCHIC_EASY', 'wildcard 9, POOL, PSYCHIC_EASY'], base=10)
    check('levels: wBaseLevel + the wildcard line, not the entry', [l for _, l, _ in g.party] == [10, 13, 19], g.party)

    # the entry's own lines apply (the Battle Tower list has moves and items)
    tower = {e[0]: e for e in LISTS['ELITE_TOWER']}
    ok, seen = True, []
    size = None
    for s in seeds(6):
        g = load(['mon 0, PIDGEY', 'wildcard 40, POOL, ELITE_TOWER', 'wildcard 40, POOL, ELITE_TOWER'], seed=s)
        size = g.sym['wOTPartyMon2'][1] - g.sym['wOTPartyMon1'][1]
        for i, (sp, lv, moves) in enumerate(g.party[1:], 1):
            e = tower.get(sp)
            item = g.rd(f'wOTPartyMon1+{i * size + g.const("MON_ITEM")}')
            good = e is not None and moves == e[1] and bool(item) == e[2] and lv == 50
            ok &= good
            seen.append((sp, good))
    check('an entry arrives as the list defines it (moves, item), at the wildcard level', ok and len(seen) == 12, [x for x in seen if not x[1]])

    # tiers on wildcards
    lines = ['mon 0, PIDGEY', 'wildcard 0, POOL, PSYCHIC_EASY', 'wildcard 0, POOL, PSYCHIC_EASY', '\ttier 2',
             'wildcard 0, POOL, PSYCHIC_EASY', '\ttier 3', 'mon 0, RATTATA', '\ttier 2']
    counts = [len(load(lines, badges=b).party) for b in (0, 4, 14)]
    check('tier 2 / tier 3 wildcards join at 4 and 14 badges', counts == [2, 4, 5], counts)
    g = load(lines, badges=4)
    check('a Pokemon after a skipped wildcard still loads', S.names(g.party)[-1] == 'RATTATA', g.party)

    # a scaled party: the drawn Pokemon evolve for their level, and stay different
    lines = ['mon 0, PIDGEY'] + ['wildcard 30, POOL, PSYCHIC_EASY'] * 5
    teams = [S.names(load(lines, 'SCALED', base=20, seed=s).party) for s in seeds(12)]
    evolved = {x for t in teams for x in t[1:] if x not in psy}
    check('SCALED: six Pokemon, drawn ones evolved, none twice', all(len(t) == 6 and len(set(t)) == 6 for t in teams) and len(evolved) >= 4,
          f'{sorted(evolved)[:8]} {[t for t in teams if len(set(t)) < 6]}')

    # a list too small for the team: the load still finishes, with a repeat
    def one_entry(g):
        g.poke_rom(g.rom_addr('RandomList_BIRDS_EASY'), [1])
    g = load(['wildcard 0, POOL, BIRDS_EASY'] * 3, patch=one_entry)
    first = LISTS['BIRDS_EASY'][0][0]
    check('a one-entry list for three wildcards: three of that entry (no hang)', S.names(g.party) == [first] * 3, g.party)

    # hard teams, doubles
    lines = ['mon 0, PIDGEY', 'hard', 'mon 0, RATTATA', 'wildcard 1, POOL, PSYCHIC_EASY', 'wildcard 1, POOL, ROCKET_EASY']
    n, h = load(lines).party, load(lines, hard=True).party
    rocket = [e[0] for e in LISTS['ROCKET_EASY']]
    check('a hard team with wildcards from two lists; the Normal team is untouched',
          S.names(n) == ['PIDGEY'] and len(h) == 3 and h[0][0] == 'RATTATA' and h[1][0] in psy and h[2][0] in rocket, f'{n} {h}')
    lines = ['wildcard 0, POOL, PSYCHIC_EASY', 'wildcard 0, POOL, PSYCHIC_EASY', 'hard', 'mon 0, RATTATA', 'mon 0, PIDGEY']
    h = load(lines, hard=True).party
    check('a Normal team of wildcards is skipped correctly for the hard team', S.names(h) == ['RATTATA', 'PIDGEY'], h)
    g = load(['wildcard 0, POOL, PSYCHIC_EASY', 'wildcard 0, POOL, PSYCHIC_EASY'], 'DOUBLES')
    single = load(['wildcard 0, POOL, PSYCHIC_EASY', 'wildcard 0, POOL, PSYCHIC_EASY'])
    check('a DOUBLES party of two wildcards starts a double battle', len(g.party) == 2 and len(set(S.names(g.party))) == 2
          and g.rd('wDoubleBattle') and not single.rd('wDoubleBattle'), f'{g.party} {g.rd("wDoubleBattle"):#x}')

    # ENTRY_LEVEL and random_mons (a team of ENTRY_LEVEL wildcards)
    birds = {e[0]: e[3] for e in LISTS['BIRDS_EASY']}
    ok, teams = True, []
    for s_ in seeds(8):
        p = load(['mon 0, RATTATA', 'wildcard ENTRY_LEVEL, POOL, BIRDS_EASY', 'wildcard ENTRY_LEVEL, POOL, BIRDS_EASY'], seed=s_).party
        teams.append(p)
        ok &= len(p) == 3 and p[1][0] != p[2][0] and all(sp in birds and lv == 10 + birds[sp] for sp, lv, _ in p[1:])
    check('ENTRY_LEVEL: each drawn Pokemon is at its own entry level', ok, [(sp, lv) for t in teams[:3] for sp, lv, _ in t[1:]])
    ok, teams = True, []
    for s_ in seeds(10):
        p = load(['random_mons 3, BIRDS_EASY'], seed=s_).party
        teams.append(S.names(p))
        ok &= len(p) == 3 and len(set(S.names(p))) == 3 and all(sp in birds and lv == 10 + birds[sp] for sp, lv, _ in p)
    check('random_mons 3: three different entries at their own levels', ok and len({tuple(t) for t in teams}) >= 7, teams[:3])
    p = load(['random_mons 6, TRIAL_EASY']).party
    check('random_mons 6: a full team', len(p) == 6 and len(set(S.names(p))) == 6, S.names(p))
    counts = [len(load(['random_mons 3, PSYCHIC_EASY'], 'SCALED', badges=b).party) for b in (0, 4, 14)]
    check('a SCALED random team draws one more per badge tier', counts == [3, 4, 5], counts)
    counts = [len(load(['random_mons 5, PSYCHIC_EASY'], 'SCALED', badges=b).party) for b in (0, 4, 14)]
    check('... up to six', counts == [5, 6, 6], counts)
    counts = [len(load(['random_mons 3, PSYCHIC_EASY'], badges=b).party) for b in (0, 14)]
    check('a random team that is not SCALED stays the same size', counts == [3, 3], counts)
    lines = ['random_mons 2, PSYCHIC_EASY', 'hard', 'random_mons 4, ROCKET_EASY']
    n, h = load(lines).party, load(lines, hard=True).party
    check('random teams as Normal and hard teams', len(n) == 2 and all(x in psy for x in S.names(n)) and len(h) == 4
          and all(x in rocket for x in S.names(h)), f'{S.names(n)} {S.names(h)}')

    bad = [n for n, ok in S.RESULTS if not ok]
    print(f'{len(S.RESULTS) - len(bad)}/{len(S.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
