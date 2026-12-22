"""The credits pages after the Hall of Fame and after Red.

A turns the page and the last page ("The End") ends the credits; B skips to the
last page only when the Hall of Fame had been entered before.

usage: test_credits.py ROM SYM STATE [--shots DIR]
"""
import sys
import test_region_travel as R

check = R.check
PAGES = 12
# a word from each page (the screen reader has no "é" and no pre-drawn tiles)
WORDS = ['LOW BUDGET CRYSTAL', 'pret pokecrystal', 'Megaman-Omega', 'SageDeoxys', 'HexTheSpriter', 'SkidMarc25',
         'Polished Crystal', 'Vulcandth', 'Snorelaxe', None, 'Thanks for', None]


def text(g):
    return ' '.join(g.screen_text().split())


def start(command, hof_before, league='LEAGUE_KANTO'):
    g = R.setup(badges=8)
    g.wr('wStatusFlags', (g.rd('wStatusFlags') & ~(1 << g.const('STATUSFLAGS_HALL_OF_FAME_F')))
         | (hof_before << g.const('STATUSFLAGS_HALL_OF_FAME_F')))
    g.run_script(f'\t{command}' + (f' {league}' if command == 'halloffame' else '') + '\n\tend\n')
    # the Hall of Fame scene needs A; stop pressing once the title page is up
    for i in range(400):
        g.frames(30)
        if 'LOW BUDGET CRYSTAL' in text(g):
            return g, i
        if command.startswith('halloffame') and i % 4 == 3:
            g.press('A', after=4)
            if 'LOW BUDGET CRYSTAL' in text(g):
                return g, i
    return g, None


def page(g):
    return g.rd('wCreditsPos')


def leave(g, name, where):
    g.press('A', after=30)
    for _ in range(40):
        g.frames(30)
        if where and g.rd('wScriptRunning') == 0 and R.at(g, where):
            break
    g.frames(120)
    R.shot(g, f'{name}_after.png')
    if where:
        check(f'{name}: ends in {where}', R.at(g, where), R.here(g))
    else:
        # the game restarts after a Hall of Fame entry (it was saved there)
        check(f'{name}: the game restarted (title screen)', R.here(g) == (0, 0, 0, 0), R.here(g))


def case(name, command, where):
    # first time: B does nothing, A goes through every page
    g, n = start(command, 0)
    check(f'{name} first: the title page shows', n is not None)
    if n is None:
        return
    check(f'{name} first: the post-credits tune plays', g.rd('wMusicID', 2) == [g.const('MUSIC_POST_CREDITS') & 0xff,
                                                                                 g.const('MUSIC_POST_CREDITS') >> 8])
    for _ in range(3):
        g.press('B', after=20)
    check(f'{name} first: B does not skip', page(g) == 0, page(g))
    seen = []
    for p in range(PAGES):
        g.frames(20)
        ok = page(g) == p and (WORDS[p] is None or WORDS[p] in text(g))
        seen.append(ok)
        if not ok:
            print('   page', p, page(g), text(g))
        R.shot(g, f'{name}_page{p:02d}.png')
        if p < PAGES - 1:
            g.press('A', after=20)
    check(f'{name} first: A shows all {PAGES} pages in order', all(seen), seen)
    g.press('B', after=30)
    check(f'{name} first: B does not leave the last page', page(g) == PAGES - 1 and g.rd('wScriptRunning') != 0)
    leave(g, f'{name} first', where)

    # later: B skips to the last page, A leaves
    g, n = start(command, 1, 'LEAGUE_HOENN')
    check(f'{name} later: the title page shows', n is not None)
    if n is None:
        return
    g.press('A', after=20)
    check(f'{name} later: A still turns the page', page(g) == 1, page(g))
    g.press('B', after=20)
    check(f'{name} later: B skips to the last page', page(g) == PAGES - 1, page(g))
    R.shot(g, f'{name}_skipped.png')
    g.press('B', after=20)
    check(f'{name} later: B stays on the last page', page(g) == PAGES - 1 and g.rd('wScriptRunning') != 0)
    leave(g, f'{name} later', where)


def main():
    case('Red', 'credits', 'SILVER_CAVE_OUTSIDE')
    case('Hall of Fame', 'halloffame', None)
    bad = [n for n, ok in R.T.RESULTS if not ok]
    print(f'{len(R.T.RESULTS) - len(bad)}/{len(R.T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
