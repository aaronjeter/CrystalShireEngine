"""Wild build quality in real battles: a tier 3 (Silver Cave) and a tier 0 (Route 29)
wild battle from a script (loadwildmon + startbattle, as legendary encounters do),
caught with a Master Ball: the battle Pokemon and the caught one have the tier's
DVs, moves and EVs. Also an overworld spawn's DVs on tier 3.

usage: test_wild_quality_battle.py ROM SYM STATE
"""
import sys

import battle_test as bt
from battle_test import Game, Battle, SCENE_OFF

ROM, SYM, STATE = sys.argv[1:4]
RESULTS = []


def check(name, ok, info=''):
    RESULTS.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def catch_on(mapc, species, level):
    g = Game(ROM, SYM, STATE)
    g.seed()
    g.clear_bag()
    g.run_script(f'TestScript:\n\twarp {mapc}, 4, 4\n\tend\n')
    g.frames(200)
    g.set_party([('SNORLAX', 50, None, ['TACKLE'])], items=[('MASTER_BALL', 1)])
    g.start_wild(species, level, 0x01 | SCENE_OFF)
    for _ in range(400):
        t = g.screen_text()
        if 'Fight' in t and 'Run' in t:
            break
        g.press('B', hold=2, after=6)
    g.frames(60)
    enemy = {'dvs': g.rd('wEnemyMonDVs', 2), 'moves': g.rd('wEnemyMonMoves', 4),
             'evs': g.rd('wWildMonEVs', 6), 'stats': g.rd('wEnemyMonStats', 10)}
    Battle(g, [('item', 'MASTER_BALL', None)]).at_menu()
    for _ in range(1500):
        g.frames(4)
        if g.rd('wPartyCount') == 2 and not g.in_battle():
            break
        g.press('B', hold=2, after=2)
    caught = {'dvs': g.rd('wPartyMon2DVs', 2), 'moves': g.rd('wPartyMon2Moves', 4),
              'evs': g.rd('wPartyMon2EVs', 6), 'count': g.rd('wPartyCount'),
              'species': g.rd('wPartyMon2Species')}
    return g, enemy, caught


def main():
    for mapc, tier in (('SILVER_CAVE_ROOM_1', 3), ('ROUTE_29', 0)):
        g, e, c = catch_on(mapc, 'MACHOP', 40)
        dv = [e['dvs'][0] >> 4, e['dvs'][0] & 15, e['dvs'][1] >> 4, e['dvs'][1] & 15]
        print(f'  {mapc}: battle DVs {dv}, moves {e["moves"]}, EVs {e["evs"]} (total {sum(e["evs"])})')
        check(f'{mapc}: caught (party of 2)', c['count'] == 2, c['count'])
        check(f'{mapc}: caught DVs = battle DVs', c['dvs'] == e['dvs'], (c['dvs'], e['dvs']))
        check(f'{mapc}: caught moves = battle moves', c['moves'] == e['moves'], (c['moves'], e['moves']))
        check(f'{mapc}: caught EVs = battle EVs', c['evs'] == e['evs'], (c['evs'], e['evs']))
        if tier == 3:
            check(f'{mapc}: tier 3 DVs 15/15/15/14+', dv[:3] == [15, 15, 15] and dv[3] >= 14, dv)
            check(f'{mapc}: tier 3 EVs well above level x 3', sum(e['evs']) > 40 * 3 * 1.4, sum(e['evs']))
            tier3_moves = e['moves']
        else:
            check(f'{mapc}: tier 0 moves differ from tier 3', e['moves'] != tier3_moves, e['moves'])
            check(f'{mapc}: tier 0 EVs about level x 3', 40 * 3 * 0.6 < sum(e['evs']) < 40 * 3 * 1.4, sum(e['evs']))

    # an overworld spawn on tier 3: PlaceWildSpawn's DVs
    g = Game(ROM, SYM, STATE)
    g.run_script('TestScript:\n\twarp SILVER_CAVE_ROOM_1, 4, 4\n\tend\n')
    g.frames(200)
    seen = []
    for _ in range(40):
        g.frames(60)
        d = g.rd('wWildSpawnDVs', 2)
        if d != [0, 0] and d not in seen:
            seen.append(d)
    good = [d for d in seen if d[0] == 0xff and d[1] in (0xfe, 0xff)]
    check('tier 3 overworld spawns: DVs 15/15/15/14+', seen and len(good) == len(seen), [bytes(d).hex() for d in seen])
    print(f'{sum(RESULTS)}/{len(RESULTS)} passed')


main()
