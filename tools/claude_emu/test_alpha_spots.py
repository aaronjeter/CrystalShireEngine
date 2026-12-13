"""The alpha spots of game/data/wild/alpha_spots.asm: each one is there on arrival
(its species, within 2 tiles of its place, level >= the base wild level + its
bonus), gone while its gone flag is set (recurring spots have none), and each
League's reset clears that region's gone flags only.

python3 test_alpha_spots.py ROM SYM STATE [map ...]"""
import sys
from battle_test import Game

ROM, SYM, STATE = sys.argv[1:4]
FAILS = []
# map, x, y, species, bonus, gone flag (None: recurring), arrival
SPOTS = [
    ('ROUTE_32', 8, 10, 'MAREEP', 5, 'EVENT_ALPHA_ROUTE_32', (11, 74)),
    ('ILEX_FOREST', 25, 22, 'FARFETCH_D', 5, 'EVENT_ALPHA_ILEX_FOREST', (1, 6)),
    ('ROUTE_37', 14, 4, 'SUDOWOODO', 5, 'EVENT_ALPHA_ROUTE_37', (14, 8)),
    ('BURNED_TOWER_B1F', 5, 2, 'HOUNDOUR', 5, 'EVENT_ALPHA_BURNED_TOWER_B1F', (10, 10)),
    ('MOUNT_MORTAR_1F_OUTSIDE', 30, 9, 'MACHOKE', 5, 'EVENT_ALPHA_MOUNT_MORTAR_1F_OUTSIDE', (3, 32)),
    ('ROUTE_44', 24, 6, 'LICKITUNG', 5, 'EVENT_ALPHA_ROUTE_44', (56, 6)),
    ('ROUTE_45', 16, 65, 'DONPHAN', 5, 'EVENT_ALPHA_ROUTE_45', (2, 6)),
    ('SILVER_CAVE_ITEM_ROOMS', 5, 12, 'TYRANITAR', 5, None, (5, 15)),
    ('VIRIDIAN_FOREST', 21, 21, 'PIKACHU', 5, 'EVENT_ALPHA_VIRIDIAN_FOREST', (22, 48)),
    ('MT_MOON_1F', 16, 5, 'CLEFAIRY', 5, 'EVENT_ALPHA_MT_MOON_1F', (15, 32)),
    ('ROCK_TUNNEL_B1F', 4, 18, 'KANGASKHAN', 5, 'EVENT_ALPHA_ROCK_TUNNEL_B1F', (3, 4)),
    ('ROUTE_10', 15, 4, 'ELECTABUZZ', 5, 'EVENT_ALPHA_ROUTE_10', (7, 40)),
    ('ROUTE_17', 8, 52, 'DODRIO', 5, 'EVENT_ALPHA_ROUTE_17', (16, 82)),
    ('DIGLETTS_CAVE', 4, 11, 'DUGTRIO', 5, 'EVENT_ALPHA_DIGLETTS_CAVE', (3, 32)),
    ('CINNABAR_VOLCANO', 6, 9, 'MAGMAR', 5, 'EVENT_ALPHA_CINNABAR_VOLCANO', (17, 20)),
    ('CERULEAN_CAVE_1F', 4, 6, 'STARMIE', 5, None, (4, 9)),
    ('ROUTE_102', 7, 19, 'RALTS', 5, 'EVENT_ALPHA_ROUTE_102', (0, 8)),
    ('PETALBURG_WOODS', 18, 25, 'SHROOMISH', 5, 'EVENT_ALPHA_PETALBURG_WOODS', (10, 1)),
    ('GRANITE_CAVE_B3F', 5, 15, 'MAWILE', 5, 'EVENT_ALPHA_GRANITE_CAVE_B3F', (6, 8)),
    ('ROUTE_113', 37, 8, 'SKARMORY', 5, 'EVENT_ALPHA_ROUTE_113', (93, 12)),
    ('LAVARIDGE_DESERT', 28, 12, 'VIBRAVA', 5, 'EVENT_ALPHA_LAVARIDGE_DESERT', (8, 36)),
    ('ROUTE_120', 8, 44, 'ABSOL', 5, 'EVENT_ALPHA_ROUTE_120', (11, 52)),
    ('MT_PYRE', 32, 28, 'CHIMECHO', 5, 'EVENT_ALPHA_MT_PYRE', (7, 54)),
    ('CAVE_OF_ORIGIN_DEPTHS', 8, 18, 'LUNATONE', 5, None, (14, 18)),
]
REGIONS = {'Johto': SPOTS[0:8], 'Kanto': SPOTS[8:16], 'Hoenn': SPOTS[16:24]}


def spawns(g):
    """[{obj, word, level, x, y}] of the map's wild spawns (x, y: map object coordinates, + 4)"""
    out = []
    size = g.const('MAPOBJECT_LENGTH')
    spr1 = g.const('SPRITE_MON_1')
    words = g.rd('wMonSpriteSpecies', 32)
    for obj in range(1, 19):
        o = g.rd(f'wMapObjects+{obj * size}', size)  # (by label: WRAM bank 1)
        if o[8] != g.const('OBJECTTYPE_WILDSPAWN') or o[1] < spr1:
            continue
        slot = o[1] - spr1
        out.append({'obj': obj, 'word': words[2 * slot] | words[2 * slot + 1] << 8, 'level': o[14],
                    'y': o[2], 'x': o[3]})
    return out


def alphas_of(g):
    return [s for s in spawns(g) if s['word'] & 1 << (8 + 6)]  # (SPAWN_SLOT_ALPHA_F)


def check(name, ok, info=''):
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info != '' else ''))
    if not ok:
        FAILS.append(name)


def arrive(g, mp, ax, ay):
    g.run_script(f'TestScript:\n\twarp {mp}, {ax}, {ay}\n\tend\n')
    g.frames(120)


def flags(g, names, on):
    body = ''.join(f'\t{"setevent" if on else "clearevent"} {n}\n' for n in names)
    g.run_script(f'TestScript:\n{body}\tend\n')
    g.frames(10)


def check_flag(g, name):
    i = g.const16(name)
    return g.rd(f'wEventFlags+{i // 8}') >> (i % 8) & 1


def spot_alpha(g, sp, x, y):
    for a in alphas_of(g):
        if a['word'] & 0x3fff == g.const16(sp) and abs(a['x'] - 4 - x) <= 2 and abs(a['y'] - 4 - y) <= 2:
            return a
    return None


def case_spot(row):
    mp, x, y, sp, bonus, gone, (ax, ay) = row
    g = Game(ROM, SYM, STATE)
    if gone:
        flags(g, [gone], False)
    arrive(g, mp, ax, ay)
    a = spot_alpha(g, sp, x, y)
    base = g.rd('wWildLevel')
    check(f'{mp}: {sp} there on arrival', a is not None,
          [(hex(s['word']), s['x'] - 4, s['y'] - 4) for s in spawns(g)])
    if a:
        check(f'{mp}: level >= base {base} + {bonus}', a['level'] >= base + bonus, a['level'])
    if gone:  # (from a fresh start: the first visit's alpha may be busy chasing the player)
        g = Game(ROM, SYM, STATE)
        flags(g, [gone], True)
        arrive(g, mp, ax, ay)
        check(f'{mp}: gone while {gone} is set', spot_alpha(g, sp, x, y) is None)


def case_reset():
    g = Game(ROM, SYM, STATE)
    allf = [r[5] for r in SPOTS if r[5]]
    for region, rows in REGIONS.items():
        flags(g, allf, True)
        b, a = g.sym[f'Reset{region}AlphaSpots']
        g.run_script(f'TestScript:\n\tdb callasm_command, {b}\n\tdw {a}\n\tend\n')
        g.frames(10)
        mine = [r[5] for r in rows if r[5]]
        others = [f for f in allf if f not in mine]
        check(f'reset {region}: its {len(mine)} flags cleared', all(check_flag(g, f) == 0 for f in mine),
              [f for f in mine if check_flag(g, f)])
        check(f'reset {region}: the others kept', all(check_flag(g, f) == 1 for f in others),
              [f for f in others if not check_flag(g, f)])


def main():
    want = sys.argv[4:]
    for row in SPOTS:
        if not want or row[0] in want:
            case_spot(row)
    if not want or 'reset' in want:
        case_reset()
    n = len(FAILS)
    print(f'{n} failures' + (': ' + str(FAILS) if n else ''))


main()
