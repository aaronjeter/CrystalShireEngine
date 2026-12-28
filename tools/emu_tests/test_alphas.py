"""Alphas (engine/events/alphas.asm).

    python3 test_alphas.py ROM SYM STATE [case ...]

Cases:
  spawn   - an alpha spot (patched into AlphaSpots) places an alpha on arrival:
            its sprite slot's alpha bit, tier 3 DVs, Aggressive and Bold, the
            alpha colors in its OBJ palette; a new one on the next visit
  spots   - alpha spots: the spot's place, a fixed species and level, the chance,
            the condition flag (set / clear), the gone flag, never recycled
  spots2  - the safety check (a wall, the player's own spot, an object's spot),
            up to MAX_ALPHA_SPOTS on a map, walking into one for real, caught
            (party and box) sets the gone flag, fled doesn't
  odds    - RollWildAlpha off a nest: about 1 in 64
  level   - AlphaSpawnLevel against the level cap
  catch   - battling the spawn: "It's an alpha!", the alpha colors, the boss AI,
            then a Master Ball: MON_ALPHA_F and MONCOLOR_ALPHA kept
  beat    - beating it: Exp x1.5 (against a normal spawn) and a drop in the bag
  drops   - WildSpawnAlphaDrop many times: the tiers' rates and its type item
  hard    - Hard mode: full EVs (level x 4 / 256 scaled)
"""
import re
import sys
from collections import Counter

import battle_test as bt
from battle_test import Game, Battle, SCENE_OFF
from harness import CHARS

ROM, SYM, STATE = sys.argv[1:4]
RESULTS = []
MAP = 'ROUTE_29'
ALPHA_F = 6  # SPAWN_SLOT_ALPHA_F, in the slot word's high byte


def check(name, ok, info=''):
    RESULTS.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def far(g, label):
    b, a = g.sym[label]
    return f'\trst $08\n\tdb {b}\n\tdw {a}\n'


def ram(g, label):
    return g.sym[label][1]


def callasm(g, code):
    g.run_script(f'TestScript:\n\tcallasm .code\n\tend\n.code\n{code}\tret\n')
    g.frames(8)
    for _ in range(100):
        if not g.rd('wScriptRunning'):
            break
        g.frames(4)


def rom_addr(g, label):
    b, a = g.sym[label]
    return a if b == 0 else b * 0x4000 + a - 0x4000


SPOT_X, SPOT_Y = 14, 10  # (4 tiles from the warp point: on screen; spawns are frozen after warps)


def spot_bytes(g, mapc=None, x=SPOT_X, y=SPOT_Y, species=0, level=0, chance=100, flag=None, rule=0, gone=None):
    mapc = mapc or MAP
    f = 0xffff if flag is None else g.const(flag)
    gf = 0xffff if gone is None else g.const(gone)
    sp = species if isinstance(species, int) else g.const16(species)
    return [g.const(f'GROUP_{mapc}'), g.const(f'MAP_{mapc}'), x + 4, y + 4, sp & 0xff, sp >> 8, level, chance,
            f & 0xff, f >> 8, rule, gf & 0xff, gf >> 8]


def nest_game(nest=True, spots=None, **spot):
    """warp to MAP; with nest, an alpha spot there (spot_bytes arguments), or
    several (spots: a list of spot_bytes argument dicts)"""
    g = Game(ROM, SYM, STATE)
    g.seed()
    if spots:
        set_spots(g, sum((spot_bytes(g, **sp) for sp in spots), []))
    elif nest:
        set_spots(g, spot_bytes(g, **spot))
    else:
        set_spots(g, [])
    warp(g)
    return g


SPOTS_RAM = 'wOTPartyMon1'  # (only used in trainer battles; AlphaSpots may sit at a bank's end, with no room to patch)


def set_spots(g, data):
    """the alpha spot table PlaceAlphaSpots reads: data + the end, in WRAM"""
    rom = open(ROM, 'rb').read()
    at = rom_addr(g, 'PlaceAlphaSpots')
    assert rom[at] == 0x21 and rom[at + 1] | rom[at + 2] << 8 == g.sym['AlphaSpots'][1], \
        'PlaceAlphaSpots starts with ld hl, AlphaSpots'
    addr = g.sym[SPOTS_RAM][1]
    g.poke_rom(rom_addr(g, 'PlaceAlphaSpots') + 1, [addr & 0xff, addr >> 8])
    g.wr(SPOTS_RAM, data + [0xff])


def land(g, x, y):
    """True if map coordinates x, y are walkable land (as CheckAlphaSpot sees it)"""
    callasm(g, f"""	ld d, {x + 4}
	ld e, {y + 4}
	call {g.sym['GetCoordTileCollisionRaw'][1]}
	ld [{ram(g, 'wStringBuffer1')}], a
	call {g.sym['GetTilePermission'][1]}
	ld [{ram(g, 'wStringBuffer1') + 1}], a
""")
    coll, perm = g.rd('wStringBuffer1', 2)
    warp_lo, warp_hi = g.const('COLL_PIT'), g.const('COLL_WARP_7F')
    return coll != 0xff and not (warp_lo <= coll <= warp_hi) and perm == 0


FREEZE = {}


def freeze_spawns(g):
    """the FROZEN flag on the object structs of the map's wild spawns (they don't wander; walking
    into one still starts its battle)"""
    if not FREEZE:
        FREEZE.update(size=g.sym['wMapObject2'][1] - g.sym['wMapObject1'][1] if 'wMapObject2' in g.sym.d else 16,
                      olen=g.const('OBJECT_LENGTH'), flags2=g.const('OBJECT_FLAGS2'),
                      frozen=1 << g.const('FROZEN_F'), wild=g.const('OBJECTTYPE_WILDSPAWN'))
    f = FREEZE
    mb, ma = g.sym['wMapObjects']
    sb, sa = g.sym['wObjectStructs']
    wram = g.wram_full()

    def at(bank, addr):  # (WRAM banks 1-7 at $d000)
        return bank * 0x1000 + (addr - 0xd000) if addr >= 0xd000 else addr - 0xc000
    for obj in range(1, 19):
        o = at(mb, ma + obj * f['size'])
        sid = wram[o]
        if wram[o + 8] != f['wild'] or sid in (0, 0xff):
            continue
        x = at(sb, sa + sid * f['olen'] + f['flags2'])
        wram[x] |= f['frozen']


def warp(g, mapc=None):
    g.run_script(f'TestScript:\n\twarp {mapc or MAP}, 10, 10\n\tend\n')
    for _ in range(300):
        g.frames(1)
        freeze_spawns(g)


def flag(g, name, on):
    g.run_script(f'TestScript:\n\t{"setevent" if on else "clearevent"} {name}\n\tend\n')
    g.frames(20)


def check_flag(g, name):
    g.run_script(f'TestScript:\n\tcheckevent {name}\n\tend\n')
    g.frames(20)
    return g.rd('wScriptVar')


def spawns(g):
    """[(object, slot index, slot word, level, dvs, state, mods)] of the map's spawns"""
    out = []
    size = g.sym['wMapObject2'][1] - g.sym['wMapObject1'][1] if 'wMapObject2' in g.sym.d else 16
    spr1 = g.const('SPRITE_MON_1')
    words = g.rd('wMonSpriteSpecies', 32)
    for obj in range(1, 19):
        o = g.rd(f'wMapObjects+{obj * size}', size)  # (by label: WRAM bank 1)
        if o[8] != g.const('OBJECTTYPE_WILDSPAWN') or o[1] < spr1:
            continue
        slot = o[1] - spr1
        word = words[2 * slot] | words[2 * slot + 1] << 8
        out.append({'obj': obj, 'slot': slot, 'word': word, 'level': o[14], 'dvs': (o[10], o[11]),
                    'state': o[15], 'mods': o[9], 'y': o[2], 'x': o[3]})
    return out


def alphas_of(g):
    return [s for s in spawns(g) if s['word'] >> 8 & (1 << ALPHA_F)]


def case_spawn():
    g = nest_game()
    sp = spawns(g)
    al = alphas_of(g)
    check('spot: one alpha on arrival', len(al) == 1, [hex(s['word']) for s in sp])
    if not al:
        return
    a = al[0]
    others = [s for s in sp if s['obj'] != a['obj']]
    check('alpha: its own sprite slot', all(s['slot'] != a['slot'] for s in others))
    check('alpha: tier 3 DVs', a['dvs'][0] == 0xff and a['dvs'][1] in (0xfe, 0xff), a['dvs'])
    check('alpha: Aggressive', a['state'] & 0xf == g.const('OW_AGGRESSIVE'), a['state'])
    check('alpha: Bold, not Timid', a['mods'] & g.const('OW_BOLD') and not a['mods'] & g.const('OW_TIMID'), a['mods'])
    # its OBJ palette has the alpha colors (MONCOLOR_ALPHA: 24,6,6 and 12,1,3, red; the overworld's
    # time of day and weather tint them, so: red, well above green and blue)
    sid = g.rd(f"wMapObjects+{a['obj'] * 16}")  # (by label: WRAM bank 1)
    pal = g.rd(f"wObjectStructs+{sid * g.const('OBJECT_LENGTH') + g.const('OBJECT_PALETTE')}") & 7
    p = g.rd(f'wOBPals1+{pal * 8}', 8)
    rgb = [((w & 31), (w >> 5 & 31), (w >> 10 & 31)) for w in (p[i] | p[i + 1] << 8 for i in range(0, 8, 2))]
    (lr, lg, lb), (dr, dg, db) = rgb[1], rgb[2]
    check('alpha: its OBJ palette has the alpha colors', lr >= 2 * max(lg, lb) and dr > max(dg, db), (pal, rgb))
    # leaving and coming back: a new alpha
    warp(g, 'ROUTE_30')
    check('spot: none on another map', len(alphas_of(g)) == 0)
    warp(g)
    check('spot: another alpha on the next visit', len(alphas_of(g)) == 1, [hex(s['word']) for s in spawns(g)])
    g2 = nest_game(nest=False)
    check('no spot: no alpha on arrival (this seed)', len(alphas_of(g2)) == 0, [hex(s['word']) for s in spawns(g2)])


def case_spots():
    g = nest_game()
    a = alphas_of(g)
    check('spots: at its place', a and (a[0]['x'], a[0]['y']) == (SPOT_X + 4, SPOT_Y + 4), a and (a[0]['x'], a[0]['y']))
    # fixed species and level
    g = nest_game(species='TYRANITAR', level=60)
    a = alphas_of(g)
    check('spots: a fixed species', a and a[0]['word'] & 0x3fff == g.const16('TYRANITAR'), a and hex(a[0]['word']))
    check('spots: a fixed level', a and a[0]['level'] == 60, a and a[0]['level'])
    # a level of 0: like a random alpha, 3 under the level cap (GetWorldLevelCap), or the map's
    # spawn level + 2 if higher (Route 29's spawns are about the others' levels)
    g = nest_game(species='TYRANITAR', level=0)
    a = alphas_of(g)
    lv = [s['level'] for s in spawns(g) if s not in a]
    callasm(g, far(g, 'GetWorldLevelCap') + f'\tld [{ram(g, "wScriptVar")}], a\n')
    want = g.rd('wScriptVar') - 3
    check('spots: level 0 is 3 under the cap, or the spawn level + 2 if higher',
          a and lv and (a[0]['level'] == want or (min(lv) + 2 <= a[0]['level'] <= max(lv) + 2 and a[0]['level'] > want)),
          (a and a[0]['level'], want, lv))
    # ALPHA_PLUS + n: the level cap, or the spawn level + n if higher
    g = nest_game(species='TYRANITAR', level=0x80 + 5)
    a = alphas_of(g)
    callasm(g, far(g, 'GetWorldLevelCap') + f'\tld [{ram(g, "wScriptVar")}], a\n')
    want = g.rd('wScriptVar')
    check('spots: ALPHA_PLUS + 5 is at the cap', a and a[0]['level'] == want, (a and a[0]['level'], want))
    # the chance (rolled straight through TryAlphaSpot: the harness's RNG comes
    # out of each warp the same way)
    g = nest_game(nest=False)
    entry = spot_bytes(g, chance=50)
    g.wr('wAlphaSpotEntry', entry)
    n = 0
    for i in range(32):
        callasm(g, far(g, 'ClearWildSpawns') + far(g, 'InitAlphaSpots') + far(g, 'TryAlphaSpot'))
        obj = g.rd('wAlphaSpotObjects')
        if obj:
            n += 1
            b, ad = g.sym['RemoveWildSpawn']
            callasm(g, f'\tld a, {obj}\n' + far(g, 'RemoveWildSpawn'))
    check('spots: a 50% chance comes up about half the time', 8 <= n <= 24, f'{n}/32')
    # the condition flag
    for rule, name in ((0, 'ALPHA_IF_SET'), (1, 'ALPHA_IF_CLEAR')):
        g = nest_game(flag='EVENT_BEAT_ELITE_FOUR', rule=rule)
        for on in (False, True):
            flag(g, 'EVENT_BEAT_ELITE_FOUR', on)
            warp(g)
            want = on if rule == 0 else not on
            check(f'spots: {name}, flag {"set" if on else "clear"}: {"there" if want else "not there"}',
                  (len(alphas_of(g)) == 1) == want, len(alphas_of(g)))
    # never recycled for being far away: off screen and far, RecycleFarSpawn leaves it
    g = nest_game()
    a = alphas_of(g)[0]
    base = a['obj'] * 16  # (wMapObjects offset: by label, WRAM bank 1)
    g.wr(f'wMapObjects+{base + 2}', [g.rd('wYCoord') + 4 + 20, g.rd('wXCoord') + 4 + 20])
    g.wr(f'wMapObjects+{base + 0}', [0xff])  # no object struct
    for _ in range(4):
        callasm(g, far(g, 'RecycleFarSpawn'))
    check('spots: never recycled', g.rd(f'wMapObjects+{base + 1}') != 0 and alphas_of(g), g.rd(f'wMapObjects+{base + 1}'))
    # the gone flag: beaten, it's gone for good; fled, it comes back
    g = nest_game(gone='EVENT_GOT_HM01_CUT')
    flag(g, 'EVENT_GOT_HM01_CUT', False)
    warp(g)
    check('spots: there before it\'s beaten', len(alphas_of(g)) == 1)
    g.clear_bag()
    beat(g, True)
    for _ in range(80):
        g.frames(10)
        g.press('A', hold=2, after=6)
    check('spots: beaten, its gone flag is set', check_flag(g, 'EVENT_GOT_HM01_CUT') == 1)
    warp(g, 'ROUTE_30')
    warp(g)
    check('spots: gone for good', len(alphas_of(g)) == 0, [hex(s['word']) for s in spawns(g)])


def walk_into_alpha(g, tries=60):
    """step toward the alpha (it may move) until a battle starts; if a step is
    blocked, the other way next"""
    other = False
    for i in range(tries):
        if g.in_battle():
            return True
        al = alphas_of(g)
        if not al:
            g.frames(30)
            continue
        dx = al[0]['x'] - 4 - g.rd('wXCoord')
        dy = al[0]['y'] - 4 - g.rd('wYCoord')
        across = (abs(dx) >= abs(dy)) != other and dx != 0 or dy == 0
        k = ('R' if dx > 0 else 'L') if across else ('D' if dy > 0 else 'U')
        pos = (g.rd('wXCoord'), g.rd('wYCoord'))
        g.press(k, hold=10, after=20)
        g.press('A', after=10)
        other = (g.rd('wXCoord'), g.rd('wYCoord')) == pos and not other
    return g.in_battle()


def case_spots2():
    g = nest_game(nest=False)
    px, py = g.rd('wXCoord'), g.rd('wYCoord')
    near = [(px + dx, py + dy) for dy in range(-4, 5) for dx in range(-5, 6)]
    walls = [(x, y) for x, y in near if max(abs(x - px), abs(y - py)) >= 2 and not land(g, x, y)]
    grounds = [(x, y) for x, y in near if max(abs(x - px), abs(y - py)) >= 3 and land(g, x, y)]
    print('  walls', walls[:4], 'ground', grounds[:6])
    # a wall: skipped
    if walls:
        g = nest_game(x=walls[0][0], y=walls[0][1])
        check('safety: not placed on a wall', len(alphas_of(g)) == 0, walls[0])
    # the player's own spot and the one next to it: skipped
    for d in (0, 1):
        g = nest_game(x=px + d, y=py)
        check(f'safety: not placed {d} step(s) from the player', len(alphas_of(g)) == 0)
    # up to MAX_ALPHA_SPOTS on a map
    sp = [dict(x=x, y=y) for x, y in grounds[:5]]
    g = nest_game(spots=sp)
    al = alphas_of(g)
    callasm(g, far(g, 'CountMapMonSprites') + f"\tld a, e\n\tld [{ram(g, 'wStringBuffer1')}], a\n")
    want = min(g.const('MAX_ALPHA_SPOTS'), 4 - 1 - g.rd('wStringBuffer1'))  # one sprite slot stays for ordinary spawns
    check(f'several: {want} of 5 spots placed (a sprite slot stays free)', len(al) == want, (len(al), g.rd('wStringBuffer1')))
    check('several: ordinary spawns still come', len(spawns(g)) > len(al), [hex(x['word']) for x in spawns(g)])
    # an object's spot: skipped (one spot on another's place: the second is skipped)
    g = nest_game(spots=[dict(x=grounds[0][0], y=grounds[0][1]), dict(x=grounds[0][0], y=grounds[0][1])])
    check('safety: not placed where an object stands', len(alphas_of(g)) == 1, len(alphas_of(g)))

    # walking into one for real: a spot 2 steps right of the player (on land)
    right = [(px + 2, py)] if land(g, px + 2, py) and land(g, px + 1, py) else []
    if not right:
        check('walk-in: a spot 2 steps right of the player is land', False)
    else:
        g = nest_game(x=px + 2, y=py, gone='EVENT_GOT_HM01_CUT')
        flag(g, 'EVENT_GOT_HM01_CUT', False)
        warp(g)
        a = alphas_of(g)
        check('walk-in: placed', len(a) == 1)
        base = a[0]['obj'] * 16  # (wMapObjects offset: by label, WRAM bank 1)
        g.set_party([('MEWTWO', 100, None, ['PSYCHIC_M'])])
        g.wr('wRepelEffect', [250])  # no grass encounters on the way (an alpha is Bold)
        g.clear_bag()
        walk_into_alpha(g)
        check('walk-in: walking into it starts the battle with it', g.in_battle() and g.rd('wWildAlpha') & 1)
        Battle(g, [('move', 0)] * 3).run(end_presses=0)
        for _ in range(80):
            g.frames(10)
            g.press('A', hold=2, after=6)
        for _ in range(40):  # A beside the follower talks to it: out of its text
            if not g.rd('wScriptRunning'):
                break
            g.press('B', hold=2, after=14)
        check('walk-in: beaten, it\'s off the map', len(alphas_of(g)) == 0 and g.rd(f'wMapObjects+{base + 1}') == 0)
        check('walk-in: beaten, its gone flag is set', check_flag(g, 'EVENT_GOT_HM01_CUT') == 1)
        check('walk-in: no longer listed', g.rd('wAlphaSpotObjects', 4) == [0, 0, 0, 0], g.rd('wAlphaSpotObjects', 4))

    # caught (party, then box) and fled. (Started with hLastTalked set by hand:
    # walking into a moving alpha is unreliable here, and that start leaves a
    # stale spawn that soon starts another battle, so the gone flag is read
    # straight from wEventFlags as soon as the drop script has run.)
    fbit = g.const16('EVENT_GOT_HM01_CUT')
    for how in ('party', 'box', 'fled'):
        g = nest_game(nest=False)
        g.clear_bag()
        if how == 'fled':
            party = [('CROBAT', 100, None, ['TACKLE'])]
        else:
            party = [('SNORLAX', 100, None, ['TACKLE'])] * (6 if how == 'box' else 1)
        flag(g, 'EVENT_GOT_HM01_CUT', False)
        set_spots(g, spot_bytes(g, gone='EVENT_GOT_HM01_CUT'))
        g.set_party(party, items=[('MASTER_BALL', 1)])
        warp(g, 'ROUTE_30')
        warp(g)
        check(f'{how}: placed', len(alphas_of(g)) == 1)
        battle_alpha(g, None)
        check(f'{how}: the battle is with the alpha', g.rd('wWildAlpha') & 1)
        for i in range(3000):
            g.frames(1)
            t = g.screen_text()
            if 'Fight' in t and 'Run' in t:
                break
            if i % 40 == 39:
                g.press('B', hold=2, after=2)
        g.frames(60)
        if how == 'fled':
            Battle(g, [('run',)]).run(end_presses=0)
        else:
            Battle(g, [('item', 'MASTER_BALL', None)]).at_menu()
        seen_battle_end = False
        for _ in range(3000):
            g.frames(2)
            if not g.in_battle():
                seen_battle_end = True
            if seen_battle_end and g.rd('wWildAlpha') == 0:
                break
            g.press('B', hold=2, after=2)
        g.frames(10)
        got = g.rd('wEventFlags', fbit // 8 + 1)[fbit // 8] >> (fbit % 8) & 1
        if how == 'fled':
            check('fled: got away', g.rd('wPartyCount') == 1)
            check('fled: the gone flag isn\'t set', got == 0, got)
        else:
            if how == 'box':
                check('caught (box): went to the PC', g.rd('wPartyCount') == 6, g.rd('wPartyCount'))
            else:
                check('caught (party): in the party', g.rd('wPartyCount') == 2)
            check(f'caught ({how}): the gone flag is set', got == 1, got)


def case_ai():
    g = nest_game(nest=False)
    want = (ram(g, 'WildAIProfiles') + 2 * g.const('WILDAI_BOSS')) & 0xff
    for alpha in (1, 0):
        callasm(g, f'\tld a, {alpha}\n\tld [{ram(g, "wWildAlpha")}], a\n' + far(g, 'WildAIProfilePointer') +
                f'\tld a, l\n\tld [{ram(g, "wScriptVar")}], a\n\txor a\n\tld [{ram(g, "wWildAlpha")}], a\n')
        got = g.rd('wScriptVar')
        if alpha:
            check('ai: an alpha gets the boss profile', got == want, (got, want))
        else:
            check('ai: others don\'t', got != want, (got, want))


def case_odds():
    g = nest_game(nest=False)
    n = 0
    hits = 0
    for _ in range(8):
        g.wr('wStringBuffer1', [0])
        callasm(g, f"""	ld hl, {ram(g, "wStringBuffer1")}
	ld c, 0
.loop
	push hl
	push bc
""" + far(g, 'RollWildAlpha') + f"""	pop bc
	pop hl
	ld a, [{ram(g, "wWildAlpha")}]
	add [hl]
	ld [hl], a
	dec c
	jr nz, .loop
	xor a
	ld [{ram(g, "wWildAlpha")}], a
""")
        n += 256
        hits += g.rd('wStringBuffer1')
    check('odds: about 1 in 64 off a nest', 14 <= hits <= 52, f'{hits}/{n}')


def case_level():
    g = nest_game(nest=False)

    def lvl(level, cap, fn='AlphaSpawnLevel', add=None):
        callasm(g, f'''	ld a, 1 << WILD_ALPHA_F
	ld [{ram(g, "wWildAlpha")}], a
	ld a, {level}
	ld [{ram(g, "wCurPartyLevel")}], a
	ld a, {cap}
	ld [{ram(g, "wLevelCap")}], a
''' + (f'\tld a, {add}\n' if add is not None else '') + far(g, fn) + f'''	xor a
	ld [{ram(g, "wWildAlpha")}], a
''')
        return g.rd('wCurPartyLevel')

    def spot(level, cap):  # ALPHA_PLUS + 5
        return lvl(level, cap, 'AlphaSpawnLevelBy', 5)
    cap0 = g.rd('wLevelCap')
    g.run_script('TestScript:\n\tsetevent EVENT_LEVELCAPS_ENABLED\n\tend\n')
    g.frames(30)
    gap, bonus = g.const('ALPHA_CAP_GAP'), g.const('ALPHA_LEVEL_BONUS')
    check('level: ALPHA_CAP_GAP 3, ALPHA_LEVEL_BONUS 2', (gap, bonus) == (3, 2), (gap, bonus))
    check('level: random: 3 under the cap', lvl(10, 20) == 17, lvl(10, 20))
    check('level: random: the spawn + 2 when higher', lvl(19, 20) == 21, lvl(19, 20))
    check('level: random: one past the cap: + 2', lvl(25, 20) == 27, lvl(25, 20))
    check('level: random: never past 100', lvl(99, 100) == 100, lvl(99, 100))
    check('level: spot: at the cap', spot(10, 20) == 20, spot(10, 20))
    check('level: spot: the spawn + 5 when higher', spot(18, 20) == 23, spot(18, 20))
    check('level: spot: never past 100', spot(97, 100) == 100, spot(97, 100))
    # caps off (wLevelCap 100): the cap they would set (GetWorldLevelCap)
    g.run_script(f'TestScript:\n\tclearevent EVENT_LEVELCAPS_ENABLED\n\tend\n')
    g.frames(30)
    callasm(g, far(g, 'GetWorldLevelCap') + f'\tld [{ram(g, "wScriptVar")}], a\n')
    world = g.rd('wScriptVar')
    check('level: caps off: the world cap is below 100', world < 100, world)
    check('level: caps off: random 3 under the world cap', lvl(10, 100) == world - 3, (lvl(10, 100), world))
    check('level: caps off: spot at the world cap', spot(10, 100) == world, (spot(10, 100), world))
    g.wr('wLevelCap', [cap0])


def battle_alpha(g, party, items=()):
    # the party first, indoors, then a fresh arrival: set_party takes long enough for a
    # spawn, the alpha too, to walk into the player and start its own battle
    if party:
        g.run_script('TestScript:\n\twarp CHERRYGROVE_POKECENTER_1F, 3, 5\n\tend\n')
        g.frames(300)
        g.set_party(party, items=items)
        warp(g)
    a = alphas_of(g)[0]
    # the map's other spawns go: one walking into the player would start its own battle
    for s in spawns(g):
        if s['obj'] != a['obj']:
            callasm(g, f'\tld a, {s["obj"]}\n' + far(g, 'RemoveWildSpawn'))
    g.wr('hLastTalked', [a['obj']])
    b, ad = g.sym['WildSpawnScript']
    g.wr('wOptions', [0x01 | SCENE_OFF])
    g.run_script(f'TestScript:\n\tdb farsjump_command\n\tdb {b}\n\tdw {ad}')
    for _ in range(600):
        g.frames(2)
        if g.in_battle():
            break
    return a


def case_catch():
    g = nest_game()
    g.clear_bag()
    bt.LIB.GB_set_rendering_disabled(g.gb, False)
    a = battle_alpha(g, [('SNORLAX', 50, None, ['TACKLE'])], items=[('MASTER_BALL', 1)])
    text, last = '', ''
    for i in range(3000):
        g.frames(1)
        t = g.screen_text()
        if t != last:
            text += t
            last = t
        if 'Fight' in t and 'Run' in t:
            break
        if i % 40 == 39:
            g.press('B', hold=2, after=2)
    check('battle: "It\'s an alpha!"', "an alpha!" in text, text[-200:])
    check('battle: wWildAlpha set', g.rd('wWildAlpha') & 1 == 1)
    check('battle: the alpha colors', g.rd('wWildMonColor') == g.const('MONCOLOR_ALPHA'), g.rd('wWildMonColor'))
    tm = g.sym['wTilemap'][1]
    check('battle: "α" on the enemy HUD', g.rd(tm + 20 * 1 + 2) == 0xc1, hex(g.rd(tm + 21)))
    check('battle: the spawn\'s level', g.rd('wEnemyMonLevel') == a['level'], (g.rd('wEnemyMonLevel'), a['level']))
    ev = sum(g.rd('wWildMonEVs', 6))
    check('battle: EVs x2 (tier 3)', ev > a['level'] * 3 * 1.4, ev)
    g.frames(60)
    Battle(g, [('item', 'MASTER_BALL', None)]).at_menu()
    for _ in range(1500):
        g.frames(4)
        if g.rd('wPartyCount') == 2 and not g.in_battle():
            break
        g.press('B', hold=2, after=2)
    flags = g.rd('wPartyMon2Flags') if 'wPartyMon2Flags' in g.sym.d else None
    check('caught: in the party', g.rd('wPartyCount') == 2)
    check('caught: MON_ALPHA_F', flags is not None and flags & 1, flags)
    check('caught: MONCOLOR_ALPHA', g.rd('wPartyMon2Color') & 0x7f == g.const('MONCOLOR_ALPHA'), g.rd('wPartyMon2Color'))
    for _ in range(60):
        g.frames(10)
        g.press('B', hold=2, after=4)
    check('caught: no drop', g.rd('wNumItems') == 0, g.rd('wNumItems'))
    check('after: wWildAlpha cleared', g.rd('wWildAlpha') == 0)


def beat(g, alpha):
    g.wr('wLevelCap', [100])
    if alpha:
        g.fought_alpha = battle_alpha(g, [('MEWTWO', 80, None, ['PSYCHIC_M'])])
    exp0 = int.from_bytes(bytes(g.rd('wPartyMon1Exp', 3)), 'big')
    r = Battle(g, [('move', 0)] * 3).run(end_presses=0)
    log = r[-1]['log']
    exp1 = int.from_bytes(bytes(g.rd('wPartyMon1Exp', 3)), 'big')
    return exp1 - exp0, log


def case_beat():
    g = nest_game()
    g.clear_bag()
    gained, log = beat(g, True)
    a = g.fought_alpha  # (battle_alpha places it again: its species and level may differ from the first)
    text = ''
    for _ in range(80):
        g.frames(10)
        text += g.screen_text()
        g.press('A', hold=2, after=6)
    check('beat: "The alpha dropped" a thing', 'The alpha dropped' in text, text[-300:])
    check('beat: put in the bag', 'put the' in text or 'Pocket' in text or 'pocket' in text, text[-300:])
    flat = ' '.join(text.split())
    # the screens are read while the text prints: a match must not run from a half-printed
    # line across to the next "alpha dropped"
    m = re.search(r'alpha dropped ((?:(?!alpha dropped).)+?)!', flat)
    check('beat: the drop text names the item put in the bag', bool(m) and f'put the {m.group(1)} in' in flat,
          flat[-300:])
    # Exp: the same species and level from a normal battle, x1.5
    g2 = nest_game(nest=False)
    sp_index = a['word'] & 0x3fff
    g2.set_party([('MEWTWO', 80, None, ['PSYCHIC_M'])])
    g2.wr('wLevelCap', [100])
    g2.wr('wWildLevel', [0])
    g2.run_script(f'TestScript:\n\tcallasm .c\n\tstartbattle\n\treloadmapafterbattle\n\tend\n.c\n'
                  f'\tld hl, {sp_index}\n\tcall {g2.sym["GetPokemonIDFromIndex"][1]}\n'
                  f'\tld [{ram(g2, "wTempWildMonSpecies")}], a\n\tld a, {a["level"]}\n'
                  f'\tld [{ram(g2, "wCurPartyLevel")}], a\n\tret\n')
    for _ in range(600):
        g2.frames(2)
        if g2.in_battle():
            break
    normal, _ = beat(g2, False)
    check('beat: Exp x1.5 against a normal one of the same level', normal and abs(gained / normal - 1.5) < 0.02,
          f'{gained} vs {normal}')


def case_drops():
    g = nest_game(nest=False)
    names = {}
    cnt = Counter()
    sp = g.const16('CHARMANDER')
    for _ in range(40):
        callasm(g, f"""	ld hl, {sp}
	call {g.sym["GetPokemonIDFromIndex"][1]}
	ld [{ram(g, "wWildAlphaSpecies")}], a
	ld hl, {ram(g, "wStringBuffer1")}
	ld c, 16
.loop
	push hl
	push bc
	ld a, 3
	ld [{ram(g, "wWildAlpha")}], a
""" + far(g, 'WildSpawnAlphaDrop') + f"""	pop bc
	pop hl
	ld a, [{ram(g, "wScriptVar")}]
	ld [hli], a
	dec c
	jr nz, .loop
""")
        for x in g.rd('wStringBuffer1', 16):
            cnt[x] += 1
    n = sum(cnt.values())

    def idx(item):
        callasm(g, f'\tld hl, {g.const16(item)}\n\tcall {g.sym["GetItemIDFromIndex"][1]}\n\tld [{ram(g, "wScriptVar")}], a\n')
        return g.rd('wScriptVar')
    tiers = {
        'common': ['CHARCOAL', 'HP_UP', 'PROTEIN', 'IRON', 'CALCIUM', 'ZINC', 'CARBOS', 'BIG_MUSHROOM', 'PEARL'],
        'uncommon': ['PP_UP', 'STAR_PIECE', 'BIG_PEARL', 'MINT'],
        'rare': ['RARE_CANDY', 'ABILITY_CAPSULE', 'LEFTOVERS', 'LIFE_ORB', 'FLAME_ORB', 'TOXIC_ORB',
                 'BLACK_SLUDGE', 'ROCKY_HELMET', 'FOCUS_SASH', 'EXPERT_BELT'],
        'veryrare': ['ABILITY_PATCH'],
    }
    ids = {t: {idx(i) for i in items} for t, items in tiers.items()}
    candies = {c: idx(c) for c in ('EXP_CANDY_S', 'EXP_CANDY_M', 'EXP_CANDY_L', 'EXP_CANDY_XL')}
    got = {t: sum(cnt[i] for i in s) for t, s in ids.items()}
    print('  drops:', n, got, {c: cnt[i] for c, i in candies.items()})
    check('drops: always one', cnt[0] == 0, cnt[0])
    charcoal = cnt[idx('CHARCOAL')]
    check('drops: Charmander\'s type item (Charcoal) about 20%', 0.13 < charcoal / n < 0.28, charcoal / n)
    check('drops: no other type item', cnt[idx('MYSTIC_WATER')] == 0 and cnt[idx('PINK_BOW')] == 0)
    check('drops: uncommon items about 28% (35% less the candies)', 0.2 < got['uncommon'] / n < 0.36, got['uncommon'] / n)
    check('drops: rare about 12%', 0.07 < got['rare'] / n < 0.18, got['rare'] / n)
    check('drops: very rare (Patch) about 1.5%', 0.003 < got['veryrare'] / n < 0.04, got['veryrare'] / n)
    check('drops: candies L and XL with 16+ badges (this save)', g.rd('wBadges') and cnt[candies['EXP_CANDY_L']] > 0
          and cnt[candies['EXP_CANDY_XL']] > 0 and cnt[candies['EXP_CANDY_S']] == 0, {c: cnt[i] for c, i in candies.items()})
    # no badges: S and M
    badges = g.rd('wBadges', 3)
    g.wr('wBadges', [0, 0, 0])
    small = Counter()
    for _ in range(6):
        callasm(g, f"""	ld hl, {ram(g, "wStringBuffer1")}
	ld c, 16
.loop
	push hl
	push bc
	ld a, 3
	ld [{ram(g, "wWildAlpha")}], a
""" + far(g, 'WildSpawnAlphaDrop') + f"""	pop bc
	pop hl
	ld a, [{ram(g, "wScriptVar")}]
	ld [hli], a
	dec c
	jr nz, .loop
""")
        small.update(g.rd('wStringBuffer1', 16))
    g.wr('wBadges', badges)
    check('drops: candies S and M with no badges', small[candies['EXP_CANDY_S']] > 0 and small[candies['EXP_CANDY_M']] > 0
          and small[candies['EXP_CANDY_L']] == 0, {c: small[i] for c, i in candies.items()})


def case_hard():
    g = nest_game(nest=False)
    for level, want in ((40, 40 * 4 - (40 * 4 >> 6)), (70, 252)):
        callasm(g, f'''	xor a
	ld [{ram(g, "wHardMode")}], a
	ld a, 1 << WILD_ALPHA_F
	ld [{ram(g, "wWildAlpha")}], a
	ld a, {level}
	ld [{ram(g, "wCurPartyLevel")}], a
''' + far(g, 'AlphaHardModeEVs') + f'''	xor a
	ld [{ram(g, "wWildAlpha")}], a
''')
        evs = g.rd('wWildMonEVs', 6)
        check(f'hard: level {level} alpha EVs all {want}', evs == [want] * 6, evs)


def main():
    cases = sys.argv[4:] or ['spawn', 'spots', 'spots2', 'odds', 'level', 'ai', 'catch', 'beat', 'drops', 'hard']
    for c in cases:
        try:
            globals()['case_' + c]()
        except Exception as e:
            import traceback
            traceback.print_exc()
            check(f'{c}: ran', False, repr(e))
    print(f'{sum(1 for r in RESULTS if r)}/{len(RESULTS)} passed')


main()
