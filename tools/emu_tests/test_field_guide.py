"""The Field Guide (engine/pokedex/field_guide.asm): the key item's screen with the wild Pokemon
of the map the player is on.

    python3 test_field_guide.py ROM SYM STATE [case ...] [--shots DIR]

Cases: limits (every map's lists fit the screen), lists (what the screen lists against the wild
data files, on one map of each kind), screen (the grid is steady, also while the cursor moves;
tabs; the box), pack (used from the Pack), empty (a map without wild Pokemon), profs (each
professor hands one over, once).
"""
import glob
import os
import re
import sys
import battle_test as bt
from battle_test import Game
from PIL import Image

ARGS = sys.argv[1:]
SHOTS = None
if '--shots' in ARGS:
    i = ARGS.index('--shots')
    SHOTS = ARGS[i + 1]
    os.makedirs(SHOTS, exist_ok=True)
    del ARGS[i:i + 2]
ROM, SYM, STATE = ARGS[:3]
CSE = os.environ.get('CSE', '.')
RESULTS = []
CAUGHT = 'BELLSPROUT WEEDLE PIDGEY LEDYBA GEODUDE ODDISH HOOTHOOT POLIWAG MAGIKARP'.split()
SEEN = CAUGHT + 'MANKEY SPINARAK WOOPER'.split()
CELLS, MAX_ENTRIES = 15, 48


def check(name, ok, info=''):
    RESULTS.append(bool(ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''), flush=True)


# ---- the wild data, from the files

def lines(path):
    for x in open(os.path.join(CSE, path), encoding='latin-1'):
        x = x.split(';')[0].rstrip()
        if x.strip():
            yield x


def add(entries, species, percent, group):
    """as Guide_Add: entries = {species: [groups, chance, {group: sum}]}, in order"""
    e = entries.setdefault(species, [0, 0, {}])
    e[0] |= group
    e[2][group] = e[2].get(group, 0) + percent
    e[1] = max(e[1], e[2][group])


def wild_tables():
    grass, water = {}, {}
    chance = [30, 30, 20, 10, 5, 4, 1]
    for f in glob.glob(os.path.join(CSE, 'game/data/wild/*_grass.asm')):
        if 'swarm' in f:
            continue
        cur, n = None, 0
        for x in lines(os.path.relpath(f, CSE)):
            m = re.match(r'\s*def_grass_wildmons\s+(\w+)', x)
            if m:
                cur, n = grass.setdefault(m[1], {}), 0
            m = re.match(r'\s*dbw\s+[^,]+,\s*(\w+)', x)
            if m:
                add(cur, m[1], chance[n % 7], 1 << n // 7)
                n += 1
    for f in glob.glob(os.path.join(CSE, 'game/data/wild/*_water.asm')):
        if 'swarm' in f:
            continue
        for x in lines(os.path.relpath(f, CSE)):
            m = re.match(r'\s*def_water_wildmons\s+(\w+)', x)
            if m:
                cur, n = water.setdefault(m[1], {}), 0
            m = re.match(r'\s*dbw\s+[^,]+,\s*(\w+)', x)
            if m:
                add(cur, m[1], [60, 30, 10][n], 7)
                n += 1
    return grass, water


def fish_tables():
    """{group number: entries}"""
    groups, slots, times, cur = [], {}, [], None
    for x in lines('game/data/wild/fish.asm'):
        m = re.match(r'\s*fishgroup\s+[^,]+,\s*(\S+),\s*(\S+),\s*(\S+)', x)
        if m:
            groups.append(m.groups())
        m = re.match(r'(\.\w+):', x)
        if m:
            if cur is None or cur:
                cur = []  # labels right after one another share their slots
            slots[m[1]] = cur
        m = re.match(r'\s*dbbw\s+(\d+) percent(?: \+ 1)?,\s*(\w+),\s*(\w+)', x)
        if m:
            cur.append((int(m[1]), m[2], m[3]))
        m = re.match(r'\s*dbwbw\s+\w+,\s*(\w+),\s*\w+,\s*(\w+)', x)
        if m:
            times.append(m.groups())
    out = {}
    for i, rods in enumerate(groups):
        e = out[i + 1] = {}
        for r, label in enumerate(rods):
            last = 0
            for total, level, sp in slots[label]:
                both = [sp] if sp not in ('0', 'TIME_GROUP') else dict.fromkeys(times[int(level)])
                for s in both:
                    add(e, s, total - last, 1 << r)
                last = total
    return out


def tree_tables():
    """({map: entries}, {map: entries}): the Headbutt maps, the Rock Smash maps"""
    sets, body, names = [], {}, []
    labels = []
    for x in lines('game/data/wild/treemons.asm'):
        m = re.match(r'\s*dw\s+(TreeMonSet_\w+)', x)
        if m:
            sets.append(m[1])
        m = re.match(r'(TreeMonSet_\w+):', x)
        if m:
            if labels and body[labels[0]]['t']:
                labels = []
            labels.append(m[1])
            shared = body[labels[0]] if len(labels) > 1 else {'t': []}
            body[m[1]] = shared
            shared.setdefault('open', True)
        m = re.match(r'\s*dbbw\s+(\d+),\s*\w+,\s*(\w+)', x)
        if m:
            b = body[labels[0]]
            if b['open']:
                b['t'].append([])
                b['open'] = False
            b['t'][-1].append((int(m[1]), m[2]))
        if re.match(r'\s*db\s+-1', x) and labels:
            body[labels[0]]['open'] = True
    const = [re.match(r'\s*const (TREEMON_SET_\w+)', x)[1] for f in ('constants/pokemon_data_constants.asm', 'constants/battle_constants.asm')
             if os.path.exists(os.path.join(CSE, f)) for x in lines(f) if re.match(r'\s*const TREEMON_SET_', x)]
    if not const:
        const = [m for f in glob.glob(os.path.join(CSE, '**/constants/*.asm'), recursive=True)
                 for m in re.findall(r'const (TREEMON_SET_\w+)', open(f, encoding='latin-1').read())]
    maps, which = ({}, {}), None
    for x in lines('game/data/wild/treemon_maps.asm'):
        if x.startswith('TreeMonMaps'):
            which = 0
        if x.startswith('RockMonMaps'):
            which = 1
        m = re.match(r'\s*treemon_map\s+(\w+),\s*(\w+)', x)
        if m and m[1] != '\\1':
            n = const.index(m[2])
            e = maps[which][m[1]] = {}
            for percent, sp in body[sets[n]]['t'][0]:
                add(e, sp, percent, 7)
    return maps


def map_fields():
    """{MAP_CONST: (environment, fishing group number)}"""
    groups = [m for x in lines('game/constants/map_data_constants.asm') for m in re.findall(r'const (FISHGROUP_\w+)', x)]
    by_label = {}
    for x in lines('game/data/maps/maps.asm'):
        m = re.match(r'\s*map\s+(\w+),\s*\w+,\s*(\w+),.*,\s*(FISHGROUP_\w+)', x)
        if m:
            by_label[m[1]] = (m[2], groups.index(m[3]))
    out = {}
    for x in lines('game/data/maps/attributes.asm'):
        m = re.match(r'\s*map_attributes\s+(\w+),\s*(\w+),', x)
        if m and m[1] in by_label:
            out[m[2]] = by_label[m[1]]
    return out


GRASS, WATER = wild_tables()
FISH = fish_tables()
TREES, ROCKS = tree_tables()
FIELDS = map_fields()


def expected(mapc, water):
    env, group = FIELDS[mapc]
    return [GRASS.get(mapc, {}), WATER.get(mapc, {}) if water else {},
            FISH.get(group, {}) if water else {}, TREES.get(mapc, {}), ROCKS.get(mapc, {})]


# ---- the game

def new(warp=None, item=True):
    g = Game(ROM, SYM, STATE)
    bt.LIB.GB_set_rendering_disabled(g.gb, False)
    g.frames(30)
    if item:
        g.run_script('TestScript:\n\tgiveitem FIELD_GUIDE\n\tend\n')
        g.frames(60)
    dex(g)
    if warp:
        go(g, warp)
    return g


def dex(g):
    n = g.sym['wEndPokedexSeen'][1] - g.sym['wPokedexSeen'][1]
    for table, names in (('wPokedexSeen', SEEN), ('wPokedexCaught', CAUGHT)):
        b = [0] * n
        for x in names:
            i = g.const16(x) - 1
            b[i // 8] |= 1 << i % 8
        g.wr(table, b)


def go(g, mapc, x=None, y=None):
    if x is None:
        x, y = 10, 10
    g.run_script(f'TestScript:\n\twarp {mapc}, {x}, {y}\n\tend\n')
    g.frames(300)


def register(g):
    conv, reg = g.sym['GetItemIDFromIndex'][1], g.sym['wRegisteredItem'][1]
    g.run_script('\tdb callasm_command\n\tdb 0\n\tdw TestCode\n\tend\nTestCode:\n\tld hl, FIELD_GUIDE\n'
                 f'\tcall ${conv:04X}\n\tld [${reg:04X}], a\n\tret')
    g.frames(6)


def open_guide(g):
    g.press('SEL', after=100)


def guide_lists(g):
    """[{species index: (groups, chance)}] per method, in order"""
    counts = g.rd('wGuideCounts', 5)
    raw = g.rd('wGuideEntries', 5 * max(1, sum(counts)))
    out, at = [], 0
    for c in counts:
        out.append([(raw[5 * i] | raw[5 * i + 1] << 8, raw[5 * i + 2], raw[5 * i + 3]) for i in range(at, at + c)])
        at += c
    return out


def image(g):
    im = Image.new('RGB', (160, 144))
    im.putdata([((p >> 16) & 255, (p >> 8) & 255, p & 255) for p in g.buf])
    return im


def shot(g, name):
    if SHOTS:
        image(g).resize((480, 432), 0).save(os.path.join(SHOTS, name + '.png'))


def text(g, y):
    return g.screen_text().split('\n')[y]


def icons(g):
    """the grid's icons, without the line the cursor's arrow is on"""
    im = image(g)
    return [im.crop((24 + 24 * c, 24 + 24 * r, 40 + 24 * c, 40 + 24 * r)).tobytes() for r in range(3) for c in range(5)]


def case_limits():
    bad, wide, most = [], [], 0
    maps = set(GRASS) | set(WATER) | set(TREES) | set(ROCKS) | {m for m, f in FIELDS.items() if f[1]}
    for m in sorted(maps & set(FIELDS)):
        e = expected(m, True)
        most = max(most, sum(map(len, e)))
        if max(map(len, e)) > CELLS or sum(map(len, e)) > MAX_ENTRIES:
            bad.append((m, [len(x) for x in e]))
        outdoors = FIELDS[m][0] in ('ROUTE', 'TOWN')
        w = [n for n, x in zip((5 if outdoors else 4, 4, 4, 4, 4), e) if x]
        if sum(w) + len(w) - 1 > 20:
            wide.append((m, w))
    check(f"every map's lists fit ({len(maps)} maps, at most {most} entries)", not bad, bad)
    check('... and their tabs', not wide, wide)


def case_lists():
    index = {}
    for mapc in LIST_MAPS:
        g = new(mapc)
        register(g)
        open_guide(g)
        got = guide_lists(g)
        for water in (True, False):
            want = expected(mapc, water)
            for e in want:
                for s in e:
                    if s not in index:
                        index[s] = g.const16(s)
            want = [[(index[s], v[0], v[1]) for s, v in e.items()] for e in want]
            same = [len(a) == len(b) and all(x[:2] == y[:2] and abs(x[2] - y[2]) <= 1 for x, y in zip(a, b))
                    for a, b in zip(got, want)]
            if all(same):
                break
        check(f'{mapc}: the lists are the data files\'' + ('' if water else ' (no water on the map)'), all(same),
              (same, got, want))
        kinds = {x[0] for e in want for x in e}
        own = {index[s] for s in CAUGHT if s in index}
        check(f'{mapc}: the counts', (g.rd('wGuideCaught'), g.rd('wGuideTotal')) == (len(kinds & own), len(kinds)),
              (g.rd('wGuideCaught'), g.rd('wGuideTotal')))
        shot(g, 'list_' + mapc)


LIST_MAPS = ['ROUTE_31', 'ROUTE_29', 'DARK_CAVE_VIOLET_ENTRANCE', 'CIANWOOD_CITY', 'ILEX_FOREST', 'SPROUT_TOWER_2F',
             'CHERRYGROVE_CITY', 'ROUTE_41', 'VIRIDIAN_FOREST', 'ROUTE_119_SOUTH', 'METEOR_FALLS', 'ROUTE_101',
             'PETALBURG_WOODS', 'SAFARI_ZONE_WEST', 'MOUNT_MORTAR_SUMMIT', 'VIRIDIAN_CITY', 'ROUTE_12',
             'FORTREE_CITY', 'ROUTE_120']


def case_screen():
    g = new()
    go(g, 'ROUTE_31', 12, 10)
    register(g)
    open_guide(g)
    shot(g, 'grass')
    base = icons(g)
    blank = base[14]
    check('12 icons, 3 empty cells', base[12:] == [blank] * 3 and blank not in base[:12])
    steady = True
    for _ in range(40):
        g.frames(1)
        steady &= icons(g) == base
    check('the icons are steady', steady)
    torn = 0
    for key in 'RRRDLLLDRUULRD':
        g.press(key, hold=3, after=0)
        for _ in range(16):
            torn += icons(g) != base
            g.frames(1)
    check('... in every frame while the cursor moves', torn == 0, torn)
    for _ in range(12):
        if g.rd('wGuideCursor') == 0:
            break
        g.press('L', hold=3, after=20)
    t = g.screen_text()
    check('the first: Bellsprout, common', 'Bellsprout' in t and 'Common' in t, t)
    check('the caught and the total', '9' in text(g, 4)[18:] and '22' in text(g, 6)[18:], (text(g, 4), text(g, 6)))
    for _ in range(6):
        g.press('R', hold=3, after=20)
    t = g.screen_text()
    check('an unseen one has no name, but its chance', '?????' in t and 'Very rare' in t and 'Pichu' not in t, t)
    for k in range(6):
        g.press('R', hold=3, after=20 if k < 5 else 90)
    check('right from the last: the next tab', g.rd('wGuideMethod') == 1 and g.rd('wGuideCursor') == 0)
    check('... the surfing list', 'Poliwag' in g.screen_text())
    shot(g, 'surf')
    g.press('L', hold=3, after=90)
    check('left from the first: the last of the tab before', g.rd('wGuideMethod') == 0 and g.rd('wGuideCursor') == 11)
    g.press('SEL', after=90)
    g.press('SEL', after=90)
    check('Select: the next tabs', g.rd('wGuideMethod') == 2 and 'Magikarp' in g.screen_text())
    shot(g, 'fish')
    g.press('SEL', after=90)
    shot(g, 'tree')
    g.press('SEL', after=90)
    check('... and back to the first', g.rd('wGuideMethod') == 0 and icons(g) == base)
    g.press('B', after=40)
    check('B closes it', not g.rd('hInMenu'))
    # at once: a wild Pokemon may start a battle next, and a battle's gradient takes the LCD interrupt
    check('the LCD interrupt is as before', g.rd('hFunctionTargetLo') == g.sym['LCDGeneric'][1] & 0xff)
    at = g.rd('wXCoord'), g.rd('wYCoord')
    for key in 'DLRU':
        g.press(key, hold=10, after=30)
    check('the player can walk', g.rd('wStepCount') or at != (g.rd('wXCoord'), g.rd('wYCoord')))
    shot(g, 'map_after')


def case_pack():
    g = new(item=False)
    g.wr('wNumKeyItems', 0)
    g.wr('wKeyItems', [0xff])
    g.run_script('TestScript:\n\tgiveitem FIELD_GUIDE\n\tend\n')
    g.frames(60)
    go(g, 'ROUTE_31', 12, 10)
    g.press('START', after=60)
    g.press('D', after=20)
    g.press('A', after=120)
    for _ in range(12):
        if 'Field Guide' in g.screen_text():
            break
        g.press('R', after=60)
    for _ in range(12):
        row = [x for x in g.screen_text().split('\n') if '▶Field' in x or 'Lists the' in x]
        if row:
            break
        g.press('D', after=30)
    t = g.screen_text()
    check('the Pack shows it and its description', 'Field Guide' in t and 'Lists the' in t, t)
    g.frames(40)
    before = image(g).tobytes()
    shot(g, 'pack')
    g.press('A', after=40)
    check('it has Use and Sel', 'Use' in g.screen_text() and 'Sel' in g.screen_text(), g.screen_text())
    g.press('A', after=140)
    check('Use opens the guide', 'Bellsprout' in g.screen_text() and g.rd('wGuideTotal') == 22, g.screen_text())
    g.press('B', after=160)
    shot(g, 'pack_after')
    check('B goes back to the Pack, as it was', image(g).tobytes() == before)


def case_empty():
    g = new()
    register(g)
    open_guide(g)
    t = g.screen_text()
    check('at home: no wild Pokemon', 'No wild' in t and g.rd('wGuideNumEntries') == 0, t)
    shot(g, 'empty')
    g.press('B', after=200)
    check('B closes it', not g.rd('hInMenu'))


def has(g):
    n = g.rd('wNumKeyItems')
    return g.const16('FIELD_GUIDE') & 0xff in g.rd('wKeyItems', 41)[:n]


def talk(g, until, name):
    """Press A through a talk; the text seen. Stops a little after `until` was on screen."""
    log, left = '', None
    for _ in range(120):
        g.press('A', hold=2, after=24)
        s = g.screen_text()
        log += ' '.join(s.split()) + '|'
        if until in s and left is None:
            shot(g, name)
            left = 6
        if left is not None:
            left -= 1
            if not left:
                break
    for _ in range(10):
        g.press('B', hold=2, after=30)
    return log


def case_profs():
    """a player who already has the Pokedex"""
    for name, warp in PROFS:
        for have_dex in (False, True):
            g = new(item=False)
            g.run_script(f'TestScript:\n\t{"setflag" if have_dex else "clearflag"} ENGINE_POKEDEX\n'
                         '\tsetevent EVENT_GOT_A_POKEMON\n\tsetmapscene ELMS_LAB, 2\n'
                         f'\twarp {warp}\n\tend\n')
            g.frames(300)
            g.press('U', hold=3, after=20)
            if not have_dex:
                talk(g, '(never)', '')
                check(f'{name}: not without the Pokedex', not has(g))
                continue
            log = talk(g, 'look at it', 'prof_' + name)
            check(f'{name} hands it over to a player without one', has(g) and 'have one of these' in log, log[-400:])
            n = g.rd('wNumKeyItems')
            log = talk(g, 'have one of these', '')
            check(f'{name}: only once', 'have one of these' not in log and g.rd('wNumKeyItems') == n)


PROFS = [('Elm', 'ELMS_LAB, 5, 3'), ('Oak', 'OAKS_LAB, 4, 3'), ('Birch', 'BIRCHS_LAB, 5, 3')]


def case_pokedex():
    """with the Pokedex, at the start of each region's story"""
    for name, warp, events in (
            ('Johto', 'MR_POKEMONS_HOUSE, 2, 7', []),
            ('Kanto', 'OAKS_LAB, 4, 3', ['EVENT_START_KANTO', 'EVENT_FOUND_ROUTE22_GREEN']),
            ('Hoenn', 'BIRCHS_LAB, 5, 3', ['EVENT_START_HOENN', 'EVENT_FOUND_ROUTE103_WALLY'])):
        g = new(item=False)
        g.run_script('TestScript:\n\tclearflag ENGINE_POKEDEX\n\tsetevent EVENT_GOT_A_POKEMON\n'
                     + ('\tclearevent EVENT_START_JOHTO\n' if events else '')
                     + ''.join(f'\tsetevent {e}\n' for e in events) + f'\twarp {warp}\n\tend\n')
        g.frames(300)
        g.press('U', hold=3, after=20)
        log = talk(g, 'look at it', 'dex_' + name)
        g.run_script('\tcheckflag ENGINE_POKEDEX\n\tend')
        g.frames(20)
        check(f'{name}: the Field Guide comes with the Pokedex', has(g) and 'this goes with' in log, log[-500:])
        check(f'{name}: the Pokedex too', g.rd('wScriptVar') != 0)


def main():
    cases = {k[5:]: v for k, v in globals().items() if k.startswith('case_')}
    for name in ARGS[3:] or cases:
        cases[name]()
    print(f'{sum(RESULTS)}/{len(RESULTS)} passed')
    sys.exit(0 if all(RESULTS) else 1)


if __name__ == '__main__':
    main()
