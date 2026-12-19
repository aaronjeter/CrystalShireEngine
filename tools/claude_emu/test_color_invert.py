"""Inverted colors (MON_COLOR_INVERT_F) and the paintresses' Mirror Scale service.

usage: test_color_invert.py ROM SYM STATE [--shots DIR]
"""
import sys
import test_region_travel as R

check = R.check
SCALES = ['MARVEL_SCALE', 'MIRROR_SCALE']
INV = 0x80


def mon(g, field, n=1):
    return g.rd(f'wPartyMon1+{g.const(field)}', n)


def setcolor(g, v):
    g.wr(f'wPartyMon1+{g.const("MON_COLOR")}', v)


GLOW, SWAP, WASH, CANCEL = range(4)


# map and the player's spot below her
CLEA = ('LILYCOVE_PAINT_HOUSE', 2, 5)
ALINE = ('CELADON_MANSION_2F', 2, 6)
MAELLE = ('RUINS_OF_ALPH_OUTSIDE', 13, 15)


def visit(choice, scales=(), color=0, shiny=False, refuse=False, shot_name=None, who=CLEA):
    """Talk to a paintress holding the given scales and pick a menu row; the lead Pokémon's
    MON_COLOR = color, shiny or not. refuse: answer No to the wash question."""
    g = R.setup(badges=8)
    g.wr('wStatusFlags', g.rd('wStatusFlags') | 1 << g.const('STATUSFLAGS_NO_WILD_ENCOUNTERS_F'))
    for item in SCALES:
        while R.has(g, item):
            g.script(f'\ttakeitem {item}, 1', 10)
        if item in scales:
            g.script(f'\tgiveitem {item}, 1', 20)
    for i in range(1, g.rd('wPartyCount') + 1):  # the test save's party has shiny Pokémon
        g.wr(f'wPartyMon{i}+{g.const("MON_COLOR")}', 0)
        a = f'wPartyMon{i}+{g.const("MON_ABILITY_SLOT")}'
        g.wr(a, g.rd(a) & 0x7f | (0x80 if shiny and i == 1 else 0))
    setcolor(g, color)
    g.wr(f'wPartyMon1+{g.const("MON_DVS")}', [0x12, 0x34])
    g.before = dict(ability=mon(g, 'MON_ABILITY_SLOT'), stats=mon(g, 'MON_MAXHP', 14))
    R.warp(g, *who, face='U')
    texts = []
    for _ in range(5):
        g.press('U', hold=2, after=20)
        g.press('A', after=60)
        if g.rd('wScriptRunning'):
            break
    for _ in range(80):
        t = g.screen_text()
        texts.append(' '.join(t.split()))
        if not g.rd('wScriptRunning'):
            break
        if choice is not None and 'Make it glow' in t and 'Wash off' in t:
            if shot_name:
                R.shot(g, shot_name)
            for _ in range(choice):
                g.press('D', after=10)
            choice = None
        elif refuse and 'or recolored' in t:
            g.press('B', after=40)
            continue
        g.press('A', after=40)
    g.left = {item: R.count(g, item) for item in SCALES}
    g.shiny = bool(mon(g, 'MON_ABILITY_SLOT') & 0x80)
    return g, texts


def battle_pal(color):
    """The player's back pic colors (2 words) in a wild battle."""
    g = R.setup(badges=8)
    setcolor(g, color)
    g.run_script('\tloadwildmon RATTATA, 5\n\tstartbattle\n\treloadmapafterbattle\n\tend')
    for _ in range(200):
        g.frames(10)
        if g.rd('wBattleMode') and 'Fight' in g.screen_text():
            break
        g.press('A', after=10)
    pal = g.const('PAL_BATTLE_BG_PLAYER')
    b = g.rd(f'wBGPals1+{pal * 8 + 2}', 4)
    return (b[0] | b[1] << 8, b[2] | b[3] << 8)


def follower_pal(color):
    g = R.setup(badges=8)
    setcolor(g, color)
    R.warp(g, 'LILYCOVE_PAINT_HOUSE', 2, 5, face='U')
    b = g.rd('wFollowerColors', 4)
    return (b[0] | b[1] << 8, b[2] | b[3] << 8)


def main():
    # the pictures
    n, i = battle_pal(0), battle_pal(INV)
    check('battle: species colors exchanged', n[0] != n[1] and i == (n[1], n[0]), f'{n} {i}')
    fire = R.setup().const('MONCOLOR_FIRE')
    n, i = battle_pal(fire), battle_pal(fire | INV)
    check('battle: recolor exchanged', n[0] != n[1] and i == (n[1], n[0]), f'{n} {i}')
    s, n, i = follower_pal(0), follower_pal(fire), follower_pal(fire | INV)
    check('follower: recolor exchanged', n != s and n[0] != n[1] and i == (n[1], n[0]), f'{s} {n} {i}')
    check('follower: species colors as they were with only the flag', follower_pal(INV) == s)

    # the paintress
    c = R.setup().const('MONCOLOR_WATER')
    g, t = visit(CANCEL, SCALES, shot_name='paintress_menu.png')
    check('Cancel: nothing changes', mon(g, 'MON_COLOR') == 0 and not g.shiny and
          g.left == {'MARVEL_SCALE': 1, 'MIRROR_SCALE': 1}, f'{t[-3:]} {g.left}')

    g, t = visit(GLOW)
    check('Make it glow without a Marvel Scale: she asks for one', R.said(t, 'Bring me a Marvel') and not g.shiny, t[-3:])
    g, t = visit(GLOW, SCALES, color=INV)
    check('Make it glow: shiny, the Marvel Scale used, still inverted', R.said(t, 'artfully') and g.shiny and
          mon(g, 'MON_COLOR') == INV and g.left == {'MARVEL_SCALE': 0, 'MIRROR_SCALE': 1}, f'{t[-3:]} {g.left}')

    g, t = visit(SWAP, SCALES)
    check('Swap colors, normal colors: inverted, the Mirror Scale used', R.said(t, 'changed places') and
          mon(g, 'MON_COLOR') == INV and g.left == {'MARVEL_SCALE': 1, 'MIRROR_SCALE': 0}, f'{t[-3:]} {g.left}')
    check('Swap colors: DVs, ability byte and stats untouched', mon(g, 'MON_DVS', 2) == [0x12, 0x34]
          and mon(g, 'MON_ABILITY_SLOT') == g.before['ability'] and mon(g, 'MON_MAXHP', 14) == g.before['stats'])
    g, t = visit(SWAP)
    check('Swap colors, normal colors, no Mirror Scale: she asks for one', R.said(t, 'need a Mirror') and
          mon(g, 'MON_COLOR') == 0, t[-3:])
    for name, kw, want in (('recolored', dict(color=c), c | INV), ('shiny', dict(shiny=True), INV),
                           ('inverted', dict(color=INV), 0), ('recolored and inverted', dict(color=c | INV), c)):
        g, t = visit(SWAP, **kw)
        check(f'Swap colors, {name}, no scale: free', R.said(t, 'touches up') and mon(g, 'MON_COLOR') == want
              and g.shiny == bool(kw.get('shiny')), f'{t[-3:]} {mon(g, "MON_COLOR"):#x}')
    g, t = visit(SWAP, SCALES, color=c)
    check('Swap colors, recolored, with a Mirror Scale: free, the scale kept', mon(g, 'MON_COLOR') == c | INV and
          g.left['MIRROR_SCALE'] == 1, f'{t[-3:]} {g.left}')

    g, t = visit(WASH, color=c | INV, shiny=True)
    check('Wash off: asks first, then normal colors and not shiny', R.said(t, 'or recolored') and R.said(t, 'natural colors')
          and mon(g, 'MON_COLOR') == 0 and not g.shiny, f'{t[-3:]} {mon(g, "MON_COLOR"):#x}')
    check('Wash off: DVs and stats untouched', mon(g, 'MON_DVS', 2) == [0x12, 0x34] and mon(g, 'MON_MAXHP', 14) == g.before['stats'])
    g, t = visit(WASH, color=c | INV, shiny=True, refuse=True)
    check('Wash off, answering No: nothing changes', R.said(t, 'or recolored') and mon(g, 'MON_COLOR') == c | INV and g.shiny,
          f'{t[-3:]} {mon(g, "MON_COLOR"):#x}')
    g, t = visit(WASH)
    check('Wash off, nothing to wash: she says so, no question', R.said(t, 'no paint on') and not R.said(t, 'or recolored'), t[-3:])

    # the other paintresses: their own greeting, the same services
    for name, who, hello in (('Aline', ALINE, 'to my studio'), ('Maelle', MAELLE, 'the ruins, but')):
        g, t = visit(CANCEL, SCALES, shot_name=f'{name.lower()}_menu.png', who=who)
        check(f'{name}: her greeting; Cancel changes nothing', R.said(t, hello) and not R.said(t, 'Paint Shop') and
              mon(g, 'MON_COLOR') == 0 and not g.shiny and g.left == {'MARVEL_SCALE': 1, 'MIRROR_SCALE': 1}, f'{t} {g.left}')
        g, t = visit(GLOW, SCALES, who=who)
        check(f'{name}: Make it glow', g.shiny and g.left == {'MARVEL_SCALE': 0, 'MIRROR_SCALE': 1}, f'{t[-3:]} {g.left}')
        g, t = visit(SWAP, SCALES, who=who)
        check(f'{name}: Swap colors', mon(g, 'MON_COLOR') == INV and g.left == {'MARVEL_SCALE': 1, 'MIRROR_SCALE': 0},
              f'{t[-3:]} {g.left}')
        g, t = visit(WASH, color=c | INV, shiny=True, who=who)
        check(f'{name}: Wash off', R.said(t, 'natural colors') and mon(g, 'MON_COLOR') == 0 and not g.shiny, t[-3:])

    # the item balls
    for mapc, x, y, face, flag in (('UNION_CAVE_B1F', 4, 18, 'R', 'EVENT_UNION_CAVE_B1F_MIRROR_SCALE'),
                                   ('CERULEAN_CAVE_1F', 6, 7, 'R', 'EVENT_CERULEAN_CAVE_1F_MIRROR_SCALE'),
                                   ('GRANITE_CAVE_B2F', 15, 44, 'R', 'EVENT_GRANITE_CAVE_B2F_MIRROR_SCALE')):
        g = R.setup(badges=8)
        g.wr('wStatusFlags', g.rd('wStatusFlags') | 1 << g.const('STATUSFLAGS_NO_WILD_ENCOUNTERS_F'))
        while R.has(g, 'MIRROR_SCALE'):
            g.script('\ttakeitem MIRROR_SCALE, 1', 10)
        clear = not R.flag(g, flag)
        R.warp(g, mapc, x, y, face=face)
        R.shot(g, f'ball_{mapc.lower()}.png')
        for _ in range(5):
            g.press(face, hold=2, after=20)
            g.press('A', after=60)
            if g.rd('wScriptRunning'):
                break
        R.idle(g)
        check(f'{mapc}: the ball gives a Mirror Scale (flag clear on the test save, set after)',
              clear and R.flag(g, flag) and R.has(g, 'MIRROR_SCALE'), f'clear={clear}')

    bad = [n for n, ok in R.T.RESULTS if not ok]
    print(f'{len(R.T.RESULTS) - len(bad)}/{len(R.T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
