"""Small pics (engine/battle/shrink_pic.asm, fill_pic.asm): LoadSmallMonPic's 16 tiles for the
front and back pic of every species and Unown letter against tools/small_pic_hints.py's,
byte for byte; GetSmallMonPic's copy into VRAM; a hand-made small pic when the ROM lists one.

usage: test_shrink_pic.py ROM SYM STATE [--small SPECIES:front|back:FILE.2bpp ...] [--sheet OUT.png]
    --small: the ROM was built with that pic in SmallFrontPics/SmallBackPics
    --sheet: the game's own small pics as a picture
"""
import os, re, sys
from battle_test import Game, free_space, assemble_block
from harness import vram
from scripts import CSE

sys.path.insert(0, CSE + '/tools')
import shrink_table
import small_pic_hints

ROM, SYM, STATE = sys.argv[1:4]
MAP = SYM[:-4] + '.map'
RESULTS = []


def check(name, ok, info=''):
    RESULTS.append((name, bool(ok)))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''))


def species_pics():
    """[(16-bit index, front folder, back folder)] from PokemonPicPointers, and the Unown letters' folders."""
    folder = {}
    for l in open(f'{CSE}/gfx/pics.asm', encoding='latin-1'):
        m = re.match(r'(\w+):\s*INCBIN "gfx/pokemon/(\w+)/(front|back)', l)
        if m:
            folder[m.group(1)] = m.group(2)

    def entries(path, label):
        out, on = [], False
        for l in open(path, encoding='latin-1'):
            l = l.split(';')[0].strip()
            if l.startswith(label):
                on = True
            elif on and l.startswith('dba '):
                out.append(folder[l[4:].strip()])
            elif on and l.startswith('dbw '):
                out.append(None)
        return out
    mons = entries(f'{CSE}/data/pokemon/pic_pointers.asm', 'PokemonPicPointers::')
    unown = entries(f'{CSE}/data/pokemon/unown_pic_pointers.asm', 'UnownPicPointers::')
    return ([(i, mons[2 * i], mons[2 * i + 1]) for i in range(len(mons) // 2) if mons[2 * i]],
            [(unown[2 * i], unown[2 * i + 1]) for i in range(len(unown) // 2)])


class Shrinker:
    def __init__(self):
        g = self.g = Game(ROM, SYM, STATE)
        self.p = g.sym['wStringBuffer1'][1]
        s = lambda n: g.sym[n][1]
        bank = next(b for b in range(0x7e, 0, -1) if self._room(b))
        org = free_space(MAP, bank, 0x80)
        common = (f'\tld a, [${self.p:04x}]\n\tld l, a\n\tld a, [${self.p + 1:04x}]\n\tld h, a\n'
                  f'\tcall ${s("GetPokemonIDFromIndex"):04x}\n\tld [${s("wCurPartySpecies"):04x}], a\n'
                  f'\tld a, [${self.p + 2:04x}]\n\tld [${s("wUnownLetter"):04x}], a\n'
                  f'\tld a, [${self.p + 3:04x}]\n\tld c, a\n')
        done = f'\tld a, 1\n\tld [${self.p + 4:04x}], a\n\tret\n'
        far = lambda n: f'\trst $08\n\tdb ${g.sym[n][0]:02x}\n\tdw ${s(n):04x}\n'
        code = assemble_block('TestStub:\n' + common + far('LoadSmallMonPic') + done
                              + 'TestStub2:\n' + common + '\tld de, $9600\n' + far('GetSmallMonPic') + done, bank, org)
        g.poke_rom(bank * 0x4000 + org - 0x4000, code)
        self.bank, self.org = bank, org
        self.org2 = org + code.index(code[:8], 8)

    def _room(self, bank):
        try:
            free_space(MAP, bank, 0x80)
            return True
        except RuntimeError:
            return False

    def run(self, index, side, letter=0, vram_copy=False):
        g = self.g
        g.wr('wStringBuffer1', [index & 0xff, index >> 8, letter, 1 if side == 'front' else 0, 0])
        org = self.org2 if vram_copy else self.org
        g.run_script(f'\tdb callasm_command\n\tdb ${self.bank:02x}\n\tdw ${org:04x}\n\tend')
        for _ in range(200):
            g.frames(4)
            if g.rd('wStringBuffer1+4'):  # by label: another WRAM bank is selected while the pic is made
                break
        else:
            raise RuntimeError(f'the stub did not finish for {index} {side}')
        g.frames(2)
        if vram_copy:
            return vram(g)[0x1600:0x1700]
        return bytes(g.rd('wSmallPic', 256))


def main():
    args = sys.argv[4:]
    small = {}
    for i, a in enumerate(args):
        if a == '--small':
            sp, side, path = args[i + 1].split(':')
            small[(sp, side)] = open(path, 'rb').read()
    sheet = args[args.index('--sheet') + 1] if '--sheet' in args else None
    mons, unown = species_pics()
    sh = Shrinker()
    g = sh.g
    unown_index = g.const16('UNOWN')
    small_index = {(g.const16(sp), side): data for (sp, side), data in small.items()}
    todo = [(i, 0, f, b) for i, f, b in mons if i != unown_index]
    todo += [(unown_index, n + 1, f, b) for n, (f, b) in enumerate(unown)]
    bad, got = [], {}
    for index, letter, front, back in todo:
        for side, name in (('front', front), ('back', back)):
            want = small_index.get((index, side)) or small_pic_hints.small_tiles(CSE, name, side)
            out = sh.run(index, side, letter)
            got[(name, side)] = out
            if out != want:
                bad.append(f'{name} {side}')
    n = 2 * len(todo)
    check(f'LoadSmallMonPic matches the tool for {n} pics ({len(mons)} species, {len(unown)} Unown letters)',
          not bad, f'{len(bad)} differ: {bad[:8]}' if bad else '')
    for (index, side), data in small_index.items():
        check(f'hand-made small pic used for species {index} {side}', sh.run(index, side) == data)
        other = 'back' if side == 'front' else 'front'
        if (index, other) not in small_index:
            name = next(f if other == 'front' else b for i, f, b in mons if i == index)
            check(f'species {index} {other}: still the scaled pic',
                  sh.run(index, other) == small_pic_hints.small_tiles(CSE, name, other))
    for index, letter, front, back in (todo[0], todo[142], todo[-1]):
        for side, name in (('front', front), ('back', back)):
            check(f'GetSmallMonPic copies {name} {side} into VRAM',
                  sh.run(index, side, letter, vram_copy=True) == got[(name, side)])
    sizes = {}
    for index, letter, front, back in todo:
        w = len(shrink_table.load_pic(CSE, front, 'front')) // 8
        sizes[w] = sizes.get(w, 0) + 1
    check('front pics of 5, 6 and 7 tiles were all covered', set(sizes) == {5, 6, 7}, sizes)
    if sheet:
        from PIL import Image
        names = [(f, b) for _, _, f, b in todo]
        im = Image.new('L', (20 * 68, -(-len(names) // 10) * 34), 255)
        for i, (f, b) in enumerate(names):
            for j, (name, side) in enumerate(((f, 'front'), (b, 'back'))):
                px = shrink_table.tiles_to_pixels(got[(name, side)], 4, 4)
                cell = Image.new('L', (32, 32))
                cell.putdata([shrink_table.GREYS[c] for row in px for c in row])
                im.paste(cell, ((i % 10) * 136 + j * 68, (i // 10) * 34))
        im.save(sheet)
    fails = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(fails)}/{len(RESULTS)} passed')
    sys.exit(1 if fails else 0)


if __name__ == '__main__':
    main()
