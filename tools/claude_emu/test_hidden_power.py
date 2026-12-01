"""Hidden Power's type is stored with the Pokémon (MON_ABILITY_SLOT bits 2-6:
type number + 1; 0 is DEFAULT_HIDDEN_POWER).

- battle: the player's and a trainer Pokémon's Hidden Power use the stored type;
  a `dvs HP_<TYPE>[_COLOR]` preset gives a trainer Pokémon the type (and colors)
  with DVS_PERFECT; nothing stored is the default type
- new Pokémon (gifts, wild) get a random type; a caught one keeps the wild one's;
  a wild Pokémon in a type's colors has that type
- every type number maps to its type
- a double battle (four battlers, four types), eggs, and a trip through the PC

usage: test_hidden_power.py ROM SYM STATE   (the .map next to the .sym)
"""
import sys
from battle_test import Game, Battle, SCENE_OFF

ROM, SYM, STATE = sys.argv[1:4]
RESULTS = []
TYPES = ['FIGHTING', 'FLYING', 'POISON', 'GROUND', 'ROCK', 'BUG', 'GHOST', 'STEEL', 'FIRE',
         'WATER', 'GRASS', 'ELECTRIC', 'PSYCHIC', 'ICE', 'DRAGON', 'DARK', 'FAIRY']
OPTS = 0x01 | SCENE_OFF


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''))


def type_const(g, t):
    return g.const('PSYCHIC_TYPE' if t == 'PSYCHIC' else t)


def bits(g, t):
    return (g.const(f'HP_TYPE_{t}') + 1) << 2


def field(g, mon, name):
    return f'{mon}+{g.const(name)}'


def new_game():
    g = Game(ROM, SYM, STATE)
    g.seed()
    g.clear_bag()
    return g


def battle_types(player_type, preset, enemy_species='SNORLAX'):
    """One turn of Hidden Power from both sides. player_type: a type name or None
    (nothing stored); preset: a trainer dvs preset or None.
    Returns the game and the trainer Pokémon's struct bytes read at the start."""
    g = new_game()
    g.set_party([('SNORLAX', 50, None, ['HIDDEN_POWER'])])
    a = field(g, 'wPartyMon1', 'MON_ABILITY_SLOT')
    slot = g.rd(a) & 3
    g.wr(a, slot | (bits(g, player_type) if player_type else 0))
    g.seed()
    extra = {0: [f'dvs {preset}']} if preset else None
    g.set_trainer('YOUNGSTER', 'Hp', [(50, enemy_species, None, ['HIDDEN_POWER'])], extra=extra)
    g.seed()
    g.start_battle('YOUNGSTER', OPTS)
    ot = {k: g.rd(field(g, 'wOTPartyMon1', k)) for k in ('MON_ABILITY_SLOT', 'MON_COLOR')}
    ot['dvs'] = g.rd(field(g, 'wOTPartyMon1', 'MON_DVS'), 2)
    b = Battle(g, [('move', 0)])
    for _ in range(400):  # until both have attacked once
        if g.rd('wPlayerTurnsTaken') and g.rd('wEnemyTurnsTaken'):
            break
        if b.at_menu():
            g.press('A', after=20)
        else:
            g.press('A', after=10)
    mask = g.const('TYPE_MASK')
    return g, ot, g.rd('wPlayerMoveStructType') & mask, g.rd('wEnemyMoveStructType') & mask


def main():
    # battle: stored types on both sides
    for ptype, etype, color in [('FIRE', 'WATER', True), ('FIGHTING', 'FAIRY', False), ('FAIRY', 'FIGHTING', True),
                                ('ICE', 'GROUND', False)]:
        preset = f'HP_{etype}' + ('_COLOR' if color else '')
        g, ot, pt, et = battle_types(ptype, preset)
        check(f'battle: the player\'s Hidden Power is {ptype.capitalize()}', pt == type_const(g, ptype), f'{pt}')
        check(f'battle: dvs {preset}: the trainer\'s is {etype.capitalize()}', et == type_const(g, etype), f'{et}')
        want_color = g.const(f'MONCOLOR_{etype}') if color else 0
        check(f'trainer: dvs {preset}: type stored, colors {"set" if color else "kept"}, DVs perfect',
              ot['MON_ABILITY_SLOT'] & g.const('MON_HIDDEN_POWER_MASK') == bits(g, etype) and
              ot['MON_COLOR'] == want_color and ot['dvs'] == [0xff, 0xfd], str(ot))

    g, ot, pt, et = battle_types(None, None)
    dark = type_const(g, 'DARK')
    check('battle: nothing stored is Dark on both sides', pt == dark and et == dark and
          ot['MON_ABILITY_SLOT'] & g.const('MON_HIDDEN_POWER_MASK') == 0, f'{pt} {et} {ot}')
    g, ot, pt, et = battle_types(None, 'PERFECT')
    check('trainer: a plain dvs preset stores no type and keeps its DVs',
          ot['MON_ABILITY_SLOT'] & g.const('MON_HIDDEN_POWER_MASK') == 0 and ot['dvs'] == [0xff, 0xfd] and
          ot['MON_COLOR'] == 0 and et == dark, str(ot))

    # new Pokémon: gifts roll a type
    g = new_game()
    g.set_party([('PIDGEY', 5, None, ['TACKLE'])] * 6)
    mask = g.const('MON_HIDDEN_POWER_MASK')
    size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    got = [(g.rd(g.sym['wPartyMon1'][1] + i * size + g.const('MON_ABILITY_SLOT')) & mask) >> 2 for i in range(6)]
    check('gifts: each has a stored type (1-17), not all the same',
          all(1 <= v <= 17 for v in got) and len(set(got)) > 1, str(got))

    # wild: a type is rolled; catching keeps it
    g = new_game()
    g.set_party([('SNORLAX', 50, None, ['TACKLE'])], items=[('MASTER_BALL', 1)])
    g.seed()
    g.start_wild('PIDGEY', 5, OPTS)
    wild = g.rd('wEnemyAbilitySlot')
    color = g.rd('wWildMonColor')
    check('wild: a type is rolled into wEnemyAbilitySlot', 1 <= (wild & mask) >> 2 <= 17, f'{wild:#x}')
    Battle(g, [('item', 'MASTER_BALL', None)]).run()
    caught = g.rd(field(g, 'wPartyMon2', 'MON_ABILITY_SLOT'))
    check('catch: the caught Pokémon keeps the wild one\'s byte', g.rd('wPartyCount') == 2 and caught == wild,
          f'count {g.rd("wPartyCount")} wild {wild:#x} caught {caught:#x}')

    # wild in a type's colors (the roll forced): that type, DVs as rolled
    g = new_game()
    a = g.rom_addr('SetWildMonColor.not_shiny')
    rom = bytes(g.rom()[a:a + 32])
    i = a + rom.index(bytes([0xfe, g.const('HIGH(WILD_TYPE_COLORS_CHANCE)')]))
    assert i - a < 24, i - a
    g.poke_rom(i + 1, [0xff])
    g.set_party([('SNORLAX', 50, None, ['TACKLE'])])
    g.seed()
    g.start_wild('PIDGEY', 5, OPTS)
    color = g.rd('wWildMonColor')
    wild = g.rd('wEnemyAbilitySlot')
    dvs = g.rd('wEnemyMonDVs', 2)
    check('wild type colors: the Hidden Power type matches the colors',
          1 <= color <= 17 and (wild & mask) >> 2 == color, f'color {color} byte {wild:#x}')
    check('wild type colors: the DVs are the rolled ones (no preset)', dvs[1] != 0xfe and dvs == g.rd('wWildMonDVs', 2),
          str(dvs))

    # every type number maps to its type (the routine the battle and the screens share)
    g = new_game()
    fb, fa = g.sym['HiddenPowerTypeFromByte']
    rst = 0xc7 | g.sym['FarCall'][1]
    sv = g.sym['wScriptVar'][1]
    seen = []
    for t in TYPES:
        g.wr('wScriptVar', bits(g, t) | 2)
        g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb 1\n\tdw .r\n\tend\n.r\n\tld a, [${sv:04x}]\n'
                     f'\tdb {rst}, {fb}\n\tdw {fa}\n\tld [${sv:04x}], a\n\tret')
        g.frames(20)
        seen.append(g.rd('wScriptVar'))
    check('every stored type number gives its type', seen == [type_const(g, t) for t in TYPES], str(seen))

    # a double battle: each battler uses its own type. The player's are read from each
    # slot's move data; the enemies' show in the text (Electric is super effective on
    # Pidgeot, Ground doesn't affect it), since the AI reloads their move data each turn.
    import test_doubles as D
    g = new_game()
    g.rom_path = ROM
    g.set_party([('PIDGEOT', 50, None, ['HIDDEN_POWER']), ('PIDGEOT', 50, None, ['HIDDEN_POWER'])])
    for i, t in enumerate(('FIRE', 'ICE')):
        a = field(g, f'wPartyMon{i + 1}', 'MON_ABILITY_SLOT')
        g.wr(a, (g.rd(a) & 3) | bits(g, t))
    g.seed()
    g.set_trainer('YOUNGSTER', 'Hp', [(30, 'SNORLAX', None, ['HIDDEN_POWER']), (30, 'SNORLAX', None, ['HIDDEN_POWER'])],
                  doubles=True, extra={0: ['dvs HP_ELECTRIC'], 1: ['dvs HP_GROUND']})
    g.seed()
    g.start_battle('YOUNGSTER', OPTS)
    b = D.DoublesBattle(g, [('move', 0), ('move', 0)])
    recs = b.run()
    v = D.View(g)
    tm = g.const('TYPE_MASK')
    rec = recs[2]  # the menu after the first full turn
    got = [v.get(rec, sl, 'wPlayerMoveStructType')[0] & tm for sl in range(2)]
    want = [type_const(g, t) for t in ('FIRE', 'ICE')]
    check('doubles: the player\'s two Pokémon use their own types (Fire, Ice)', got == want, f'{got} want {want}')
    text = ' '.join(' '.join(x) if isinstance(x, (list, tuple)) else str(x) for r in recs[:4] for x in r.get('log', []))
    check('doubles: the trainer\'s two use their presets (Electric: super effective; Ground: no effect)',
          'super' in text and 'affect' in text, text[:400])

    # an egg gets a type
    g = new_game()
    g.set_party([('PIDGEY', 20, None, ['TACKLE']), ('PIDGEY', 20, None, ['TACKLE'])])
    box = g.const('BOXMON_STRUCT_LENGTH')
    for i in (1, 2):
        g.wr(f'wBreedMon{i}', g.rd(f'wPartyMon{i}', box))
    seen = []
    for _ in range(6):
        fb, fa = g.sym['DayCare_InitBreeding.UselessJump']
        g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb {fb}\n\tdw {fa}\n\tend')
        g.frames(30)
        seen.append((g.rd('wEggMonAbilitySlot') & mask) >> 2)
    check('eggs: each has a stored type (1-17), not all the same',
          all(1 <= v <= 17 for v in seen) and len(set(seen)) > 1 and g.rd('wEggMonSpecies') != 0, str(seen))

    # through the PC: party -> box -> party keeps the byte
    g = new_game()
    g.set_party([('SNORLAX', 50, None, ['TACKLE']), ('PIDGEY', 20, None, ['TACKLE'])])
    a = field(g, 'wPartyMon2', 'MON_ABILITY_SLOT')
    want = 1 | bits(g, 'GHOST')
    g.wr(a, want)
    fb, fa = g.sym['SwapStorageBoxSlots']
    rst = 0xc7 | g.sym['FarCall'][1]
    sv = g.sym['wScriptVar'][1]

    def swap(b_, c_, d_, e_):
        g.wr('wScriptVar', 0xee)
        g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb 1\n\tdw .r\n\tend\n.r\n'
                     f'\tld bc, {b_ << 8 | c_}\n\tld de, {d_ << 8 | e_}\n\tdb {rst}, {fb}\n\tdw {fa}\n'
                     f'\tld [${sv:04x}], a\n\tret')
        g.frames(40)
        return g.rd('wScriptVar')
    r1 = swap(1, 0, 0, 2)       # party slot 2 -> box 1
    count1 = g.rd('wPartyCount')
    r2 = swap(0, 0, 1, 1)       # box 1 slot 1 -> the party
    got = g.rd(field(g, 'wPartyMon2', 'MON_ABILITY_SLOT'))
    check('PC: deposited and withdrawn, the Pokémon keeps its type and ability slot',
          r1 == 0 and count1 == 1 and r2 == 0 and g.rd('wPartyCount') == 2 and got == want,
          f'deposit {r1} count {count1} withdraw {r2} count {g.rd("wPartyCount")} byte {got:#x} want {want:#x}')

    bad = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(bad)}/{len(RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
