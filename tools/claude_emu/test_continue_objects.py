"""Continue refreshes the map's own objects from the ROM (RefreshObjectEvents): a save
made with an older build keeps script pointers a rebuilt ROM may have moved (an item
ball then read garbage: "found HM27", then a freeze). Saved places are kept, and wild
spawns aren't touched.

usage: test_continue_objects.py ROM SYM STATE
"""
import sys
import test_facility as T
from test_pack_repair import save_and_continue

ROM, SYM, STATE = sys.argv[1:4]
check = T.check
SIZE = 16  # MAPOBJECT_LENGTH


def objects(g):
    base = g.sym['wMapObjects'][1]
    return {i: g.rd(base + SIZE * i, SIZE) for i in range(1, g.const('NUM_OBJECTS'))}


def case_follower():
    """The following Pokemon's script address, as a build with other code before
    FollowerScript left it in the save: talking to the follower ran garbage."""
    g = T.G(ROM, None, SYM)
    g.load(STATE)
    g.frames(30)
    g.run_script('TestScript:\n\twarp ROUTE_29, 48, 5\n\tend\n')
    g.frames(300)
    n = g.const('FOLLOWER_OBJECT')
    base = g.sym['wMapObjects'][1] + SIZE * n
    script = g.sym['FollowerScript'][1]
    o = objects(g)[n]
    check('a Pokemon follows on Route 29', o[1] == g.const('SPRITE_FOLLOWER') and o[10] | o[11] << 8 == script, o)
    g.wr(base + 10, [(script - 0x11) & 0xff, (script - 0x11) >> 8])
    g2 = save_and_continue(g)
    o2 = objects(g2)[n]
    check("the follower's script is the ROM's again", o2[10] | o2[11] << 8 == script, hex(o2[10] | o2[11] << 8))
    check('the follower is otherwise as saved', o2[1] == o[1] and o2[4:10] == o[4:10], (o, o2))


def main():
    g = T.G(ROM, None, SYM)
    g.load(STATE)
    g.frames(30)
    g.run_script('TestScript:\n\twarp ROUTE_29, 48, 3\n\tend\n')
    g.frames(300)
    g.press('U', hold=3, after=20)  # facing the ball
    itemball = g.const('OBJECTTYPE_ITEMBALL')
    balls = [i for i, o in objects(g).items() if o[8] == itemball and o[1]]
    check('Route 29 has its item ball', len(balls) == 1, balls)
    ball = balls[0]
    potion = g.sym['Route29Potion'][1]
    base = g.sym['wMapObjects'][1] + SIZE * ball
    o = objects(g)[ball]
    # as an older build left it: the script elsewhere, another sprite; and a saved place
    g.wr(base + 10, [(potion + 0x23b) & 0xff, (potion + 0x23b) >> 8])
    g.wr(base + 1, [o[1] + 1])
    count = g.rd('wCurMapObjectEventCount')
    spawn = g.const('OBJECTTYPE_WILDSPAWN')
    g2 = save_and_continue(g)
    on_map = g2.rd('wMapGroup') == g.rd('wMapGroup') and g2.rd('wMapNumber') == g.rd('wMapNumber')
    check('Continue reaches Route 29', on_map)
    o2 = objects(g2)[ball]
    check("the ball's script is the ROM's again", o2[10] | o2[11] << 8 == potion, hex(o2[10] | o2[11] << 8))
    check("the ball's sprite is the ROM's again", o2[1] == o[1], (o2[1], o[1]))
    check('its place is the saved one', o2[2:4] == o[2:4], (o2[2:4], o[2:4]))
    check('the object count is kept', g2.rd('wCurMapObjectEventCount') == count)
    spawns = [i for i, x in objects(g2).items() if x[8] == spawn and x[1]]
    check('wild spawns are there (after the map objects)', spawns and min(spawns) > count, spawns)
    text = ''
    g2.press('A', hold=2, after=2)
    for _ in range(8):
        g2.frames(30)
        text += g2.screen_text() + '|'
        g2.press('A', hold=2, after=2)
    check('picking it up gives the Potion', 'Potion' in text and 'HM' not in text, text[:160])
    check('one Potion', g2.rd('wItemBallQuantity') == 1, g2.rd('wItemBallQuantity'))
    case_follower()
    bad = [x for x, ok in T.RESULTS if not ok]
    print(f'{len(T.RESULTS) - len(bad)}/{len(T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
