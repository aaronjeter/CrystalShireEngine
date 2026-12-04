"""Silver League, Will's room: on a rematch run the door behind Will is closed again when the
entrance locks, so Will can't be skipped.

    python3 test_silver_league_door.py ROM SYM STATE
"""
import sys
from battle_test import Game
from harness import warp_script
from test_region_travel import flag, set_flag

ROM, SYM, STATE = sys.argv[1:4]
results = []


def check(name, ok, info=''):
    ok = bool(ok)
    results.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''))


def enter(beaten):
    """Enter Will's room from the lobby door with EVENT_BEAT_ELITE_4_WILL as given, let the
    entrance lock, then walk to the door behind Will and push against it."""
    g = Game(ROM, SYM, STATE)
    if beaten:
        set_flag(g, 'EVENT_BEAT_ELITE_4_WILL')
    g.run_script(warp_script('SILVER_LEAGUE_WILLS_ROOM', 5, 17))
    g.frames(200)
    g.press('U', hold=20, after=300)  # onto the trigger: the entrance locks
    cleared = not flag(g, 'EVENT_BEAT_ELITE_4_WILL')
    g.press('L', hold=20, after=20)
    for _ in range(16):
        g.press('U', hold=20, after=10)
    g.frames(120)
    return g, cleared


def main():
    here = None
    for beaten in (False, True):
        g, cleared = enter(beaten)
        group, number = g.rd('wMapGroup'), g.rd('wMapNumber')
        if here is None:
            here = (group, number)
        what = 'after beating Will on the last run' if beaten else 'first run'
        check(f'{what}: the door behind Will is closed (still in his room, in front of the door)',
              (group, number) == here and cleared and g.rd('wYCoord') == 3, f'map {group}:{number} y {g.rd("wYCoord")}')
    print(f'{sum(results)}/{len(results)} passed')
    sys.exit(0 if all(results) else 1)


if __name__ == '__main__':
    main()
