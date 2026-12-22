"""The Pokédex Evolution page's family list (Pokedex_BuildEvoList).

A family's evolutions come before the forms its members change into and back from, and a
form with its own evolution line is listed on that line. Playtest bug (Dec 7): Vulpix's
page showed Kanto Ninetales as reached with a Fire Stone (from Vulpix's Water Stone form)
and hid its level-30 evolution.

Each case builds the list for one species (callasm) and compares it, member by member
(species, stage, method), with the expected page; Vulpix's page is also checked on screen.

usage: test_pokedex_evos.py ROM SYM STATE
"""
import sys

import battle_test as bt
from battle_test import Game

ROM, SYM, STATE = sys.argv[1:4]
RESULTS = []


def check(name, ok, info=''):
    RESULTS.append((name, bool(ok)))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''))


L, I, H = 'EVOLVE_LEVEL', 'EVOLVE_ITEM', 'EVOLVE_HAPPINESS'
# viewed species: [(member, stage, method of the member's evolution or form change)]
FAMILIES = {
    'VULPIX': [('VULPIX', 0, None), ('NINETALES', 1, L), ('VULPIX2', 0, I), ('NINETALES2', 1, L),
               ('AVULPIX', 0, I), ('ANINETALES', 1, L)],
    'AVULPIX': [('AVULPIX', 0, None), ('ANINETALES', 1, L), ('VULPIX2', 0, I), ('NINETALES2', 1, L),
                ('VULPIX', 0, I), ('NINETALES', 1, L)],
    'NINETALES': [('VULPIX', 0, None), ('NINETALES', 1, L), ('VULPIX2', 0, I), ('NINETALES2', 1, L),
                  ('AVULPIX', 0, I), ('ANINETALES', 1, L)],
    'PONYTA': [('PONYTA', 0, None), ('RAPIDASH', 1, L), ('GPONYTA', 0, I), ('GRAPIDASH', 1, L),
               ('PONYTA2', 0, I), ('RAPIDASH2', 1, L)],
    'ABRA': [('ABRA', 0, None), ('KADABRA', 1, L), ('ALAKAZAM', 2, L), ('ABRA2', 0, I), ('KADABRA2', 1, L),
             ('ALAKAZAM2', 2, L)],
    'CHIKORITA': [('CHIKORITA', 0, None), ('BAYLEEF', 1, L), ('MEGANIUM', 2, L), ('CHIKORITA2', 0, I),
                  ('BAYLEEF2', 1, L), ('MEGANIUM2', 2, L)],
    # unchanged families
    'ODDISH': [('ODDISH', 0, None), ('GLOOM', 1, L), ('VILEPLUME', 2, I), ('BELLOSSOM', 2, I)],
    'SLOWPOKE': [('SLOWPOKE', 0, None), ('SLOWBRO', 1, L), ('SLOWBROX', 2, I), ('SLOWKING', 1, I)],
    'EEVEE': [('EEVEE', 0, None)] + [(m, 1, I) for m in ('JOLTEON', 'VAPOREON', 'FLAREON', 'ESPEON', 'UMBREON',
                                                         'SYLVEON', 'LEAFEON', 'GLACEON')],
    'ZUBAT': [('ZUBAT', 0, None), ('GOLBAT', 1, L), ('CROBAT', 2, H)],
}


def species_indexes():
    """Species constant -> 16-bit index (g.const is 8-bit), from constants/pokemon_constants.asm."""
    import os, re
    out, n, on = {}, 0, False
    for line in open(os.path.join(os.environ.get('CSE', '.'), 'constants/pokemon_constants.asm')):
        if re.match(r'\s*const_def 1', line):
            if on:
                break
            on = True
            continue
        if not on:
            continue
        if re.match(r'DEF NUM_POKEMON', line):
            break
        m = re.match(r'\s*const\s+(\w+)', line)
        if m:
            n += 1
            out[m.group(1)] = n
        elif re.match(r'\s*const_skip', line):
            n += 1
    return out


SPECIES = species_indexes()


def build(g, species):
    """Pokedex_BuildEvoList for species index `species`: [(index, stage, EVOLVE_*)]. The
    harness's script call sometimes doesn't start (the list is left as it was): retried."""
    for _ in range(4):
        got = build_once(g, species)
        if got and all(0 < m <= len(SPECIES) for m, _, _ in got):
            break
        g.frames(60)
    return got


def build_once(g, species):
    bk, ad = g.sym['Pokedex_BuildEvoList']
    cnt = g.sym['wDexMoveCount'][1]
    g.wr('wDexEvoViewed', [species & 0xff, species >> 8])
    g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb ${bk:02x}\n\tdw ${ad:04x}\n'
                 f'\treadmem ${cnt:04x}\n\tend\n')
    g.frames(30)
    while g.rd('wScriptRunning'):
        g.frames(5)
    n = g.rd('wScriptVar')
    raw = g.rd('wDexEvoList', 7 * n)
    return [(raw[7 * i] | raw[7 * i + 1] << 8, raw[7 * i + 2], raw[7 * i + 3]) for i in range(n)]


def main():
    g = Game(ROM, SYM, STATE)
    for viewed, fam in FAMILIES.items():
        want = [(SPECIES[m], st, g.const(e) if e else 0) for m, st, e in fam]
        got = build(g, SPECIES[viewed])
        check(f'{viewed}: ' + ', '.join(f'{m}@{st}' for m, st, _ in fam), got == want, (got, want))

    # Vulpix's page on screen
    import test_pokedex_list as P
    g = P.new()
    i = SPECIES['VULPIX']
    g.wr('wPrevDexEntry', [i & 0xff, i >> 8])
    P.open_dex(g)
    g.press('A', after=120)
    for _ in range(3):
        g.press('R', after=90)
    rows = [r.strip() for r in g.screen_text().split('\n')]
    check('Vulpix\'s page: no Fire Stone; Ninetales at Lv.30 under each Vulpix',
          'Fire Stone' not in g.screen_text() and rows.count('Lv.30') == 3 and rows.count('Ninetales') == 3,
          rows)


if __name__ == '__main__':
    sys.argv = sys.argv[:4]
    main()
    n = sum(ok for _, ok in RESULTS)
    print(f'{n}/{len(RESULTS)} passed')
