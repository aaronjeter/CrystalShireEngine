"""Boons (engine/menus/boons.asm, home/boons.asm): each boon's hook, the slot count,
the slots screen and the boon list, and saving.

Hooks are checked by calling the routine they sit in (a stub placed in free ROM, run with
callasm) or by playing the case: a wild battle for Exp. and the catch rate, a wild battle's
DVs for the Shiny Charm, the follower's pickup roll with its chances patched.

usage: test_boons.py ROM SYM STATE
"""
import os, re, sys
from battle_test import Game, Battle, free_space, assemble_block
from test_facility import check, RESULTS

ROM, SYM, STATE = sys.argv[1:4]
MAP = SYM[:-4] + '.map'
STARTMENUITEM_BOONS = 11
RES = 'wUsingLevelCap'  # an unused saved byte: the stubs' result
CURSOR = next(int(m.group(1), 16) for m in [re.match(r'\s*charmap "▶",\s*\$(\w\w)', l)
              for l in open(os.environ.get('CSE', '/root/cse') + '/constants/charmap.asm', encoding='utf-8')] if m)


def boon(g, name):
    return 1 << g.const(f'BOON_{name}')


def equip(g, *names):
    """Put the named boons (BOON_* without the prefix) in slots 1, 2, 3."""
    vals = [g.const(f'BOON_{n}') + 1 for n in names] + [0] * 3
    g.wr('wBoonSlots', vals[:3])


def slots(g):
    """The slots' boons: a BOON_* number or None for each."""
    return [v - 1 if v else None for v in g.rd('wBoonSlots', 3)]


def new(owned=0, equipped=(), badges=(0, 0, 0)):
    g = Game(ROM, SYM, STATE)
    g.seed()
    g.wr('wBoonsOwned', [owned & 0xff, owned >> 8 & 0xff, 0, 0])
    equip(g, *equipped)
    g.wr('wJohtoBadges', list(badges))
    return g


def far(g, name):
    b, a = g.sym[name]
    return f'\trst $08\n\tdb ${b:02x}\n\tdw ${a:04x}\n'


_STUB = []


def stub_space():
    """A ROMX bank with 128 free bytes for the stubs (the highest one)."""
    if not _STUB:
        for bank in range(0x7f, 0, -1):
            try:
                _STUB.append((bank, free_space(MAP, bank, 0x80)))
                break
            except RuntimeError:
                pass
    return _STUB[0]


def stub(g, body, frames=20):
    """Run asm `body` (then ret) through callasm; the routine's result goes to RES."""
    bank, org = stub_space()
    code = assemble_block('TestStub:\n' + body + '\tret\n', bank, org)
    g.poke_rom(bank * 0x4000 + org - 0x4000, code)
    g.run_script(f'\tdb callasm_command\n\tdb ${bank:02x}\n\tdw ${org:04x}\n\tend')
    g.frames(frames)
    return g.rd(RES)


def res(g):
    return f'\tld [${g.sym[RES][1]:04x}], a\n'


# ---------------------------------------------------------------- hooks
def case_check_boon():
    g = new()
    for name, others in (('AMULET_COIN', ('LURE', 'PICKUP', 'EXP_CHARM')), ('PICKUP', ('AMULET_COIN', 'LURE', 'INCUBATOR'))):
        n = g.const(f'BOON_{name}')
        for eq, want in (((), 0), ((name,), 1), (others, 0), ((others[0], name), 1), ((others[0], others[1], name), 1)):
            equip(g, *eq)
            r = stub(g, f'\tld a, {n}\n\tcall ${g.sym["CheckBoon"][1]:04x}\n\tld a, 0\n\tjr z, .z\n\tinc a\n.z\n' + res(g))
            check(f'CheckBoon {name} with {list(eq)} equipped: {want}', r == want, r)


def case_encounter():
    lure, cleanse = 'LURE', 'CLEANSE'
    for name, act, tag, rate, want in [
            ('no boon', [], False, 100, 100), ('Lure', [lure], False, 100, 200),
            ('Cleanse', [cleanse], False, 100, 50), ('Lure at 200: capped', [lure], False, 200, 255),
            ('Cleanse Tag held', [], True, 100, 50), ('Cleanse Tag held + Cleanse: no stacking', [cleanse], True, 100, 50),
            ('Lure + Cleanse Tag held', [lure], True, 100, 100)]:
        g = new()
        equip(g, *act)
        if tag:
            g.set_party([('SNORLAX', 50, 'CLEANSE_TAG', ['TACKLE'])])
        r = stub(g, f'\tld b, {rate}\n' + far(g, 'ApplyCleanseTagEffectOnEncounterRate') + '\tld a, b\n' + res(g))
        check(f'encounter rate: {name} ({rate} -> {want})', r == want, r)


def case_eggs():
    for name, inc, h, hatch, left in [('no boon, 2 cycles', False, 2, False, 1), ('Incubator, 2 cycles', True, 2, True, 0),
                                      ('Incubator, 3 cycles', True, 3, False, 1), ('Incubator, 1 cycle', True, 1, True, 0),
                                      ('no boon, 1 cycle', False, 1, True, 0)]:
        g = new()
        if inc:
            equip(g, 'INCUBATOR')
        g.wr('wPartySpecies', [g.const('EGG') & 0xff, 0xff])
        g.wr('wPartyMon1Happiness', h)
        r = stub(g, far(g, 'DoEggStep') + '\tld a, 0\n\tjr z, .z\n\tinc a\n.z\n' + res(g))
        check(f'egg step: {name}: hatch {hatch}, {left} left', r == hatch and g.rd('wPartyMon1Happiness') == left,
              f'hatch {r}, left {g.rd("wPartyMon1Happiness")}')
    g = new()
    equip(g, 'INCUBATOR')
    h = g.rd('wPartyMon1Happiness')
    stub(g, far(g, 'DoEggStep'))
    check('egg step: Incubator leaves a hatched Pokémon\'s happiness alone', g.rd('wPartyMon1Happiness') == h)


def case_amulet_coin():
    # (the held coin is checked on the battle Pokémon, so only the boon is checked here)
    for name, act, item, want in [('nothing', False, False, 0), ('boon', True, False, 1)]:
        g = new()
        if act:
            equip(g, 'AMULET_COIN')
        if item:
            g.set_party([('SNORLAX', 50, 'AMULET_COIN', ['TACKLE'])])
        g.wr('wAmuletCoin', 0)
        stub(g, far(g, 'CheckAmuletCoin'))
        check(f'Amulet Coin: {name} -> wAmuletCoin {want}', g.rd('wAmuletCoin') == want, g.rd('wAmuletCoin'))


def case_shiny_charm():
    import test_shiny_charm as SC
    for name, act, want in [('no boon', False, False), ('boon', True, True)]:
        g = Game(ROM, SYM, STATE)
        ok = SC.patched(g)
        if act:
            equip(g, 'SHINY_CHARM')
        g.start_wild('PIDGEY', 10)
        for _ in range(60):
            g.frames(10)
            if g.rd('wBattleMode'):
                break
        shiny = bool(g.rd('wEnemyAbilitySlot') & 0x80)
        check(f'Shiny Charm boon: {name}: wild re-roll {"made" if want else "not made"}', ok and shiny == want, shiny)
    for name, key, eq, want in [('nothing', False, False, 0), ('key item', True, False, 3),
                                ('boon', False, True, 3), ('both: they stack', True, True, 6)]:
        g = new(equipped=('SHINY_CHARM',) if eq else ())
        if key:
            g.run_script('TestScript:\n\tgiveitem SHINY_CHARM\n\tend\n')
            g.frames(30)
        r = stub(g, far(g, 'HasShinyCharm') + '\tld a, d\n\tjr nc, .nc\n\tor $80\n.nc\n' + res(g))
        check(f'Shiny Charm re-rolls, {name}: {want}', r == (want | (0x80 if want else 0)), r)


def wild_battle(g, species, level, party_item=None, actions=(('move', 0),), hp1=True):
    g.clear_bag()
    g.set_party([('SNORLAX', 50, party_item, ['TACKLE'])], items=[('POKE_BALL', 5), ('GREAT_BALL', 5)])
    g.start_wild(species, level)
    for _ in range(400):
        t = g.screen_text()
        if 'Fight' in t and 'Run' in t:
            break
        g.press('B', hold=2, after=6)
    g.frames(30)
    if hp1:
        g.wr('wEnemyMonHP', [0, 1])
    return Battle(g, list(actions))


def exp_of(g):
    e = g.rd('wPartyMon1Exp', 3)
    return e[0] << 16 | e[1] << 8 | e[2]


def case_exp():
    got = {}
    for name, act, egg in [('none', False, False), ('boon', True, False), ('Lucky Egg', False, True), ('both', True, True)]:
        g = Game(ROM, SYM, STATE)
        g.seed()
        equip(g, *(['EXP_CHARM'] if act else []))
        b = wild_battle(g, 'RATTATA', 20, 'LUCKY_EGG' if egg else None)
        e0 = exp_of(g)
        b.run()
        got[name] = exp_of(g) - e0
    base = got['none']
    check('Exp.: a wild win gives Exp. without a boon', base > 0, got)
    check('Exp. Charm: x1.25', base and got['boon'] == base + base // 4, got)
    check('the Lucky Egg: x1.5', got['Lucky Egg'] == base + base // 2, got)
    check('Exp. Charm + Lucky Egg: the egg\'s x1.5 only', got['both'] == got['Lucky Egg'], got)


def case_training_charms():
    """Rattata yields 1 Speed EV. EVs gained by the party's Snorlax for one knockout."""
    got = {}
    for name, eq, item in [('none', (), None), ('HP Charm', ('HP_CHARM',), None),
                           ('Speed Charm', ('SPD_CHARM',), None),
                           ('Atk. + Sp.Def Charms', ('ATK_CHARM', 'SDF_CHARM'), None),
                           ('Speed Charm + Macho Brace', ('SPD_CHARM',), 'MACHO_BRACE'),
                           ('Speed Charm + Power Anklet', ('SPD_CHARM',), 'POWER_ANKLET'),
                           ('Def. + Sp.Atk Charms', ('DEF_CHARM', 'SAT_CHARM'), None),
                           ('Macho Charm', ('MACHO_CHARM',), None),
                           ('Macho Charm + Speed Charm', ('MACHO_CHARM', 'SPD_CHARM'), None),
                           ('Macho Charm + Macho Brace: once', ('MACHO_CHARM',), 'MACHO_BRACE'),
                           ('Macho Charm + Speed Charm + Power Anklet', ('MACHO_CHARM', 'SPD_CHARM'), 'POWER_ANKLET')]:
        g = Game(ROM, SYM, STATE)
        g.seed()
        equip(g, *eq)
        b = wild_battle(g, 'RATTATA', 20, item)
        e0 = g.rd('wPartyMon1EVs', 6)
        b.run()
        got[name] = [a - b_ for a, b_ in zip(g.rd('wPartyMon1EVs', 6), e0)]
    print('  EVs gained (HP, Atk, Def, Spd, SpA, SpD):', got)
    want = {'none': [0, 0, 0, 1, 0, 0], 'HP Charm': [4, 0, 0, 1, 0, 0], 'Speed Charm': [0, 0, 0, 5, 0, 0],
            'Atk. + Sp.Def Charms': [0, 4, 0, 1, 0, 4], 'Speed Charm + Macho Brace': [0, 0, 0, 10, 0, 0],
            'Speed Charm + Power Anklet': [0, 0, 0, 13, 0, 0], 'Def. + Sp.Atk Charms': [0, 0, 4, 1, 4, 0],
            'Macho Charm': [0, 0, 0, 2, 0, 0], 'Macho Charm + Speed Charm': [0, 0, 0, 10, 0, 0],
            'Macho Charm + Macho Brace: once': [0, 0, 0, 2, 0, 0],
            'Macho Charm + Speed Charm + Power Anklet': [0, 0, 0, 26, 0, 0]}
    for k, v in want.items():
        check(f'training charms: {k}: {v}', got[k] == v, got[k])
    # the cap
    g = Game(ROM, SYM, STATE)
    g.seed()
    equip(g, 'SPD_CHARM')
    b = wild_battle(g, 'RATTATA', 20)
    evs = g.rd('wPartyMon1EVs', 6)
    g.wr('wPartyMon1EVs', evs[:3] + [250] + evs[4:])
    b.run()
    check('training charms: the 252 cap', g.rd('wPartyMon1EVs', 6)[3] == 252, g.rd('wPartyMon1EVs', 6))


def case_catch():
    got = {}
    for name, act, ball in [('Poke Ball', False, 'POKE_BALL'), ('Poke Ball + boon', True, 'POKE_BALL'),
                            ('Great Ball', False, 'GREAT_BALL'), ('Great Ball + boon', True, 'GREAT_BALL')]:
        g = Game(ROM, SYM, STATE)
        g.seed()
        equip(g, *(['CATCH_CHARM'] if act else []))
        b = wild_battle(g, 'BULBASAUR', 10, hp1=False, actions=[('item', ball, None)])
        g.wr('wFinalCatchRate', 0)
        b.at_menu()
        for _ in range(60):
            g.frames(10)
            if g.rd('wFinalCatchRate'):
                break
        got[name] = g.rd('wFinalCatchRate')
    print('  final catch rates (Bulbasaur, catch rate 45, full HP):', got)
    p, pb, gr, gb = got['Poke Ball'], got['Poke Ball + boon'], got['Great Ball'], got['Great Ball + boon']
    check('Catch Charm: Poké Ball final rate x1.25 (within rounding)', p and pb > p and abs(pb - p * 1.25) <= 2, got)
    check('Catch Charm stacks with the Great Ball', gr and gb > gr and abs(gb - gr * 1.25) <= 2, got)


def case_pickup():
    import test_follower_pickup as FP
    for name, act, first, second, want in [
            ('first window always (10% -> 100%)', False, 0xff, 0x00, True),
            ('second window only, no boon', False, 0x00, 0xff, False),
            ('second window only, boon', True, 0x00, 0xff, True),
            ('neither window, boon', True, 0x00, 0x00, False)]:
        g = FP.new(chance=first)
        a = FP.chance_addr(g)
        r = g.rom()
        check(f'pickup: the boon\'s compare follows the first (jr c; cp)', r[a + 1] == 0x38 and r[a + 3] == 0xfe, list(r[a:a + 5]))
        g.poke_rom(a + 4, [second])
        equip(g, *(['PICKUP'] if act else []))
        FP.roll(g)
        check(f'pickup: {name}', (FP.held(g) != 0) == want, hex(FP.held(g)))
    g = Game(ROM, SYM, STATE)
    r = g.rom()
    a = FP.chance_addr(g)
    check('pickup: the boon window is twice the base chance', r[a + 4] == 2 * r[a], (r[a], r[a + 4]))


def case_slots():
    for j, k, h, want in [(0, 0, 0, 1), (0x7f, 0, 0, 1), (0xff, 0, 0, 2), (0x00, 0xff, 0, 2), (0x0f, 0x03, 0x03, 2),
                          (0x7f, 0xff, 0, 2), (0x7f, 0xff, 0x01, 3), (0xff, 0xff, 0, 3), (0xff, 0xff, 0xff, 3), (0x00, 0xff, 0xff, 3)]:
        g = new(badges=(j, k, h))
        r = stub(g, far(g, 'GetBoonSlotCount') + res(g))
        check(f'slots with badges {j:08b} {k:08b} {h:08b}: {want}', r == want, r)


def money(g):
    m = g.rd('wMoney', 3)
    return m[0] << 16 | m[1] << 8 | m[2]


def case_prize_money():
    got = {}
    for name, act, item in [('none', False, None), ('boon', True, None), ('held coin', False, 'AMULET_COIN'),
                            ('both', True, 'AMULET_COIN')]:
        g = Game(ROM, SYM, STATE)
        g.seed()
        equip(g, *(['AMULET_COIN'] if act else []))
        g.clear_bag()
        g.set_party([('SNORLAX', 50, item, ['TACKLE'])])
        g.set_trainer('YOUNGSTER', 'Joey', [(5, 'RATTATA', None, ['TACKLE'])])
        m0 = money(g)
        g.start_battle('YOUNGSTER')
        for _ in range(200):
            t = g.screen_text()
            if 'Fight' in t and 'Run' in t:
                break
            g.press('B', hold=2, after=6)
        g.wr('wEnemyMonHP', [0, 1])
        Battle(g, [('move', 0)]).run()
        got[name] = money(g) - m0
    base = got['none']
    check('prize money: a trainer win pays', base > 0, got)
    check('Amulet Coin boon: prize money x2', got['boon'] == 2 * base, got)
    check('Amulet Coin boon equals the held coin', got['boon'] == got['held coin'], got)
    check('boon + held coin: no stacking', got['both'] == got['held coin'], got)


# ---------------------------------------------------------------- the second batch
def case_smoke_charm():
    for name, eq, want in [('no boon', (), False), ('Smoke Charm', ('SMOKE_CHARM',), True)]:
        g = Game(ROM, SYM, STATE)
        g.seed()
        equip(g, *eq)
        g.clear_bag()
        g.set_party([('MAGIKARP', 2, None, ['SPLASH'])])
        g.start_wild('JOLTEON', 60)
        for _ in range(400):
            t = g.screen_text()
            if 'Fight' in t and 'Run' in t:
                break
            g.press('B', hold=2, after=6)
        g.frames(30)
        g.press('D', hold=2, after=10)
        g.press('R', hold=2, after=10)
        g.press('A', hold=2, after=10)
        seen = ''
        for _ in range(120):
            g.frames(5)
            seen += g.screen_text()
            if not g.rd('wBattleMode'):
                break
        escaped = 'Got away safely' in seen
        check(f'Smoke Charm: {name}: Magikarp L2 {"escapes" if want else "can\'t escape"} a L60 Jolteon', escaped == want,
              'escaped' if escaped else ('can\'t' if 'Can\'t escape' in seen else seen[-80:]))


def case_ever_charm():
    for name, eq, want in [('no boon', (), 1), ('Ever Charm', ('EVER_CHARM',), 0)]:
        g = new(equipped=eq)
        g.wr('wCurPartyMon', 0)
        r = stub(g, far(g, 'IsMonHoldingEverstone') + '\tld a, 0\n\tjr z, .z\n\tinc a\n.z\n' + res(g))
        check(f'Ever Charm: {name}: evolution {"allowed" if want else "blocked"} (no Everstone held)', r == want, r)


def case_status_cures():
    PSN, BRN, FRZ, PAR, SLP = 1 << 3, 1 << 4, 1 << 5, 1 << 6, 3
    statuses = [PSN, BRN, FRZ, PAR, SLP, PSN]
    for name, eq, want in [('none', (), statuses), ('Poison Cure', ('POISON_CURE',), [0, BRN, FRZ, PAR, SLP, 0]),
                           ('Burn Cure', ('BURN_CURE',), [PSN, 0, FRZ, PAR, SLP, PSN]),
                           ('Freeze Cure', ('FREEZE_CURE',), [PSN, BRN, 0, PAR, SLP, PSN]),
                           ('Paralyz Cure', ('PARLYZ_CURE',), [PSN, BRN, FRZ, 0, SLP, PSN]),
                           ('Sleep Cure', ('SLEEP_CURE',), [PSN, BRN, FRZ, PAR, 0, PSN]),
                           ('Sleep + Burn Cures', ('SLEEP_CURE', 'BURN_CURE'), [PSN, 0, FRZ, PAR, 0, PSN]),
                           ('Miracle Cure', ('MIRACLE_CURE',), [0] * 6)]:
        g = new(equipped=eq)
        n = g.rd('wPartyCount')
        st = g.sym['wPartyMon1Status'][1]
        size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
        for i in range(n):
            g.wr(st + i * size, statuses[i])
        stub(g, far(g, 'BoonsAfterBattle'))
        got = [g.rd(st + i * size) for i in range(n)]
        check(f'status cures: {name}', got == want[:n], got)
    # after a real battle: a burned Pokemon is cured with the Burn Cure only
    for name, eq, want in [('no boon', (), 1 << 4), ('Burn Cure', ('BURN_CURE',), 0)]:
        g = Game(ROM, SYM, STATE)
        g.seed()
        equip(g, *eq)
        b = wild_battle(g, 'RATTATA', 20)
        g.wr('wBattleMonStatus', 1 << 4)
        b.run()
        g.frames(60)
        check(f'status cures: after a won battle, {name}: status {want}', g.rd('wPartyMon1Status') == want, g.rd('wPartyMon1Status'))


def hp_of(g, i):
    size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    a = g.sym['wPartyMon1HP'][1] + i * size
    h = g.rd(a, 4)
    return h[0] << 8 | h[1], h[2] << 8 | h[3]


def set_hp(g, i, hp):
    size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    g.wr(g.sym['wPartyMon1HP'][1] + i * size, [hp >> 8, hp & 0xff])


def case_healer_charm():
    for name, eq in [('no boon', ()), ('Healer Charm', ('HEALER_CHARM',))]:
        g = new(equipped=eq)
        n = g.rd('wPartyCount')
        maxes = [hp_of(g, i)[1] for i in range(n)]
        set_hp(g, 0, 1)                      # low
        set_hp(g, 1, 0)                      # fainted
        set_hp(g, 2, maxes[2] - 1)           # near full
        stub(g, far(g, 'HealerCharmStep'))
        got = [hp_of(g, i)[0] for i in range(3)]
        if eq:
            want = [1 + max(1, maxes[0] // 16), 0, maxes[2]]
        else:
            want = [1, 0, maxes[2] - 1]
        check(f'Healer Charm: {name}: low +1/16, fainted stays, capped at max', got == want, (got, want, maxes[:3]))
    # the step hook: the 64th step heals
    import test_follower_pickup as FP
    g = FP.new(chance=0)
    equip(g, 'HEALER_CHARM')
    set_hp(g, 0, 1)
    g.wr('wStepCount', g.const('HEALER_CHARM_STEPS') - 1)
    FP.step(g)
    check('Healer Charm: a step onto a multiple of 64 heals', hp_of(g, 0)[0] > 1, hp_of(g, 0))
    set_hp(g, 0, 1)
    FP.step(g)
    check('Healer Charm: the next step doesn\'t', hp_of(g, 0)[0] == 1, hp_of(g, 0))


def case_green_thumb():
    from battle_test import item_count
    for name, eq, want in [('no boon', (), 0), ('Green Thumb', ('GREEN_THUMB',), 1)]:
        g = new(equipped=eq)
        before = item_count(g, 'ORAN_BERRY')
        # wCurFruit = Oran Berry's item ID (GetItemIDFromIndex), then the routine
        idx = g.const16('ORAN_BERRY')
        stub(g, f'\tld hl, ${idx:04x}\n\tcall ${g.sym["GetItemIDFromIndex"][1]:04x}\n'
                f'\tld [${g.sym["wCurFruit"][1]:04x}], a\n' + far(g, 'GreenThumbExtraFruit'))
        check(f'Green Thumb: {name}: {want} extra fruit', item_count(g, 'ORAN_BERRY') - before == want,
              (before, item_count(g, 'ORAN_BERRY')))

# ---------------------------------------------------------------- the third batch
def case_alpha_charm():
    got = {}
    for name, eq in [('none', ()), ('Alpha Charm', ('ALPHA_CHARM',))]:
        g = new(equipped=eq)
        # 2048 rolls, the alphas counted in de
        body = (f'\tld de, 0\n\tld bc, 2048\n.loop\n\tpush bc\n\tpush de\n' + far(g, 'RollWildAlpha') +
                f'\tpop de\n\tld a, [${g.sym["wWildAlpha"][1]:04x}]\n\tand a\n\tjr z, .no\n\tinc de\n.no\n'
                f'\tpop bc\n\tdec bc\n\tld a, b\n\tor c\n\tjr nz, .loop\n\tld a, e\n' + res(g))
        got[name] = stub(g, body, frames=600)
    print('  alphas in 2048 rolls:', got)
    check('Alpha Charm: about 1 in 64 without (16-48 of 2048)', 16 <= got['none'] <= 48, got)
    check('Alpha Charm: about 1 in 32 with (44-88 of 2048)', 44 <= got['Alpha Charm'] <= 88 and got['Alpha Charm'] > got['none'], got)


def case_oval_charm():
    for name, eq, want in [('none', (), False), ('Oval Charm', ('OVAL_CHARM',), True)]:
        g = new(equipped=eq)
        rom = g.rom()
        # no compatibility check (wBreedingCompatibility 255: 31%), and the egg roll fixed at 100
        b, a = g.sym['CheckBreedmonCompatibility']
        start = g.rom_addr('DayCareStep')
        for i in range(start, start + 400):
            if list(rom[i:i + 4]) == [0xCF, b, a & 0xff, a >> 8]:
                g.poke_rom(i, [0, 0, 0, 0])
                break
        else:
            check('Oval Charm: compatibility farcall found', False)
        rnd = g.sym['Random'][1]
        i = g.rom_addr('DayCareStep.no_oval')
        ok = list(rom[i:i + 3]) == [0xCD, rnd & 0xff, rnd >> 8]
        g.poke_rom(i, [0x3E, 100, 0x00])
        g.wr('wBreedingCompatibility', 255)
        g.wr('wDayCareMan', 1 << 5)  # DAYCAREMAN_MONS_COMPATIBLE_F only
        g.wr('wStepsToEgg', 1)
        stub(g, far(g, 'DayCareStep'))
        egg = g.rd('wDayCareMan') != 1 << 5
        check(f'Oval Charm: {name}: roll 100 vs 31% ({"egg" if want else "no egg"})', ok and egg == want, (ok, hex(g.rd('wDayCareMan'))))


def case_soothe_charm():
    got = {}
    for name, eq in [('none', ()), ('Soothe Charm', ('SOOTHE_CHARM',))]:
        g = new(equipped=eq)
        size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
        hp = g.sym['wPartyMon1Happiness'][1]
        g.wr('wCurPartyMon', 0)
        g.wr(hp, 100)
        stub(g, f'\tld c, {g.const("HAPPINESS_GAINLEVEL")}\n' + far(g, 'ChangeHappiness'))
        lvl = g.rd(hp) - 100
        g.wr(hp, 100)
        g.wr('wHappinessStepCount', 1)
        stub(g, far(g, 'StepHappiness'))
        got[name] = (lvl, g.rd(hp) - 100)
    print('  happiness gains (level up, a step cycle):', got)
    n, s_ = got['none'], got['Soothe Charm']
    check('Soothe Charm: a level-up gain doubled', n[0] > 0 and s_[0] == 2 * n[0], got)
    check('Soothe Charm: walking gains 2 instead of 1', n[1] == 1 and s_[1] == 2, got)
    g = new(equipped=('SOOTHE_CHARM',))
    hp = g.sym['wPartyMon1Happiness'][1]
    g.wr('wCurPartyMon', 0)
    g.wr(hp, 254)
    stub(g, f'\tld c, {g.const("HAPPINESS_GAINLEVEL")}\n' + far(g, 'ChangeHappiness'))
    check('Soothe Charm: capped at 255', g.rd(hp) == 255, g.rd(hp))


def case_keen_eye():
    for name, eq, off, want in [('none, 10 under', (), 10, (0, 0)), ('Keen Eye, 10 under', ('KEEN_EYE',), 10, (20, 44)),
                                ('Keen Eye, exactly 5 under', ('KEEN_EYE',), 5, (20, 44)),
                                ('Keen Eye, 4 under', ('KEEN_EYE',), 4, (0, 0)), ('Keen Eye, stronger', ('KEEN_EYE',), -3, (0, 0))]:
        g = new(equipped=eq)
        lead = g.rd('wPartyMon1Level')
        g.wr('wCurPartyLevel', max(1, lead - off))
        body = (f'\tld e, 0\n\tld c, 64\n.loop\n\tpush bc\n\tpush de\n' + far(g, 'KeenEyeSkipsWildMon') +
                f'\tpop de\n\tjr nc, .no\n\tinc e\n.no\n\tpop bc\n\tdec c\n\tjr nz, .loop\n\tld a, e\n' + res(g))
        r = stub(g, body, frames=60)
        check(f'Keen Eye: {name}: skipped {want[0]}-{want[1]} of 64', want[0] <= r <= want[1], (r, lead))


def case_silent_step():
    for name, eq, pairs in [('none', (), [(3, 3), (5, 5), (1, 1)]), ('Silent Step', ('SILENT_STEP',), [(3, 1), (5, 3), (4, 2), (2, 1), (1, 1)])]:
        g = new(equipped=eq)
        zero = g.sym['wStringBuffer1'][1]
        g.wr(zero, [0] * 32)
        got = []
        for r_in, want in pairs:
            b, a = g.sym['WildSpawnBrain.Range']
            r = stub(g, f'\tld bc, ${zero:04x}\n\tld a, {r_in}\n\trst $08\n\tdb ${b:02x}\n\tdw ${a:04x}\n' + res(g))
            got.append((r_in, r))
        check(f'Silent Step: {name}: notice ranges {pairs}', got == pairs, got)


def case_compound_pedigree():
    for name, eq in [('none', ()), ('Compound Charm', ('COMPOUND_CHARM',))]:
        g = new(equipped=eq)
        r = stub(g, far(g, 'WildQualityNoItemChance') + res(g))
        g._nc = r
        if not eq:
            base = r
    check('Compound Charm: the no-item chance halved', r == base // 2 and base > 0, (base, r))
    tiers = {}
    for name, eq in [('none', ()), ('Pedigree', ('PEDIGREE',))]:
        g = new(equipped=eq)
        tiers[name] = stub(g, far(g, 'GetWildQualityTier') + res(g))
        g.wr('wWildAlpha', 1 << g.const('WILD_ALPHA_F'))
        tiers[name + ' alpha'] = stub(g, far(g, 'GetWildQualityTier') + res(g))
    elite = g.const('WILDQUALITY_ELITE')
    check('Pedigree: one tier higher', tiers['Pedigree'] == min(elite, tiers['none'] + 1), tiers)
    check('Pedigree: alphas stay elite', tiers['Pedigree alpha'] == elite == tiers['none alpha'], tiers)


# ---------------------------------------------------------------- the screens
NAMES = ['Amulet Coin', 'Lure', 'Cleanse', 'Incubator', 'Shiny Charm', 'Exp. Charm', 'Catch Charm', 'Pickup']


def start_entries(g):
    """The start menu's entries, scrolling through all of them."""
    g.press('START', hold=4, after=40)
    seen = []
    for _ in range(14):
        for l in g.screen_text().split('\n'):
            w = l[11:20].strip()
            if w and w not in seen:
                seen.append(w)
        g.press('D', hold=2, after=12)
    return seen


def open_boons(g):
    """Start menu > Boons: True on the slots screen."""
    g.press('START', hold=4, after=40)
    for _ in range(14):
        if g.rd('wMenuSelection') == STARTMENUITEM_BOONS:
            break
        g.press('D', hold=2, after=12)
    else:
        return False
    g.press('A', hold=2, after=80)
    g.frames(30)
    return on_slots(g)


def text(g):
    return g.screen_text().split('\n')


def on_slots(g):
    return 'Equipped boons' in text(g)[1]


def on_list(g):
    return g.rd(g.sym['wTilemap'][1]) == 0x60  # the Boons label's first tile


def slot_names(g):
    t = text(g)
    return [t[3 + 3 * i][6:].strip() for i in range(3)]


def slot_cursor(g):
    base = g.sym['wTilemap'][1]
    return [i for i in range(3) if g.rd(base + (3 + 3 * i) * 20 + 1) == CURSOR]


def desc(g):
    t = text(g)
    return (t[14].strip() + ' ' + t[16].strip()).strip()


def list_names(g):
    """The boon list's visible names (rows 2, 4, ...), and the "Slot N" marks under them."""
    t = text(g)
    return [t[2 + 2 * i][8:].strip() for i in range(5)], [t[3 + 2 * i][13:].strip() for i in range(5)]


def press(g, keys, after=20):
    for k in keys:
        g.press(k, hold=2, after=after)
    g.frames(20)


def to_list(g, slot):
    """From the slots screen: the cursor to `slot`, then A."""
    while slot_cursor(g) and slot_cursor(g)[0] < slot:
        press(g, 'D')
    while slot_cursor(g) and slot_cursor(g)[0] > slot:
        press(g, 'U')
    press(g, 'A', after=90)
    return on_list(g)


def pick(g, idx, option=0):
    """In the list: entry idx (from the top), A, then the submenu's option (0 = Equip/Remove,
    1 = Cancel). Waits for the slots screen (or the list, after Cancel)."""
    for _ in range(idx):
        press(g, 'D', after=12)
    press(g, 'A', after=30)
    sub = text(g)[8][12:].strip(), text(g)[10][12:].strip()
    if option:
        press(g, 'D', after=12)
    press(g, 'A', after=120)
    return sub


def pal_colors(g, pal, live=True):
    """BG palette pal's colours 1 and 2 as RGB triples (5-bit)."""
    d = g.rd('wBGPals2' if live else 'wBGPals1', 64)[pal * 8 + 2: pal * 8 + 6]
    out = []
    for i in (0, 2):
        v = d[i] | d[i + 1] << 8
        out.append((v & 31, v >> 5 & 31, v >> 10 & 31))
    return out


def table_colors(g, boon_name):
    """The colours of a boon in BoonPictures."""
    n = g.const(f'BOON_{boon_name}')
    a = g.rom_addr('BoonPictures') + 5 * n
    r = g.rom()
    out = []
    for i in (1, 3):
        v = r[a + i] | r[a + i + 1] << 8
        out.append((v & 31, v >> 5 & 31, v >> 10 & 31))
    return out


def case_screens():
    g = new()
    check('start menu: no Boons entry without a boon', 'Boons' not in start_entries(g))

    # one boon, one slot
    g = new(owned=boon(Game(ROM, SYM, STATE), 'EXP_CHARM'))
    check('start menu: the Boons entry opens the slots screen', open_boons(g))
    check('slots screen: Empty, Locked, Locked; cursor on slot 1', slot_names(g) == ['Empty', 'Locked', 'Locked'] and slot_cursor(g) == [0],
          (slot_names(g), slot_cursor(g)))
    check('slots screen: an empty slot\'s text', desc(g) == 'A: equip a boon in this slot.', desc(g))
    press(g, 'D')
    check('locked slot 2: the 8 badges text', slot_cursor(g) == [1] and desc(g) == 'Win 8 badges to unlock.', desc(g))
    press(g, 'D')
    check('locked slot 3: the 16 badges text', slot_cursor(g) == [2] and desc(g) == 'Win 16 badges to unlock.', desc(g))
    press(g, 'D')
    check('the cursor stops at slot 3', slot_cursor(g) == [2])
    press(g, 'A', after=60)
    check('A on a locked slot: stays on the slots screen', on_slots(g) and not on_list(g))
    press(g, 'UUU')
    check('the cursor stops at slot 1', slot_cursor(g) == [0])
    check('A on slot 1: the boon list', to_list(g, 0))
    names, marks = list_names(g)
    check('the list: the one owned boon, then Cancel', names[0] == 'Exp. Charm' and names[1] == 'Cancel' and not marks[0], (names, marks))
    check('the list: its description', desc(g) == 'Pok mon earn 1.25x Exp. from battles.', desc(g))
    check('the list: its picture in the Pack\'s palette', pal_colors(g, 6) == table_colors(g, 'EXP_CHARM'), (pal_colors(g, 6), table_colors(g, 'EXP_CHARM')))
    sub = pick(g, 0, option=1)
    check('the submenu offers Equip and Cancel', sub == ('Equip', 'Cancel'), sub)
    check('Cancel: still on the list, nothing equipped', on_list(g) and slots(g) == [None] * 3, slots(g))
    press(g, 'B', after=90)
    check('B: back to the slots screen, nothing equipped', on_slots(g) and slots(g) == [None] * 3)
    to_list(g, 0)
    pick(g, 0)
    ex = g.const('BOON_EXP_CHARM')
    check('Equip: the boon in slot 1, back on the slots screen', slots(g) == [ex, None, None] and on_slots(g), slots(g))
    check('the slots screen shows it', slot_names(g)[0] == 'Exp. Charm' and desc(g) == 'Pok mon earn 1.25x Exp. from battles.', (slot_names(g), desc(g)))
    check('its picture: slot 1\'s palette has its colours', pal_colors(g, 1) == table_colors(g, 'EXP_CHARM'), (pal_colors(g, 1), table_colors(g, 'EXP_CHARM')))
    attrs = g.rd(g.sym['wAttrmap'][1] + 2 * 20 + 2, 3)
    check('its picture: the attributes use palette 1', attrs == [1, 1, 1], attrs)
    to_list(g, 0)
    names, marks = list_names(g)
    check('the list marks it "Slot 1"', marks[0] == 'Slot 1', marks)
    sub = pick(g, 0)
    check('the boon in this slot: the submenu offers Remove', sub == ('Remove', 'Cancel'), sub)
    check('Remove: the slot is empty', slots(g) == [None] * 3 and slot_names(g)[0] == 'Empty', (slots(g), slot_names(g)))
    press(g, 'B', after=60)
    check('B leaves the slots screen for the start menu', g.rd('wMenuSelection') == STARTMENUITEM_BOONS and 'Option' in g.screen_text())
    press(g, 'A', after=80)
    g.press('START', hold=2, after=60)
    g.frames(20)
    check('START leaves too', 'Option' in g.screen_text())

    # every boon, 3 slots
    g = new(owned=0xff, badges=(0xff, 0xff, 0))
    open_boons(g)
    check('16 badges: three open slots', slot_names(g) == ['Empty'] * 3, slot_names(g))
    to_list(g, 0)
    names, _ = list_names(g)
    check('the list: the first 5 boons in order', names == NAMES[:5], names)
    for _ in range(12):
        press(g, 'D', after=10)
    names, _ = list_names(g)
    check('the list scrolls to the rest, then Cancel', names[-4:] == NAMES[5:] + ['Cancel'], names)
    press(g, 'B', after=90)
    lure, cl, amu, sh = (g.const(f'BOON_{n}') for n in ('LURE', 'CLEANSE', 'AMULET_COIN', 'SHINY_CHARM'))
    to_list(g, 0); pick(g, 1)       # Lure in slot 1
    to_list(g, 1); pick(g, 4)       # Shiny Charm in slot 2
    to_list(g, 2); pick(g, 0)       # Amulet Coin in slot 3
    check('three boons in three slots', slots(g) == [lure, sh, amu], slots(g))
    check('the slots screen names them', slot_names(g) == ['Lure', 'Shiny Charm', 'Amulet Coin'], slot_names(g))
    check('each slot\'s picture in its own colours',
          [pal_colors(g, 1 + i) for i in range(3)] == [table_colors(g, n) for n in ('LURE', 'SHINY_CHARM', 'AMULET_COIN')])
    to_list(g, 1); pick(g, 0)       # Amulet Coin into slot 2: leaves slot 3
    check('equipping a boon from another slot moves it', slots(g) == [lure, amu, None], slots(g))
    to_list(g, 2); pick(g, 2)       # Cleanse into slot 3: Lure leaves slot 1
    check('Cleanse takes Lure out (they exclude each other)', slots(g) == [None, amu, cl], slots(g))
    to_list(g, 2); pick(g, 1)       # Lure into Cleanse's own slot
    check('Lure into Cleanse\'s slot replaces it', slots(g) == [None, amu, lure], slots(g))
    to_list(g, 1); pick(g, 4)       # Shiny Charm into slot 2 (holding Amulet Coin)
    check('equipping into a full slot replaces its boon', slots(g) == [None, sh, lure], slots(g))
    names, marks = (lambda r: r)(([], []))
    to_list(g, 0)
    names, marks = list_names(g)
    check('the list marks each equipped boon\'s slot', marks[1] == 'Slot 3' and marks[4] == 'Slot 2' and not marks[0], marks)
    press(g, 'B', after=90)


def case_save():
    import test_facility as T
    g = T.G(ROM, None, SYM)
    g.load(STATE)
    g.frames(60)
    g.wr('wBoonsOwned', [0xa5, 0x01, 0, 0])
    g.wr('wBoonSlots', [3, 0, 6])
    g.script(g.call('SaveGameData'), 240)
    g.wr('wBoonsOwned', [0] * 4)
    g.wr('wBoonSlots', [0] * 3)
    g.script(g.call('LoadSaveExtension'), 60)
    check('save and load keep the boons and slots', g.rd('wBoonsOwned', 4) == [0xa5, 1, 0, 0] and g.rd('wBoonSlots', 3) == [3, 0, 6],
          (g.rd('wBoonsOwned', 4), g.rd('wBoonSlots', 3)))


def case_testroom():
    g = new()
    g.run_script('\twarp TESTROOM, 17, 17\n\tend')
    g.frames(240)
    g.press('U', hold=2, after=20)
    for _ in range(12):  # (the item giver's third answer)
        g.press('A', hold=2, after=40)
        if 'boon' in g.screen_text():
            break
    g.press('D', hold=2, after=20)
    g.press('D', hold=2, after=20)
    for _ in range(4):
        g.press('A', hold=2, after=40)
    want = (1 << g.const('NUM_BOONS')) - 1
    check('test room: every boon', g.rd('wBoonsOwned', 4) == [want >> (8 * i) & 0xff for i in range(4)], g.rd('wBoonsOwned', 4))


def main():
    for case in (case_check_boon, case_encounter, case_eggs, case_amulet_coin, case_slots, case_pickup,
                 case_shiny_charm, case_exp, case_training_charms, case_catch, case_prize_money, case_smoke_charm, case_ever_charm,
                 case_status_cures, case_healer_charm, case_green_thumb,
                 case_alpha_charm, case_oval_charm, case_soothe_charm, case_keen_eye, case_silent_step,
                 case_compound_pedigree, case_screens, case_save, case_testroom):
        print('--', case.__name__, flush=True)
        try:
            case()
        except Exception as e:
            import traceback
            traceback.print_exc()
            check(case.__name__ + ' ran', False, repr(e))
    n = sum(ok for _, ok in RESULTS)
    print(f'{n}/{len(RESULTS)} passed')
    sys.exit(0 if n == len(RESULTS) else 1)


if __name__ == '__main__':
    main()
