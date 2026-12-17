"""Overworld wild spawns (engine/overworld/wild_spawns.asm).

Warps to maps with wild Pokémon and reads the spawned map objects
(OBJECTTYPE_WILDSPAWN). For the battle cases, the player steps once and one
spawn is moved onto the tile just left (known to be walkable), standing still,
and its object struct is made (InitializeVisibleSprites); the player then turns
and walks into it, or presses A. The battle must have the spawn's level and
DVs, and the spawn must be gone after the player runs. The behavior cases put a
spawn with a given behavior 1-2 steps away in a straight line, facing the
player, and watch it.

usage: test_spawns.py ROM SYM STATE
"""
import sys
import ctypes as C
from gb import LIB
from harness import H, warp_script, at_menu
from battle_test import assemble_block, SCRIPT_ORG

ROM, SYM, STATE = sys.argv[1:4]
MOLEN = 16
OLEN = 0x28
FOLLOWER_OFF = 1 << 1
NUZLOCKE_ON = 1 << 4
OPP = {'U': 'D', 'D': 'U', 'L': 'R', 'R': 'L'}
RESULTS = []


class G(H):
    def _addr(self, a):
        # numeric WRAMX addresses here (map objects, object structs) are in bank 1
        bank, addr = super()._addr(a)
        if bank is None and 0xD000 <= addr < 0xE000:
            bank = 1
        return bank, addr

    def const(self, expr):
        return assemble_block(f'\tdb {expr}', 0, SCRIPT_ORG)[0]


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def addr(g, name):
    return g.sym[name][1]


def spawns(g):
    """The spawn map objects: dicts with obj, struct, sprite, x, y, dvs, lvl, species index."""
    mo = addr(g, 'wMapObjects')
    wild = g.const('OBJECTTYPE_WILDSPAWN')
    out = []
    for i in range(1, 16):
        m = g.rd(mo + i * MOLEN, MOLEN)
        if m[1] and m[8] == wild:
            slot = m[1] - g.const('SPRITE_MON_1')
            sp = g.rd(f'wMonSpriteSpecies+{slot * 2}', 2)
            out.append(dict(obj=i, struct=m[0], sprite=m[1], y=m[2] - 4, x=m[3] - 4, dvs=(m[10], m[11]),
                            lvl=m[14], species=sp[0] | sp[1] << 8))
    return out


def setup(mapc, x, y, follower=True, state=STATE):
    g = G(ROM, None, SYM)
    g.load(state)
    # the boot save has 4+ badges: without this the professor's travel call
    # interrupts the walk on routes
    g.run_script('\tsetevent EVENT_TRAVEL_PROF_CALLED\n\tend')
    g.frames(20)
    o = g.rd('wOptions2') & ~FOLLOWER_OFF
    g.wr('wOptions2', o if follower else o | FOLLOWER_OFF)
    g.run_script(warp_script(mapc, x, y))
    for _ in range(50):
        g.frames(4)
        calm(g)
    for _ in range(4):
        g.press('B', after=10)
    g.wr('wRepelEffect', 250)  # no grass encounters while testing
    calm(g)
    return g


def calm(g):
    """Every spawn a plain wanderer, so none comes after the player on its own."""
    f1 = g.const('OBJECT_FLAGS1')
    for t in spawns(g):
        b = addr(g, 'wMapObjects') + t['obj'] * MOLEN
        g.wr(b + 15, 0)
        g.wr(b + 9, 0)
        if t['struct'] != 255:
            st = addr(g, 'wObjectStructs') + t['struct'] * OLEN + f1
            g.wr(st, g.rd(st) & ~1)


def free_spawn(g):
    """A spawn without an object struct, to be moved: an off-screen one, or one whose
    struct is deleted first (spawns are placed near the player, often on screen)."""
    off = [s for s in spawns(g) if s['struct'] == 255]
    if off:
        return off[0]
    t = spawns(g)[0]
    bk, ad = g.sym['DeleteObjectStruct']
    g.run_script(f'TestScript:\n\tcallasm TestCode\n\tend\nTestCode:\n\tld a, {t["obj"]}\n'
                 f'\trst $08\n\tdb ${bk:02x}\n\tdw ${ad:04x}\n\tret\n')
    g.frames(20)
    g.wr(addr(g, 'wObjectMasks') + t['obj'], 0)
    t['struct'] = 255
    return t


def place_next(g, shiny=False):
    """Step once; move an off-screen spawn onto the tile left behind, standing still, and
    make its object struct. Returns (spawn, the direction to face it)."""
    for d in 'DURL':
        p = (g.rd('wXCoord'), g.rd('wYCoord'))
        g.press(d, hold=10, after=24)
        if (g.rd('wXCoord'), g.rd('wYCoord')) != p:
            break
    t = free_spawn(g)
    b = addr(g, 'wMapObjects') + t['obj'] * MOLEN
    g.wr(b + 2, p[1] + 4)
    g.wr(b + 3, p[0] + 4)
    g.wr(b + 4, g.const('SPRITEMOVEDATA_STANDING_DOWN'))
    if shiny:
        slot = t['sprite'] - g.const('SPRITE_MON_1')
        a = f'wMonSpriteSpecies+{slot * 2 + 1}'
        g.wr(a, g.rd(a) | 0x80)
        g.wr(b + 11, 0xff)
        t['dvs'] = (t['dvs'][0], 0xff)
    bk, ad = g.sym['InitializeVisibleSprites']
    g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb ${bk:02x}\n\tdw ${ad:04x}\n\tend')
    g.frames(60)
    return t, OPP[d]


def to_battle_menu(g):
    for _ in range(300):
        g.frames(5)
        if g.rd('wBattleMode') and at_menu(g):
            g.frames(40)
            return True
        g.press('B', hold=2, after=3)
    return False


def run_away(g):
    g.wr('wEnemyMonAbility', 0)  # (a Shadow Tag spawn can't be run from)
    g.press('R', hold=2, after=10)
    g.press('D', hold=2, after=10)
    g.press('A', hold=2, after=10)
    for _ in range(200):
        g.frames(5)
        if not g.rd('wBattleMode'):
            break
        g.press('B', hold=2, after=3)
    g.frames(120)


def case_battle(mapc, x, y, how, shiny=False):
    g = setup(mapc, x, y, follower=False)
    t, d = place_next(g, shiny)
    if how == 'A':
        g.press(d, hold=2, after=16)
        g.press('A', hold=2, after=10)
    else:
        g.press(d, hold=10, after=10)
    label = f'{mapc} {how}' + (' shiny' if shiny else '')
    if not to_battle_menu(g):
        check(f'{label}: battle starts', False)
        return
    dv = tuple(g.rd('wEnemyMonDVs', 2))
    lvl = g.rd('wEnemyMonLevel')
    # a shiny spawn is shiny in battle (MON_SHINY_F) and gets a new spd/spc DV byte
    same = dv[0] == t['dvs'][0] and bool(g.rd('wEnemyAbilitySlot') & 0x80) if shiny else dv == t['dvs']
    check(f'{label}: battle has the spawn\'s DVs and level', same and lvl == t['lvl'],
          f'spawn {t["dvs"]} L{t["lvl"]}, battle {dv} L{lvl}')
    run_away(g)
    # the slot is empty, or a new spawn has already taken it (other DVs)
    m = g.rd(addr(g, 'wMapObjects') + t['obj'] * MOLEN, 12)
    check(f'{label}: spawn removed after the battle',
          (m[1] == 0 or (m[10], m[11]) != tuple(t['dvs'])) and g.rd('wWildSpawnBattle') == 0,
          f'slot {list(m)}, {len(spawns(g))} left')


def case_counts():
    # Union Cave 1F: 9 objects near the entrance, so 3 spawns fill the object structs;
    # Ilex Forest: 14 objects, so 2 spawns (1 before NUM_OBJECTS went from 16 to 20)
    for mapc, x, y, want in (('ROUTE_29', 20, 10, 3), ('UNION_CAVE_1F', 5, 19, 3), ('ICE_PATH_1F', 4, 18, 5),
                             ('ROUTE_101', 10, 10, 3), ('ILEX_FOREST', 3, 40, 2), ('ROUTE_30', 7, 30, 3),
                             ('NEW_BARK_TOWN', 10, 10, 0)):
        g = setup(mapc, x, y)
        s = spawns(g)
        check(f'{mapc}: {want} spawn(s)', len(s) == want, str([(d['x'], d['y'], d['species']) for d in s]))
        # spawns sharing a sprite slot look alike: a shiny slot only holds shinies
        same = all((d['species'] >> 15) == (d['dvs'][1] == 0xff) for d in s)
        check(f'{mapc}: every spawn matches its sprite slot (shiny or not)', same)


def case_nuzlocke():
    g = setup('ROUTE_29', 20, 10, follower=False)
    g.wr('wOptions2', g.rd('wOptions2') | NUZLOCKE_ON)
    a0 = list(g.rd('wNuzlockeAreaFlags', 12))
    t, d = place_next(g)
    g.press(d, hold=10, after=10)
    to_battle_menu(g)
    enc = g.rd('wNuzlockeEncounter')
    check('Nuzlocke: a spawn is the area\'s catchable encounter', enc == g.const('NUZLOCKE_CATCHABLE') and
          list(g.rd('wNuzlockeAreaFlags', 12)) != a0, f'enc={enc}')


def step_after_search(g):
    """The spot search for a respawn runs in the frames after the counting step; the spawn
    comes in on the next step once it's done (wSpawnSearching = SPAWN_SEARCH_DONE)."""
    for _ in range(30):
        if g.rd('wSpawnSearching') == 2:
            break
        g.frames(10)
    done = g.rd('wSpawnSearching') == 2
    for dd in 'LRUD':
        p = (g.rd('wXCoord'), g.rd('wYCoord'))
        g.press(dd, hold=10, after=24)
        if (g.rd('wXCoord'), g.rd('wYCoord')) != p:
            break
    return done


def case_topup():
    """Until a map has been full, a spawn comes in every WILD_SPAWN_TOPUP_STEPS steps."""
    g = setup('ROUTE_29', 20, 10, follower=False)
    t, d = place_next(g)
    g.press(d, hold=10, after=10)
    to_battle_menu(g)
    run_away(g)
    left = [x['obj'] for x in spawns(g)]
    g.wr('wWildSpawnSteps', 15)  # not filled yet, WILD_SPAWN_TOPUP_STEPS - 1
    for dd in 'LRUD':
        p = (g.rd('wXCoord'), g.rd('wYCoord'))
        g.press(dd, hold=10, after=24)
        if (g.rd('wXCoord'), g.rd('wYCoord')) != p:
            break
    check('top-up: the spot search ends in the frames after the step', step_after_search(g))
    for _ in range(12):
        new = [x for x in spawns(g) if x['obj'] not in left]
        if new:
            break
        g.frames(10)
    check('top-up: a map not yet full gets a spawn after the shorter step count', len(new) == 1,
          f'{len(spawns(g))} spawns, filled bit {g.rd("wWildSpawnSteps") >> 7}')


def case_static_wanderer():
    """A map's own Pokémon with SPRITEMOVEDATA_WILDSPAWN (Route 29's Eevee): it gets its
    behavior, wanders, and walking into it starts its own battle script."""
    g = setup('ROUTE_29', 49, 4, follower=False)  # on screen, a few tiles from the Eevee
    mo = addr(g, 'wMapObjects')
    obj = [i for i in range(1, 15) if g.rd(mo + i * MOLEN + 4) == g.const('SPRITEMOVEDATA_WILDSPAWN')
           and g.rd(mo + i * MOLEN + 8) == g.const('OBJECTTYPE_SCRIPT')]
    check('static wanderer: Route 29 has one', len(obj) == 1, str(obj))
    if not obj:
        return
    b = mo + obj[0] * MOLEN
    g.wr(b + 15, 0)  # a plain wanderer
    g.wr(b + 9, 0)
    p0 = (g.rd(b + 3), g.rd(b + 2))
    moved = False
    for _ in range(60):
        g.frames(10)
        moved |= (g.rd(b + 3), g.rd(b + 2)) != p0
    check('static wanderer: moves around', moved, f'state {g.rd(b + 15)}')
    g = setup('ROUTE_29', 52, 1, follower=False)
    mo = addr(g, 'wMapObjects')
    b = mo + obj[0] * MOLEN
    bk, ad = g.sym['DeleteObjectStruct']
    g.run_script(f'TestScript:\n\tcallasm TestCode\n\tend\nTestCode:\n\tld a, {obj[0]}\n'
                 f'\trst $08\n\tdb ${bk:02x}\n\tdw ${ad:04x}\n\tret\n')
    g.frames(20)
    g.wr(addr(g, 'wObjectMasks') + obj[0], 0)
    px, py = g.rd('wXCoord'), g.rd('wYCoord')
    g.wr(b + 2, py + 1 + 4)
    g.wr(b + 3, px + 4)
    bk, ad = g.sym['InitializeVisibleSprites']
    g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb ${bk:02x}\n\tdw ${ad:04x}\n\tend')
    g.frames(2)
    g.press('D', hold=10, after=10)
    check('static wanderer: walking into it starts its battle', to_battle_menu(g) and
          g.rd('wWildSpawnBattle') == 0)
    run_away(g)
    check('static wanderer: gone after the battle', g.rd(b + 1) == 0 or g.rd(addr(g, 'wObjectMasks') + obj[0]) != 0)


def case_zzz():
    """A sleepy spawn shows a "Zzz" once when the player comes within WILD_SPAWN_ZZZ_RANGE."""
    g = setup('ROUTE_29', 20, 10, follower=False)
    t, d = place_line(g, SLEEPY, dist=3)
    st = addr(g, 'wObjectStructs')
    f1, ef = g.const('OBJECT_FLAGS1'), g.const('EMOTE_OBJECT_F')
    seen = []
    for _ in range(400):
        g.frames(1)
        seen.append(any(g.rd(st + i * OLEN) and g.rd(st + i * OLEN + f1) >> ef & 1 for i in range(13)))
    shows = sum(1 for a, b in zip([False] + seen, seen) if b and not a)
    check('sleepy: shows its "Zzz" once when the player is near, then it goes away',
          shows == 1 and not seen[-1], f'{shows} times, {sum(seen)} frames')


def case_continue():
    g = setup('ROUTE_29', 20, 10)
    n = len(spawns(g))
    before = {(d['obj'], d['dvs']) for d in spawns(g)}
    g.press('START', after=40)
    for _ in range(9):  # Save: found by its description
        if 'Save your' in g.screen_text():
            break
        g.press('D', after=12)
    g.press('A', after=60)
    for _ in range(12):
        g.press('A', after=60)
    g.frames(200)
    size = C.c_size_t()
    bank = C.c_uint16()
    p = LIB.GB_get_direct_access(g.gb, 2, C.byref(size), C.byref(bank))
    sav = '/tmp/test_spawns.sav'
    open(sav, 'wb').write(bytes((C.c_uint8 * size.value).from_address(p)))
    g2 = G(ROM, sav, SYM)
    g2.frames(400)
    for _ in range(14):
        g2.press('A', after=50)
    g2.frames(200)
    same_map = (g2.rd('wMapGroup'), g2.rd('wMapNumber')) == (g.rd('wMapGroup'), g.rd('wMapNumber'))
    after = spawns(g2)
    check('Continue: the saved spawns are replaced by new ones', n > 0 and same_map and len(after) > 0 and
          not before & {(d['obj'], d['dvs']) for d in after}, f'{n} before saving, {len(after)} after')
    ok = True
    for d in after:  # each new spawn has a sprite slot with its species
        ok &= d['species'] & 0x7fff != 0
    check('Continue: the new spawns have their species', ok)


DIRV = {'D': 0, 'U': 1, 'L': 2, 'R': 3}
(WANDERER, SKITTISH, AGGRESSIVE, SLEEPY, CURIOUS, TERRITORIAL, PACER, LAZY, MIMIC,
 HIT_AND_RUN, HIDER, TELEPORTER, BURROWER) = range(13)
ACTIVE, ONCE, ALT = 1 << 4, 1 << 5, 1 << 6
TIMID = 1 << 5


def place_line(g, temper, dist=2, mods=0):
    """Walk `dist` steps in a line; put a spawn with behavior `temper` and modifiers
    `mods` on the start tile, facing the player. Returns (spawn, the direction walked)."""
    for d in 'LRUD':
        p = (g.rd('wXCoord'), g.rd('wYCoord'))
        n = 0
        for _ in range(dist):
            q = (g.rd('wXCoord'), g.rd('wYCoord'))
            g.press(d, hold=10, after=24)
            if (g.rd('wXCoord'), g.rd('wYCoord')) != q:
                n += 1
        if n == dist:
            break
        for _ in range(n):
            g.press(OPP[d], hold=10, after=24)
    t = free_spawn(g)
    b = addr(g, 'wMapObjects') + t['obj'] * MOLEN
    g.wr(b + 2, p[1] + 4)
    g.wr(b + 3, p[0] + 4)
    g.wr(b + 15, temper)  # MAPOBJECT_SPAWN_STATE
    g.wr(b + 9, mods)  # MAPOBJECT_SPAWN_MODS
    bk, ad = g.sym['InitializeVisibleSprites']
    g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb ${bk:02x}\n\tdw ${ad:04x}\n\tend')
    for _ in range(120):  # turn it toward the player as soon as its struct exists
        g.frames(1)
        if 0 < g.rd(b) < 13:
            break
    t['st'] = addr(g, 'wObjectStructs') + g.rd(b) * OLEN
    t['b'] = b
    t['home'] = (p[0] + 4, p[1] + 4)
    g.wr(t['st'] + 8, DIRV[d] << 2)  # OBJECT_DIRECTION
    g.frames(30)
    return t, d


def pos(g, t):
    return g.rd(t['st'] + 0x10) - 4, g.rd(t['st'] + 0x11) - 4


def manhattan(g, t):
    x, y = pos(g, t)
    return abs(x - g.rd('wXCoord')) + abs(y - g.rd('wYCoord'))


def watch(g, frames):
    """Run up to `frames` frames; True if a battle started."""
    for _ in range(frames // 10):
        g.frames(10)
        if g.rd('wBattleMode'):
            return True
    return False


def case_behaviors():
    # it may wander out of line before it sees the player: up to 3 tries
    for i in range(3):
        g = setup('ROUTE_29', 20, 10, follower=False)
        g.frames(i * 37)
        g.wr('wRepelEffect', 0)
        t, d = place_line(g, AGGRESSIVE)
        charged = watch(g, 1500)
        if charged:
            break
    check('aggressive: sees the player in line and charges into a battle', charged)
    g = setup('ROUTE_29', 20, 10, follower=False)
    t, d = place_line(g, AGGRESSIVE)
    charging = False
    for _ in range(60):  # it may still wander into the player: only charging counts
        g.frames(10)
        if g.rd('wBattleMode'):
            break
        charging |= bool(g.rd(t['b'] + 15) & ACTIVE) or g.rd('wWildSpawnSpotted') != 0
    check('aggressive weaker than the lead, with a Repel: never charges', not charging)
    g = setup('ROUTE_29', 20, 10, follower=False)
    t, d = place_line(g, SLEEPY)
    p0 = pos(g, t)
    check('sleepy: still while the player is 2 steps away', not watch(g, 400) and pos(g, t) == p0)
    g.press(OPP[d], hold=10, after=24)
    woke = False
    for _ in range(30):  # once awake it may walk into the player at once
        g.frames(10)
        if g.rd('wBattleMode'):
            break
        woke |= g.rd(t['b'] + 15) & ACTIVE != 0
    check('sleepy: wakes up when the player is next to it', woke)
    for i in range(3):  # it may be boxed in where it's put: up to 3 tries
        g = setup('ROUTE_29', 20, 10, follower=False)
        g.frames(i * 29)
        t, d = place_line(g, SKITTISH)
        m0 = manhattan(g, t)
        fled = not watch(g, 800) and manhattan(g, t) > m0
        if fled:
            break
    check('skittish: moves away from the player', fled, f'{m0} -> {manhattan(g, t)}')
    g = setup('ROUTE_29', 20, 10, follower=False)
    t, d = place_line(g, WANDERER, dist=1)
    check('wanderer next to the player: walks into them (a battle)', watch(g, 4000))
    case_new_behaviors()


def fresh(behavior, dist=2, mods=0):
    g = setup('ROUTE_29', 20, 10, follower=False)
    g.wr('wRepelEffect', 0)
    t, d = place_line(g, behavior, dist, mods)
    return g, t, d


def state(g, t):
    return g.rd(t['b'] + 15)


def case_new_behaviors():
    g, t, d = fresh(AGGRESSIVE, mods=TIMID)
    check('aggressive, Timid: notices the player but never starts the battle',
          not watch(g, 1500) and state(g, t) & ACTIVE)
    g, t, d = fresh(CURIOUS, dist=3)
    g.frames(60)
    near = []
    for _ in range(60):
        g.frames(10)
        if g.rd('wBattleMode'):
            break
        near.append(manhattan(g, t))
    check('curious: notices the player and comes over', state(g, t) & (ACTIVE | ONCE) == ACTIVE | ONCE and
          (g.rd('wBattleMode') or min(near) <= 3), str(near[-5:]))
    g, t, d = fresh(TERRITORIAL)
    check('territorial: chases the player near its home into a battle', watch(g, 1500))
    g, t, d = fresh(PACER, dist=4)
    x0, y0 = pos(g, t)
    ps = set()
    for _ in range(80):
        g.frames(10)
        ps.add(pos(g, t))
    near = all(max(abs(p[0] - x0), abs(p[1] - y0)) <= 2 for p in ps)
    check('pacer: paces about, at most 2 from its spot',
          len(ps) > 1 and near, str(sorted(ps)))
    g, t, d = fresh(HIT_AND_RUN)
    backed = battle = False
    for _ in range(300):
        g.frames(10)
        if g.rd('wBattleMode'):
            battle = True
            break
        backed |= bool(state(g, t) & ALT)
    check('hit and run: dashes in, backs off or starts the battle', battle or backed)
    g, t, d = fresh(HIDER, dist=4)
    f1 = g.const('OBJECT_FLAGS1')
    hidden = g.rd(t['st'] + f1) & 1
    for _ in range(3):
        g.press(OPP[d], hold=10, after=24)
    g.frames(90)
    check('hider: unseen until the player comes close, then shows itself',
          hidden and state(g, t) & ACTIVE and not g.rd(t['st'] + f1) & 1)
    for kind, name, far in ((TELEPORTER, 'teleporter', None), (BURROWER, 'burrower', 5)):
        g, t, d = fresh(kind)
        b = t['b']
        p0 = t['home']
        for _ in range(40):
            g.frames(10)
            if (g.rd(b + 3), g.rd(b + 2)) != p0:
                break
        p1 = (g.rd(b + 3), g.rd(b + 2))
        moved = p1 != p0 and state(g, t) & ONCE
        if far:
            moved = moved and max(abs(p1[0] - p0[0]), abs(p1[1] - p0[1])) <= far
        check(f'{name}: moves to a new spot when the player comes close', moved, f'{p0} -> {p1}')


def case_move_script():
    """WildSpawnMoveScript (burrowers and teleporters) brings back the spawn itself
    (appear LAST_TALKED), not map object LAST_TALKED: with a sprite left in the bytes
    that object would be read from, no other object comes up."""
    g = setup('UNION_CAVE_1F', 10, 12, follower=False)
    g.wr('wRepelEffect', 0)
    t, d = place_line(g, 0, 2, 0)
    fe = addr(g, 'wMapObjects') + (-2 & 0xff) * MOLEN - 0x2000  # its echo RAM address
    g.wr(fe, [0xff, 5, 16, 14, 2, 0, 0, 0, 0, 0, 0, 0, 0xff, 0xff, 0, 0])
    g.wr('wObjectMasks+254', 0x5a)
    bk, ad = g.sym['WildSpawnMoveScript']
    g.wr('hLastTalked', t['obj'])
    g.run_script(f'\tdb farsjump_command\n\tdb {bk}\n\tdw {ad}\n\tend')
    g.frames(60)
    base, idx = addr(g, 'wObjectStructs'), g.const('OBJECT_MAP_OBJECT_INDEX')
    stray = [g.rd(base + i * OLEN + idx) for i in range(1, 13)
             if g.rd(base + i * OLEN) and g.rd(base + i * OLEN + idx) == 254]
    check('burrow/teleport move: no stray object, the mask byte past the table untouched',
          not stray and g.rd('wObjectMasks+254') == 0x5a, f'{stray} {g.rd("wObjectMasks+254"):#x}')


def case_respawn():
    """Every WILD_SPAWN_RESPAWN_STEPS steps a map below the cap gets a new spawn, off
    screen, in the freed sprite slot."""
    g = setup('ROUTE_29', 20, 10, follower=False)
    t, d = place_next(g)
    g.press(d, hold=10, after=10)
    to_battle_menu(g)
    run_away(g)
    left = [x['obj'] for x in spawns(g)]
    steps = g.rd('wWildSpawnSteps')
    # full since arrival (WILD_SPAWN_FILLED_F): no top-up after WILD_SPAWN_TOPUP_STEPS
    g.wr('wWildSpawnSteps', 0x80 | 15)
    for dd in 'LRUD':
        p = (g.rd('wXCoord'), g.rd('wYCoord'))
        g.press(dd, hold=10, after=60)
        if (g.rd('wXCoord'), g.rd('wYCoord')) != p:
            break
    check('respawn: a map that was full waits the full step count', steps & 0x80 and
          len(spawns(g)) == len(left), f'steps {steps:02x}, {len(spawns(g))} spawns')
    left = [x['obj'] for x in spawns(g)]
    g.wr('wWildSpawnSteps', 0x80 | 63)  # WILD_SPAWN_RESPAWN_STEPS - 1
    for dd in 'LRUD':
        p = (g.rd('wXCoord'), g.rd('wYCoord'))
        g.press(dd, hold=10, after=24)
        if (g.rd('wXCoord'), g.rd('wYCoord')) != p:
            break
    check('respawn: the spot search ends in the frames after the step', step_after_search(g))
    # (how many spawns are left after the battle depends on the spawn rolls)
    for _ in range(12):  # the respawn comes in when the next step's done
        now = spawns(g)
        new = [x for x in now if x['obj'] not in left]
        if new:
            break
        g.frames(10)
    px, py = g.rd('wXCoord'), g.rd('wYCoord')
    # another spawn can come in during the same wait (the emulator's clock follows the
    # host's, so the spot searches' timing varies): at least one new spawn, one of them in
    # the freed sprite slot, every new one off screen
    check('respawn: a new spawn after the step count, off screen, in the freed sprite slot',
          new and any(x['sprite'] == t['sprite'] for x in new) and
          all(max(abs(x['x'] - px), abs(x['y'] - py)) >= 6 for x in new), str(new))


def main():
    case_counts()
    for mapc, x, y in (('ROUTE_29', 20, 10), ('UNION_CAVE_1F', 5, 19), ('ROUTE_101', 10, 10)):
        case_battle(mapc, x, y, 'bump')
        case_battle(mapc, x, y, 'A')
    case_battle('ROUTE_29', 20, 10, 'bump', shiny=True)
    case_behaviors()
    case_move_script()
    case_respawn()
    case_topup()
    case_static_wanderer()
    case_zzz()
    case_nuzlocke()
    case_continue()
    bad = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(bad)}/{len(RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
