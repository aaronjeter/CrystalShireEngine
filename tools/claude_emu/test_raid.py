"""Raids (BOSS_RAID, engine/battle/raid.asm): the player's three against one wild boss.

    python3 test_raid.py ROM.gbc ROM.sym STATE [case ...]      (SHOW=1 prints every menu's log)

The boss is Articuno's record, ROM-patched (`boss(...)`: extra bars, flags, aura and phase
command lists) with the moves a case gives it. `Raid.acts` is the
order of the turn's moves, from the "used" texts. The last case goes through the Test Room.
"""
import os
import sys

import battle_test as bt
import test_doubles as td
from test_wild_doubles import WildBattle, callasm

P1, P2, P3 = bt.SLOT_P1, bt.SLOT_P1 + 1, bt.SLOT_P1 + 2
E1, E2, E3 = bt.SLOT_E1, bt.SLOT_E1 + 1, bt.SLOT_E1 + 2
LISTS = 'BossTDMarinaText'  # the patched command lists go over the title defense bosses' texts (same bank)
CASES = {}

TANKS = [('SNORLAX', 100, None, ['SPLASH', 'TACKLE']), ('BLISSEY', 100, None, ['SPLASH', 'TACKLE']),
         ('MILTANK', 100, None, ['SPLASH', 'TACKLE'])]
HITTERS = [('MACHAMP', 100, None, ['CROSS_CHOP', 'ROCK_SLIDE']), ('TYRANITAR', 100, None, ['ROCK_SLIDE']),
           ('GOLEM', 100, None, ['ROCK_SLIDE'])]


def case(f):
    CASES[f.__name__] = f
    return f


def patch_boss(g, bars=1, flags=0, aura=(), phases=((),)):
    """Articuno's record; aura and each phase are lists of (command, arg, arg)."""
    rec = g.rom_addr('BossRecords') + (g.const('BOSS_ARTICUNO') - 1) * g.const('BOSS_RECORD_SIZE')
    at = g.sym[LISTS][1]
    flat = g.rom_addr(LISTS) - at
    end = g.sym['BossTDAaronText'][1]
    lists = []
    for cmds in (aura,) + tuple(phases):
        code = [x if isinstance(x, int) else g.const(x) for c in cmds for x in c] + [0]
        g.poke_rom(flat + at, code)
        lists.append(at)
        at += len(code)
    g.poke_rom(flat + at, [b for a in lists[1:] for b in (a & 0xff, a >> 8)])
    g.poke_rom(rec, [bars, flags | g.const('BOSS_RAID'), lists[0] & 0xff, lists[0] >> 8, at & 0xff, at >> 8])
    assert at + 2 * bars <= end


def actions(n):
    return ('BOSSCMD_ACTIONS', n, 0)


class Raid:
    def __init__(self, rom, sym, state, party, acts=(), moves=None, boss=None, level=50, first=None, max_menus=None,
                 replace=(), bag=(), hp=None, speeds=None, speed=None, abilities=None, patch=None, shots=None,
                 fixed=False, party_moves=None, hold=None):
        g = self.g = bt.Game(rom, sym, state)
        g.rom_path = rom
        g.seed()
        bt.set_abilities(g, abilities or {})
        if fixed:
            fixed_damage(g)
        if party_moves:
            party = [(sp, lv, it, [party_moves.get(i, mv[0])]) for i, (sp, lv, it, mv) in enumerate(party)]
        g.clear_bag()
        g.set_party(party, bag)
        size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
        for i, n in (hp or {}).items():
            g.wr16(f'wPartyMon1HP+{i * size}', n)
        for i, n in enumerate(speeds or ()):
            g.wr16(f'wPartyMon1Speed+{i * size}', n)
        g.wr('wHardMode', [1])
        g.wr('wWildLevel', [0])
        patch_boss(g, **(boss or {}))
        if patch:
            patch(g)
        g.run_script('TestScript:\n\twarp ROUTE_29, 10, 10\n\tend\n')
        g.frames(300)
        g.wr('wOptions', [0x01 | bt.SCENE_OFF])
        ids = [self.move_id(m) for m in moves or ()] + [0] * (4 - len(moves or ()))
        g.seed()
        g.run_script(f"TestScript:\n\tloadmem ${g.sym['wBossID'][1]:04x}, {g.const('BOSS_ARTICUNO')}\n"
                     f"\tloadwildmon ARTICUNO, {level}\n\tstartbattle\n\treloadmapafterbattle\n\tend")
        for _ in range(600):
            g.frames(2)
            if g.in_battle():
                break
        self.b = WildBattle(g, list(acts or ()))
        self.b.replace = list(replace)
        if hold is not None:
            hold['b'] = self.b
        self.b.shots = shots
        self.start = {}
        self.seen = []
        at_menu = self.b.at_menu

        def menu():
            if not self.b.records:
                self.start = {k: g.rd(k) for k in ('wDoubleBattle', 'wRaidFlags', 'wBossActions', 'wEmptyBattlerSlots',
                                                   'hDoublesScreen', 'wBossBarsLeft', 'wBattleType')}
                self.start['areas'] = list(g.rd('wAreaSlots', 2))
                # the boss's moves (its first pick was made before this menu: changed too)
                if moves:
                    g.wr('wEnemyMonMoves', ids)
                    g.wr('wEnemyMonPP', [20 if i else 0 for i in ids])
                    g.wr('wCurEnemyMove', ids[0])
                    g.wr('wCurEnemyMoveNum', 0)
                if speed:
                    g.wr('wEnemyMonSpeed', [speed >> 8, speed & 0xff])
                    g.wr('wEnemyStats+4', [speed >> 8, speed & 0xff])
                if first:
                    first(g)
            self.seen.append({'bars': g.rd('wBossBarsLeft')})
            at_menu()
            if max_menus and len(self.b.records) >= max_menus:
                raise StopIteration
        self.b.at_menu = menu
        self.error = None
        try:
            self.b.run()
        except StopIteration:
            pass
        except Exception as e:
            self.error = repr(e)[:300]
        self.recs = self.b.records
        self.view = td.View(g)
        if os.environ.get('SHOW'):
            print('   start', self.start)
            for i, r in enumerate(self.recs):
                print('  ', i, r.get('action'), ' | '.join(r.get('log') or [])[:900])
            print('   error:', self.error)

    def move_id(self, name):
        """The 8-bit ID of a move (GetMoveIDFromIndex, called from a script)."""
        g = self.g
        callasm(g, f"\tld hl, {name}\n\tcall ${g.sym['GetMoveIDFromIndex'][1]:04x}\n"
                   f"\tld [${g.sym['wStringBuffer5'][1]:04x}], a\n")
        return g.rd('wStringBuffer5')

    mid = move_id

    def ids(self, i):
        return list(self.boss(i, 'wEnemyMonMoves', 4))

    def pp(self, i):
        return list(self.boss(i, 'wEnemyMonPP', 4))

    def log(self, i=None):
        rs = self.recs if i is None else [self.recs[i]]
        return ' | '.join(' | '.join(r.get('log') or []) for r in rs)

    def acts(self, i):
        """who moved in the turn that ended at menu i, in order"""
        out = []
        for m in (self.recs[i].get('log') or []):
            if m.startswith('Articuno used '):  # ("Wild"/"Enemy" already scrolled away: read twice)
                continue
            if ' used ' in m:
                out.append(m.split(' used ')[0].replace('Wild ', '').split()[-1])
        return out

    def hp(self, i, slot):
        return self.view.hp(self.recs[i], slot)

    def result(self):
        return self.recs[-1].get('result') if self.recs and 'end' in self.recs[-1] else None

    def boss(self, i, label, n=1):
        return self.view.get(self.recs[i], E2, label.replace('wEnemyMon', 'wBattleMon').replace('wEnemy', 'wPlayer'), label, n)


A3 = dict(aura=[actions(3)], bars=1)


@case
def raid_start(R):
    r = R(TANKS, [], ['SPLASH'], boss=dict(bars=2, phases=((), ())), max_menus=4)
    s, log = r.start, r.log(0)
    yield 'runs as a triple battle, flagged as a raid', s['wDoubleBattle'] == 2 and s['wRaidFlags'] & 1, s
    yield 'the raid screen', s['hDoublesScreen'] & 0xd == 0x9, s
    yield 'the boss is in the centre slot, alone', s['areas'] == [P1, E2] and s['wEmptyBattlerSlots'] & 0x77 == 0x50, s
    yield 'the wild text, then the player sends out three', all(x in log for x in ('Articuno', 'Go! Snorlax', 'Go! Blissey', 'Go! Miltank')), log
    yield 'three menus a turn', [r.view.areas(x)[0] for x in r.recs[:4]] == [P1, P2, P3, P1]
    yield 'the boss acts once by default, and nothing joins it', r.acts(3).count('Articuno') == 1 and r.start['wBossActions'] == 1, r.log(3)
    yield 'its bars', s['wBossBarsLeft'] == 2 and r.error is None, (s, r.error)


@case
def raid_actions(R):
    for n in (2, 3):
        r = R(TANKS, [], ['SPLASH'], boss=dict(aura=[actions(n)]), max_menus=7)
        yield f'{n} actions a turn, two turns running', [r.acts(i).count('Articuno') for i in (3, 6)] == [n, n], (r.log(), r.error)
        yield f'{n} actions: the text', ('acts twice' if n == 2 else 'acts 3 times') in r.log(0), r.log(0)
    for party in (1, 2, 3):
        r = R(TANKS[:party], [], ['SPLASH'], boss=dict(aura=[actions('BOSS_ACTIONS_PER_FOE')]), max_menus=party + 1)
        yield f'one action per opponent out ({party})', r.acts(party).count('Articuno') == party, (r.log(), r.error)


@case
def raid_order(R):
    r = R(TANKS, [], ['SPLASH'], boss=A3, speeds=(250, 150, 50), speed=300, max_menus=4)
    yield 'at 2/3 and 1/3 of its Speed', r.acts(3) == ['Articuno', 'Snorlax', 'Articuno', 'Blissey', 'Articuno', 'Miltank'], (r.acts(3), r.error)
    r = R(TANKS, [], ['QUICK_ATTACK'], boss=A3, speeds=(250, 150, 50), speed=30, max_menus=4)
    yield 'only the first action has priority', r.acts(3) == ['Articuno', 'Snorlax', 'Blissey', 'Miltank', 'Articuno', 'Articuno'], (r.acts(3), r.error)
    r = R(TANKS, [], ['SPLASH'], boss=A3, speeds=(250, 150, 50), speed=300, max_menus=4, first=lambda g: g.wr('wTrickRoomCount', 5))
    yield 'Trick Room: the slowest first', r.acts(3) == ['Miltank', 'Articuno', 'Blissey', 'Articuno', 'Snorlax', 'Articuno'], (r.acts(3), r.error)


@case
def raid_choice(R):
    # P1 (1 HP) faints to the first action; the later ones go to someone still standing
    r = R(TANKS + [('RATTATA', 5, None, ['SPLASH'])], [], ['ICE_BEAM', 'TACKLE'], boss=A3, speeds=(50, 40, 30), speed=300,
          hp={0: 1, 1: 1, 2: 1}, max_menus=4)
    yield 'three actions knock out three', r.log(3).count('fainted') == 3, (r.log(), r.error)


@case
def raid_residual(R):
    def poison(g):
        g.wr('wEnemyMonStatus', 1 << g.const('PSN'))
    r = R(TANKS, [], ['SPLASH'], boss=A3, speeds=(250, 150, 50), speed=300, first=poison, max_menus=4)
    log = r.recs[3]['log']
    hurt = [i for i, m in enumerate(log) if 'poison' in m.lower()]
    used = [i for i, m in enumerate(log) if 'Articuno' in m and 'used' in m]
    yield 'poison hurts it once, after its last action', len(hurt) == 1 and len(used) == 3 and hurt[0] > used[-1], log
    yield 'for an eighth', abs((r.hp(0, E2) - r.hp(3, E2)) - r.hp(0, E2) // 8) <= 1, (r.hp(0, E2), r.hp(3, E2))


@case
def raid_flinch(R):
    biter = [('SNORLAX', 20, None, ['BITE'])] + TANKS[1:]

    def patch(g):
        i = g.const16('BITE')
        g.poke_rom(g.rom_addr('MovesGen1') + (i - 1) * (g.const('MOVE_LENGTH') - 1) + g.const('MOVE_CHANCE') - 1, [255])
    r = R(biter, [], ['SPLASH'], boss=A3, speeds=(250, 150, 50), speed=300, patch=patch, max_menus=4)
    yield 'a flinch after its first action costs the second, not the third', \
        r.log(3).count('flinched') == 1 and r.acts(3).count('Articuno') == 2, (r.log(3), r.error)


@case
def raid_recharge(R):
    r = R(TANKS, [], ['HYPER_BEAM'], boss=A3, speeds=(50, 40, 30), speed=300, max_menus=4)
    yield 'a recharge costs one action', r.acts(3).count('Articuno') in (2, 3) and \
        r.log(3).lower().count('recharge') == 3 - r.acts(3).count('Articuno') and 'recharge' in r.log(3), (r.log(3), r.error)


@case
def raid_bars(R):
    r = R(HITTERS, [], ['SPLASH'], level=20, boss=dict(bars=2, aura=[('BOSSCMD_STAT', 'SP_ATTACK', 2)],
          phases=([('BOSSCMD_STAT', 'DEFENSE', 1), actions(2)], [actions(3)])), speeds=(250, 150, 50), speed=20)
    bars = [x['bars'] for x in r.seen]
    yield 'one bar a turn', bars[:9] == [2, 2, 2, 1, 1, 1, 0, 0, 0], (bars, r.error)
    yield 'it holds on at 1 HP, said once a turn', r.hp(3, E2) == 1 and r.log(3).count('holding on') == 1, (r.hp(3, E2), r.log(3))
    lv = r.boss(3, 'wEnemyStatLevels', 7)
    yield 'its stat stages are reset, then the phase\'s', list(lv[:5]) == [7, 8, 7, 7, 7], lv
    mon, base = r.boss(3, 'wEnemyMonSpclAtk', 2), r.boss(3, 'wEnemyStats', 10)[6:8]
    yield 'its stats follow', list(mon) == list(base), (mon, base)
    yield 'the new count starts next turn', r.acts(3).count('Articuno') <= 1 and r.acts(6).count('Articuno') == 2, (r.acts(3), r.acts(6))
    yield 'three turns, then won', r.result() == 0 and 'Articuno fainted' in r.log(), (r.result(), r.log()[-300:])


@case
def raid_residual_bar(R):
    # poison takes a bar at the end of the boss's turn
    def poison(g):
        g.wr('wEnemyMonStatus', 1 << g.const('PSN'))
        g.wr('wEnemyMonHP', [0, 1])
    r = R(TANKS, [], ['SPLASH'], boss=A3, speeds=(250, 150, 50), speed=300, first=poison, max_menus=4)
    yield 'poison breaks the bar after the third action', r.acts(3).count('Articuno') == 3 and 'still standing' in r.log(3) and \
        r.seen[3]['bars'] == 0, (r.log(3), r.error)


@case
def raid_ball(R):
    r = R(TANKS, [('throw', 'MASTER_BALL', 1)], ['SPLASH'], boss=dict(bars=1), bag=[('MASTER_BALL', 2)],
          first=lambda g: g.wr('wBossBarsLeft', 0), max_menus=3)
    yield 'a ball bounces off even on the last bar', 'bounce' in r.log(1).lower() and 'Gotcha' not in r.log(), (r.log(), r.error)


@case
def raid_auto_catch(R):
    r = R(HITTERS, [], ['SPLASH'], level=20, boss=dict(bars=1, flags=1))
    yield 'BOSS_AUTO_CATCH: caught on the last bar, which ends the battle', r.result() is not None and r.result() & 0xf == 0 and \
        'exhausted' in r.log() and r.g.rd('wPartyCount') == 4, (r.result(), r.g.rd('wPartyCount'), r.log()[-300:], r.error)


@case
def raid_lose(R):
    weak = [('RATTATA', 3, None, ['SPLASH'])] * 4
    r = R(weak, [], ['ICE_BEAM'], boss=A3)
    yield 'a replacement comes in, then the battle is lost', r.result() == 1 and r.log().count('Rattata fainted') == 4, (r.result(), r.error, r.log()[-300:])


@case
def raid_switch(R):
    r = R(TANKS + [('RATTATA', 50, None, ['SPLASH'])], [('move', 0), ('switch', 3), ('move', 0)], ['TACKLE'], boss=A3, max_menus=6)
    yield 'a switch; the boss still acts three times', r.view.party_index(r.recs[3], P2) == 3 and r.pp(0)[0] - r.pp(3)[0] == 3, (r.pp(0), r.pp(3), r.log(3), r.error)


@case
def raid_pursuit(R):
    r = R(TANKS + [('RATTATA', 50, None, ['SPLASH'])], [('move', 0), ('switch', 3), ('move', 0)], ['PURSUIT'], boss=A3,
          max_menus=6, first=lambda g: g.wr('wEnemyBattlerLinks', 1 << P2))
    yield 'Pursuit on a switch uses up one action', 20 - r.boss(3, 'wEnemyMonPP')[0] == 3, (r.boss(3, 'wEnemyMonPP', 4), r.log(2), r.log(3), r.error)


# ---------------------------------------------------------------- slice B


def word(n):
    return n & 0xff, n >> 8


def move(g, name):
    """boss_move NAME"""
    return ('BOSSCMD_MOVE',) + word(g.const16(name))


def at_data(g, off=0):
    """A place for records beside the lists: (RAM address, flat address)."""
    a = g.sym['BossTDAaronText'][1] + off
    return a, g.rom_addr('BossTDAaronText') + off


def moveset(g, names, off=0):
    """boss_moves: writes the record, returns the command."""
    a, flat = at_data(g, off)
    g.poke_rom(flat, [b for n in (list(names) + [0] * 4)[:4] for b in word(g.const16(n) if n else 0)])
    return ('BOSSCMD_MOVES',) + word(a)


def ally(g, species, level, off=0):
    """boss_call with a boss_ally record"""
    a, flat = at_data(g, off)
    g.poke_rom(flat, list(word(g.const16(species))) + [level])
    return ('BOSSCMD_CALL',) + word(a)


def guard(n):
    return ('BOSSCMD_GUARD', n, 0)


def fixed_damage(g):  # no damage rolls, no crits
    for f in ('BattleCommand_DamageVariation', 'BattleCommand_Critical'):
        g.poke_rom(g.rom_addr(f), [0xC9])


def lowhp(g):
    g.wr('wEnemyMonHP', [0, 1])


@case
def raid_guard(R):
    lost = {}
    for n in (100, 50, 150):
        for mv in ('TACKLE', 'NIGHT_SHADE'):
            p = [('SNORLAX', 40, None, [mv])] + [(a, 100, None, ['SPLASH']) for a in ('BLISSEY', 'MILTANK')]
            r = R(p, [], ['SPLASH'], boss=dict(aura=[guard(n)]), fixed=True, max_menus=4)
            lost[n, mv] = r.hp(0, E2) - r.hp(3, E2)
            if mv == 'TACKLE':
                t = 'guard went up' if n < 100 else 'guard dropped' if n > 100 else ''
                yield f'guard {n}: its text', (t in r.log(0)) if t else 'guard' not in r.log(0), (r.log(0), r.error)
    for mv in ('TACKLE', 'NIGHT_SHADE'):
        base = lost[100, mv]
        yield f'{mv}: half and one and a half times the damage', base > 4 and lost[50, mv] == base // 2 and \
            lost[150, mv] == base * 3 // 2, lost
    res = {}
    for n in (100, 50):
        def poison(g):
            g.wr('wEnemyMonStatus', 1 << g.const('PSN'))
        r = R(TANKS, [], ['SPLASH'], boss=dict(aura=[guard(n)]), first=poison, max_menus=4)
        res[n] = r.hp(0, E2) - r.hp(3, E2)
    yield 'poison too', res[100] > 4 and res[50] == res[100] // 2, res
    # the boss's own hits and the player's battlers aren't touched
    hit = {}
    for n in (100, 50):
        r = R(TANKS, [], ['TACKLE'], boss=dict(aura=[guard(n)]), fixed=True, max_menus=4)
        hit[n] = sum(r.hp(0, s) - r.hp(3, s) for s in (P1, P2, P3))
    yield 'its own attacks do the same', hit[100] == hit[50] > 0, hit
    ko = [('GOLEM', 100, None, ['EARTHQUAKE'])] + TANKS[1:]
    al = {}
    for n in (100, 50):
        r = R(ko, [], ['SPLASH'], level=100, boss=dict(aura=[guard(n)]), fixed=True, max_menus=4)
        al[n] = r.hp(0, P2) - r.hp(3, P2)
    yield 'nor is a hit on the player\'s own ally', al[100] == al[50] > 0, al


@case
def raid_moves(R):
    def patch(g):
        patch_boss(g, bars=1, aura=[moveset(g, ['HARDEN'])], phases=([moveset(g, ['GROWL', 'LEER'], 8), actions(2)],))
    r = R(TANKS, [], None, patch=patch, speeds=(250, 150, 50), speed=20, first=lowhp, max_menus=7,
          party_moves={0: 'TACKLE'})
    yield 'the aura\'s moves, with their PP', r.ids(0)[1:] == [0, 0, 0] and r.ids(0)[0] and r.pp(0)[0] > 0 and r.pp(0)[1:] == [0, 0, 0], (r.ids(0), r.pp(0))
    yield 'a break before it acts: it picks from the new ones that turn', 'still standing' in r.log(3) and 'Harden' not in r.log(3) and \
        ('used Growl' in r.log(3) or 'used Leer' in r.log(3)), (r.log(3), r.error)
    yield 'two moves known now, PP used by what it did', [bool(x) for x in r.ids(6)] == [True, True, False, False] and \
        sum(r.pp(3)) - sum(r.pp(6)) == 2 - r.log(6).count('flinched'), (r.ids(6), r.pp(3), r.pp(6))


@case
def raid_break_move(R):
    def patch(g):
        patch_boss(g, bars=1, phases=([move(g, 'SWIFT')],))
    r = R(HITTERS, [], ['SPLASH'], patch=patch, speeds=(250, 150, 50), speed=20, first=lowhp, max_menus=4, fixed=True)
    a = r.acts(3)
    yield 'right after the action that broke the bar, then its own action', a[:2] == ['Machamp', 'Articuno'] and a.count('Articuno') == 2 and \
        a[-1] == 'Articuno', (r.log(3), r.error)
    yield 'once; no PP; its moves are its own again', r.log(3).count('used Swift') == 1 and r.pp(3)[0] == 19 and r.ids(3)[1:] == [0, 0, 0], (r.pp(3), r.ids(3))
    # from poison after its last action: no second poison hit, no extra action
    def poison(g):
        g.wr('wEnemyMonStatus', 1 << g.const('PSN'))
        lowhp(g)
    r = R(TANKS, [], ['SPLASH'], patch=patch, speeds=(250, 150, 50), speed=300, first=poison, max_menus=7)
    yield 'poison breaks the bar: the attack follows at once', r.log(3).count('used Swift') == 1 and \
        r.acts(3)[:3] == ['Articuno', 'Articuno', 'Snorlax'], (r.log(3), r.error)
    yield 'nothing is left for the next turn', 'Swift' not in r.log(6), r.log(6)
    # from the weather, at the end of the turn
    def sand(g):
        g.wr('wBattleWeather', g.const('WEATHER_SANDSTORM'))
        g.wr('wWeatherCount', 5)
        lowhp(g)
    r = R(TANKS, [], ['SPLASH'], patch=patch, first=sand, max_menus=4, abilities={'ARTICUNO': 'ABILITY_INNER_FOCUS'})
    log = r.log(3)
    yield 'the sandstorm breaks it: the attack follows', 'still standing' in log and log.find('used Swift') > log.find('still standing') > 0, (log, r.error)


@case
def raid_break_recharge(R):
    def patch(g):
        patch_boss(g, bars=2, phases=([move(g, 'HYPER_BEAM'), actions(2)], ()))
    r = R(HITTERS, [], ['SPLASH'], patch=patch, speeds=(250, 150, 50), speed=20, first=lowhp, max_menus=4)
    yield 'Hyper Beam as a break attack: its own action is the recharge', r.log(3).count('used Hyper Beam') == 1 and \
        'recharge' in r.log(3) and r.acts(3).count('Articuno') == 1, (r.log(3), r.error)


@case
def raid_break_locked(R):
    # recharging when its bar breaks: the break attack comes out all the same
    def patch(g):
        patch_boss(g, bars=1, phases=([move(g, 'SWIFT')],))

    def recharge(g):
        lowhp(g)
        g.wr('wEnemySubStatus4', g.rd('wEnemySubStatus4') | 1 << g.const('SUBSTATUS_RECHARGE'))
    r = R(HITTERS, [], ['SPLASH'], patch=patch, speeds=(250, 150, 50), speed=20, first=recharge, max_menus=4)
    yield 'a recharging boss still uses it', r.log(3).count('used Swift') == 1 and 'recharge' not in r.log(3), (r.log(3), r.error)


@case
def raid_future_sight(R):
    def patch(g):
        patch_boss(g, bars=1, phases=([move(g, 'FUTURE_SIGHT')],))
    r = R([('SNORLAX', 100, None, ['TACKLE', 'SPLASH'])] + TANKS[1:] + [('RATTATA', 100, None, ['SPLASH'])],
          [('move', 0), ('move', 0), ('move', 0), ('move', 1)] + [('move', 0)] * 1 + [('switch', 3)], ['SPLASH'], patch=patch,
          speeds=(250, 150, 50), speed=20, first=lowhp, max_menus=16)
    log = r.log()
    yield 'foreseen at the break', 'used Future Sight' in r.log(3) and 'foresaw' in r.log(3), (r.log(3), r.error)
    yield 'it lands once, a few turns later', log.count('was hit by Future Sight') + log.count('hit by Future') == 1 or 'Future Sight!' in log.split('foresaw')[1], (log[-900:], r.error)


@case
def raid_break_no_foe(R):
    # its last blow knocks out everyone, then the sandstorm breaks its bar: it waits for a foe
    def patch(g):
        patch_boss(g, bars=1, phases=([move(g, 'ICE_BEAM')],))

    def setup(g):
        g.wr('wBattleWeather', g.const('WEATHER_SANDSTORM'))
        g.wr('wWeatherCount', 5)
        lowhp(g)
    r = R([('RATTATA', 5, None, ['SPLASH'])] * 3 + [('MILTANK', 100, None, ['SPLASH'])], [], ['SWIFT'], patch=patch, first=setup,
          max_menus=6, abilities={'ARTICUNO': 'ABILITY_INNER_FOCUS'})
    log = r.log()
    yield 'nobody is out when the bar breaks', r.log(3).count('fainted') >= 1 and 'still standing' in log, (log, r.error)
    yield 'the attack comes next turn, once', r.error is None and 'Ice Beam' not in r.log(3) and log.count('used Ice Beam') == 1, (log, r.error)


@case
def raid_allies(R):
    """Allies called at the start and at a bar break; a third one waits for a free slot."""
    def patch(g):
        patch_boss(g, bars=2, aura=[actions(3), ally(g, 'PIDGEY', 45)],
                   phases=([ally(g, 'RATTATA', 44, 4), ally(g, 'SPEAROW', 43, 8)], ()))
    killer = [('MACHAMP', 100, None, ['CROSS_CHOP', 'SPLASH'])] + TANKS[1:]
    r = R(killer, [('move', 0, E2), ('move', 0), ('move', 0), ('move', 0, E1)], ['SPLASH'], patch=patch, speeds=(250, 150, 50), speed=20,
          first=lowhp, max_menus=10, fixed=True)
    yield 'one at the start', not r.view.empty(r.recs[0], E1) and r.view.empty(r.recs[0], E3), r.log(0)
    yield 'one joins at the end of the turn its bar broke, the other waits', not r.view.empty(r.recs[3], E3) and \
        r.g.rd('wOTPartyCount') == 4 and r.log(3).count('joined') == 1, (r.log(3), r.error)
    yield 'the boss has one action while both are out', r.acts(6).count('Articuno') == 1, r.log(6)
    yield 'the waiting one takes the fallen one\'s place', 'Pidgey fainted' in r.log(6) and 'Spearow joined' in r.log(6), r.log(6)
    yield 'the boss is still the one with bars', [x['bars'] for x in r.seen[:7]] == [2, 2, 2, 1, 1, 1, 1], r.seen


@case
def raid_allies_end(R):
    def patch(g):
        patch_boss(g, bars=1, aura=[ally(g, 'PIDGEY', 45), ally(g, 'RATTATA', 45, 4)], phases=((),))
    r = R(HITTERS, [], ['SPLASH'], patch=patch, speeds=(250, 150, 50), speed=20, level=20)
    log = r.log()
    yield 'the battle ends with the boss, allies out or not', r.result() == 0 and 'Articuno fainted' in log, (r.result(), r.error, log[-400:])


@case
def raid_ai_allies(R):
    """The boss beside two allies: no Earthquake on them while something else does the job."""
    def patch(g):
        patch_boss(g, bars=1, aura=[ally(g, 'RATTATA', 45), ally(g, 'SANDSHREW', 45, 4)], phases=((),))
    used = []
    for pt in (patch, None):
        r = R(TANKS, [], ['EARTHQUAKE', 'TACKLE'], patch=pt, level=50, speed=300, max_menus=7)
        used.append(r.log(6))
    yield 'Tackle with allies out', 'Articuno used Tackle' in used[0] and 'Articuno used Earthquake' not in used[0], used[0]
    yield 'Earthquake alone', 'Articuno used Earthquake' in used[1], used[1]


@case
def raid_catch_moves(R):
    """boss_moves isn't kept by the one that's caught."""
    def patch(g):
        patch_boss(g, bars=1, flags=1, aura=[moveset(g, ['HARDEN'])], phases=([moveset(g, ['GROWL', 'LEER'], 8)],))
    r = R(HITTERS, [], None, patch=patch, level=20)
    g = r.g
    size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    mv, pp = list(g.rd(f'wPartyMon1Moves+{3 * size}', 4)), list(g.rd(f'wPartyMon1PP+{3 * size}', 4))
    raid = {r.mid(n) for n in ('HARDEN', 'GROWL', 'LEER')}
    yield 'caught with its own moves and PP', g.rd('wPartyCount') == 4 and not raid & set(mv) and mv[0] and \
        all(bool(m) == bool(p) for m, p in zip(mv, pp)), (mv, pp, raid, r.error)


# ---------------------------------------------------------------- slice C

CATCH = 1 << 5  # BOSS_CATCH


def bag(g):
    n = g.rd('wNumBalls')
    b = list(g.rd('wNumBalls+1', 2 * n)) if n else []
    return {b[2 * i]: b[2 * i + 1] for i in range(n)}


class Picker:
    """Drives the catch phase from the battle's loop: plan = a list of 'ball n' (the nth in the pocket), 'other' (an
    item of another pocket, refused), 'back no' / 'back yes' (B, then the answer to "Leave it be?")."""
    def __init__(self, r_b, g, plan):
        self.g, self.plan, self.seen = g, list(plan), []
        note = r_b.note

        def hooked(t):
            note(t)
            if g.rd('wRaidFlags') & 1 << 5 and g.rd('wRaidFlags') & 1:
                self.pack()
        r_b.note = hooked

    def pack(self):
        g = self.g
        g.frames(60)
        self.seen.append(g.screen_text())
        step = self.plan.pop(0) if self.plan else 'ball 0'
        if step.startswith('ball'):
            for _ in range(int(step.split()[1])):
                g.press('D', after=20)
            g.press('A', after=30)
            g.press('A', after=30)
        elif step == 'other':
            g.press('L', after=60)
            g.press('A', after=40)
            g.press('A', after=60)
            self.seen.append(g.screen_text())
            g.press('A', after=40)
            self.refused = bool(g.rd('wRaidFlags') & 1 << 5)
            g.press('R', after=60)
        else:
            g.press('B', after=60)
            for _ in range(40):
                if 'YES' in g.screen_text().upper():
                    break
                g.frames(10)
            self.seen.append(g.screen_text())
            if step.endswith('no'):
                g.press('D', after=10)
            g.press('A', after=30)


def catch_run(R, plan, **k):
    hold = {}
    boss = dict(bars=1, flags=CATCH)
    boss.update(k.pop('boss', {}))
    k.setdefault('level', 20)

    def first(g):
        hold['p'] = Picker(hold['b'], g, plan)
        hold['bag'] = bag(g)
    r = R(k.pop('party', HITTERS), [], ['SPLASH'], boss=boss, first=first, hold=hold, **k)
    r.p, r.bag0, r.bag1 = hold['p'], hold['bag'], bag(r.g)
    return r


def caught_ball(g, i):
    size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    return g.rd(f'wPartyMon1CaughtData+{i * size}', 2) if 'wPartyMon1CaughtData' in g.sym.d else None


@case
def raid_catch(R):
    r = catch_run(R, ['ball 1'], bag=[('GREAT_BALL', 3), ('ULTRA_BALL', 2)])
    log = r.log()
    yield 'the beaten boss is left exhausted, the Pack opens on the balls', 'exhausted' in log and 'Pick a Ball' in log and \
        any('Ultra Ball' in t for t in r.p.seen), (log[-500:], r.error, r.p.seen[:1])
    yield 'the ball picked is used up, and only it', sorted(r.bag0.values()) == [2, 3] and sorted(r.bag1.values()) == [1, 3], (r.bag0, r.bag1)
    yield 'caught, and the battle is won', r.result() is not None and r.result() & 0xf == 0 and r.g.rd('wPartyCount') == 4 and \
        'Gotcha' in log and 'Articuno fainted' not in log, (r.result(), log[-500:], r.error)
    yield 'nothing else happened in the turn', 'used Splash' not in log.split('exhausted')[1], log[-400:]


@case
def raid_catch_last_ball(R):
    r = catch_run(R, ['ball 0'], bag=[('POKE_BALL', 1)])
    yield 'the last ball goes', r.g.rd('wNumBalls') == 0 and r.g.rd('wPartyCount') == 4, (r.bag1, r.error, r.log()[-300:])


@case
def raid_catch_no_balls(R):
    r = catch_run(R, [])
    yield 'without a ball it\'s caught all the same', 'exhausted' in r.log() and 'Pick a Ball' not in r.log() and \
        r.g.rd('wPartyCount') == 4 and r.result() & 0xf == 0, (r.log()[-400:], r.error)


@case
def raid_catch_back(R):
    r = catch_run(R, ['back no', 'ball 0'], bag=[('GREAT_BALL', 3)])
    yield '"Leave it be?" No: the Pack again, then caught', len(r.p.seen) >= 3 and 'Leave it be' in ' '.join(r.p.seen[1].split()) and \
        r.g.rd('wPartyCount') == 4, (r.p.seen, r.error, r.log()[-300:])
    r = catch_run(R, ['back yes'], bag=[('GREAT_BALL', 3)])
    yield 'Yes: it faints, won, no ball used', 'Articuno fainted' in r.log() and r.result() == 0 and r.g.rd('wPartyCount') == 3 and \
        r.bag1 == r.bag0, (r.log()[-300:], r.error, r.result(), r.bag1)


@case
def raid_catch_other_item(R):
    r = catch_run(R, ['other', 'ball 0'], bag=[('POTION', 3), ('GREAT_BALL', 3)])
    n = r.g.rd('wNumMedicine+2') if 'wNumMedicine' in r.g.sym.d else 3
    yield 'another item is refused', getattr(r.p, 'refused', False) and n == 3, (r.p.seen, n)
    yield 'then a ball works', r.g.rd('wPartyCount') == 4, (r.error, r.log()[-300:])


@case
def raid_catch_box(R):
    party = HITTERS + [('RATTATA', 5, None, ['SPLASH'])] * 3
    r = catch_run(R, ['ball 0'], bag=[('GREAT_BALL', 3)], party=party)
    yield 'with a full party it goes to the box', r.g.rd('wPartyCount') == 6 and 'Gotcha' in r.log() and r.result() & 0xf == 0, \
        (r.error, r.log()[-400:], r.result())


@case
def raid_catch_residual(R):
    # the last bar falls to poison while P1's spot is empty, with no one on the bench
    def patch(g):
        patch_boss(g, bars=1, flags=CATCH)

    def setup(g):
        g.wr('wBossBarsLeft', 0)
        g.wr('wEnemyMonStatus', 1 << g.const('PSN'))
        lowhp(g)
    hold = {}

    def first(g):
        hold['p'] = Picker(hold['b'], g, ['ball 0'])
        setup(g)
    r = R([('RATTATA', 5, None, ['SPLASH'])] + TANKS[1:], [], ['ICE_BEAM'], patch=patch, first=first, hold=hold, bag=[('GREAT_BALL', 3)],
          speeds=(5, 4, 3), speed=300, max_menus=8)
    yield 'caught after poison took its last HP', r.g.rd('wPartyCount') == 4 and r.result() is not None, (r.error, r.log()[-500:])


@case
def raid_ability(R):
    """BOSS_ABILITY: in the battle only; the caught one has its own."""
    def patch(g):
        rec = g.rom_addr('BossRecords') + (g.const('BOSS_ARTICUNO') - 1) * g.const('BOSS_RECORD_SIZE')
        g.poke_rom(rec + g.const('BOSS_ABILITY'), [g.const('ABILITY_MAGIC_GUARD')])

    def poison(g):
        g.wr('wEnemyMonStatus', 1 << g.const('PSN'))
    r = R(TANKS, [], ['SPLASH'], patch=patch, boss=dict(bars=1, aura=[]), first=poison, max_menus=4)
    yield 'the boss has it: poison does nothing', r.boss(0, 'wEnemyMonAbility')[0] == r.g.const('ABILITY_MAGIC_GUARD') and \
        r.hp(0, E2) == r.hp(3, E2), (r.hp(0, E2), r.hp(3, E2), r.error)

    def patch2(g):
        patch(g)
        patch_boss(g, bars=1, aura=[ally(g, 'PIDGEY', 45)])
    r = R(TANKS, [], ['SPLASH'], patch=patch2, max_menus=2)
    yield 'its ally doesn\'t', r.view.get(r.recs[0], E1, 'wBattleMonAbility', 'wEnemyMonAbility')[0] != r.g.const('ABILITY_MAGIC_GUARD'), r.error


@case
def raid_cerulean(R):
    """Cerulean Cave: the warning, No, then Yes, the raid and the catch; Mewtwo is gone after it."""
    g = bt.Game(*R.args)
    g.rom_path = R.args[0]
    g.seed()
    g.clear_bag()
    g.set_party([(sp, 100, None, mv) for sp, mv in (('TYRANITAR', ['CRUNCH']), ('GENGAR', ['SHADOW_BALL']),
                                                    ('HOUNDOOM', ['CRUNCH']))], [('GREAT_BALL', 2)])
    g.wr('wHardMode', [1])
    g.wr('wWildLevel', [30])
    g.wr('wStatusFlags', g.rd('wStatusFlags') | 1 << g.const('STATUSFLAGS_NO_WILD_ENCOUNTERS_F'))  # no spawns in the way
    g.run_script('TestScript:\n\tclearevent EVENT_GOT_MEWTWO\n\twarp CERULEAN_CAVE_B1F, 17, 5\n\tend\n')
    g.frames(500)
    g.wr('wOptions', [0x01 | bt.SCENE_OFF])

    def talk(yes):
        g.press('U', hold=4, after=30)
        g.press('A', after=40)
        seen = ''
        for _ in range(40):
            t = g.screen_text()
            seen += t
            if 'YES' in t.upper():
                break
            g.press('A', after=30)
        if not yes:
            g.press('D', after=10)
        for _ in range(12):
            g.press('A', after=40)
            if g.in_battle() or not yes:
                break
        return seen
    seen = talk(False)
    g.frames(60)
    yield 'the warning, and No leaves', 'first three' in seen and not g.in_battle() and not g.rd('wScriptRunning'), seen[-400:]
    talk(True)
    yield 'Yes: the raid', g.in_battle() and g.rd('wBossID') == g.const('BOSS_RAID_MEWTWO'), g.screen_text()
    b = WildBattle(g, [])
    b.shots = os.environ.get('SHOTS')
    Picker(b, g, ['ball 0'])
    start = {}
    b.on_first = lambda: start.update(ab=g.rd('wEnemyMonAbility'), lv=g.rd('wEnemyMonLevel'))
    b.run()
    log = ' | '.join(m for rec in b.records for m in rec.get('log') or [])
    yield 'level +14, Magic Guard', start == {'ab': g.const('ABILITY_MAGIC_GUARD'), 'lv': 44}, start
    yield 'caught with the ball picked', g.rd('wPartyCount') == 4 and 'Gotcha' in log, log[-500:]
    g.frames(400)
    for _ in range(6):
        g.press('B', after=30)
    flag = g.const16('EVENT_GOT_MEWTWO')
    yield 'its event is set, and the map goes on', g.rd(f'wEventFlags+{flag // 8}') >> flag % 8 & 1 == 1 and not g.in_battle() and \
        not g.rd('wScriptRunning'), (g.rd('wScriptRunning'), g.screen_text())


@case
def raid_ally(R):
    def patch(g):  # boss_ally PIDGEY, 45: after the lists
        pidgey = g.const16('PIDGEY')
        g.poke_rom(g.rom_addr('BossTDAaronText'), [pidgey & 0xff, pidgey >> 8, 45])
    g0 = bt.Game(*R.args)
    at = g0.sym['BossTDAaronText'][1]
    r = R(TANKS, [], ['SPLASH'], boss=dict(aura=[actions(3), ('BOSSCMD_CALL', at & 0xff, at >> 8)]), patch=patch, max_menus=4)
    yield 'a called ally comes out beside the boss', not r.view.empty(r.recs[0], E1) and r.view.empty(r.recs[0], E3) and \
        r.start['wDoubleBattle'] == 2, (r.start, r.log(0))
    yield 'the enemy side still has three actions: the ally\'s and two of the boss\'s', \
        r.acts(3).count('Articuno') == 2 and r.acts(3).count('Pidgey') == 1, (r.log(3), r.error)


@case
def raid_test_room(R):
    """The Test Room's raids, from their bg_event: Mewtwo (1 action, then 2, then 3) and Ho-Oh (No
    at the first question; it calls Raikou)."""
    for boss in os.environ.get('RAID', 'mewtwo ho-oh').split():
        yield from test_room_raid(R, boss)


def test_room_raid(R, boss):
    g = bt.Game(*R.args)
    g.rom_path = R.args[0]
    g.seed()
    g.clear_bag()
    g.set_party([(sp, 100, None, mv) for sp, mv in (('TYRANITAR', ['CRUNCH']), ('GENGAR', ['SHADOW_BALL']),
                                                    ('HOUNDOOM', ['CRUNCH']), ('SNORLAX', ['CRUNCH']))])
    g.wr('wHardMode', [1])
    g.wr('wWildLevel', [40])
    g.run_script('TestScript:\n\twarp TESTROOM, 12, 17\n\tend\n')
    g.frames(500)
    g.wr('wOptions', [0x01 | bt.SCENE_OFF])
    g.press('U', hold=4, after=30)  # (a turn, once the warp has settled)
    where = (g.rd('wXCoord'), g.rd('wYCoord'))
    if boss == 'ho-oh':
        g.press('A', after=60)
        for _ in range(8):
            if 'NO' in g.screen_text().upper().split():
                break
            g.press('A', after=40)
        g.press('D', after=20)
    for _ in range(12):
        g.press('A', after=40)
        if g.in_battle():
            break
    yield f'{boss}: the battle starts from (12, 17), facing up', g.in_battle(), (where, g.screen_text())
    b = WildBattle(g, [])
    b.shots = os.environ.get('SHOTS')
    n = []
    at_menu = b.at_menu

    def menu():
        n.append((g.rd('wBossBarsLeft'), g.rd('wBossActions')))
        at_menu()
    b.at_menu = menu
    b.run()
    if os.environ.get('SHOW'):
        for i, rec in enumerate(b.records):
            print('  ', i, ' | '.join(rec.get('log') or [])[:900])
    want = {2: 1, 1: 2, 0: 3} if boss == 'mewtwo' else {3: 1, 2: 1, 1: 2, 0: 2}
    yield f'{boss}: actions follow the bars', all(a == want[left] for left, a in n) and n[0] == (max(want), 1), n
    if boss == 'ho-oh':
        yield 'ho-oh: Raikou joins', any('Raikou joined' in m for rec in b.records for m in rec.get('log') or [])
    yield f'{boss}: it ends', 'end' in b.records[-1], b.records[-1].get('result')


def main():
    rom, sym, state = sys.argv[1:4]
    names = sys.argv[4:] or list(CASES)
    R = lambda *a, **k: Raid(rom, sym, state, *a, **k)
    R.args = (rom, sym, state)
    passed = total = 0
    for name in names:
        try:
            for what, ok, *info in CASES[name](R):
                total += 1
                passed += bool(ok)
                print(('PASS ' if ok else 'FAIL ') + f'{name}: {what}' + (f'  [{info[0]}]' if info and not ok else ''), flush=True)
        except Exception as e:
            total += 1
            print(f'FAIL {name}: {e!r}'[:300], flush=True)
    print(f'{passed}/{total} passed')
    sys.exit(0 if passed == total else 1)


if __name__ == '__main__':
    main()
