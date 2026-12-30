#!/usr/bin/env python3
"""Static checks for mistakes that assemble without an error.

    python3 tools/lint.py [REPO] [--check] [--all]

Each rule comes from a bug that built cleanly (a trainer ID in a flag's place, a
mart count that went stale, an item ball using another map's label...). Known,
intended cases are listed in ALLOW below with the reason; --all shows them too.
--check exits 1 if anything is reported.

Rules
  maps      warp destinations and indexes, event coordinates inside the map,
            object and bg event types against the script they point at, script
            labels defined in the map's own file (or, for a shared script, in a
            file of the same section: an event's pointer has no bank)
  flags     item ball / hidden item flags and fruit tree ids used twice, a beaten
            flag shared by different trainers, a trainer line whose third
            argument isn't an EVENT_BEAT_* flag or whose ID isn't in its class
  scenes    scene scripts on a map with no scene variable (game/data/maps/scenes.asm)
  items     item scripts nothing points at; items with no source at all
  lists     `db count` lists whose count doesn't match their `dw` lines
  gifts     a held item given without `iffalse` after it (the Held pocket can
            fill up: it has fewer slots than there are held items)
  engine    the generated lists of names engine code uses
            (constants/engine_event_flags.asm, engine_flag_names.asm,
            ram/engine_saved_ram.asm) are out of date: run
            tools/engine_names.py
"""
import collections
import glob
import os
import re
import sys

# (rule, text that appears in the finding): why it is fine
ALLOW = {
    ('out of bounds', 'GoldenrodPokecenter1F.asm'): 'vanilla: an object parked off the map',
    ('flag used twice', 'NationalParkBugContest.asm'): 'vanilla: the contest copy of the park',
    ('beaten flag shared', 'SaffronGym.asm'): 'paired headers for one trainer',
    ('scene scripts but no scene variable', 'SeafoamGym.asm'): 'vanilla no-op scene',
    ('scene scripts but no scene variable', 'AzaleaPokecenter1F.asm'): 'vanilla no-op scene',
    ('scene scripts but no scene variable', 'LakeOfRage.asm'): 'vanilla no-op scenes',
    ('scene scripts but no scene variable', 'CianwoodPharmacy.asm'): 'vanilla no-op scene',
    ('scene scripts but no scene variable', 'Route28SteelWingHouse.asm'): 'vanilla no-op scene',
    ('scene scripts but no scene variable', 'RedsHouse1F.asm'): 'vanilla no-op scene',
    ('scene scripts but no scene variable', 'LavenderNameRater.asm'): 'vanilla no-op scene',
    ('scene scripts but no scene variable', 'FuchsiaPokecenter1F.asm'): 'vanilla no-op scene',
    ('scene scripts but no scene variable', 'SaffronSouthGate.asm'): 'vanilla no-op scene',
    ('held item given without iffalse', 'PlayersHouse2F.asm'): 'debug gifts',
    ('held item given without iffalse', 'ChallengeHall.asm'): 'facility_prize_room checks before the run',
    ('held item given without iffalse', 'AshenGauntlet.asm'): 'repeatable reward',
    ('held item given without iffalse', 'region_travel.asm'): 'the script checks for room before taking the parcel',
    ('count does not match', 'rooftop_sale.asm'): 'item and price pairs',
    ('count does not match', 'bargain_shop.asm'): 'item and price pairs',
}
NO_SOURCE_OK = {'POKE_FLUTE', 'EXP_SHARE', 'NORMAL_BOX', 'GORGEOUS_BOX', 'ITEM_BE',
                'ITEM_DC', 'ITEM_C3', 'ITEM_FA', 'TM_', 'HM_', 'NO_ITEM'}

args = [a for a in sys.argv[1:] if not a.startswith('--')]
R = args[0] if args else '.'
SHOW_ALL = '--all' in sys.argv
found = collections.defaultdict(list)


def rd(p):
    return open(os.path.join(R, p), encoding='latin-1').read()


def code(l):
    return l.split(';')[0].rstrip()


def report(rule, text):
    for (r, needle), why in ALLOW.items():
        if rule.startswith(r) and needle in text:
            if SHOW_ALL:
                found[rule].append(f'{text}   [allowed: {why}]')
            return
    found[rule].append(text)


def args_of(t):
    a = [x.strip() for x in t.split(',')]
    a[0] = a[0].split(None, 1)[1] if ' ' in a[0] or '\t' in a[0] else ''
    return a


def first_cmd(s, label):
    m = re.search(r'^' + re.escape(label) + r':+[^\n]*\n((?:[ \t]*(?:;[^\n]*)?\n)*)[ \t]*(\w+)', s, flags=re.M)
    return m.group(2) if m else None


# ---- maps
size = {m.group(1): (int(m.group(2)) * 2, int(m.group(3)) * 2)
        for m in re.finditer(r'^\s*map_const\s+(\w+)\s*,\s*(\d+)\s*,\s*(\d+)', rd('game/constants/map_constants.asm'), flags=re.M)}
label2const = dict(re.findall(r'^\s*map_attributes\s+(\w+)\s*,\s*(\w+)', rd('game/data/maps/attributes.asm'), flags=re.M))
M = {}
map_files = {}
for f in sorted(glob.glob(os.path.join(R, 'game/maps/**/*.asm'), recursive=True)):
    s = open(f, encoding='latin-1').read()
    path = os.path.relpath(f, R)
    map_files[path] = s
    m = re.search(r'^(\w+)_MapScripts:', s, flags=re.M)
    if not m or m.group(1) not in label2const:
        continue
    info = dict(path=path, s=s, warps=[], objs=[], bgs=[], coords=[])
    for i, l in enumerate(s.splitlines(), 1):
        t = code(l).strip()
        for key, cmd in (('warps', 'warp_event'), ('warps', 'cond_warp_event'), ('objs', 'object_event'),
                         ('bgs', 'bg_event'), ('coords', 'coord_event')):
            if re.match(cmd + r'\b', t):
                info[key].append((i, args_of(t), cmd))
    M[label2const[m.group(1)]] = info

# each map file's section, and the file each top-level label of a map file is in
script_section, cur = {}, None
for l in rd('game/data/maps/scripts.asm').splitlines():
    m = re.match(r'\s*SECTION\s+"([^"]+)"', l)
    if m:
        cur = m.group(1)
    m = re.match(r'\s*INCLUDE\s+"([^"]+)"', code(l))
    if m:
        script_section[os.path.normpath(m.group(1))] = cur
label_file = {}
for path, s in map_files.items():
    for m in re.finditer(r'^(\w+):', s, flags=re.M):
        label_file.setdefault(m.group(1), path)

for c, i in M.items():
    w, h = size[c]
    for key in ('warps', 'objs', 'bgs', 'coords'):
        for ln, a, cmd in i[key]:
            try:
                x, y = int(a[0], 0), int(a[1], 0)
            except ValueError:
                continue
            if not (0 <= x < w and 0 <= y < h):
                report('out of bounds', f"{i['path']}:{ln} {cmd} at ({x},{y}) on a {w}x{h} map")
    for ln, a, cmd in i['warps']:
        if cmd != 'warp_event':
            continue
        dest, n = a[2], int(a[3], 0)
        if dest not in M:
            report('warp to an unknown map', f"{i['path']}:{ln} -> {dest}")
        elif n != -1 and not 1 <= n <= len(M[dest]['warps']):
            report("warp index past the destination's warps",
                   f"{i['path']}:{ln} -> {dest} warp {n} (it has {len(M[dest]['warps'])})")
    for ln, a, cmd in i['objs']:
        typ, script = a[9], a[11]
        fc = first_cmd(i['s'], script)
        if script == 'ObjectEvent':
            continue
        if fc is None and typ in ('OBJECTTYPE_TRAINER', 'OBJECTTYPE_ITEMBALL'):
            report("script label not in the map's own file", f"{i['path']}:{ln} {script} ({typ})")
        elif typ == 'OBJECTTYPE_TRAINER' and fc != 'trainer':
            report('object type does not match its script', f"{i['path']}:{ln} TRAINER object, {script} starts with {fc}")
        elif typ == 'OBJECTTYPE_ITEMBALL' and fc != 'itemball':
            report('object type does not match its script', f"{i['path']}:{ln} ITEMBALL object, {script} starts with {fc}")
        elif typ == 'OBJECTTYPE_SCRIPT' and fc in ('trainer', 'itemball'):
            report('object type does not match its script', f"{i['path']}:{ln} SCRIPT object, {script} is a {fc}")
    # a script in another map's file: the event's pointer has no bank, so both files
    # have to be in the same section of game/data/maps/scripts.asm
    for ln, script, cmd in ([(ln, a[11], cmd) for ln, a, cmd in i['objs']] + [(ln, a[3], cmd) for ln, a, cmd in i['bgs']]
                            + [(ln, a[3], cmd) for ln, a, cmd in i['coords']]):
        home = label_file.get(script)
        if home and home != i['path'] and first_cmd(i['s'], script) is None \
                and script_section.get(home) != script_section.get(i['path']):
            report("script in another map's file, in another bank", f"{i['path']}:{ln} {cmd} {script} is in {home}")
    for ln, a, cmd in i['bgs']:
        fc = first_cmd(i['s'], a[3])
        if (a[2] == 'BGEVENT_ITEM') != (fc == 'hiddenitem') and fc is not None:
            report('object type does not match its script', f"{i['path']}:{ln} {a[2]}, {a[3]} starts with {fc}")

# a Pokemon Center entered from outdoors: its outside map has to be in SpawnPoints,
# or a white-out after healing there goes to SPAWN_HOME
map_info = {}
for m in re.finditer(r'^\s*map\s+(\w+)\s*,\s*(\w+)\s*,\s*(\w+)', rd('game/data/maps/maps.asm'), flags=re.M):
    if m.group(1) in label2const:
        map_info[label2const[m.group(1)]] = (m.group(2), m.group(3))
spawn_maps = set(re.findall(r'^\s*spawn\s+(\w+)', rd('game/data/maps/spawn_points.asm'), flags=re.M))
for c, i in M.items():
    if map_info.get(c, ('', ''))[1] not in ('TOWN', 'ROUTE') or c in spawn_maps:
        continue
    for ln, a, cmd in i['warps']:
        if map_info.get(a[2], ('',))[0] in ('TILESET_CENTER', 'TILESET_CENTER_KANTO', 'TILESET_CENTER_JOHTO'):
            report('Pokemon Center without a spawn point', f"{i['path']}:{ln} {a[2]}: {c} is not in SpawnPoints")

# ---- flags
ball, hid, tree, beaten = (collections.defaultdict(list) for _ in range(4))
classes, cur = {}, None
for l in rd('constants/trainer_constants.asm').splitlines():
    m = re.match(r'\s*trainerclass\s+(\w+)', code(l))
    if m:
        cur = m.group(1)
        classes[cur] = set()
    m = re.match(r'\s*const\s+(\w+)', code(l))
    if m and cur:
        classes[cur].add(m.group(1))
for c, i in M.items():
    for ln, a, cmd in i['objs']:
        if a[9] == 'OBJECTTYPE_ITEMBALL':
            ball[a[12]].append(f"{i['path']}:{ln}")
for path, s in map_files.items():
    for ln, l in enumerate(s.splitlines(), 1):
        t = code(l).strip()
        m = re.match(r'hiddenitem\s+(\w+)\s*,\s*(\w+)', t)
        if m:
            hid[m.group(2)].append(f'{path}:{ln}')
        m = re.match(r'fruittree\s+(\w+)', t)
        if m:
            tree[m.group(1)].append(f'{path}:{ln}')
        m = re.match(r'(trainer|loadtrainer)\s+(\w+)\s*,\s*(\w+)(?:\s*,\s*(\w+))?', t)
        if m:
            cls, tid, flag = m.group(2), m.group(3), m.group(4)
            if cls in classes and tid not in classes[cls] and not tid.isdigit():
                report('trainer ID is not in its class', f'{path}:{ln} {cls}, {tid}')
            if m.group(1) == 'trainer':
                if not (flag or '').startswith('EVENT_BEAT_'):
                    report('trainer line without an EVENT_BEAT_* flag', f'{path}:{ln} {t[:60]}')
                beaten[flag].append((cls, tid, path))
for kind, d in (('item ball', ball), ('hidden item', hid), ('fruit tree', tree)):
    for f, v in d.items():
        if len(v) > 1 or (kind == 'item ball' and f == '-1'):
            report('flag used twice', f'{kind} {f}: {", ".join(v)}')
for f in set(ball) & set(hid):
    report('flag used twice', f'{f}: an item ball ({ball[f][0]}) and a hidden item ({hid[f][0]})')
for f, v in beaten.items():
    if len({(a, b) for a, b, _ in v}) > 1:
        report('beaten flag shared by different trainers', f'{f}: ' + ', '.join(sorted({f"{a} {b} ({p})" for a, b, p in v})))

# ---- scenes
scene_vars = set(re.findall(r'scene_var\s+(\w+)', rd('game/data/maps/scenes.asm')))
for c, i in M.items():
    m = re.search(r'def_scene_scripts(.*?)def_callbacks', i['s'], flags=re.S)
    n = len(re.findall(r'^\s*scene_script', m.group(1), flags=re.M)) if m else 0
    if n and c not in scene_vars:
        report('scene scripts but no scene variable', f"{i['path']} ({n})")

# ---- items
items = []
for l in rd('constants/item_constants.asm').splitlines():
    m = re.match(r'\s*const\s+(\w+)', code(l))
    if m:
        items.append(m.group(1))
    m = re.match(r'\s*add_(tm|hm)\s+(\w+)', code(l))
    if m:
        items.append(m.group(1).upper() + '_' + m.group(2))
ic = rd('constants/item_constants.asm')
held = set(re.findall(r'^\s*const\s+(\w+)', ic[ic.index('DEF FIRST_HELD_ITEM'):ic.index('DEF NUM_HELD_POCKET')], flags=re.M))
words = collections.Counter(re.findall(r'\b\w+\b', '\n'.join(map_files.values())))
sources = set()
script_files = dict(map_files)
for f in glob.glob(os.path.join(R, 'engine/events/*.asm')):
    script_files[os.path.relpath(f, R)] = open(f, encoding='latin-1').read()
for path, s in script_files.items():
    L = [code(l) for l in s.splitlines()]
    for i, l in enumerate(L):
        t = l.strip()
        m = re.match(r'(itemball|hiddenitem)\s+(\w+)', t)
        if m:
            j = i - 1
            while j >= 0 and not re.match(r'^\w+:', L[j]):
                j -= 1
            lab = re.match(r'^(\w+):', L[j]).group(1) if j >= 0 else None
            if lab and words[lab] <= 1:
                report('item script that nothing points at', f'{path}:{i + 1} {lab}: {t}')
                continue
            sources.add(m.group(2))
        m = re.match(r'itemshop_item\s+(\w+)', t)
        if m:
            sources.add(m.group(1))
        m = re.match(r'(verbosegiveitem|giveitem)\s+(\w+)', t)
        if m:
            sources.add(m.group(2))
            j = i + 1
            while j < len(L) and not L[j].strip():
                j += 1
            nxt = L[j].strip() if j < len(L) else ''
            if m.group(1) == 'verbosegiveitem' and m.group(2) in held and not nxt.startswith(('iffalse', 'iftrue')):
                report('held item given without iffalse', f'{path}:{i + 1} {m.group(2)}')
other = ''
for f in glob.glob(os.path.join(R, 'data/**/*.asm'), recursive=True) + glob.glob(os.path.join(R, 'game/data/**/*.asm'), recursive=True) + glob.glob(os.path.join(R, 'engine/**/*.asm'), recursive=True):
    rel = os.path.relpath(f, R).replace(os.sep, '/')
    if rel.startswith(('data/items/names', 'data/items/descriptions', 'data/items/attributes', 'data/moves/tmhm',
                       'data/pokemon/base_stats')) or 'item_effects' in rel:
        continue
    other += open(f, encoding='latin-1').read()
mentioned = set(re.findall(r'\b[A-Z][A-Z0-9_]+\b', other))
for it in items:
    if it not in sources and it not in mentioned and it not in NO_SOURCE_OK:
        report('item with no source', it)

# ---- counted lists
for f in glob.glob(os.path.join(R, 'engine/**/*.asm'), recursive=True) + glob.glob(os.path.join(R, 'data/**/*.asm'), recursive=True) + glob.glob(os.path.join(R, 'game/data/**/*.asm'), recursive=True):
    L = open(f, encoding='latin-1').read().splitlines()
    for i, l in enumerate(L):
        m = re.match(r'\s*db (\d+)\s*(;.*)?$', l)
        if not m or i == 0 or not re.match(r'^\.?\w+:', L[i - 1]):
            continue
        j, k, kinds = i + 1, 0, set()
        while j < len(L) and L[j].strip() and not re.match(r'^\.?\w+:', L[j]):
            t = code(L[j]).strip()
            if t.startswith('dw '):
                k += len([x for x in t[3:].split(',') if x.strip()])
                kinds.add('dw')
            elif t.startswith('follower_line'):
                k += 1
                kinds.add('line')
            elif t:
                kinds.add('other')
            j += 1
        if len(kinds) == 1 and 'other' not in kinds and k != int(m.group(1)):
            report('count does not match the list', f'{os.path.relpath(f, R)}:{i + 1} {L[i - 1].strip()} says {m.group(1)}, has {k}')

import subprocess
r = subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'engine_names.py'), R, '--check'],
                   capture_output=True, text=True)
for x in r.stdout.splitlines():
    report('engine name list out of date (run tools/engine_names.py)', x)

total = sum(len(v) for v in found.values())
for rule, v in found.items():
    print(f'{rule}: {len(v)}')
    for x in v:
        print('   ', x)
real = sum(1 for v in found.values() for x in v if '[allowed:' not in x)
print(f'{len(M)} maps, {len(items)} items checked: {real} finding(s)' + (f', {total - real} allowed' if SHOW_ALL else ''))
if '--check' in sys.argv and real:
    sys.exit(1)
