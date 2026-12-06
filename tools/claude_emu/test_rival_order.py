"""Rival encounters met out of order: each encounter marks the earlier ones of the same rival
done (Silver: scenes and EVENT_RIVAL_BURNED_TOWER; Green and Wally: EVENT_FOUND_* flags), and
the Slowpoke Well doesn't switch on Silver's Azalea battle after a later one.

Each case warps onto the encounter's trigger tile and runs its script (by address), losing
the battle with one weak Pokemon (Green's and Wally's battles go on after a loss).

usage: test_rival_order.py ROM SYM STATE [case ...]
"""
import sys

from battle_test import Game
import test_region_travel as R

ROM, SYM, STATE = sys.argv[1:4]
ONLY = sys.argv[4:]
RESULTS = []

GREEN = ['EVENT_FOUND_ROUTE22_GREEN', 'EVENT_FOUND_PEWTER_CITY_GREEN', 'EVENT_FOUND_ROUTE10_GREEN',
         'EVENT_FOUND_SILPH_GREEN']
WALLY = ['EVENT_FOUND_ROUTE103_WALLY', 'EVENT_FOUND_DEWFORD_WALLY', 'EVENT_FOUND_MAUVILLE_WALLY',
         'EVENT_FOUND_NEW_MAUVILLE_WALLY', 'EVENT_FOUND_LILYCOVE_WALLY', 'EVENT_FOUND_VICTORY_ROAD_WALLY']


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def new(start='JOHTO'):
    g = Game(ROM, SYM, STATE)
    g.seed()
    g.set_party([('MAGIKARP', 2, None, ['SPLASH'])])
    for s in ('JOHTO', 'KANTO', 'HOENN'):
        R.set_flag(g, f'EVENT_START_{s}', s == start)
    for f in GREEN + WALLY:
        R.set_flag(g, f, False)
    g.wr('wStatusFlags', g.rd('wStatusFlags') | 1 << g.const('STATUSFLAGS_NO_WILD_ENCOUNTERS_F'))
    R.set_flag(g, 'EVENT_TRAVEL_PROF_CALLED', True)
    return g


def scene(g, mapname, value=None):
    name = 'w' + ''.join(p.capitalize() for p in mapname.split('_')) + 'SceneID'
    name = name.replace('1f', '1F')
    if value is not None:
        g.wr(name, value)
    return g.rd(name)


def run_script_at(g, mapname, x, y, label):
    R.warp(g, mapname, x, y)
    b, a = g.sym[label]
    g.run_script(f'\tdb farsjump_command\n\tdb ${b:02x}\n\tdw ${a:04x}\n')
    battled = False
    for _ in range(400):
        g.frames(15)
        if g.rd('wBattleMode'):
            battled = True
        if g.rd('wScriptRunning') == 0 and not g.rd('wBattleMode') and g.rd('wScriptMode') == 0:
            g.frames(30)
            if g.rd('wScriptRunning') == 0:
                break
        g.press('A', after=5)
    return battled


def case_green():
    g = new('KANTO')
    battled = run_script_at(g, 'ROUTE_10', 13, 20, 'Route10GreenEventScript1')
    on = [R.flag(g, f) for f in GREEN]
    check('Green on Route 10 first: Route 22 and Pewter marked done, Silph not', battled and on == [True, True, True, False], on)


def case_wally():
    g = new('HOENN')
    battled = run_script_at(g, 'LILYCOVE_CITY', 44, 28, 'LilycoveWallyStairsLeftScript')
    on = [R.flag(g, f) for f in WALLY]
    check('Wally at Lilycove first: the four earlier ones marked done, Evergrande not', battled and on == [True] * 5 + [False], on)


def case_burned_tower():
    for azalea_before, azalea_after, what in ((1, 0, 'its rival battle'), (2, 2, "Kurt's GS Ball scene")):
        g = new('KANTO')
        scene(g, 'CHERRYGROVE_CITY', 1)
        scene(g, 'AZALEA_TOWN', azalea_before)
        R.set_flag(g, 'EVENT_RIVAL_BURNED_TOWER', False)
        scene(g, 'BURNED_TOWER_1F', 1)  # SCENE_BURNEDTOWER1F_RIVAL_BATTLE
        battled = run_script_at(g, 'BURNED_TOWER_1F', 11, 9, 'BurnedTowerRivalBattleScript')
        got = (scene(g, 'CHERRYGROVE_CITY'), scene(g, 'AZALEA_TOWN'), R.flag(g, 'EVENT_RIVAL_BURNED_TOWER'))
        check(f'Silver at the Burned Tower with Azalea on {what}: Cherrygrove off, Azalea {azalea_after}',
              battled and got == (0, azalea_after, True), got)


def case_silver_pass():
    g = new('HOENN')
    scene(g, 'AZALEA_TOWN', 1)
    scene(g, 'GOLDENROD_UNDERGROUND_SWITCH_ROOM_ENTRANCES', 0)  # rival battle armed
    R.set_flag(g, 'EVENT_RIVAL_BURNED_TOWER', False)
    R.set_flag(g, 'EVENT_BEAT_RIVAL_SILVER_PASS', False)
    R.warp(g, 'SILVER_PASS', 23, 6)
    b, a = g.sym['SilverPassRivalScript']
    g.run_script(f'\tdb farsjump_command\n\tdb ${b:02x}\n\tdw ${a:04x}\n')
    for _ in range(200):
        g.frames(15)
        if g.rd('wBattleMode'):
            break
        g.press('A', after=5)
    got = (scene(g, 'AZALEA_TOWN'), R.flag(g, 'EVENT_RIVAL_BURNED_TOWER'),
           scene(g, 'GOLDENROD_UNDERGROUND_SWITCH_ROOM_ENTRANCES'))
    check('Silver in the Silver Pass first: Azalea, Burned Tower and Underground marked done',
          g.rd('wBattleMode') and got == (0, True, 1), got)


def case_burned_tower_after_later():
    """Silver met later first (Underground / Silver Pass): the Burned Tower still drops the
    player to the beasts' floor."""
    g = new('KANTO')
    R.set_flag(g, 'EVENT_RIVAL_BURNED_TOWER', True)
    R.set_flag(g, 'EVENT_HOLE_IN_BURNED_TOWER', False)
    scene(g, 'BURNED_TOWER_1F', 1)  # armed by meeting Eusine
    battled = run_script_at(g, 'BURNED_TOWER_1F', 11, 9, 'BurnedTowerRivalBattleScript')
    g.frames(120)
    b1f = (g.rd('wMapGroup'), g.rd('wMapNumber')) == (
        g.const('GROUP_BURNED_TOWER_B1F'), g.const('MAP_BURNED_TOWER_B1F'))
    check('Burned Tower after a later Silver battle: no battle, the floor collapses, B1F',
          not battled and R.flag(g, 'EVENT_HOLE_IN_BURNED_TOWER') and b1f,
          (battled, R.flag(g, 'EVENT_HOLE_IN_BURNED_TOWER'), g.rd('wMapGroup'), g.rd('wMapNumber')))


def case_slowpoke_well():
    for burned, want, what in ((False, 1, 'switches on'), (True, 0, 'stays off after the Burned Tower')):
        g = new('JOHTO')
        scene(g, 'AZALEA_TOWN', 0)
        R.set_flag(g, 'EVENT_RIVAL_BURNED_TOWER', burned)
        run_script_at(g, 'SLOWPOKE_WELL_B1F', 7, 7, 'TrainerGruntM1.Script')
        check(f"Slowpoke Well cleared: Azalea's rival battle {what}", scene(g, 'AZALEA_TOWN') == want,
              scene(g, 'AZALEA_TOWN'))


CASES = [case_green, case_wally, case_burned_tower, case_silver_pass, case_burned_tower_after_later, case_slowpoke_well]
for c in CASES:
    if not ONLY or c.__name__ in ONLY:
        c()
fails = [n for n, ok in RESULTS if not ok]
print(f'{len(RESULTS) - len(fails)}/{len(RESULTS)} passed')
sys.exit(1 if fails else 0)
