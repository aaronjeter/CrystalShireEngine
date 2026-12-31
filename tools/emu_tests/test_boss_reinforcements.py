"""Boss reinforcements (BOSS_DOUBLE, boss_call): a wild boss fight in the double battle
layout, the boss alone; boss_call brings allies.

The test boss is Articuno's record, ROM-patched: BOSS_DOUBLE, an aura that calls a fixed
ally (Pidgey, level 5) and a bar-1 phase that calls one of the map's wild Pokemon (level
from the map). The command lists and ally records go in free ROM0 space (16 bytes, found in the map file; the
header gap at $0063 is the harness's own).

usage: test_boss_reinforcements.py ROM SYM STATE [case ...]
Cases: start, fight, ball, single
"""
import sys
import battle_test as bt
from battle_test import Game, SCENE_OFF
from test_wild_doubles import WildBattle, logs

ROM, SYM, STATE = sys.argv[1:4]
ARGS = sys.argv[4:]
RESULTS = []
PARTY = [('MACHAMP', 100, None, ['KARATE_CHOP', 'CROSS_CHOP']), ('ARCANINE', 100, None, ['EMBER'])]


def check(name, ok, info=''):
    RESULTS.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def rom0_free(need):
    """an empty range of ROM0 past the header with room for `need` bytes (the map file)"""
    import re
    rom0 = False
    for l in open(SYM[:-3] + 'map'):
        if l.startswith('ROM0'):
            rom0 = True
        elif l.startswith('ROMX'):
            break
        m = re.search(r'EMPTY: \$(\w+)-\$(\w+) \(\$(\w+) bytes', l)
        if rom0 and m and int(m.group(1), 16) >= 0x150 and int(m.group(3), 16) >= need:
            return int(m.group(1), 16)
    raise RuntimeError(f'no {need} free bytes in ROM0')


def patch_boss(g, double=True, flags=0):
    boss = g.const('BOSS_ARTICUNO')
    rec = g.rom_addr('BossRecords') + (boss - 1) * g.const('BOSS_RECORD_SIZE')
    call, end = g.const('BOSSCMD_CALL'), g.const('BOSSCMD_END')
    pidgey = g.const('PIDGEY')
    aura = rom0_free(16)
    ally1, phases, bar1, ally2 = aura + 4, aura + 7, aura + 9, aura + 13
    g.poke_rom(aura, [call, ally1 & 0xff, ally1 >> 8, end])
    g.poke_rom(ally1, [pidgey & 0xff, pidgey >> 8, 5])
    g.poke_rom(phases, [bar1 & 0xff, bar1 >> 8])
    g.poke_rom(bar1, [call, ally2 & 0xff, ally2 >> 8, end])
    g.poke_rom(ally2, [0, 0, 0])  # the map's, its own level
    f = flags | (g.const('BOSS_DOUBLE') if double else 0)
    g.poke_rom(rec, [1, f, aura & 0xff, aura >> 8, phases & 0xff, phases >> 8])
    return boss


def start(g, boss, level=30):
    g.run_script(f"TestScript:\n\twarp ROUTE_29, 10, 10\n\tend\n")
    g.frames(300)
    g.wr('wOptions', [0x01 | SCENE_OFF])
    g.run_script(f"TestScript:\n\tloadmem ${g.sym['wBossID'][1]:04x}, {boss}\n"
                 f"\tloadwildmon ARTICUNO, {level}\n\tstartbattle\n\treloadmapafterbattle\n\tend")
    for _ in range(600):
        g.frames(2)
        if g.in_battle():
            break


def game(items=None, party=PARTY):
    g = Game(ROM, SYM, STATE)
    g.rom_path = ROM
    g.seed()
    g.clear_bag()
    g.set_party(party, items) if items else g.set_party(party)
    g.wr('wHardMode', [1])  # normal: Articuno has 1 extra bar
    g.wr('wWildLevel', [10])  # the boss: level 40; the ally: level 15
    return g


def ot(g):
    n = g.rd('wOTPartyCount')
    psize = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    return n, [g.rd(f'wOTPartyMon1Level+{i * psize}') for i in range(n)]


def case_start():
    g = game()
    boss = patch_boss(g)
    start(g, boss)
    seen = {}

    def first():
        seen['double'] = g.rd('wDoubleBattle')
        seen['ot'] = ot(g)
        seen['empty'] = g.rd('wEmptyBattlerSlots') & ~bt.CLOSED_SLOTS
        seen['bars'] = g.rd('wBossBarsLeft')
    b = WildBattle(g, [('run',)], on_first=first)
    recs = b.run()
    log = logs(recs)
    check('start: a double battle', seen.get('double') == 1, seen)
    check('start: the boss and the ally it called (level 15: scaled)', seen.get('ot', (0, []))[0] == 2 and
          seen['ot'][1] == [40, 15], seen.get('ot'))
    check('start: the ally is out at once', seen.get('empty') == 0, seen.get('empty'))
    check('start: the boss keeps its bars', seen.get('bars') == 1, seen.get('bars'))
    check('start: "called for help!"', any('called for help' in m for m in log), log[:8])
    check('start: "Wild Pidgey joined the battle!"', any('Pidgey' in m and 'joined' in m for m in log), log[:8])
    check('start: can\'t run (a boss)', any("Can't escape" in m or 'escape' in m.lower() for m in log), log[-4:])


def case_fight():
    g = game()
    boss = patch_boss(g)
    start(g, boss)
    seen = []

    def each():
        seen.append((ot(g)[0], g.rd('wBossBarsLeft'), g.rd('wEmptyBattlerSlots') & ~bt.CLOSED_SLOTS))
    # P1 hits the boss, P2 the ally
    b = WildBattle(g, [('move', 0, 0), ('move', 0, 1)] * 12)
    b.on_menu = each
    recs = b.run()
    log = logs(recs)
    # (a frame caught while the line prints logs its end alone: only whole lines count)
    calls = sum('called for help' in m and not m.startswith('called') for m in log)
    joins = [m for m in log if 'joined' in m]
    check('fight: a second call when the bar broke', calls == 2, calls)
    check('fight: a map ally joined too', len(joins) == 2, joins)
    check('fight: three in the OT party', g.rd('wOTPartyCount') == 3, g.rd('wOTPartyCount'))
    check('fight: won when the boss fell', recs[-1]['result'] & 0xf == 0 and
          any('Articuno' in m and 'fainted' in m for m in log), recs[-1]['result'])
    print(log) if '-v' in ARGS else None
    last = [m for m in log if 'fainted' in m]
    check('fight: the boss fainting ends it', last and 'Articuno' in last[-1], last)


def case_ball():
    # Machamp only splashes and Arcanine's Heat Wave hits both foes: the hit that breaks the boss's bar
    # can't KO it, and the next ball goes before any move.
    g = game(items=[('MASTER_BALL', 5)],
             party=[('MACHAMP', 100, None, ['SPLASH']), ('ARCANINE', 100, None, ['HEAT_WAVE'])])
    boss = patch_boss(g)
    start(g, boss)
    # a ball with the boss's bar left: it bounces; then break the bar; then catch it
    b = WildBattle(g, [('throw', 'MASTER_BALL', 1)]
                   + [('move', 0, 0), ('move', 0, 0), ('throw', 'MASTER_BALL', 1)] * 4)
    recs = b.run()
    log = logs(recs)
    print(log) if '-v' in ARGS else None
    check('ball: it bounces while the boss has a bar left', any('bounce' in m.lower() for m in log),
          [m for m in log if 'ball' in m.lower()][:4])
    got = [m for m in log if 'Gotcha' in m]
    check('ball: aimed at the boss even with the ally picked: caught', bool(got) and 'Articuno' in got[0], got)
    check('ball: the battle ends at the catch', len(got) == 1 and not any('fainted' in m and 'Articuno' in m
                                                                         for m in log))
    n = g.rd('wPartyCount')
    check('ball: Articuno in the party', n == 3, n)


def case_single():
    # without BOSS_DOUBLE: a single battle; boss_call does nothing
    g = game()
    boss = patch_boss(g, double=False, flags=g.const('BOSS_CAN_FLEE'))
    start(g, boss)
    seen = {}

    def first():
        seen['double'] = g.rd('wDoubleBattle')
    recs = WildBattle(g, [('run',)], on_first=first).run()
    log = logs(recs)
    check('single: not a double battle', seen.get('double') == 0, seen)
    check('single: no call', not any('called for help' in m for m in log), log[:6])


def main():
    for c in ARGS or ['start', 'fight', 'ball', 'single']:
        try:
            globals()['case_' + c]()
        except Exception as e:
            import traceback
            traceback.print_exc()
            check(f'{c}: ran', False, repr(e))
    print(f'{sum(RESULTS)}/{len(RESULTS)} passed')


if __name__ == '__main__':
    main()
