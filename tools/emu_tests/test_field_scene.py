"""The battle field's look (FieldScene, engine/battle/terrain.asm): which gradient is up at each
battle menu. The terrain's if one is up, else the weather's, else the place's (water, forest,
cave, building), else the time of day's; it follows a terrain or a weather that starts or ends.
And each look in the layout of the battle's screen (FieldSceneLayout): a double battle's, a triple
battle's, a raid's.
    python3 test_field_scene.py ROM.gbc ROM.sym STATE [case ...]
"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import battle_test as bt

SCENES = ('MORN DAY NITE EVE BUILDING CAVE FOREST WATER RAIN SUN SANDSTORM SNOW '
          'ELECTRIC GRASSY MISTY PSYCHIC').split()
HOURS = {'MORN': 7, 'DAY': 13, 'EVE': 18, 'NITE': 23}
LAYOUTS = 'SINGLES DOUBLES TRIPLES RAID'.split()
PLAYER_SURF = 4


TABLES = SCENES + ['RAIN_FLASH']  # a layout's tables: its looks, then FIELD_TABLE_*


def name(i):
    layout, i = divmod(i, len(TABLES))
    if layout >= len(LAYOUTS):
        return str(i)
    return TABLES[i] if layout == 0 else f'{LAYOUTS[layout]}:{TABLES[i]}'


def scene(g):
    """The look that is up (wFieldScene)."""
    return name(g.rd('wFieldScene'))


def table(g):
    """The table the gradient is drawn from now: the look's own, or one it changes to by itself."""
    at = g.rd('wFieldGradientTable') | g.rd('wFieldGradientTable+1') << 8
    size = (g.sym['FieldGradients.end'][1] - g.sym['FieldGradients'][1]) // (len(TABLES) * len(LAYOUTS))
    i, rest = divmod(at - g.sym['FieldGradients'][1], size)
    return hex(at) if rest else name(i)


def runs(g, frames):
    """[table, frames] for each stretch of frames a table stays up."""
    out = []
    for _ in range(frames):
        g.frames(1)
        t = table(g)
        if out and out[-1][0] == t:
            out[-1][1] += 1
        else:
            out.append([t, 1])
    return out


def place(g, environment='ROUTE', time='DAY', tileset='TILESET_JOHTO', surf=False, fish=False):
    g.wr('wEnvironment', [g.const(environment)])
    g.wr('wMapTileset', [g.const(tileset)])
    g.wr('wStartHour', [(g.rd('wStartHour') + HOURS[time] - g.rd('hHours')) % 24])
    g.frames(3)
    if surf:
        g.wr('wPlayerState', [PLAYER_SURF])
    if fish:  # (as a bite does, before the battle starts)
        g.wr('wBattleType', [g.const('BATTLETYPE_FISH')])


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


def multi(rom, sym, state, kind):
    """The scene at the first battle menu of a double or triple battle, and at the next one, after
    an Electric Terrain; then the tables that are up over a second."""
    import test_doubles as td
    n = 3 if kind == 'TRIPLES' else 2
    g = bt.Game(rom, sym, state, rom[:-4] + '.map')
    g.seed()
    g.clear_bag()
    g.set_party([('MEW', 60, None, ['ELECTRIC_TERRAIN', 'SPLASH'])] + [('SNORLAX', 60, None, ['SPLASH'])] * (n - 1))
    g.seed()
    place(g)
    g.set_trainer('COOLTRAINERM', 'Scene', [(50, 'BLISSEY', None, ['SPLASH'])] * n, doubles=kind if kind == 'TRIPLES' else True)
    g.seed()
    g.start_battle('COOLTRAINERM', 0x01)
    b = td.DoublesBattle(g, [('move', 0, 0)] * n)
    seen = []
    at_menu = b.at_menu

    class Done(Exception):
        pass

    def menu():
        seen.append(scene(g))
        if len(seen) > n:
            raise Done
        return at_menu()
    b.at_menu = menu
    try:
        b.run(max_steps=60, end_presses=1)
    except Done:
        pass
    return [seen[0], seen[-1], sorted({t for t, _ in runs(g, 60)})]


def boss_weather(rom, sym, state, legend='HO_OH', weather='SUN'):
    """A raid boss that starts a weather by itself (not by an ability): whether the weather came
    up, and the frames it was up with another look on the field."""
    import types
    argv, sys.argv = sys.argv, ['x', rom, sym, state]
    import test_raid as tr
    sys.argv = argv
    g = tr.legend(types.SimpleNamespace(args=(rom, sym, state)), legend)
    tr.legend_talk(g, False)
    g.frames(60)
    tr.legend_talk(g, True)
    up = other = 0
    for i in range(2400):
        g.frames(1)
        if not g.in_battle() or not g.rd('wFieldGradientState'):
            continue
        if g.rd('wBattleWeather') == g.const('WEATHER_' + weather):
            up += 1
            other += not scene(g).endswith(weather)
            if up > 200:
                break
        elif i % 50 == 0:
            g.press('A', after=1)
    return [up > 200, other]


def raid(rom, sym, state):
    """The scene's layout at a raid's first battle menu."""
    argv, sys.argv = sys.argv, ['x', rom, sym, state]
    import test_raid as tr
    sys.argv = argv
    seen = []
    tr.Raid(rom, sym, state, tr.TANKS, [], ['SPLASH'], boss=dict(bars=2, phases=((), ())), max_menus=1,
            first=lambda g: seen.append(scene(g).split(':')[0]), abilities={'ARTICUNO': 'ABILITY_INNER_FOCUS'})
    return seen


def swaps(rom, sym, state, where, move=None, frames=200):
    """The tables that take turns at a battle menu (after a move, if one is given): [table, frames]
    for each whole stretch, and whether a palette still shows the gradient at the end."""
    hold = {}

    def at_menu(g):
        hold['runs'] = runs(g, frames)[1:-1]
        hold['show'] = g.rd('wFieldGradientShow')
    n = 1 if move else 0
    menus(rom, sym, state, where, moves=(move or 'SPLASH',), acts=(0,) * n, pokes={n: at_menu})
    return hold['runs'] + [hold['show']]


WIPES = ['FADE', 'DOWN', 'UP']  # FIELD_WIPE_*


def colors(g, name_, bands=range(36)):
    """The bands' colors in a table of the singles layout."""
    out = []
    for b in bands:
        lo, hi = g.rd(f'FieldGradients+{TABLES.index(name_) * 144 + b * 4}', 2)
        out.append((lo | hi << 8) & 0x7fff)
    return out


def transitions(rom, sym, state, moves, acts, pokes):
    """How each change of look in a battle is brought in: [FIELD_WIPE_* name, frames] for each
    stretch of frames the gradient is drawn from its fade table; and for the first one, at its
    step 10, whether the bands the edge has passed have the new look's colors and the ones ahead
    of it the old look's."""
    g = bt.Game(rom, sym, state)
    g.seed()
    g.set_party([('MEW', 60, 'NO_ITEM', list(moves))])
    g.seed()
    place(g)
    g.start_wild('MAGIKARP', 5, options=0x01)
    b = bt.Battle(g, [('move', i) for i in acts])
    out, split, n = [], [], [0]
    frames = g.frames

    def watched(k=1):
        for _ in range(k):
            frames(1)
            if g.rd('wFieldGradientTable+1') & 0x80:
                mode = WIPES[g.rd('wFieldGradientWipe')]
                if out and out[-1][2]:
                    out[-1][1] += 1
                else:
                    out.append([mode, 1, True])
                if len(out) == 1 and not split and g.rd('wFieldGradientFadePos') == 10:
                    now = [(g.rd(f'wFieldGradientFade+{2 * i}') | g.rd(f'wFieldGradientFade+{2 * i + 1}') << 8) & 0x7fff
                           for i in range(36)]
                    split.append(now[:11] == colors(g, 'RAIN', range(11)) and now[14:24] == colors(g, 'DAY', range(14, 24)))
            elif out:
                out[-1][2] = False
    g.frames = watched
    at_menu = b.at_menu

    class Done(Exception):
        pass

    def menu():
        if n[0] in pokes:
            pokes[n[0]](g)
        n[0] += 1
        if n[0] > len(acts):
            raise Done
        return at_menu()
    b.at_menu = menu
    try:
        b.run(max_steps=400, end_presses=1)
    except Done:
        pass
    return [[m, k] for m, k, _ in out] + split


def flat(rom, sym, state):
    """With Field Colors off in the Options (NO_FIELD_GRADIENT in wControlOptions): at each
    battle menu, whether a gradient runs, and the tint. An Electric Terrain starts, then ends."""
    seen = []

    def look(g):
        seen.append([g.rd('wFieldGradientState'), g.rd('wFieldTint') | g.rd('wFieldTint+1') << 8, g.rd(0xff41) & 0x40])
    g = bt.Game(rom, sym, state)
    g.seed()
    g.set_party([('MEW', 60, 'NO_ITEM', ['ELECTRIC_TERRAIN', 'SPLASH'])])
    g.seed()
    place(g)
    g.wr('wControlOptions', [g.rd('wControlOptions') | 1])
    g.start_wild('MAGIKARP', 5, options=0x01)
    b = bt.Battle(g, [('move', 0), ('move', 1)])
    at_menu = b.at_menu

    class Done(Exception):
        pass

    def menu():
        look(g)
        if len(seen) == 2:
            g.wr('wTerrainCount', [1])
        if len(seen) > 2:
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
    electric = 31 | 31 << 5 | 23 << 10
    yield ('Field Colors off: no gradient, a terrain\'s one color while it is up', flat(*a),
           [[0, 0, 0], [0, electric, 0], [0, 0, 0]])
    yield ('wipes: rain comes down, a terrain comes up and goes down, the rain lifts',
           transitions(*a, ('RAIN_DANCE', 'ELECTRIC_TERRAIN', 'SPLASH'), (0, 1, 2, 2),
                       {2: lambda g: g.wr('wTerrainCount', [1]), 3: lambda g: g.wr('wWeatherCount', [1])}),
           [['DOWN', 24], ['UP', 24], ['DOWN', 24], ['UP', 24], True])
    yield 'the day look has one table', swaps(*a, dict(), frames=120), [1]
    yield 'the water look has one table', swaps(*a, dict(surf=True), frames=120), [1]
    r = swaps(*a, dict(), 'RAIN_DANCE', 800)
    pair = [['RAIN_FLASH', 3], ['RAIN', 7], ['RAIN_FLASH', 2]]
    yield ('rain: its flashes', [any(r[i:i + 3] == pair for i in range(len(r))), sorted({t for t, _ in r[:-1]}),
                                 sorted({n for t, n in r[:-1] if t == 'RAIN_FLASH'}), r[-1]],
           [True, ['RAIN', 'RAIN_FLASH'], [2, 3], 1])
    yield 'Electric Terrain has one table', swaps(*a, dict(), 'ELECTRIC_TERRAIN', 120), [1]
    yield 'a double battle, then a terrain', multi(*a, 'DOUBLES'), ['DOUBLES:DAY', 'DOUBLES:ELECTRIC', ['DOUBLES:ELECTRIC']]
    yield 'a triple battle, then a terrain', multi(*a, 'TRIPLES'), ['TRIPLES:DAY', 'TRIPLES:ELECTRIC', ['TRIPLES:ELECTRIC']]
    yield 'a raid', raid(*a), ['RAID']
    yield "a raid boss's weather: the field's colors come with it", boss_weather(*a), [True, 0]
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
    yield 'a hooked Pokemon', menus(*a, dict(fish=True)), ['WATER']
    yield 'a hooked Pokemon in a cave', menus(*a, dict(environment='CAVE', fish=True)), ['WATER']
    yield 'a hooked Pokemon at night', menus(*a, dict(time='NITE', fish=True)), ['WATER']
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
