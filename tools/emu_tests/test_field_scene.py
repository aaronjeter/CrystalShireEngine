"""The battle field's look (FieldScene, engine/battle/terrain.asm): which gradient is up at each
battle menu. The terrain's if one is up, else the weather's, else the place's (water, forest,
cave, building), else the time of day's; it follows a terrain or a weather that starts or ends.
    python3 test_field_scene.py ROM.gbc ROM.sym STATE [case ...]
"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import battle_test as bt

SCENES = ('MORN DAY NITE EVE BUILDING CAVE FOREST WATER RAIN SUN SANDSTORM SNOW '
          'ELECTRIC GRASSY MISTY PSYCHIC').split()
HOURS = {'MORN': 7, 'DAY': 13, 'EVE': 18, 'NITE': 23}
PLAYER_SURF = 4


def scene(g):
    at = g.rd('wFieldGradientTable') | g.rd('wFieldGradientTable+1') << 8
    size = (g.sym['FieldGradients.end'][1] - g.sym['FieldGradients'][1]) // len(SCENES)
    i, rest = divmod(at - g.sym['FieldGradients'][1], size)
    return SCENES[i] if rest == 0 and 0 <= i < len(SCENES) else hex(at)


def place(g, environment='ROUTE', time='DAY', tileset='TILESET_JOHTO', surf=False):
    g.wr('wEnvironment', [g.const(environment)])
    g.wr('wMapTileset', [g.const(tileset)])
    g.wr('wStartHour', [(g.rd('wStartHour') + HOURS[time] - g.rd('hHours')) % 24])
    g.frames(3)
    if surf:
        g.wr('wPlayerState', [PLAYER_SURF])


def menus(rom, sym, state, where, moves=('SPLASH',), acts=(), lead='MEW', pokes=None):
    """The scene at each battle menu. pokes: {menu index: function of g}, run at that menu."""
    g = bt.Game(rom, sym, state)
    g.seed()
    g.set_party([(lead, 60, 'NO_ITEM', list(moves))])
    g.seed()
    place(g, **where)
    g.start_wild('MAGIKARP', 5, options=0x01)
    b = bt.Battle(g, [('move', i) for i in acts])
    seen = []
    at_menu = b.at_menu

    class Done(Exception):
        pass

    def menu():
        if pokes and len(seen) in pokes:
            pokes[len(seen)](g)
        seen.append(scene(g))
        if len(seen) > len(acts):
            raise Done
        return at_menu()
    b.at_menu = menu
    try:
        b.run(max_steps=400, end_presses=1)
    except Done:
        pass
    return seen


def cases(rom, sym, state):
    a = (rom, sym, state)
    yield 'morning on a route', menus(*a, dict(time='MORN')), ['MORN']
    yield 'day on a route', menus(*a, dict(time='DAY')), ['DAY']
    yield 'evening in a town', menus(*a, dict(environment='TOWN', time='EVE')), ['EVE']
    yield 'night on a route', menus(*a, dict(time='NITE')), ['NITE']
    yield 'a building, at night', menus(*a, dict(environment='INDOOR', time='NITE')), ['BUILDING']
    yield 'a gate', menus(*a, dict(environment='GATE')), ['BUILDING']
    yield 'a cave by its environment', menus(*a, dict(environment='CAVE')), ['CAVE']
    yield 'a cave by its tileset', menus(*a, dict(environment='DUNGEON', tileset='TILESET_ICE_PATH')), ['CAVE']
    yield 'a forest', menus(*a, dict(environment='DUNGEON', tileset='TILESET_FOREST')), ['FOREST']
    yield 'another dungeon', menus(*a, dict(environment='DUNGEON')), ['BUILDING']
    yield 'surfing', menus(*a, dict(surf=True)), ['WATER']
    yield 'surfing in a cave', menus(*a, dict(environment='CAVE', surf=True)), ['WATER']
    # a weather over the place, a terrain over the weather, and each one's end
    yield ('rain, a terrain over it, the terrain ends, the rain ends',
           menus(*a, dict(), moves=('RAIN_DANCE', 'ELECTRIC_TERRAIN', 'SPLASH'), acts=(0, 1, 2, 2, 2),
                 pokes={2: lambda g: g.wr('wTerrainCount', [1]), 3: lambda g: g.wr('wWeatherCount', [1])}),
           ['DAY', 'RAIN', 'ELECTRIC', 'RAIN', 'DAY', 'DAY'])
    yield ('each weather in a cave',
           menus(*a, dict(environment='CAVE'), moves=('SUNNY_DAY', 'SANDSTORM', 'SNOWSCAPE', 'RAIN_DANCE'), acts=(0, 1, 2, 3)),
           ['CAVE', 'SUN', 'SANDSTORM', 'SNOW', 'RAIN'])
    yield ('each terrain',
           menus(*a, dict(), moves=('GRASSY_TERRAIN', 'MISTY_TERRAIN', 'PSYCHIC_TERRAIN', 'ELECTRIC_TERRAIN'), acts=(0, 1, 2, 3)),
           ['DAY', 'GRASSY', 'MISTY', 'PSYCHIC', 'ELECTRIC'])
    yield 'a weather ability on entering', menus(*a, dict(), lead='ZAPDOS', acts=(0,)), ['RAIN', 'RAIN']


def main():
    rom, sym, state = sys.argv[1:4]
    only = sys.argv[4:]
    bad = n = 0
    for name, got, want in cases(rom, sym, state):
        if only and not any(o in name for o in only):
            continue
        n += 1
        ok = got == want
        bad += not ok
        print(('ok   ' if ok else 'FAIL ') + name, '' if ok else f'{got}, wanted {want}', flush=True)
    print(f'{n - bad}/{n} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
