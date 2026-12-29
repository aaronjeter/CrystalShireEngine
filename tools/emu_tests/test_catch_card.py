"""The catch card (engine/pokemon/catch_card.asm): the screen after "Gotcha!" with the
nickname question on it, the Box line for a full party, and the gradient behind the card
(CatchCardGradient): every pixel against the same catch with Field Colors off.

usage: test_catch_card.py ROM SYM STATE [--shots DIR]
"""
import os
import sys

import battle_test as bt
from battle_test import Game, Battle, SCENE_OFF

ROM, SYM, STATE = sys.argv[1:4]
SHOTS = sys.argv[sys.argv.index('--shots') + 1] if '--shots' in sys.argv else None
OPTS = 0x01 | SCENE_OFF
RESULTS = []
STAR, EMPTY_STAR, SHINY_MARK = 0x43, 0x44, 0x3f
BANDS = (18, 27, 36, 50)


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + ('' if ok else f'  [{info}]'))


def rows(g):
    return g.screen_text().split('\n')


def on_card(g):
    return rows(g)[0].strip() == 'Caught!'


def naming_screen(g):
    t = g.screen_text()
    return 'DEL' in t and 'END' in t


def catch(species='MAREEP', level=12, party=None, battletype=None, nuzlocke=False, item=None, colors=True):
    """Throw a Master Ball at a wild Pokemon and stop on the card."""
    g = Game(ROM, SYM, STATE)
    g.seed()
    g.clear_bag()
    bt.LIB.GB_set_rendering_disabled(g.gb, False)
    g.set_party(party or [('SNORLAX', 50, None, ['TACKLE'])], items=[('MASTER_BALL', 1)])
    g.wr('wControlOptions', g.rd('wControlOptions') & ~1 | (0 if colors else 1))
    if nuzlocke:
        g.wr('wOptions2', g.rd('wOptions2') | 1 << g.const('NUZLOCKE_ON'))
    if battletype:
        g.run_script(f'TestScript:\n\tloadvar VAR_BATTLETYPE, {battletype}\n\tend')
        g.frames(20)
    g.start_wild(species, level, OPTS)
    for _ in range(400):
        t = g.screen_text()
        if 'Fight' in t and 'Run' in t:
            break
        g.press('B', hold=2, after=6)
    g.frames(60)
    if item:  # the wild Pokemon holds what the lead holds
        g.wr('wEnemyMonItem', g.rd('wPartyMon1Item'))
    dvs = [g.rd('wEnemyMonDVs'), g.rd('wEnemyMonDVs+1')]
    Battle(g, [('item', 'MASTER_BALL', None)]).at_menu()
    for _ in range(900):
        g.frames(4)
        if on_card(g):
            break
        g.press('B', hold=2, after=2)
    g.frames(40)
    return g, dvs


def stars(g):
    tm = g.sym['wTilemap'][1]
    return [g.rd(tm + 8 * 20 + 8 + i) for i in range(5)]


def want_stars(dvs):
    total = (dvs[0] >> 4) + (dvs[0] & 15) + (dvs[1] >> 4) + (dvs[1] & 15)
    n = 1 + sum(total >= b for b in BANDS)
    return [STAR] * n + [EMPTY_STAR] * (5 - n)


def tile(g, x, y):
    return g.rd(g.sym['wTilemap'][1] + y * 20 + x)


def icon_at(g, row, n):
    """Row icon n (nature, ability, item, Box) at columns 0-1 of the row, in palette 4."""
    first = 0x45 + 2 * n
    return [tile(g, 0, row), tile(g, 1, row)] == [first, first + 1] and attrs(g, row, 0, 2) == [4, 4]


def attrs(g, row, c0, c1):
    am = g.sym['wAttrmap'][1]
    return [g.rd(am + row * 20 + c) & 7 for c in range(c0, c1)]


def shot(g, name):
    if SHOTS:
        g.shot(os.path.join(SHOTS, name + '.png'))


def leave(g):
    """Press B until the battle is over and the map is back."""
    for _ in range(300):
        g.frames(6)
        if not g.in_battle() and g.rd('wScriptRunning') == 0 and not on_card(g):
            break
        g.press('B', hold=2, after=4)
    g.frames(120)


def icon(g, slot):
    # a type icon slot's first sprite: (y, x, tile, attributes)
    a = g.sym['wShadowOAMSprite00'][1] + (8 + slot * 4) * 4
    return tuple(g.rd(a + i) for i in range(4))


def running(g):
    f = g.sym['LCDMenuGradient'][1]
    return (g.rd('hFunctionTargetLo'), g.rd('hFunctionTargetHi')) == (f & 0xff, f >> 8) and bool(g.rd(0xffff) & 2)


def rgb(c):
    return tuple((v << 3 | v >> 2) for v in (c & 31, c >> 5 & 31, c >> 10 & 31))


def pixels(g):
    return [(p >> 16 & 255, p >> 8 & 255, p & 255) for p in g.buf]


def with_gradient(plain, table):
    """The screen without the gradient with the bands' colors where they belong: in place of
    the cream, and of the picture's white that its edge can reach."""
    white, cream = (255, 255, 255), rgb(30 | 28 << 5 | 21 << 10)
    out, todo = set(), [(x, y) for x in range(56) for y in (16, 71)] + [(x, y) for x in (0, 55) for y in range(16, 72)]
    while todo:
        x, y = todo.pop()
        if (x, y) in out or not (0 <= x < 56 and 16 <= y < 72) or plain[y * 160 + x] != white:
            continue
        out.add((x, y))
        todo += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    want = list(plain)
    for y in range(144):
        for x in range(160):
            o = y * 160 + x
            if y < 16:
                if plain[o] == (0, 0, 0):
                    want[o] = rgb(1 << 10)
            elif y < 112 and (plain[o] == cream or (x, y) in out):
                want[o] = rgb(table[y // 2])
    return want


def gradient():
    for sp, kw in (('MAREEP', {}), ('ARTICUNO', {}), ('ARIADOS', {}), ('CHARIZARD', dict(battletype='BATTLETYPE_FORCESHINY'))):
        g0, _ = catch(sp, 40, colors=False, **kw)
        plain = pixels(g0)
        off = not running(g0)
        g, _ = catch(sp, 40, **kw)
        t = g.rd('wLYOverrides', 144)
        t = [t[i] | t[i + 1] << 8 for i in range(0, 144, 2)]
        want = with_gradient(plain, t)
        # (the two runs need not have rolled the same DVs: only the stars, the nature and the ability say so)
        same = [g.rd('wTempMon', 48) == g0.rd('wTempMon', 48)]
        if same[0]:
            got = pixels(g)
            bad = [(i % 160, i // 160) for i in range(160 * 144) if got[i] != want[i]]
        else:
            got = pixels(g)
            bad = [(x, y) for y in range(72) for x in range(56 if y >= 16 else 160) if got[y * 160 + x] != want[y * 160 + x]]
        check(f'gradient {sp}: the screen is the one without it but for the bands\' colors', running(g) and off and not bad,
              f'{len(bad)} {bad[:6]} running {running(g)} off {off}')
        first, odd, worst = list(g.buf), 0, 0
        for _ in range(300):
            g.frames(1)
            lines = sum(g.buf[y * 160:y * 160 + 160] != first[y * 160:y * 160 + 160] for y in range(144))
            odd += lines > 0
            worst = max(worst, lines)
        # (a VBlank that runs long with the music leaves one band a step behind)
        check(f'gradient {sp}: 300 frames the same, but for one band of a few', odd <= 3 and worst <= 2,
              f'{odd} frames, up to {worst} lines')
        if sp in ('MAREEP', 'ARTICUNO'):
            g.press('B', after=30)
            leave(g)
            sprites = g.rd(g.sym['wShadowOAMSprite00'][1], 160)
            check(f'gradient {sp}: gone after the card', not running(g) and not g.in_battle()
                  and not any(sprites[i + 3] == 0x8f for i in range(0, 160, 4)))


def main():
    # ---- a catch with room in the party
    g, dvs = catch()
    r = rows(g)
    count = g.rd('wPartyCount')
    check('party: the card shows after the catch', on_card(g) and count == 2, r[0])
    check('party: the place in the title bar', 'New Bark Town' in r[1] and r[1].rstrip().endswith('Town'), r[1])
    check('party: name and level', 'Mareep' in r[3] and '12' in r[4], str(r[3:5]))
    i0, i1 = icon(g, 0), icon(g, 1)
    check('party: one type icon on row 5 at column 8, no type name', i0[:2] == (56, 72) and i0[3] & 0x0f == 0x08
          and i1[0] == 0 and not r[5].strip() and not r[6][:16].strip(), f'{i0} {i1} {r[5]!r}')
    check('party: the stars follow the DV total', stars(g) == want_stars(dvs), f'{stars(g)} want {want_stars(dvs)} dvs {dvs}')
    check('party: the nature and ability rows: icons, values from column 3', icon_at(g, 9, 0) and icon_at(g, 11, 1)
          and r[9][3:].strip() != '' and len(r[11][3:].strip()) > 5 and not r[9][:3].strip(), str(r[9:12]))
    tm, am = g.sym['wTilemap'][1], g.sym['wAttrmap'][1]
    ball = [g.rd(tm + (6 + y) * 20 + 16 + x) for y in range(3) for x in range(3)]
    ball_attrs = {g.rd(am + (6 + y) * 20 + 16 + x) for y in range(3) for x in range(3)}
    check("party: the ball's picture at (16,6): the nine picture tiles in VRAM bank 1, palette 6; no Ball row",
          ball == list(range(0x80, 0x89)) and ball_attrs == {0x0e} and 'Ball' not in ''.join(r[2:14]), f'{ball} {ball_attrs}')
    check('party: no item row without a held item', not r[12].strip() and not r[13].strip(), r[12])
    check('party: the nickname question with the cursor on Yes', 'Give a nickname?' in r[15] and 'Yes' in r[16] and 'No' in r[16]
          and g.rd(g.sym['wTilemap'][1] + 16 * 20 + 2) == 0xed, str(r[15:17]))
    check('party: palettes: title bar 7, picture 1 or 5, stars 4, box 5', attrs(g, 0, 0, 20) == [7] * 20 and attrs(g, 1, 0, 20) == [7] * 20
          and set(attrs(g, 4, 0, 7)) <= {1, 5} and attrs(g, 8, 8, 13) == [4] * 5 and attrs(g, 15, 0, 20) == [5] * 20, str(attrs(g, 8, 0, 20)))
    nat = g.rd(f'wPartyMon2+{g.const("MON_MARKS")}') >> 3
    if nat < 25 and nat // 5 != nat % 5:
        check('party: the raised stat in blue (0) and the lowered in red (2)', '▲' not in r[10] and r[10][4:7].strip() != ''
              and attrs(g, 10, 3, 7) == [0] * 4 and attrs(g, 10, 8, 12) == [2] * 4, r[10])
    shot(g, 'party')
    g.press('R', after=20)
    check('party: Right moves the cursor to No', g.rd(g.sym['wTilemap'][1] + 16 * 20 + 9) == 0xed
          and g.rd(g.sym['wTilemap'][1] + 16 * 20 + 2) == 0x7f)
    g.press('A', after=30)
    leave(g)
    check('party: No ends the battle; the Pokemon keeps its species name', not g.in_battle() and g.rd('wPartyCount') == 2
          and g.rd('wPartyMonNicknames+11') == 0x8c, hex(g.rd('wPartyMonNicknames+11')))  # "M"
    check('party: the type icons are gone after the card', icon(g, 0)[0] in (0, 160) and g.rd('wTypeIconPalsSaved') == 0, str(icon(g, 0)))

    g, _ = catch()
    g.press('A', after=120)
    check('party: Yes opens the naming screen', naming_screen(g), g.screen_text()[:60])

    g, _ = catch()
    g.press('B', after=30)
    leave(g)
    check('party: B answers No', not g.in_battle() and g.rd('wPartyCount') == 2)

    # ---- a shiny
    g, _ = catch(battletype='BATTLETYPE_FORCESHINY')
    tm = g.sym['wTilemap'][1]
    check('shiny: the mark by the name, in the stars\' palette', g.rd(tm + 3 * 20 + 18) == SHINY_MARK
          and attrs(g, 3, 18, 19) == [4], hex(g.rd(tm + 3 * 20 + 18)))
    shot(g, 'shiny')
    g2, _ = catch()
    check('not shiny: no mark', g2.rd(g2.sym['wTilemap'][1] + 3 * 20 + 18) == 0x7f)

    # ---- two types, a three-digit level, a held item
    g, _ = catch('SKARMORY', 100, party=[('SNORLAX', 50, 'LEFTOVERS', ['TACKLE'])], item=True)
    r = rows(g)
    check('item: the held item has its row', icon_at(g, 12, 2) and r[12][3:].startswith('Leftovers'), r[12])
    i0, i1 = icon(g, 0), icon(g, 1)
    check('two type icons, one below the other; level 100', i0[:2] == (56, 72) and i1[:2] == (64, 72) and i0[2] != i1[2]
          and i1[3] & 0x0f == 0x09 and '100' in r[4], f'{i0} {i1} {r[4]}')
    shot(g, 'item')

    # ---- a full party: sent to a Box
    full = [('PIDGEY', 5, None, ['TACKLE'])] * 5 + [('SNORLAX', 50, None, ['TACKLE'])]
    g = Game(ROM, SYM, STATE)
    g, dvs = catch(party=full)
    r = rows(g)
    check('box: the card shows the boxed Pokemon', on_card(g) and g.rd('wPartyCount') == 6 and 'Mareep' in r[3]
          and stars(g) == want_stars(dvs), str(r[3:5]))
    check("box: the Box's name is on the card, with the nickname question", icon_at(g, 13, 3) and r[13][3:].strip() != ''
          and 'Give a nickname?' in r[15], f'{r[13]!r} {r[15]!r}')
    shot(g, 'box')
    g.press('B', after=30)
    leave(g)
    check('box: No ends the battle', not g.in_battle() and g.rd('wPartyCount') == 6)

    # ---- a new Pokedex entry first: nothing of the old screen shows before the card
    g = Game(ROM, SYM, STATE)
    g.seed()
    g.clear_bag()
    bt.LIB.GB_set_rendering_disabled(g.gb, False)
    g.set_party([('SNORLAX', 50, None, ['TACKLE'])], items=[('MASTER_BALL', 1)])
    caught = g.sym['wPokedexCaught'][1]
    for i in range(60):
        g.wr(caught + i, 0)
    g.start_wild('MAREEP', 12, OPTS)
    for _ in range(400):
        t = g.screen_text()
        if 'Fight' in t and 'Run' in t:
            break
        g.press('B', hold=2, after=6)
    g.frames(60)
    Battle(g, [('item', 'MASTER_BALL', None)]).at_menu()
    dex = drawn = False
    leftover, odd = 0, 0
    tilemap = g.sym['wTilemap'][1]
    for i in range(4000):
        g.frames(1)
        t = g.screen_text()
        dex = dex or ('HT' in t and 'WT' in t)
        drawn = drawn or on_card(g)
        if drawn and len(set(g.buf)) > 1:
            break  # the card is on the screen
        if dex and not drawn and 'HT' not in t:
            # between the entry and the card: nothing in the tilemap, nothing on the screen
            leftover += set(g.rd(tilemap, 360)) != {0x7f}
            odd += len(set(g.buf)) > 1
        if i % 8 == 0:
            g.press('B', hold=2, after=0)
    check('new entry: the Pokedex entry comes before the card', dex and drawn)
    check('new entry: the screen and the tilemap are blank from the entry to the card', leftover == 0 and odd == 0,
          f'{leftover} frames with tiles, {odd} frames not blank')

    # ---- Nuzlocke mode: no question, the naming screen follows
    g, _ = catch(nuzlocke=True)
    r = rows(g)
    check('Nuzlocke: the card has no Yes/No', on_card(g) and 'Yes' not in r[16] and 'name' in r[15], str(r[15:17]))
    g.press('A', after=120)
    check('Nuzlocke: a button opens the naming screen', naming_screen(g), g.screen_text()[:60])

    gradient()

    bad = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(bad)}/{len(RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
