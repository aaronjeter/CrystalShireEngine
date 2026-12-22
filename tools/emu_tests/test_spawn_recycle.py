"""Spawns left far behind are recycled (RecycleFarSpawn, wild_spawns.asm): while the map
has its cap, every WILD_SPAWN_TOPUP_STEPS (16) steps the spawn farthest from the player,
if it is more than WILD_SPAWN_RECYCLE_DISTANCE (12) steps away and off screen, is taken
away and a new one comes in near the player.

usage: test_spawn_recycle.py ROM SYM STATE [case ...]
"""
import sys
import test_spawns as S

check = S.check
ROW = (30, 41, 10)  # Route 29: x 30-41 on row y = 10 is open


def spawn_list(g):
    out = []
    for o in range(1, g.const('NUM_OBJECTS') - 1):
        b = S.addr(g, 'wMapObjects') + o * S.MOLEN
        if g.rd(b + 1) and g.rd(b + 8) == g.const('OBJECTTYPE_WILDSPAWN'):
            out.append({'obj': o, 'x': g.rd(b + 3) - 4, 'y': g.rd(b + 2) - 4, 'struct': g.rd(b)})
    return out


def dist(g, s):
    return max(abs(s['x'] - g.rd('wXCoord')), abs(s['y'] - g.rd('wYCoord')))


def step(g):
    """One step along the open row, back and forth."""
    x = g.rd('wXCoord')
    d = 'R' if x <= ROW[0] + 1 else 'L' if x >= ROW[1] - 1 else ('R' if (g.rd('wStepCount') // 6) % 2 else 'L')
    before = g.rd('wStepCount')
    for _ in range(3):
        g.press(d, hold=10, after=18)
        if g.rd('wStepCount') != before:
            return
        d = 'L' if d == 'R' else 'R'


def fill(g, cap=3):
    for _ in range(120):
        if len(spawn_list(g)) >= cap:
            return True
        step(g)
    return False


def send_away(g, s, dx):
    """Move spawn s dx columns from the player, with no object struct."""
    bk, ad = g.sym['DeleteObjectStruct']
    g.run_script(f'TestScript:\n\tcallasm TestCode\n\tend\nTestCode:\n\tld a, {s["obj"]}\n'
                 f'\trst $08\n\tdb ${bk:02x}\n\tdw ${ad:04x}\n\tret\n')
    g.frames(10)
    b = S.addr(g, 'wMapObjects') + s['obj'] * S.MOLEN
    g.wr(b + 3, g.rd('wXCoord') + dx + 4)
    g.wr(b + 2, g.rd('wYCoord') + 4)
    g.wr(b + 4, g.const('SPRITEMOVEDATA_STANDING_DOWN'))


def fresh():
    g = S.setup('ROUTE_29', 35, 10, follower=False)
    S.calm(g)
    return g


def case_recycle():
    g = fresh()
    check('Route 29 fills to its 3 spawns', fill(g), str(spawn_list(g)))
    far = spawn_list(g)
    for s in far:
        send_away(g, s, -22)
    spots = {s['obj']: (g.rd('wXCoord') - 22, g.rd('wYCoord')) for s in far}

    def still_far():
        return [s['obj'] for s in spawn_list(g) if spots.get(s['obj']) == (s['x'], s['y'])]
    gone_at = []
    for n in range(80):
        step(g)
        if len(still_far()) < len(spots) - len(gone_at):
            gone_at.append(n + 1)
        if not still_far():
            break
    for _ in range(16):  # the last replacement's search ends a few steps later
        if len(spawn_list(g)) >= 3:
            break
        step(g)
    now = spawn_list(g)
    check('every spawn left 22 steps behind is recycled', not still_far(),
          f'gone after steps {gone_at}; now {[(s["obj"], s["x"], s["y"], dist(g, s)) for s in now]}')
    check('one at a time, about every 16 steps', len(gone_at) == 3 and all(b - a >= 12 for a, b in zip(gone_at, gone_at[1:])),
          str(gone_at))
    # placed within the 16-step search area; the player may have walked on since
    check('the map is back at 3 spawns, all near the player (within 18)',
          len(now) == 3 and all(dist(g, s) <= 18 for s in now), str([(s['obj'], s['x'], s['y'], dist(g, s)) for s in now]))


def case_near_kept():
    """A spawn 10 steps away (off screen, inside the distance) stays."""
    g = fresh()
    check('Route 29 fills to its 3 spawns', fill(g), str(spawn_list(g)))
    s = spawn_list(g)[0]
    send_away(g, s, -10)
    b = S.addr(g, 'wMapObjects') + s['obj'] * S.MOLEN
    kept = True
    for _ in range(70):
        step(g)
        # keep it 10 columns away from the walking player
        g.wr(b + 3, g.rd('wXCoord') - 10 + 4)
        if not g.rd(b + 1):
            kept = False
            break
    check('a spawn 10 steps away is never recycled (70 steps)', kept, str(spawn_list(g)))


CASES = [case_recycle, case_near_kept]

if __name__ == '__main__':
    names = sys.argv[4:]
    for c in CASES:
        if not names or c.__name__ in names:
            c()
    bad = [x for x, ok in S.RESULTS if not ok]
    print(f'{len(S.RESULTS) - len(bad)}/{len(S.RESULTS)} passed')
    sys.exit(1 if bad else 0)
