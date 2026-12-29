"""The starter pick in the three labs (game/starter_pick.asm): any of the three Poke Balls
opens the pick-one screen with the origin's six starters. For each lab and origin the
player takes one (a different option each time): the species joins the party and the
directions scene ends with EVENT_GOT_A_POKEMON. In Elm's lab the three balls are gone
afterwards; in Oak's and Birch's they stay, and a ball no longer offers a starter. One
cancel per lab: nothing is given and the balls stay.

usage: test_starter_pick.py ROM SYM STATE
"""
import sys
from battle_test import Game

ROM, SYM, STATE = sys.argv[1:4]
results = []

ORIGINS = {
    'KANTO': ['CHARMANDER', 'SQUIRTLE', 'BULBASAUR', 'PIKACHU', 'EEVEE', 'DELIBIRD'],
    'JOHTO': ['CYNDAQUIL', 'TOTODILE', 'CHIKORITA', 'TOGEPI', 'MAREEP', 'DELIBIRD'],
    'HOENN': ['TORCHIC', 'MUDKIP', 'TREECKO', 'RALTS', 'ARON', 'DELIBIRD'],
    'ALOLA': ['LITTEN', 'POPPLIO', 'ROWLET', 'AVULPIX', 'AGRIMER', 'DELIBIRD'],
    'REDDIT': ['CYNDAQUIL2', 'TOTODILE2', 'CHIKORITA2', 'VULPIX2', 'ABRA2', 'DELIBIRD'],
    'BETA': ['HONOBEA', 'KURUSU', 'KOTORA', 'SUNBOU', 'VULPIX2', 'DELIBIRD'],
}
ELM_BALLS = ['EVENT_CYNDAQUIL_POKEBALL_IN_ELMS_LAB', 'EVENT_TOTODILE_POKEBALL_IN_ELMS_LAB',
             'EVENT_CHIKORITA_POKEBALL_IN_ELMS_LAB']
OTHER_BALLS = ['EVENT_GOT_CYNDAQUIL_FROM_ELM', 'EVENT_GOT_TOTODILE_FROM_ELM',
               'EVENT_GOT_CHIKORITA_FROM_ELM']
# map, the tiles below the three balls, their scripts, their hide flags
LABS = [
    ('OAKS_LAB', [(6, 4), (7, 4), (8, 4)],
     ['OakLeftPokeBallScript', 'OakMiddlePokeBallScript', 'OakRightPokeBallScript'], OTHER_BALLS),
    ('ELMS_LAB', [(6, 4), (7, 4), (8, 4)],
     ['LeftPokeBallScript', 'MiddlePokeBallScript', 'RightPokeBallScript'], ELM_BALLS),
    ('BIRCHS_LAB', [(8, 2), (9, 2), (10, 2)],
     ['BirchLeftPokeBallScript', 'BirchMiddlePokeBallScript', 'BirchRightPokeBallScript'],
     OTHER_BALLS),
]


def check(name, ok, info=''):
    results.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def flag(g, name, value=None):
    e = g.const16(name)
    addr = f'wEventFlags+{e // 8}'
    b = g.rd(addr)
    if value is None:
        return bool(b >> (e % 8) & 1)
    g.wr(addr, b | 1 << (e % 8) if value else b & ~(1 << (e % 8)) & 0xff)


def species_index(g, mon_id):
    b = g.rd(f'wPokemonIndexTableEntries+{(mon_id - 1) * 2}', 2)
    return b[0] | b[1] << 8


def party(g):
    return [species_index(g, g.rd(f'wPartySpecies+{i}')) for i in range(g.rd('wPartyCount'))]


def press(g, key, after=30):
    g.press(key, hold=2, after=after)
    g.frames(20)


def shown(g):
    """The name the pick-one screen shows for the highlighted option."""
    return g.screen_text().split('\n')[5][9:].strip()


def start(lab, origin, ball):
    mapc, tiles, scripts, balls = lab
    g = Game(ROM, SYM, STATE)
    g.load(STATE)
    for o in ORIGINS:
        flag(g, f'EVENT_ORIGIN_{o}', o == origin)
    for f in balls + ['EVENT_GOT_A_POKEMON']:
        flag(g, f, False)
    g.wr('wPartyCount', 1)
    g.wr('wPartySpecies+1', 0xff)
    x, y = tiles[ball]
    # Elm's lab opens with a walk-in scene unless its scene is past it
    g.wr('wElmsLabSceneID', 1)  # SCENE_ELMSLAB_CANT_LEAVE
    g.run_script(f'\twarp {mapc}, {x}, {y}\n\tend')
    g.frames(240)
    bank, addr = g.sym[scripts[ball]]
    g.run_script(f'\tdb farscall_command\n\tdb {bank}\n\tdw {addr}\n\tend')
    g.frames(180)
    return g


def finish(g, limit=150):
    """Press A until no script runs."""
    for _ in range(limit):
        if not g.rd('wScriptRunning'):
            g.frames(30)
            if not g.rd('wScriptRunning'):
                return True
        press(g, 'A', 20)
    return False


def case_pick(lab, origin, option, ball):
    mapc, _, _, balls = lab
    g = start(lab, origin, ball)
    names = []
    want = ORIGINS[origin]
    n = len(want)
    for i in range(n):
        names.append(shown(g))
        if i < n - 1:
            press(g, 'R')
    for _ in range(n - 1 - option):
        press(g, 'L')
    before = party(g)
    press(g, 'A', 40)   # "Is this OK?"
    press(g, 'A', 60)   # Yes
    done = finish(g)
    after = party(g)
    got = after[len(before):]
    gone = [flag(g, f) for f in balls]
    ok = (done and len(set(names)) == n == 6 and got == [g.const16(want[option])]
          and gone == [mapc == 'ELMS_LAB'] * 3 and flag(g, 'EVENT_GOT_A_POKEMON'))
    if ok and mapc != 'ELMS_LAB':
        # the ball again: its "look at" text, no second starter
        bank, addr = g.sym[lab[2][ball]]
        g.run_script(f'\tdb farscall_command\n\tdb {bank}\n\tdw {addr}\n\tend')
        g.frames(120)
        ok = finish(g) and party(g) == after
    check(f'{mapc} {origin}: ball {ball + 1}, option {option + 1} gives {want[option]}', ok,
          f'shown {names}, script ended {done}, new {got} want {g.const16(want[option])}, '
          f'balls gone {gone}, party after a second look {party(g)}, got-a-mon {flag(g, "EVENT_GOT_A_POKEMON")}')


def case_cancel(lab):
    mapc, _, _, balls = lab
    g = start(lab, 'JOHTO', 1)
    before = party(g)
    press(g, 'B', 60)
    done = finish(g)
    ok = (done and party(g) == before and not any(flag(g, f) for f in balls)
          and not flag(g, 'EVENT_GOT_A_POKEMON'))
    check(f'{mapc}: backing out gives nothing and keeps the balls', ok,
          f'script ended {done}, party {party(g)}, balls {[flag(g, f) for f in balls]}')


def main():
    only = sys.argv[4:]
    for lab in LABS:
        if only and lab[0] not in only:
            continue
        for i, origin in enumerate(ORIGINS):
            case_pick(lab, origin, (i + 2 * LABS.index(lab)) % 6, i // 2)
        case_cancel(lab)
    print(f'{sum(results)}/{len(results)} passed')
    sys.exit(0 if all(results) else 1)


if __name__ == '__main__':
    main()
