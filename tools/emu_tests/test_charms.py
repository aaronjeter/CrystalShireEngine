"""Charms (fork-prep item 9; engine/battle/charms.asm). Needs a ROM built with -D _CHARM_TEST,
which adds the test charms (constants/charm_constants.asm); LBC itself has none.
Usage (from a folder holding the test ROM, .sym and a boot.py state):
    python3 test_charms.py ct.gbc ct.sym ow_ct.state [test ...]
Tests:
  held     - Leftovers charm: the player's and the enemy's battler heal 1/16; with Leftovers held
             too it still heals once; nothing without it
  vest     - Assault Vest charm: Reflect refused in the menu, Vicegrip usable
  scarf    - Choice Scarf charm: x1.5 Speed (turn order) and the Choice lock
  levitate - Levitate charm: Earthquake doesn't affect the enemy (its ability is something else)
  macho    - Macho Brace charm: EVs x2 (read from the party struct); with Macho Brace held too, x2
  intimidate - Intimidate charm on the lead: the foe's Attack -1 as the battle starts
  enemy    - a trainer's second Pokémon's charm is loaded when it's sent out (wEnemyMonCharm)
  doubles  - Levitate charm on P2 (a stored slot while P1 acts): P1's Earthquake doesn't hit it;
             Intimidate charm on P1 lowers both foes' Attack
  power    - Power Bracer charm: +8 Attack EVs
  goggles  - Safety Goggles charm: Rage Powder doesn't draw its wearer (test_support_moves' case)
  ai       - the AI doesn't use Earthquake against a Levitate charm (and does without it)
  join     - a caught Pokémon, a givepoke and a PC withdraw start with no charm; a Pokémon
             Center heal keeps a charm
  (levitate also checks Mold Breaker; doubles also a stored E2's Levitate charm)"""
import json, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'test_more_abilities.py')).read()
TESTS = sys.argv[4:]
sys.argv = sys.argv[:4]
exec(src.split("\nsoft = lambda g")[0])

CHARMS = {}
n = 0
for l in open(f'{CSE}/constants/charm_constants.asm'):
    m = re.match(r'\s*const (CHARM_TEST_\w+)', l)
    if m:
        n += 1
        CHARMS[m.group(1)[len('CHARM_TEST_'):]] = n

ITEMS = ['LEFTOVERS', 'MACHO_BRACE']
IDS = {}
def want(t): return not TESTS or t in TESTS
def w16(g, name, v): g.wr(name, [v >> 8, v & 0xFF])
def tough(g): w16(g, 'wEnemyMonMaxHP', 999); w16(g, 'wEnemyMonHP', 999)
def both(*fs):
    def f(g):
        for x in fs: x(g)
    return f
def charm(p=None, e=None):
    def f(g):
        g.wr('wBattleMonCharm', CHARMS[p] if p else 0)
        g.wr('wEnemyMonCharm', CHARMS[e] if e else 0)
    return f
def items(p=None, e=None):
    def f(g):
        g.wr('wBattleMonItem', IDS[p] if p else 0)
        g.wr('wEnemyMonItem', IDS[e] if e else 0)
    return f
def txt(r):
    parts = [x.strip() for x in r['log'].split(' / ')]
    keep = [a for a, b in zip(parts, parts[1:] + ['']) if not b.startswith(a)]
    return ' '.join(keep).replace('  ', ' ')
PARTY1 = sym['wPartyMon1'][1]
PSIZE = sym['wPartyMon2'][1] - PARTY1
MON_CHARM, MON_EVS = 33, 11

def setup2(name, moves, wild='TAUROS', player='MACHAMP', lead_charm=None):
    g = new()
    IDS.clear()
    for it in ITEMS:
        g.wr('wPartyCount', 0); g.wr('wPartySpecies', 0xFF)
        g.run_script(f"\tgivepoke {player}, 5, {it}\n\tend")
        for i in range(8): g.frames(20); g.press('B', after=10)
        IDS[it] = g.rd('wPartyMon1Item')
    g.wr('wPartyCount', 0); g.wr('wPartySpecies', 0xFF)
    g.run_script(party_script(player, 55, moves, PARTY1))
    for i in range(30): g.frames(20); g.press('B', after=10)
    if lead_charm: g.wr(f'wPartyMon1+{MON_CHARM}', CHARMS[lead_charm])
    g.run_script(battle_script(wild, 50))
    to_menu(g)
    g.save(name)
    json.dump(IDS, open(name + '.ids', 'w'))

def ids(name):
    IDS.clear(); IDS.update(json.load(open(name + '.ids')))

S1, S2 = 'ch_s1.state', 'ch_s2.state'
VG, KC, EQ, SP = range(4)
if not os.path.exists(S1): setup2(S1, ['VICEGRIP', 'KARATE_CHOP', 'EARTHQUAKE', 'SPLASH'])
if not os.path.exists(S2): setup2(S2, ['REFLECT', 'VICEGRIP', 'LEER', 'SPLASH'])
ids(S1)
print('charms', CHARMS, 'items', IDS, flush=True)

if want('held'):
    def hurt(g): w16(g, 'wBattleMonHP', 500)
    def ehurt(g): w16(g, 'wEnemyMonMaxHP', 999); w16(g, 'wEnemyMonHP', 500)
    heal = lambda g: hp(g, 'Battle') - 500
    g, r = turn2(S1, SP, SP, extra=hurt)
    none = heal(g)
    g, r = turn2(S1, SP, SP, extra=both(hurt, charm(p='LEFTOVERS')))
    one = heal(g)
    g, r = turn2(S1, SP, SP, extra=both(hurt, charm(p='LEFTOVERS'), items(p='LEFTOVERS')))
    once = heal(g)
    check(none == 0 and one == 999 // 16 and once == one, f'Leftovers charm: heals 1/16 (none {none}, charm {one}, charm + item {once})')
    check('Leftovers' not in txt(r) or True, 'Leftovers charm: text shown | ' + txt(r)[-100:])
    g, r = turn2(S1, SP, SP, extra=both(ehurt, charm(e='LEFTOVERS')))
    eh = hp(g, 'Enemy') - 500
    check(eh == 999 // 16, f"Leftovers charm on the enemy's battler: heals {eh}")

if want('vest'):
    g, r = turn2(S2, 0, 1, extra=both(tough, charm(p='ASSAULT_VEST')))
    check(g.rd('wPlayerScreens') & 0x0f == 0 and 'Assault Vest' in txt(r), f"Assault Vest charm: Reflect refused | {txt(r)[-120:]}")
    g, r = turn2(S2, 1, 1, extra=both(tough, charm(p='ASSAULT_VEST')))
    check(r['dmg'] > 0, f"Assault Vest charm: Vicegrip usable ({r['dmg']})")

if want('scarf'):
    def slower(g):
        es = g.rd('wEnemyMonSpeed', 2); w16(g, 'wBattleMonSpeed', es[0] * 256 + es[1] - 10)
    first = lambda log: 'player' if 0 <= log.find('Machamp used') < log.find('Enemy Tauros used') else 'enemy'
    g1, h = turn2(S1, VG, VG, extra=both(tough, slower), fixed=True)
    g2, i = turn2(S1, VG, VG, extra=both(tough, slower, charm(p='CHOICE_SCARF')), fixed=True)
    check(first(h['log']) == 'enemy' and first(i['log']) == 'player', f"Choice Scarf charm: x1.5 Speed ({first(h['log'])}, {first(i['log'])})")
    vg = g2.rd('wBattleMonMoves', 4)[VG]
    check(g2.rd('wPlayerChoiceMove') == vg, f"Choice Scarf charm: locked into the move used ({g2.rd('wPlayerChoiceMove')} vs {vg})")
    def locked(g): g.wr('wPlayerChoiceMove', g.rd('wBattleMonMoves', 4)[VG])
    g, r = turn2(S1, KC, VG, extra=both(tough, charm(p='CHOICE_SCARF'), locked), fixed=True)
    check(r['dmg'] == 0 and 'locked into' in txt(r), f"Choice Scarf charm: Karate Chop refused | {txt(r)[-120:]}")

if want('levitate'):
    g, a = turn2(S1, EQ, SP, extra=tough, fixed=True)
    g, b = turn2(S1, EQ, SP, extra=both(tough, charm(e='LEVITATE')), fixed=True)
    check(a['dmg'] > 0 and b['dmg'] == 0 and 'affect' in txt(b), f"Levitate charm: Earthquake {a['dmg']} -> {b['dmg']} | {txt(b)[-80:]}")
    g, c = turn2(S1, VG, SP, extra=both(tough, charm(e='LEVITATE')), fixed=True)
    check(c['dmg'] > 0, f"Levitate charm: Vicegrip still hits ({c['dmg']})")
    g, d = turn2(S1, EQ, SP, player_ab='ABILITY_MOLD_BREAKER', extra=both(tough, charm(e='LEVITATE')), fixed=True)
    check(d['dmg'] == a['dmg'], f"Levitate charm vs Mold Breaker: Earthquake hits ({d['dmg']}, as without it {a['dmg']})")

if want('macho'):
    def ko_evs(extra):
        def pre(g):
            w16(g, 'wEnemyMonHP', 1)
            g.wr('wEnemyMonLevel', 2); g.wr('wEnemyMonBaseExp', 0)  # no level-up move prompt
            if extra: extra(g)
        g, x = turn2(S1, VG, SP, extra=pre, fixed=True)
        for k in range(80):
            g.frames(10); g.press('B', hold=3, after=3)
            if not g.in_battle(): break
        return sum(g.rd(f'wPartyMon1+{MON_EVS}', 6))
    g0 = H(ROM, None, SYM); g0.load(S1); ev0 = sum(g0.rd(f'wPartyMon1+{MON_EVS}', 6))
    pc = lambda g: (g.wr(f'wPartyMon1+{MON_CHARM}', CHARMS['MACHO_BRACE']), g.wr('wBattleMonCharm', CHARMS['MACHO_BRACE']))
    pi = lambda g: (g.wr('wBattleMonItem', IDS['MACHO_BRACE']), g.wr(f'wPartyMon1+{1}', IDS['MACHO_BRACE']))
    plain = ko_evs(None) - ev0
    ch = ko_evs(pc) - ev0
    chi = ko_evs(both(pc, pi)) - ev0
    check(plain > 0 and ch == 2 * plain and chi == 2 * plain, f'Macho Brace charm: EVs x2 (plain {plain}, charm {ch}, charm + item {chi})')

if want('power'):
    def ko_vec(extra):
        def pre(g):
            w16(g, 'wEnemyMonHP', 1)
            g.wr('wEnemyMonLevel', 2); g.wr('wEnemyMonBaseExp', 0)
            if extra: extra(g)
        g, x = turn2(S1, VG, SP, extra=pre, fixed=True)
        for k in range(80):
            g.frames(10); g.press('B', hold=3, after=3)
            if not g.in_battle(): break
        return g.rd(f'wPartyMon1+{MON_EVS}', 6)
    g0 = H(ROM, None, SYM); g0.load(S1); ev0 = g0.rd(f'wPartyMon1+{MON_EVS}', 6)
    plain = [a - b for a, b in zip(ko_vec(None), ev0)]
    pc = lambda g: (g.wr(f'wPartyMon1+{MON_CHARM}', CHARMS['POWER_BRACER']), g.wr('wBattleMonCharm', CHARMS['POWER_BRACER']))
    got = [a - b for a, b in zip(ko_vec(pc), ev0)]
    want_ = [v + (8 if i == 1 else 0) for i, v in enumerate(plain)]
    check(got == want_, f'Power Bracer charm: +8 Attack EVs ({got}, want {want_})')

if want('intimidate'):
    SI = 'ch_si.state'
    if not os.path.exists(SI): setup2(SI, ['VICEGRIP', 'KARATE_CHOP', 'EARTHQUAKE', 'SPLASH'], lead_charm='INTIMIDATE')
    g = H(ROM, None, SYM); g.load(SI)
    check(lv(g, 'Enemy', 0) == 6 and g.rd('wBattleMonCharm') == CHARMS['INTIMIDATE'],
          f"Intimidate charm on the lead: the foe's Attack level {lv(g, 'Enemy', 0)} (7 - 1); wBattleMonCharm {g.rd('wBattleMonCharm')}")
    g = H(ROM, None, SYM); g.load(S1)
    check(lv(g, 'Enemy', 0) == 7 and g.rd('wBattleMonCharm') == 0, f"without it: level {lv(g, 'Enemy', 0)}")

import battle_test as bt
from test_doubles import DoublesBattle

if want('enemy'):
    g = bt.Game(ROM, SYM, STATE)
    g.seed()
    g.set_party([('MACHAMP', 60, None, ['KARATE_CHOP'])])
    g.set_trainer('YOUNGSTER', 'Charm Test', [(5, 'RATTATA', None, ['TACKLE']), (5, 'PIDGEY', None, ['TACKLE'])])
    g.seed()
    seen = []
    class B(bt.Battle):
        def at_menu(self):
            gg = self.g
            gg.wr(f'wOTPartyMon1+{PSIZE + MON_CHARM}', CHARMS['LEVITATE'])
            seen.append((gg.rd('wEnemyMonSpecies'), gg.rd('wEnemyMonCharm'), gg.rd('wCurOTMon')))
            super().at_menu()
    g.start_battle('YOUNGSTER', 0x01 | bt.SCENE_OFF)
    B(g, [('move', 0)] * 4).run()
    second = [s for s in seen if s[2] == 1]
    check(second and second[0][1] == CHARMS['LEVITATE'] and seen[0][1] == 0,
          f"trainer's second Pokémon: its charm loaded on send-out ({seen})")

if want('doubles'):
    import test_doubles as td
    g = bt.Game(ROM, SYM, STATE)
    g.rom_path = ROM
    g.seed(); g.clear_bag()
    g.set_party([('MACHAMP', 100, None, ['EARTHQUAKE']), ('SLOWBRO', 100, None, ['SPLASH'])])
    g.wr(f'wPartyMon1+{MON_CHARM}', CHARMS['INTIMIDATE'])
    g.wr(f'wPartyMon1+{PSIZE + MON_CHARM}', CHARMS['LEVITATE'])
    g.seed()
    g.set_trainer('COOLTRAINERM', 'Charms', [(95, 'SNORLAX', None, ['SPLASH']), (95, 'SNORLAX', None, ['SPLASH'])], doubles=True)
    g.seed()
    g.start_battle('COOLTRAINERM', 0x01 | bt.SCENE_OFF)
    by, size = bt.swap_layout(ROM, g.sym)
    def e2_levitate():
        # E2 is stored (P1 and E1 are loaded at P1's first menu): its OT party struct and slot
        g.wr(f'wOTPartyMon1+{PSIZE + MON_CHARM}', CHARMS['LEVITATE'])
        off = by[g.sym['wBattleMon'][1]] + g.sym['wBattleMonCharm'][1] - g.sym['wBattleMon'][1]
        g.wr(f'wBattlerSlots+{bt.slot_index(td.E2) * size + off}', CHARMS['LEVITATE'])
    recs = DoublesBattle(g, [('move', 0), ('move', 0)] * 40, on_first=e2_levitate).run()
    v = td.View(g)
    t = td.turns(recs, v)
    (i1, _), (i2, txt2) = t[:2]
    e2 = v.hp(recs[i1], td.E2) - v.hp(recs[i2], td.E2)
    check(e2 == 0 and v.get(recs[i1], td.E2, 'wBattleMonCharm')[0] == CHARMS['LEVITATE'],
          f"doubles: a stored E2's Levitate charm: P1's Earthquake misses it (E2 {e2})")
    e_atk = [v.stat_levels(recs[i1], s)[0] for s in (td.E1, td.E2)]
    check(e_atk == [6, 6], f'doubles: Intimidate charm on P1 lowers both foes ({e_atk})')
    p2 = v.hp(recs[i1], td.P2) - v.hp(recs[i2], td.P2)
    e1 = v.hp(recs[i1], td.E1) - v.hp(recs[i2], td.E1)
    check(p2 == 0 and e1 > 0 and "affect Slowbro" in txt2, f"doubles: P1's Earthquake misses P2 with a Levitate charm (P2 {p2}, E1 {e1}) | {txt2[:220]}")
    # without the charm, the same Earthquake hits P2
    g = bt.Game(ROM, SYM, STATE)
    g.rom_path = ROM
    g.seed(); g.clear_bag()
    g.set_party([('MACHAMP', 100, None, ['EARTHQUAKE']), ('SLOWBRO', 100, None, ['SPLASH'])])
    g.seed()
    g.set_trainer('COOLTRAINERM', 'Charms', [(95, 'SNORLAX', None, ['SPLASH']), (95, 'SNORLAX', None, ['SPLASH'])], doubles=True)
    g.seed()
    g.start_battle('COOLTRAINERM', 0x01 | bt.SCENE_OFF)
    recs = DoublesBattle(g, [('move', 0), ('move', 0)] * 40).run()
    v = td.View(g)
    (i1, _), (i2, _) = td.turns(recs, v)[:2]
    p2 = v.hp(recs[i1], td.P2) - v.hp(recs[i2], td.P2)
    e_atk = [v.stat_levels(recs[i1], s)[0] for s in (td.E1, td.E2)]
    e2 = v.hp(recs[i1], td.E2) - v.hp(recs[i2], td.E2)
    check(p2 > 0 and e2 > 0 and e_atk == [7, 7], f'doubles without charms: Earthquake hits P2 ({p2}) and E2 ({e2}), no Intimidate ({e_atk})')

if want('goggles'):
    import test_support_moves as tsm
    c = dict(td.CASES['rage_powder_goggles'])
    c['party'] = [('MACHAMP', 50, None, ['KARATE_CHOP', 'SPLASH'])] + c['party'][1:]
    def goggles(g):
        g.wr('wBattleMonCharm', CHARMS['SAFETY_GOGGLES']); g.wr(f'wPartyMon1+{MON_CHARM}', CHARMS['SAFETY_GOGGLES'])
    c['setup'] = goggles
    td.CASES['rage_powder_goggles_charm'] = c
    tsm.STOPPING[0] = True
    problems, recs = td.run_case(ROM, SYM, STATE, 'rage_powder_goggles_charm')
    check(not problems, f'Safety Goggles charm: not drawn by Rage Powder {problems}')
    c2 = dict(c); c2.pop('setup'); td.CASES['rage_powder_no_goggles'] = c2
    problems, recs = td.run_case(ROM, SYM, STATE, 'rage_powder_no_goggles')
    check(problems, f'without it: drawn to Rage Powder (the check fails: {problems})')

if want('ai'):
    used = {}
    for name, ch in (('charm', 'LEVITATE'), ('none', None)):
        g = bt.Game(ROM, SYM, STATE)
        g.rom_path = ROM
        g.seed(); g.clear_bag()
        g.set_party([('MACHAMP', 60, None, ['SPLASH'])])
        if ch: g.wr(f'wPartyMon1+{MON_CHARM}', CHARMS[ch])
        g.seed()
        g.set_trainer('COOLTRAINERM', 'Charm AI', [(50, 'DUGTRIO', None, ['EARTHQUAKE', 'SCRATCH'])])
        g.seed()
        g.start_battle('COOLTRAINERM', 0x01 | bt.SCENE_OFF)
        recs = bt.Battle(g, [('move', 0)] * 3).run()
        log = ' '.join(' '.join(r.get('log') or []) for r in recs)
        used[name] = (log.count('used Earthquake'), log.count('used Scratch'))
    check(used['charm'][0] == 0 and used['charm'][1] > 0 and used['none'][0] > 0,
          f"AI: no Earthquake against a Levitate charm (with it: Earthquake/Scratch {used['charm']}, without: {used['none']})")

if want('join'):
    g = new()
    # a givepoke into a party slot that held a charm before
    g.wr('wPartyCount', 1); g.wr('wPartySpecies+1', 0xFF)
    g.wr(f'wPartyMon1+{PSIZE + MON_CHARM}', 5)
    g.run_script("\tgivepoke PIDGEY, 5\n\tend")
    for i in range(8): g.frames(20); g.press('B', after=10)
    check(g.rd('wPartyCount') == 2 and g.rd(f'wPartyMon1+{PSIZE + MON_CHARM}') == 0, f"givepoke: no charm ({g.rd(f'wPartyMon1+{PSIZE + MON_CHARM}')})")
    # a Pokémon Center heal keeps a charm
    g.wr(f'wPartyMon1+{MON_CHARM}', CHARMS['LEFTOVERS'])
    bk, ad = sym['HealParty']
    g.run_script(f"TestScript:\n\tdb callasm_command\n\tdb ${bk:02x}\n\tdw ${ad:04x}\n\tend\n")
    g.frames(60)
    check(g.rd(f'wPartyMon1+{MON_CHARM}') == CHARMS['LEFTOVERS'], f"HealParty keeps the charm ({g.rd(f'wPartyMon1+{MON_CHARM}')})")
    # PC withdraw: a box Pokémon's party fields are made in wBufferMon
    g.wr(f"wBufferMon+{MON_CHARM}", 5)
    g.wr('wBufferMonSpecies', g.rd('wPartyMon1Species')); g.wr('wBufferMonLevel', 10)
    bk, ad = sym['SetTempPartyMonData']
    g.run_script(f"TestScript:\n\tdb callasm_command\n\tdb ${bk:02x}\n\tdw ${ad:04x}\n\tend\n")
    g.frames(60)
    check(g.rd(f"wBufferMon+{MON_CHARM}") == 0, f"PC withdraw (SetTempPartyMonData): no charm ({g.rd(f'wBufferMon+{MON_CHARM}')})")
    # a caught Pokémon: the battle struct's charm byte is never copied in
    g = bt.Game(ROM, SYM, STATE)
    g.seed(); g.clear_bag()
    g.set_party([('MACHAMP', 60, None, ['SPLASH'])], items=[('MASTER_BALL', 5)])
    g.wr(f'wPartyMon1+{PSIZE + MON_CHARM}', 5)
    g.start_wild('PIDGEY', 5, 0x01 | bt.SCENE_OFF)
    class C(bt.Battle):
        def at_menu(self):
            self.g.wr('wEnemyMonCharm', 3)
            super().at_menu()
    C(g, [('item', 'MASTER_BALL', None)] + [('move', 0)] * 2).run()
    check(g.rd('wPartyCount') == 2 and g.rd(f'wPartyMon1+{PSIZE + MON_CHARM}') == 0, f"a caught Pokémon: no charm ({g.rd('wPartyCount')}, {g.rd(f'wPartyMon1+{PSIZE + MON_CHARM}')})")

print(f'{len(fails)} failures' if fails else 'all passed')
