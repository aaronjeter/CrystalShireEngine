"""The stored shiny bit (MON_SHINY_F, bit 7 of MON_ABILITY_SLOT) and the ball a
Pokémon was caught in (MON_CAUGHTTIME bits 3-7).

usage: test_shiny_ball.py ROM SYM STATE   (the .map next to the .sym)
"""
import sys
from battle_test import Game, Battle, SCENE_OFF

ROM, SYM, STATE = sys.argv[1:4]
RESULTS = []
OPTS = 0x01 | SCENE_OFF


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''))


def new_game():
    g = Game(ROM, SYM, STATE)
    g.seed()
    g.clear_bag()
    return g


def ball_bits(g, item):
    return (g.const(f'LOW({item})') + 1) << g.const('CAUGHT_BALL_SHIFT')


def wait_menu(g):
    for _ in range(400):
        t = g.screen_text()
        if 'Fight' in t and 'Run' in t:
            return
        g.press('B', hold=2, after=6)
    raise RuntimeError('no battle menu')


def wild(g, species='PIDGEY', level=5, battletype=None):
    if battletype:
        g.run_script(f'TestScript:\n\tloadvar VAR_BATTLETYPE, {battletype}\n\tend')
        g.frames(20)
    g.start_wild(species, level, OPTS)
    wait_menu(g)


def call_far(g, label, a):
    """Call a routine with a = `a`; returns a."""
    fb, fa = g.sym[label]
    rst = 0xc7 | g.sym['FarCall'][1]
    sv = g.sym['wScriptVar'][1]
    g.wr('wScriptVar', a)
    g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb 1\n\tdw .r\n\tend\n.r\n\tld a, [${sv:04x}]\n'
                 f'\tdb {rst}, {fb}\n\tdw {fa}\n\tld [${sv:04x}], a\n\tret')
    g.frames(20)
    return g.rd('wScriptVar')


def main():
    # --- shiny
    g = new_game()
    g.set_party([('SNORLAX', 50, None, ['TACKLE'])], items=[('MASTER_BALL', 1)])
    g.seed()
    wild(g)
    check('wild: an ordinary roll is not shiny', g.rd('wEnemyAbilitySlot') & 0x80 == 0 and
          g.rd('wWildMonAbilitySlot') == g.rd('wEnemyAbilitySlot'), hex(g.rd('wEnemyAbilitySlot')))

    g = new_game()
    g.set_party([('SNORLAX', 50, None, ['TACKLE'])], items=[('MASTER_BALL', 1)])
    g.seed()
    wild(g, battletype='BATTLETYPE_FORCESHINY')
    byte = g.rd('wEnemyAbilitySlot')
    check('forced shiny battle: the shiny bit is set, its set DVs kept', byte & 0x80 and
          g.rd('wWildMonAbilitySlot') == byte and g.rd('wEnemyMonDVs', 2) == [0xff, 0xff],
          f'{byte:#x} {g.rd("wEnemyMonDVs", 2)}')
    Battle(g, [('item', 'MASTER_BALL', None)]).run()
    caught = g.rd('wPartyMon2AbilitySlot')
    ct = g.rd('wPartyMon2CaughtTime')
    check('catch: the caught Pokémon is shiny (the same byte)', g.rd('wPartyCount') == 2 and caught == byte,
          f'count {g.rd("wPartyCount")} {caught:#x} want {byte:#x}')
    check('catch: the Master Ball is stored with the time of day', ct & g.const('CAUGHT_BALL_MASK') == ball_bits(g, 'MASTER_BALL')
          and 1 <= ct & 7 <= 4, hex(ct))

    # a caught Pokémon sent to the PC (full party)
    g = new_game()
    g.set_party([('PIDGEY', 5, None, ['TACKLE'])] * 5 + [('SNORLAX', 50, None, ['TACKLE'])], items=[('MASTER_BALL', 1)])
    g.wr('wCurBattleMon', 0)
    g.seed()
    wild(g, battletype='BATTLETYPE_FORCESHINY')
    byte = g.rd('wEnemyAbilitySlot')
    Battle(g, [('switch', 5), ('item', 'MASTER_BALL', None)]).run()
    check('catch with a full party: the boxed Pokémon has the shiny bit and the Master Ball',
          g.rd('wPartyCount') == 6 and g.rd('wBufferMonAbilitySlot') == byte and
          g.rd('wBufferMonCaughtTime') & g.const('CAUGHT_BALL_MASK') == ball_bits(g, 'MASTER_BALL'),
          f'{g.rd("wBufferMonAbilitySlot"):#x} want {byte:#x}; time byte {g.rd("wBufferMonCaughtTime"):#x}')

    # gifts: 1 in 256 (the roll forced), DVs their own
    g = new_game()
    a = g.rom_addr('RollNewMonAbilityByte')
    rom = bytes(g.rom()[a:a + 16])
    lo, hi = g.sym['Random'][1] & 0xff, g.sym['Random'][1] >> 8
    i = a + rom.index(bytes([0xcd, lo, hi]))
    g.poke_rom(i, [0x3e, 0xff, 0x00])
    g.set_party([('PIDGEY', 5, None, ['TACKLE'])])
    check('gift with the shiny roll forced: shiny', g.rd('wPartyMon1AbilitySlot') & 0x80 != 0,
          hex(g.rd('wPartyMon1AbilitySlot')))
    g = new_game()
    g.set_party([('PIDGEY', 5, None, ['TACKLE'])] * 6)
    size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    bits = [g.rd(g.sym['wPartyMon1AbilitySlot'][1] + i * size) >> 7 for i in range(6)]
    cts = [g.rd(g.sym['wPartyMon1CaughtTime'][1] + i * size) for i in range(6)]
    check('gifts: ordinary rolls are not shiny', not any(bits), str(bits))
    check('gifts: the Poké Ball', all(c & g.const('CAUGHT_BALL_MASK') == ball_bits(g, 'POKE_BALL') for c in cts), str(cts))

    # shininess no longer follows the DVs
    g = new_game()
    g.set_party([('PIDGEY', 5, None, ['TACKLE'])])
    g.wr('wPartyMon1DVs', [0xff, 0xff])
    g.wr('wPartyMon1AbilitySlot', g.rd('wPartyMon1AbilitySlot') & 0x7f)
    fb, fa = g.sym['CheckShininess']
    rst = 0xc7 | g.sym['FarCall'][1]
    sv = g.sym['wScriptVar'][1]
    dvs = g.sym['wPartyMon1DVs'][1]

    def shiny_check():
        g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb 1\n\tdw .r\n\tend\n.r\n\tld bc, ${dvs:04x}\n'
                     f'\tdb {rst}, {fb}\n\tdw {fa}\n\tld a, 0\n\tadc a\n\tld [${sv:04x}], a\n\tret')
        g.frames(20)
        return g.rd('wScriptVar')
    no = shiny_check()
    g.wr('wPartyMon1DVs', [0x12, 0x34])
    g.wr('wPartyMon1AbilitySlot', g.rd('wPartyMon1AbilitySlot') | 0x80)
    yes = shiny_check()
    check('CheckShininess: DVs 15/15/15/15 without the bit are not shiny; any DVs with the bit are', (no, yes) == (0, 1),
          f'{no} {yes}')

    # trainers: a shiny line sets the bit and leaves the DVs
    def trainer(extra):
        g = new_game()
        g.set_party([('SNORLAX', 50, None, ['TACKLE'])])
        g.seed()
        g.set_trainer('YOUNGSTER', 'Sh', [(20, 'PIDGEY', None, ['TACKLE'])], extra=extra)
        g.seed()
        g.start_battle('YOUNGSTER', OPTS)
        wait_menu(g)
        return g.rd('wOTPartyMon1AbilitySlot') >> 7, g.rd('wOTPartyMon1DVs', 2), g.rd('wEnemyAbilitySlot') >> 7
    plain = trainer(None)
    shiny = trainer({0: ['shiny']})
    check('trainer: a shiny line sets the bit (party and battle) and keeps the DVs',
          plain[0] == 0 and plain[2] == 0 and shiny[0] == 1 and shiny[2] == 1 and shiny[1] == plain[1],
          f'plain {plain} shiny {shiny}')

    # Hall of Fame records: the bit is kept; older records go by their DVs
    g = new_game()
    seen = []
    for high, dv in [(0xc2, 0x12), (0x82, 0xff), (0x02, 0xff), (0x02, 0x12)]:
        g.wr('wTempMonAbilitySlot', high)
        g.wr('wTempMonDVs+1', dv)
        call_far(g, 'HOF_SetTempMonShiny', 0)
        seen.append(g.rd('wTempMonAbilitySlot'))
    check('Hall of Fame: a new record keeps its bit (shiny, not shiny); an old one is shiny by its DVs (yes, no)',
          seen == [0x80, 0, 0x80, 0], str([hex(v) for v in seen]))

    # --- the ball
    g = new_game()
    names = ['MASTER_BALL', 'ULTRA_BALL', 'GREAT_BALL', 'POKE_BALL', 'HEAVY_BALL', 'LEVEL_BALL', 'LURE_BALL',
             'FAST_BALL', 'FRIEND_BALL', 'MOON_BALL', 'LOVE_BALL', 'PARK_BALL']
    fb, fa = g.sym['GetItemIndexFromID']
    sb = g.sym['wStringBuffer1'][1]
    got = []
    for n in [None] + names:
        item = call_far(g, 'GetCaughtBallItem', (ball_bits(g, n) if n else 0) | 2)
        g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb 1\n\tdw .r\n\tend\n.r\n\tld a, {item}\n'
                     f'\tcall ${fa:04x}\n\tld a, l\n\tld [${sb:04x}], a\n\tld a, h\n\tld [${sb + 1:04x}], a\n\tret')
        g.frames(20)
        got.append(g.rd(sb) | g.rd(sb + 1) << 8)
    want = [g.const16('POKE_BALL')] + [g.const16(n) for n in names]
    check('every stored ball number gives its ball; none stored gives the Poké Ball', got == want, f'{got} want {want}')

    bad = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(bad)}/{len(RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
