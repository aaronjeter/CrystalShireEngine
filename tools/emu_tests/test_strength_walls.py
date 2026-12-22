"""Strength boulders and side-wall tiles (COLL_UP_WALL): a boulder can't cross
the wall's edge either way, and moves normally onto and off the tile across
its open sides (a push from above onto it can't happen: the edge stops the player
first). The boulder of Union Cave B1F is moved (in its map data) next
to the up-wall tile (10, 12), which has floor above and below it.

python3 test_strength_walls.py ROM SYM STATE"""
import sys
from battle_test import Game

ROM, SYM, STATE = sys.argv[1:4]
MAP = 'UNION_CAVE_B1F'
WX, WY = 10, 12  # the COLL_UP_WALL tile
FAILS = []


def check(name, ok, info=''):
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info != '' else ''))
    if not ok:
        FAILS.append(name)


def rom_addr(g, label):
    b, a = g.sym[label]
    return b * 0x4000 + (a - 0x4000 if b else a)


def boulder_event(g):
    rom = bytes(g.rom())
    at = rom_addr(g, 'UnionCaveB1F_MapEvents')
    pat = bytes([g.const('SPRITE_BOULDER'), 10 + 4, 7 + 4, g.const('SPRITEMOVEDATA_STRENGTH_BOULDER')])
    i = rom.find(pat, at, at + 600)
    assert i > 0, 'the boulder object_event'
    return i


def boulder_pos(g):
    size = g.sym['wObject1Struct'][1] - g.sym['wPlayerStruct'][1]
    spr, mx = g.const('OBJECT_SPRITE'), g.const('OBJECT_MAP_X')
    for i in range(1, 13):
        o = g.rd(f'wPlayerStruct+{i * size}', size)
        if o[spr] == g.const('SPRITE_BOULDER'):
            return o[mx] - 4, o[mx + 1] - 4
    return None


def push(bx, by, px, py, key):
    """the boulder at (bx, by), the player at (px, py); push with key; the boulder's place after"""
    g = Game(ROM, SYM, STATE)
    g.poke_rom(boulder_event(g) + 1, [by + 4, bx + 4])
    g.run_script(f'TestScript:\n\twarp {MAP}, {px}, {py}\n\tend\n')
    g.frames(300)
    before = boulder_pos(g)
    flags = g.rd('wBikeFlags')
    g.wr('wBikeFlags', [flags | 1 << g.const('BIKEFLAGS_STRENGTH_ACTIVE_F')])
    for _ in range(3):  # until it moves (a blocked one stays put)
        g.press(key, hold=16, after=40)
        if boulder_pos(g) != before:
            break
    return before, boulder_pos(g), (g.rd('wXCoord'), g.rd('wYCoord'))


def main():
    cases = [
        ('from above onto the wall tile: blocked', (WX, WY - 1), (WX, WY - 2), 'D', (WX, WY - 1)),
        ('from below onto the wall tile: moves', (WX, WY + 1), (WX, WY + 2), 'U', (WX, WY)),
        ('along the wall row, right: moves', (WX, WY), (WX - 1, WY), 'R', (WX + 1, WY)),
        ('along the wall row, left: moves', (WX, WY), (WX + 1, WY), 'L', (WX - 1, WY)),
        ('off the wall tile upward: blocked', (WX, WY), (WX, WY + 1), 'U', (WX, WY)),
        ('along the floor (control): moves', (WX, WY - 1), (WX - 1, WY - 1), 'R', (WX + 1, WY - 1)),
    ]
    for name, b, p, key, want in cases:
        before, after, player = push(*b, *p, key)
        check(f'placed: {name}', before == b, (before, b))
        check(name, after == want, (after, want, 'player', player))
    n = len(cases) * 2
    print(f'{n - len(FAILS)}/{n} passed')


main()
