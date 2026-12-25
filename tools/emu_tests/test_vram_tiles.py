"""The battle field's gradient must not disturb what is loaded into VRAM (battle-gradient.md,
"Tile corruption": its interrupt once ran during an HBlank DMA and during SafeHDMATransfer,
and a font tile or a pic tile came out as garbage). Each battle here is played twice in the
same ROM, once as built and once with LoadFieldGradient patched to return at once (no
gradient, no interrupt), with animations on; at every battle menu the tiles of both VRAM
banks, and the two tilemaps with their attributes, must be the same in both.
    python3 test_vram_tiles.py ROM.gbc ROM.sym STATE [case ...]
"""
import ctypes
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import battle_test as bt
import test_doubles as td
from gb import LIB

ANIMS_ON = 0x01
TILES = 0x1800      # vTiles0-2, then the two tilemaps up to 0x2000, in each bank
BANK = 0x2000

PARTY = [('MEW', 60, None, ['ELECTRIC_TERRAIN', 'SURF', 'GRASSY_TERRAIN', 'TACKLE']),
         ('SNORLAX', 60, None, ['BODY_SLAM', 'EARTHQUAKE', 'SWORDS_DANCE', 'TACKLE']),
         ('GOLEM', 60, None, ['ROCK_THROW', 'DEFENSE_CURL', 'EARTHQUAKE', 'TACKLE'])]
FOES = [(30, 'BLISSEY', None, ['SPLASH']), (30, 'SNORLAX', None, ['SPLASH']), (30, 'CHANSEY', None, ['SPLASH'])]


def vram(g):
    size = ctypes.c_size_t()
    bank = ctypes.c_uint16()
    p = LIB.GB_get_direct_access(g.gb, 3, ctypes.byref(size), ctypes.byref(bank))
    return bytes((ctypes.c_uint8 * size.value).from_address(p))


def no_gradient(g):
    bank, addr = g.sym['LoadFieldGradient']
    g.poke_rom(bank * 0x4000 + addr - 0x4000, [0xc9])  # ret


def watch(b, g, snaps):
    at_menu = b.at_menu

    def menu():
        snaps.append(vram(g))
        return at_menu()
    b.at_menu = menu


def wild_switch(rom, sym, state, plain):
    """The start save's party against a wild Pidgey: the lead's ability pop-up, a switch to
    the fourth Pokémon, two moves."""
    g = bt.Game(rom, sym, state)
    if plain:
        no_gradient(g)
    g.seed()
    g.start_wild('PIDGEY', 5, options=ANIMS_ON)
    snaps = []
    b = bt.Battle(g, [('switch', 3), ('move', 0), ('move', 0)])
    watch(b, g, snaps)
    try:
        b.run(max_steps=40, end_presses=2)
    except Exception:  # the list of actions is over
        pass
    return snaps


def trainer(rom, sym, state, plain, triples):
    """A double or triple battle: two terrains, Surf, Earthquake, ability pop-ups."""
    g = bt.Game(rom, sym, state, rom[:-4] + '.map')
    if plain:
        no_gradient(g)
    g.seed()
    g.clear_bag()
    g.set_party(PARTY)
    g.seed()
    g.set_trainer('COOLTRAINERM', 'Tiles', FOES, doubles='TRIPLES' if triples else True)
    g.seed()
    g.start_battle('COOLTRAINERM', ANIMS_ON)
    n = 3 if triples else 2
    snaps = []
    b = td.DoublesBattle(g, [('move', i, 0) for i in (0, 1, 2, 3, 3) for _ in range(n)])
    watch(b, g, snaps)
    try:
        b.run(max_steps=60, end_presses=6)
    except Exception:
        pass
    return snaps


def raid(rom, sym, state, plain):
    """A raid: two terrains, a bar break."""
    saved = sys.argv
    sys.argv = ['x', rom, sym, state]
    import test_raid as tr
    sys.argv = saved
    snaps = []
    hold = {}

    def first(g):
        g.wr('wOptions', [ANIMS_ON])
        snaps.append(vram(g))
        watch(hold['b'], g, snaps)
    party = [(s, 100, i, m) for s, _, i, m in PARTY]
    tr.Raid(rom, sym, state, party, [('move', i, 0) for i in (0, 1, 2, 3) for _ in range(3)], ['SPLASH'],
            boss=dict(bars=2, phases=((), ())), patch=no_gradient if plain else None, first=first, hold=hold,
            max_menus=12)
    return snaps


CASES = {
    'wild_switch': wild_switch,
    'doubles': lambda *a: trainer(*a, triples=False),
    'triples': lambda *a: trainer(*a, triples=True),
    'raid': raid,
}


def differences(a, b):
    out = []
    for bank in (0, 1):
        for t in range(TILES // 16):
            at = bank * BANK + t * 16
            if a[at:at + 16] != b[at:at + 16]:
                out.append(f'tile ${0x8000 + t * 16:04x} bank {bank}')
        for at in range(TILES, BANK):
            if a[bank * BANK + at] != b[bank * BANK + at]:
                out.append(f'map ${0x8000 + at:04x} bank {bank}')
    return out


def main():
    rom, sym, state = sys.argv[1:4]
    names = sys.argv[4:] or list(CASES)
    bad = 0
    for n in names:
        built = CASES[n](rom, sym, state, False)
        plain = CASES[n](rom, sym, state, True)
        problems = []
        if len(built) != len(plain) or len(built) < 2:
            problems.append(f'{len(built)} menus as built, {len(plain)} without the gradient')
        for i, (a, b) in enumerate(zip(built, plain)):
            d = differences(a, b)
            if d:
                problems.append(f'menu {i}: {len(d)} differ: ' + ', '.join(d[:6]))
        print(('ok   ' if not problems else 'FAIL ') + f'{n} ({len(built)} menus)', problems[:4], flush=True)
        bad += bool(problems)
    print(f'{len(names) - bad}/{len(names)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
