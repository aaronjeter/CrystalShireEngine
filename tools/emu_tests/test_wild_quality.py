"""Wild build quality: map tiers, and what a wild
Pokemon gets on each tier.

    python3 test_wild_quality.py ROM SYM STATE [N]

For maps of each tier: GetWildQualityTier, then N wild Pokemon built by the game's
own LoadEnemyMon path (_LoadEnemyMon + SetEnemyMonAbility) as in a wild battle:
DVs, held item rate, hidden ability rate and moves (egg/TM moves against the
level-up set on tier 0). Also WildQualityDVs on a shiny Speed/Special byte.
"""
import sys
from collections import Counter

from battle_test import Game

ROM, SYM, STATE = sys.argv[1:4]
N = int(sys.argv[4]) if len(sys.argv) > 4 else 40
RESULTS = []
MAPS = [('ROUTE_29', 0), ('UNION_CAVE_1F', 1), ('SAFARI_ZONE_EAST', 2), ('SILVER_CAVE_ROOM_1', 3)]
SPECIES = [('GEODUDE', 30), ('DRATINI', 30), ('MACHOP', 40)]


def check(name, ok, info=''):
    RESULTS.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def addr(g, label):
    return g.sym[label]


def callasm(g, code):
    g.run_script(f'TestScript:\n\tcallasm .code\n\tend\n.code\n{code}\tret\n')
    g.frames(8)
    for _ in range(100):
        if not g.rd('wScriptRunning'):
            break
        g.frames(4)


def far(g, label):
    b, a = addr(g, label)
    return f'\trst $08\n\tdb {b}\n\tdw {a}\n'


def ram(g, label):
    return addr(g, label)[1]


def tier(g):
    callasm(g, far(g, 'GetWildQualityTier') + f'\tld [{ram(g, "wScriptVar")}], a\n')
    return g.rd('wScriptVar')


def build(g, species, level):
    idx = g.const16(species)
    callasm(g, f'''	ld a, WILD_BATTLE
	ld [{ram(g, "wBattleMode")}], a
	xor a
	ld [{ram(g, "wBattleType")}], a
	ld [{ram(g, "wWildSpawnBattle")}], a
	ld [{ram(g, "wEnemySubStatus5")}], a
	ld [{ram(g, "wAbilitySlotOverride")}], a
	ld hl, {idx}
	call {addr(g, "GetPokemonIDFromIndex")[1]}
	ld [{ram(g, "wTempEnemyMonSpecies")}], a
	ld a, {level}
	ld [{ram(g, "wCurPartyLevel")}], a
''' + far(g, '_LoadEnemyMon') + far(g, 'SetEnemyMonAbility') + f'''	xor a
	ld [{ram(g, "wBattleMode")}], a
''')
    dvs = g.rd('wEnemyMonDVs', 2)
    return {
        'dvs': [dvs[0] >> 4, dvs[0] & 15, dvs[1] >> 4, dvs[1] & 15],
        'spdspc': dvs[1],
        'item': g.rd('wEnemyMonItem'),
        'hidden': (g.rd('wEnemyAbilitySlot') & 3) == 2,
        'moves': tuple(g.rd('wEnemyMonMoves', 4)),
        'evs': sum(g.rd('wWildMonEVs', 6)),
    }


def move_name(g, move_id):
    if not move_id:
        return '-'
    callasm(g, f'\tld a, {move_id}\n\tld [{ram(g, "wNamedObjectIndex")}], a\n'
               f'\tcall {addr(g, "GetMoveName")[1]}\n')
    return decode(g)


def decode(g):
    from harness import CHARS
    out = ''
    for c in g.rd('wStringBuffer1', 13):
        if c == 0x50:
            break
        out += CHARS.get(c, '?')
    return out


def main():
    g = Game(ROM, SYM, STATE)
    base_moves = {}
    base_items = {}
    base_evs = {}
    for mapc, want in MAPS:
        g.run_script(f'TestScript:\n\twarp {mapc}, 4, 4\n\tend\n')
        g.frames(200)
        t = tier(g)
        check(f'{mapc}: tier {want}', t == want, t)
        for sp, lv in SPECIES:
            mons = [build(g, sp, lv) for _ in range(N)]
            dv_mean = sum(sum(m['dvs']) for m in mons) / (4 * N)
            dv_min = min(min(m['dvs']) for m in mons)
            items = sum(1 for m in mons if m['item']) / N
            hidden = sum(1 for m in mons if m['hidden']) / N
            movesets = Counter(m['moves'] for m in mons)
            shiny = sum(1 for m in mons if m['spdspc'] == 0xff)
            evs = sum(m['evs'] for m in mons) / N
            if t == 0:
                base_evs[sp] = evs
            want_ev = (1, 1.25, 1.5, 2)[t]
            check(f'  {sp}: EVs x{want_ev} (about level x 3 on tier 0)',
                  abs(evs / base_evs[sp] - want_ev) < 0.12 * want_ev, f'{evs:.0f} vs {base_evs[sp]:.0f}')
            if t == 0:
                base_moves[sp] = movesets.most_common(1)[0][0]
                base_items[sp] = items
            changed = sum(1 for m in mons if m['moves'] != base_moves.get(sp))
            print(f'  {sp} L{lv}: DV mean {dv_mean:.1f} min {dv_min}, item {items:.0%}, hidden {hidden:.0%}, '
                  f'movesets changed {changed}/{N}, shiny {shiny}')
            if t == 0:
                check(f'  {sp}: tier 0 keeps one level-up moveset', len(movesets) == 1, movesets)
            if t == 1:
                check(f'  {sp}: tier 1 changes about a third of movesets', 0 < changed < N * 0.7, changed)
            if t >= 2:
                check(f'  {sp}: tier {t} changes every moveset (or none can be improved)',
                      changed in (0, N) or changed > N * 0.9, changed)
            if t == 2:
                check(f'  {sp}: tier 2 DVs never below 8', dv_min >= 8, dv_min)
            if t == 3:
                check(f'  {sp}: tier 3 DVs all 15 (Special 14 when not shiny)',
                      all(m['dvs'][:3] == [15, 15, 15] and m['dvs'][3] >= 14 for m in mons))
                check(f'  {sp}: tier 3 holds an item about as often as tier 0 or more', items >= base_items[sp] - 0.15, items)
            check(f'  {sp}: no shiny from the better DVs', shiny == 0, shiny)
            # show the most common moveset by name
            ms = movesets.most_common(2)
            for mv, k in ms:
                print('    ', k, 'x', ', '.join(move_name(g, x) for x in mv))
    # a shiny Speed/Special byte stays shiny
    g.run_script('TestScript:\n\twarp SILVER_CAVE_ROOM_1, 4, 4\n\tend\n')
    g.frames(200)
    callasm(g, '\tld b, $12\n\tld c, SHINY_SPDSPC_DV\n' + far(g, 'WildQualityDVs') +
            f'\tld a, c\n\tld [{ram(g, "wScriptVar")}], a\n')
    check('a shiny Speed/Special byte stays shiny on tier 3', g.rd('wScriptVar') == 0xff, hex(g.rd('wScriptVar')))
    print(f'{sum(RESULTS)}/{len(RESULTS)} passed')


main()
