"""Natures (engine/pokemon/natures.asm): the nature in MON_MARKS bits 3-7, its effect on
stats (CalcMonStatC), natures for new Pokemon, Everstone inheritance, and the Mint.

usage: test_natures.py ROM SYM STATE [--shots DIR]
"""
import sys
import test_region_travel as R

check = R.check
NAMES = ['Hardy', 'Lonely', 'Brave', 'Adamant', 'Naughty', 'Bold', 'Docile', 'Relaxed', 'Impish', 'Lax',
         'Timid', 'Hasty', 'Serious', 'Jolly', 'Naive', 'Modest', 'Mild', 'Quiet', 'Bashful', 'Rash',
         'Calm', 'Gentle', 'Sassy', 'Careful', 'Quirky']
# stored stat order: HP, Attack, Defense, Speed, Sp. Atk, Sp. Def; nature stats: Atk, Def, Spe, SpA, SpD
MENU = [0, 1, 3, 4, 2]  # the Mint menu's rows (Attack, Defense, Sp. Atk, Sp. Def, Speed) as nature stats


def no_spawns(g):
    g.wr('wStatusFlags', g.rd('wStatusFlags') | 1 << g.const('STATUSFLAGS_NO_WILD_ENCOUNTERS_F'))


def nature(g, i=1):
    v = g.rd(f'wPartyMon{i}+{g.const("MON_MARKS")}') >> 3
    return v if v < 25 else 0


def set_nature(g, n, i=1):
    a = f'wPartyMon{i}+{g.const("MON_MARKS")}'
    g.wr(a, g.rd(a) & 7 | n << 3)


def stats(g, i=1):
    b = g.rd(f'wPartyMon{i}+{g.const("MON_MAXHP")}', 12)
    return [b[k] << 8 | b[k + 1] for k in range(0, 12, 2)]


def recalc(g, i=1):
    """Recalculate party Pokemon i's stats as an item does (UpdateStatsAfterItem)."""
    g.wr('wCurPartyMon', i - 1)
    g.wr('wCurSpecies', g.rd(f'wPartyMon{i}Species'))
    g.wr('wCurPartyLevel', g.rd(f'wPartyMon{i}Level'))
    gb = g.sym['GetBaseData'][1]
    b, a = g.sym['UpdateStatsAfterItem']
    g.run_script(f'\tdb callasm_command\n\tdb 0\n\tdw {gb}\n\tdb callasm_command\n\tdb {b}\n\tdw {a}\n\tend')
    g.frames(6)
    return stats(g, i)


def expect(neutral, n):
    up, down = divmod(n, 5)
    out = list(neutral)
    if up != down:
        out[1 + up] = min(999, neutral[1 + up] + neutral[1 + up] // 10)
        out[1 + down] = neutral[1 + down] - -(-neutral[1 + down] // 10)
    return out


def consistent(g, i=1):
    """The stored stats are what a recalculation with the stored nature gives."""
    have = stats(g, i)
    n = nature(g, i)
    set_nature(g, 0, i)
    neutral = recalc(g, i)
    set_nature(g, n, i)
    again = recalc(g, i)
    return have == again == expect(neutral, n), (n, have, neutral)


def fresh(party=None):
    g = R.setup(badges=8)
    no_spawns(g)
    if party is not None:
        g.wr('wPartyCount', 0)
        g.wr('wPartySpecies', 0xff)
        for sp, lv in party:
            g.script(f'\tgivepoke {sp}, {lv}', 60)
            for _ in range(6):
                g.press('B', after=20)
    return g


def use_mint(g, rows, confirm=True, back_at=None):
    """START > Pack > the Mint > Use > the first Pokemon, pick the two rows, answer."""
    g.wr('wNumTrainingItems', [0, 0xff])
    g.wr('wLastPocket', 5)  # TRAINING_POCKET
    g.wr('wTrainingPocketCursor', 1); g.wr('wTrainingPocketScrollPosition', 0)
    g.script('\tgiveitem MINT, 1', 30)
    g.press('START', after=60)
    for _ in range(8):
        if 'Contains' in g.screen_text():
            break
        g.press('D', after=15)
    g.press('A', after=90)
    for _ in range(4):  # the Mint's menu (a short press can land on a frame the Pack ignores)
        g.press('A', hold=8, after=30)
        if 'Use' in g.screen_text():
            break
    g.press('A', hold=8, after=120)
    g.press('A', hold=8, after=80)   # the first Pokemon
    texts = []
    step = 0
    for _ in range(40):
        t = ' '.join(g.screen_text().split())
        texts.append(t)
        if 'which stat' in t and step < 2:
            if back_at == step:
                g.press('B', after=60)
                break
            if step == 0 and R.SHOTS:
                R.shot(g, 'mint_menu.png')
            for _ in range(rows[step]):
                g.press('D', hold=8, after=16)
            g.press('A', hold=8, after=60)
            step += 1
            continue
        if 'Make' in t and '?' in t:
            if R.SHOTS:
                R.shot(g, 'mint_confirm.png')
            g.press('A' if confirm else 'B', after=80)
            if not confirm:
                break
            continue
        if step == 2 and ('became' in t or 'effect' in t):
            texts.append(t)
            g.press('A', after=60)
            break
        g.press('A', after=40)
    for _ in range(5):
        g.press('B', after=40)
    left = int(R.has(g, 'MINT'))
    return texts, left


def main():
    # ---- the stat change
    g = fresh()
    check('an old save: every party Pokemon has nature 0', all(nature(g, i) == 0 for i in range(1, g.rd('wPartyCount') + 1)))
    # (the test save's lead has stats older than its EVs: compare recalculations)
    neutral = recalc(g)
    check('an old save: a recalculation gives the same stats every time, with nature 0', recalc(g) == neutral and nature(g) == 0, str(neutral))
    bad = []
    for n in range(25):
        set_nature(g, n)
        got = recalc(g)
        if got != expect(neutral, n):
            bad.append((NAMES[n], got, expect(neutral, n)))
    check('all 25 natures: +10% / -10% on the right stats, HP never, rounded down', not bad, f'neutral {neutral} {bad[:3]}')
    set_nature(g, 31)
    check('a value above 24 counts as nature 0', recalc(g) == neutral)

    # ---- new Pokemon
    g = fresh([('MACHOP', 20), ('ABRA', 20), ('GEODUDE', 20), ('PIDGEY', 20), ('ODDISH', 20), ('ZUBAT', 20)])
    ns = [nature(g, i) for i in range(1, 7)]
    ok = all(consistent(g, i)[0] for i in range(1, 7))
    check('gift Pokemon get a nature, and their stats match it', len(set(ns)) >= 3 and ok, [NAMES[n] for n in ns])

    # a gift with the party full goes to the PC with a nature too
    g = fresh()
    boxed = set()
    for k in range(6):
        g.frames(5 + 7 * k)
        g.script('\tgivepoke PIDGEY, 10', 60)
        for _ in range(10):
            g.press('B', after=20)
        boxed.add(g.rd('wBufferMonMarks') >> 3)
    check('gifts sent to the PC get natures (0-24)', g.rd('wPartyCount') == 6 and len(boxed) >= 3 and max(boxed) < 25, sorted(boxed))

    # level-up keeps the nature and recalculates with it
    g = fresh([('MACHOP', 20)])
    set_nature(g, 3)  # Adamant
    recalc(g)
    g.wr('wNumTrainingItems', [0, 0xff]); g.wr('wLastPocket', 5)
    g.wr('wTrainingPocketCursor', 1); g.wr('wTrainingPocketScrollPosition', 0)
    g.script('\tgiveitem RARE_CANDY, 1', 30)
    g.press('START', after=60)
    for _ in range(8):
        if 'Contains' in g.screen_text():
            break
        g.press('D', after=15)
    for wait in (90, 30, 120, 60):
        g.press('A', after=wait)
    for _ in range(30):
        g.press('A', after=40)
    for _ in range(5):
        g.press('B', after=40)
    ok, info = consistent(g)
    check('a Rare Candy level keeps the nature in the new stats', g.rd('wPartyMon1Level') == 21 and nature(g) == 3 and ok, info)

    # ---- wild Pokemon: a nature in battle, kept when caught
    seen = []
    ok = True
    for k in range(4):
        g = fresh([('MACHOP', 60)])
        g.frames(13 + 29 * k)
        g.wr('wNumBalls', [0, 0xff])
        g.script('\tgiveitem MASTER_BALL, 1', 30)
        g.run_script('\tloadwildmon RATTATA, 30\n\tstartbattle\n\treloadmapafterbattle\n\tend')
        for _ in range(300):
            g.frames(10)
            if g.rd('wBattleMode') and 'Fight' in g.screen_text():
                break  # (before an A, which would pick Fight)
            g.press('A', after=10)
        wild = g.rd('wWildMonMarks') >> 3
        enemy = g.rd('wEnemyMonMaxHP', 12)
        enemy = [enemy[i] << 8 | enemy[i + 1] for i in range(0, 12, 2)]
        g.press('D', after=20); g.press('A', after=80)   # Pack
        for _ in range(8):
            if g.rd('wCurPocket') == 2:
                break
            g.press('R', hold=6, after=30)
        # (held: before the Dec 10 menu fix a menu read the buttons once every 4-5 frames)
        g.press('A', hold=8, after=40); g.press('A', hold=8, after=40)
        for _ in range(120):
            g.frames(10)
            g.press('B', after=10)
            if not g.rd('wBattleMode') and not g.rd('wScriptRunning'):
                break
        caught = g.rd('wPartyCount') == 2
        seen.append(wild)
        good = caught and nature(g, 2) == wild and stats(g, 2) == enemy and consistent(g, 2)[0]
        ok &= good
        if not good:
            print('  wild', k, wild, caught, nature(g, 2) if caught else None, enemy, stats(g, 2) if caught else None)
    check('wild Pokemon: the nature shows in battle stats and is kept when caught', ok and len(set(seen)) >= 2, [NAMES[n] for n in seen])

    # ---- trainers stay neutral
    g = fresh()
    g.run_script('\twinlosstext 0, 0\n\tloadtrainer YOUNGSTER, JOEY\n\tstartbattle\n\treloadmapafterbattle\n\tend')
    for _ in range(300):
        g.frames(10)
        if g.rd('wBattleMode') and g.rd('wOTPartyCount'):
            break
    marks = [g.rd(f'wOTPartyMon{i}+{g.const("MON_MARKS")}') for i in range(1, g.rd('wOTPartyCount') + 1)]
    check('trainer Pokemon have nature 0', marks and all(m >> 3 == 0 for m in marks), str(marks))

    # ---- eggs: an Everstone parent passes its nature
    g = fresh()
    b, a = g.sym['SetEggNature']
    gi = g.sym['GetItemIDFromIndex'][1]
    item, m1, m2, egg = (g.sym[n][1] for n in ('wBreedMon1Item', 'wBreedMon1Marks', 'wBreedMon2Marks', 'wEggMonMarks'))
    item2 = g.sym['wBreedMon2Item'][1]

    def egg_nature(stone1, stone2, n1, n2):
        g.wr('wBreedMon1Marks', n1 << 3 | 2); g.wr('wBreedMon2Marks', n2 << 3 | 6); g.wr('wEggMonMarks', 0)
        g.wr('wBreedMon1Item', 0); g.wr('wBreedMon2Item', 0)
        setup = ''
        for on, addr in ((stone1, item), (stone2, item2)):
            if on:
                setup += f'\tld hl, EVERSTONE\n\tcall {gi}\n\tld [{addr}], a\n'
        g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb 0\n\tdw TestAsm\n\tdb callasm_command\n\tdb {b}\n\tdw {a}\n\tend\nTestAsm:\n{setup}\tret')
        g.frames(6)
        v = g.rd('wEggMonMarks')
        return v >> 3, v & 7

    check('Everstone on the first parent: its nature', egg_nature(True, False, 13, 4) == (13, 0))
    check('Everstone on the second parent: its nature', egg_nature(False, True, 13, 4) == (4, 0))
    check('Everstone on both: the first parent\'s', egg_nature(True, True, 13, 4) == (13, 0))
    rolls = set()
    for k in range(12):
        g.frames(7 + 3 * k)
        rolls.add(egg_nature(False, False, 13, 4)[0])
    check('no Everstone: a random nature (0-24)', len(rolls) >= 4 and max(rolls) < 25, sorted(rolls))

    # ---- the Mint
    g = fresh([('MACHOP', 20)])
    set_nature(g, 0)
    neutral = recalc(g)
    t, left = use_mint(g, (0, 2))       # raise Attack, lower Sp. Atk: Adamant
    check('Mint: raise Attack, lower Sp. Atk = Adamant, stats recalculated, the Mint used up',
          nature(g) == 3 and stats(g) == expect(neutral, 3) and left == 0 and R.said(t, 'Adamant'), f'{nature(g)} {stats(g)} {t[-4:]}')
    t, left = use_mint(g, (0, 2))
    check('Mint: the same nature again: no effect, the Mint kept', nature(g) == 3 and left == 1 and R.said(t, 'effect'), t[-3:])
    t, left = use_mint(g, (4, 0))       # raise Speed, lower Attack: Timid
    check('Mint: raise Speed, lower Attack = Timid', nature(g) == 10 and stats(g) == expect(neutral, 10) and left == 0, f'{nature(g)} {t[-3:]}')
    t, left = use_mint(g, (2, 2))       # the same stat twice: neutral
    check('Mint: the same stat twice = a neutral nature (Hardy)', nature(g) == 0 and stats(g) == neutral and left == 0 and R.said(t, 'Hardy'), f'{nature(g)} {t[-3:]}')
    t, left = use_mint(g, (1, 1))
    check('Mint: neutral on a neutral Pokemon: no effect', nature(g) == 0 and left == 1, t[-3:])
    t, left = use_mint(g, (0, 1), confirm=False)
    check('Mint: answering No keeps everything', nature(g) == 0 and left == 1, t[-3:])
    for step in (0, 1):
        t, left = use_mint(g, (3, 0), back_at=step)
        check(f'Mint: B at menu {step + 1} backs out', nature(g) == 0 and left == 1, t[-3:])
    marks = g.rd(f'wPartyMon1+{g.const("MON_MARKS")}')

    # every pair through the Mint's own arithmetic (the nature set = raised * 5 + lowered)
    bad = []
    for r in range(5):
        for l in range(5):
            if r == l:
                continue
            set_nature(g, 0)
            use_mint(g, (r, l))
            if nature(g) != MENU[r] * 5 + MENU[l]:
                bad.append((r, l, nature(g)))
    check('Mint: all 20 raise/lower pairs give the right nature', not bad, str(bad))

    # ---- the stats screen
    g = fresh([('MACHOP', 20)])
    set_nature(g, 3)
    recalc(g)
    g.press('START', after=60); g.press('A', after=60); g.press('A', after=40); g.press('A', after=150)
    g.press('R', after=90); g.press('R', after=90)
    t = g.screen_text()
    R.shot(g, 'stats_nature.png')
    check('stats screen: the nature\'s name on the stats page', 'Adamant' in t, ' '.join(t.split())[-80:])

    # ---- the raised stat's row in blue, the lowered stat's in red (columns 1-7)
    def tints(g):
        am = g.sym['wAttrmap'][1]
        return {r: [g.rd(am + r * 20 + c) for c in range(1, 8)] for r in range(9, 15)}

    def tinted(row, attr, text):
        # the label and the mark (columns 1-4) and each digit have the attribute; a blank keeps 0
        return row[:4] == [attr] * 4 and all((a == attr) == (ch != ' ') for a, ch in zip(row[4:], text[5:8]))

    rows, text = tints(g), t.split('\n')
    red, blue = 0x08 | 7, 0x08 | 2  # VRAM bank 1 + the nature palette / the exp bar's palette
    # Adamant: Attack (row 10) up, Sp. Atk (row 12) down
    check('stats screen: Attack\'s row uses the blue palette and Sp. Atk\'s the red one',
          tinted(rows[10], blue, text[10]) and tinted(rows[12], red, text[12])
          and all(not any(rows[r]) for r in (9, 11, 13, 14)), str(rows))
    pal = [g.rd(f'wBGPals2+{7 * 8 + i}') for i in range(8)]
    check('stats screen: the nature palette has the page colour, red and black',
          pal[0:2] == [g.rd('wBGPals2'), g.rd('wBGPals2+1')] and pal[4] | pal[5] << 8 == 27 | 4 << 5 | 4 << 10
          and pal[6:8] == [0, 0], str(pal))
    g.press('A', after=120)
    check('stats screen: no tint on the DVs sub-page', not any(any(r) for r in tints(g).values()), str(tints(g)))
    g.press('A', after=120); g.press('A', after=120)
    check('stats screen: the tint is back on the stats sub-page', tinted(tints(g)[10], blue, text[10]), str(tints(g)))
    g.press('R', after=120)
    check('stats screen: no tint on the next page', not any(any(r) for r in tints(g).values()), str(tints(g)))
    g = fresh([('MACHOP', 20)])
    set_nature(g, 0)
    recalc(g)
    g.press('START', after=60); g.press('A', after=60); g.press('A', after=40); g.press('A', after=150)
    g.press('R', after=90); g.press('R', after=90)
    check('stats screen: a neutral nature tints nothing', not any(any(r) for r in tints(g).values()), str(tints(g)))

    bad = [n for n, ok in R.T.RESULTS if not ok]
    print(f'{len(R.T.RESULTS) - len(bad)}/{len(R.T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
