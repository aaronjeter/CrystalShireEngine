"""Wild double battles (engine/battle/wild_doubles.asm).

    python3 test_wild_doubles.py ROM SYM STATE [case ...] [--shots DIR]

Cases:
  win     - a wild pair (wWildDoublePartner): the double battle, "Wild X and Y appeared!",
            both foes' wild data, beating both: the battle ends at the second, Exp for each
  run     - running away against the faster foe
  solo    - one fit party Pokémon: 1v2
  roar    - Roar fails in a wild double
"""
import os
import sys

import battle_test as bt
from battle_test import Game, SCENE_OFF
from test_doubles import DoublesBattle, slot_reader

ROM, SYM, STATE = sys.argv[1:4]
ARGS = [a for a in sys.argv[4:]]
SHOTS = None
if '--shots' in ARGS:
    i = ARGS.index('--shots')
    SHOTS = ARGS[i + 1]
    del ARGS[i:i + 2]
RESULTS = []
E1, E2 = 2, 3


def check(name, ok, info=''):
    RESULTS.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def callasm(g, code):
    g.run_script(f'TestScript:\n\tcallasm .code\n\tend\n.code\n{code}\tret\n')
    g.frames(8)
    for _ in range(100):
        if not g.rd('wScriptRunning'):
            break
        g.frames(4)


def set_partner(g, species, level):
    """wWildDoublePartner = species (its 8-bit ID), at level"""
    callasm(g, f'''	ld hl, {g.const(species)}
	call {g.sym['GetPokemonIDFromIndex'][1]}
	ld b, a
	ld a, {g.sym['wWildDoublePartner'][0]}
	ldh [$ff70], a
	ld a, b
	ld [{g.sym['wWildDoublePartner'][1]}], a
	ld a, {level}
	ld [{g.sym['wWildDoublePartnerLevel'][1]}], a
	ld a, 1
	ldh [$ff70], a
''')


def wild_double(party, sp1, lv1, sp2, lv2, actions, setup=None, on_first=None):
    g = Game(ROM, SYM, STATE)
    g.rom_path = ROM
    g.seed()
    g.clear_bag()
    g.set_party(party)
    if setup:
        setup(g)
    set_partner(g, sp2, lv2)
    g.start_wild(sp1, lv1, 0x01 | SCENE_OFF)
    b = DoublesBattle(g, actions, on_first=lambda: on_first(g) if on_first else None)
    if SHOTS:
        os.makedirs(SHOTS, exist_ok=True)
        b.shots = SHOTS
    g.exp_before = exps(g)
    recs = b.run()
    return g, recs


def exps(g):
    psize = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    out = []
    for i in range(g.rd('wPartyCount')):
        e = g.rd(f'wPartyMon1Exp+{i * psize}', 3)
        out.append(e[0] << 16 | e[1] << 8 | e[2])
    return out


def logs(recs):
    return [m for r in recs for m in r['log']]


def case_win():
    seen = {}

    def first(g):
        seen['double'] = g.rd('wDoubleBattle')
        seen['mode'] = g.rd('wBattleMode')
        seen['ot'] = g.rd('wOTPartyCount', 3)
        seen['empty'] = g.rd('wEmptyBattlerSlots')
        psize = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
        seen['lv'] = [g.rd(f'wOTPartyMon1Level+{i * psize}') for i in range(2)]
        seen['rules'] = g.rd('wNuzlockeEncounter')
    party = [('MACHOP', 12, None, ['KARATE_CHOP']), ('GROWLITHE', 12, None, ['EMBER'])]
    size = None
    g, recs = wild_double(party, 'PIDGEY', 3, 'RATTATA', 4,
                          [('move', 0, 0), ('move', 0, 1)] * 6, on_first=first)
    log = logs(recs)
    check('win: a double battle', seen.get('double') == 1, seen)
    check('win: still a wild battle', seen.get('mode') == g.const('WILD_BATTLE'), seen.get('mode'))
    check('win: both foes in the OT party', seen.get('ot', [0])[0] == 2 and all(seen['ot'][1:]), seen.get('ot'))
    check('win: both foes out', seen.get('empty') == 0, seen.get('empty'))
    check('win: their levels', seen.get('lv') == [3, 4], seen.get('lv'))
    check('win: intro text', 'Wild Pidgey and Rattata' in log and 'and Rattata appeared!' in log, log[:2])
    check('win: no "sent out" text', not any('sent out' in m for m in log))
    check('win: both fainted', sum('fainted' in m for m in log) == 2, [m for m in log if 'fainted' in m])
    gain = [b - a for a, b in zip(g.exp_before, exps(g))]
    check('win: Exp for both party Pokémon', all(x > 0 for x in gain), gain)
    check('win: won', recs[-1]['result'] & 0xf == 0, recs[-1]['result'])


def case_run():
    # the foe opposite P1 is slower than the player's Pokémon, the other far faster:
    # without the faster foe's Speed, the first attempt always succeeds
    failed = 0
    for trial in range(3):
        g, recs = wild_double([('SLOWPOKE', 10, None, ['TACKLE'])], 'SLOWPOKE', 3, 'JOLTEON', 60,
                              [('run',)] * 10)
        log = logs(recs)
        first = next((m for m in log if 'escape' in m or 'Got away' in m), None)
        failed += first is not None and 'escape' in first
        if failed:
            break
    check('run: the faster foe counts', failed > 0)
    g, recs = wild_double([('JOLTEON', 60, None, ['TACKLE'])], 'SLOWPOKE', 3, 'RATTATA', 3, [('run',)])
    log = logs(recs)
    check('run: faster than both: got away', any('Got away' in m for m in log) and recs[-1]['result'] & 0xf == 2,
          (log, recs[-1]['result']))


def case_solo():
    seen = {}

    def first(g):
        seen['empty'] = g.rd('wEmptyBattlerSlots')
    g, recs = wild_double([('MACHOP', 14, None, ['KARATE_CHOP'])], 'PIDGEY', 3, 'RATTATA', 3,
                          [('move', 0, 0), ('move', 0, 1)] * 6, on_first=first)
    check('solo: 1v2 (P2 empty)', seen.get('empty') == 2, seen)
    check('solo: won', recs[-1]['result'] & 0xf == 0, recs[-1]['result'])


def case_roar():
    g, recs = wild_double([('GROWLITHE', 14, None, ['ROAR', 'EMBER'])], 'PIDGEY', 3, 'RATTATA', 3,
                          [('move', 0, 0)] + [('move', 1, 0), ('move', 1, 1)] * 6)
    log = logs(recs)
    i = next((i for i, m in enumerate(log) if 'used Roar' in m), -1)
    check('roar: fails', i >= 0 and 'failed' in ' '.join(log[i + 1:i + 3]), log[i:i + 3])
    check('roar: the battle goes on to a win', recs[-1]['result'] & 0xf == 0 and sum('fainted' in m for m in log) == 2,
          recs[-1]['result'])


def main():
    cases = ARGS or ['win', 'run', 'solo', 'roar']
    for c in cases:
        try:
            globals()['case_' + c]()
        except Exception as e:
            import traceback
            traceback.print_exc()
            check(f'{c}: ran', False, repr(e))
    print(f'{sum(1 for r in RESULTS if r)}/{len(RESULTS)} passed')


main()
