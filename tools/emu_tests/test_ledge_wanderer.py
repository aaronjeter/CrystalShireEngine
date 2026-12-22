"""A wandering Pokemon on a side-wall tile can step off it (CanObjectLeaveTile
reads the object's walking direction). Mt. Mortar 1F Outside's row y = 12 is
COLL_UP_WALL: a spawn put there must move away, and never leave it upward.

usage: test_ledge_wanderer.py ROM SYM STATE
"""
import sys
import test_spawns as S
from harness import warp_script

check = S.check
SPOT = (10, 12)


def arrive(g, x, y):
    """Warp there and take the map's own Magmar away (Aggressive: it charges a player it sees)."""
    g.run_script(warp_script('MOUNT_MORTAR_1F_OUTSIDE', x, y))
    g.frames(40)
    g.run_script('\tdisappear 4\n\tend')  # MOUNTMORTAR1FOUTSIDE_MAGMAR
    g.frames(120)


def main():
    g = S.setup('MOUNT_MORTAR_1F_OUTSIDE', 17, 32, follower=False)
    arrive(g, *SPOT)
    coll = g.rd('wPlayerTileCollision')
    check(f'{SPOT} is a COLL_UP_WALL tile', coll == g.const('COLL_UP_WALL'), hex(coll))
    arrive(g, 14, 16)
    S.calm(g)
    t = S.free_spawn(g)
    b = S.addr(g, 'wMapObjects') + t['obj'] * S.MOLEN
    g.wr(b + 2, SPOT[1] + 4)
    g.wr(b + 3, SPOT[0] + 4)
    g.wr(b + 15, 0)  # MAPOBJECT_SPAWN_STATE: a plain wanderer
    g.wr(b + 9, 0)
    bk, ad = g.sym['InitializeVisibleSprites']
    g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb ${bk:02x}\n\tdw ${ad:04x}\n\tend')
    for _ in range(120):
        g.frames(1)
        if 0 < g.rd(b) < 20:
            break
    t['st'] = S.addr(g, 'wObjectStructs') + g.rd(b) * S.OLEN
    seen = set()
    for _ in range(60):  # every frame at first: it can step off quickly
        g.frames(1)
        p = S.pos(g, t)
        if min(p) >= 0:
            seen.add(p)
    for _ in range(240):  # 40 seconds
        g.frames(10)
        if g.rd('wBattleMode'):
            break
        seen.add(S.pos(g, t))
    check(f'the spawn is seen on {SPOT}', SPOT in seen, str(sorted(seen)))
    check('it steps off the wall tile', len(seen) > 1, str(sorted(seen)))
    check('never upward through the wall', all(y >= SPOT[1] for _, y in seen), str(sorted(seen)))
    bad = [x for x, ok in S.RESULTS if not ok]
    print(f'{len(S.RESULTS) - len(bad)}/{len(S.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
