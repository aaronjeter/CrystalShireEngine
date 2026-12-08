"""Huffman text: screens that read text in other ways than a text box, recorded on
one build, to compare with another build's.

    python3 test_huffman_screens.py ROM SYM STATE OUT.json
    python3 test_huffman_screens.py compare NEW.json OLD.json

Recorded: Pokédex entry pages (both pages, several species), the radio's Pokédex
show (its lines), the journal's mission description and step hints, ability,
item and move descriptions, Pokédex page 2 as the printer finds it, and the
other radio shows' lines.
"""
import json
import sys

if sys.argv[1] == 'compare':
    a, b = (json.load(open(p)) for p in sys.argv[2:4])
    bad = 0
    for key in sorted(set(a) | set(b)):
        if a.get(key) != b.get(key):
            bad += 1
            print('DIFF', key)
            for x, y in zip(a.get(key, []), b.get(key, [])):
                if x != y:
                    print('  new:\n' + x + '\n  old:\n' + y)
                    break
    print(f'{len(a)} screens recorded: {bad} different')
    sys.exit(1 if bad else 0)

ROM, SYM, STATE, OUT = sys.argv[1:5]
sys.argv = sys.argv[:4]
import test_pokedex_list as P  # noqa: E402  (reads ROM SYM STATE from argv)
import test_journal as J  # noqa: E402
from battle_test import Game  # noqa: E402

DEX = [1, 4, 25, 37, 130, 150, 152, 197, 249, 252, 282, 384, 387]
out = {}


def text_rows(g, y0=0, y1=18):
    return '\n'.join(g.screen_text().split('\n')[y0:y1])


def dex_pages():
    for i in DEX:
        g = P.new()
        g.wr('wPrevDexEntry', [i & 0xff, i >> 8])
        P.open_dex(g)
        screens = []
        for key in ('A', 'A', 'A', 'B'):
            g.press(key, after=150)
            screens.append(text_rows(g))
        out[f'dex {i}'] = screens


def far(g, label):
    b, a = g.sym[label]
    return f'\trst $08\n\tdb ${b:02x}\n\tdw ${a:04x}\n'


def call_asm(g, code, before='', after=''):
    """Run asm code (ROM0, after the script) from an event script."""
    g.run_script(f'TestScript:\n{before}\tcallasm .code\n{after}\tend\n.code\n{code}\tret\n')
    g.frames(10)
    for _ in range(400):
        if not g.rd('wScriptRunning'):
            break
        g.frames(5)


def radio_dex_show():
    for slot in range(6):
        g = Game(ROM, SYM, STATE)
        sp = g.rd('wPartySpecies', 6)[slot]
        if sp in (0, 0xff):
            continue
        g.run_script('\topentext\n\tend\n')
        g.frames(60)
        g.wr('wCurPartySpecies', sp)
        screens = []
        # PokedexShow2..8 print the category and then the entry, a line at a time
        for step in range(2, 9):
            call_asm(g, far(g, f'PokedexShow{step}'))
            g.frames(30)
            screens.append(text_rows(g, 12))
        out[f'radio dex slot {slot}'] = screens


def journal():
    g = J.open_journal()
    screens = []
    for n in range(3):
        g.press('A', after=60)
        screens.append(text_rows(g))
        for key in 'DDDDDD':
            g.press(key, after=20)
            screens.append(text_rows(g, 11))
        g.press('B', after=40)
        g.press('D', after=20)
    out['journal'] = screens


def abilities():
    g = Game(ROM, SYM, STATE)
    g.run_script('\topentext\n\tend\n')
    g.frames(60)
    screens = []
    for ability in range(1, 60, 3):
        call_asm(g, f'\tld a, {ability}\n\tld hl, $c4a0 + 20 * 14 + 1\n' + far(g, 'PlaceAbilityDescription'))
        screens.append(text_rows(g, 12))
    out['abilities'] = screens


def descriptions(kind, indexes, per_load=20):
    """Item or move descriptions, printed by the game's own routine at row 14."""
    screens = []
    for start in range(0, len(indexes), per_load):
        g = Game(ROM, SYM, STATE)
        g.run_script('\topentext\n\tend\n')
        g.frames(60)
        for i in indexes[start:start + per_load]:
            if kind == 'item':
                code = (f'\tld hl, {i}\n\tcall {g.sym["GetItemIDFromIndex"][1]}\n\tld [{g.sym["wCurSpecies"][1]}], a\n'
                        f'\tld de, $c4a0 + 20 * 14 + 1\n' + far(g, 'PrintItemDescription'))
            else:
                code = (f'\tld hl, {i}\n\tcall {g.sym["GetMoveIDFromIndex"][1]}\n\tld [{g.sym["wCurSpecies"][1]}], a\n'
                        f'\tld hl, $c4a0 + 20 * 14 + 1\n' + far(g, 'PrintMoveDescription'))
            # clear the box's text rows first
            call_asm(g, '\tld hl, $c4a0 + 20 * 13\n\tld bc, 20 * 5\n\tld a, $7f\n\trst $28\n' + code)
            screens.append(f'{kind} {i}\n' + text_rows(g, 12))
    out[f'{kind} descriptions'] = screens


def printer_pages():
    """Page 2 of Pokédex entries through GetDexEntryPagePointer (the printer's way)."""
    g = Game(ROM, SYM, STATE)
    g.run_script('\topentext\n\tend\n')
    g.frames(60)
    screens = []
    for i in DEX:
        sp = None
        code = (f'\tld hl, {i}\n\tcall {g.sym["GetPokemonIDFromIndex"][1]}\n\tld b, a\n\tld c, 2\n'
                + far(g, 'GetDexEntryPagePointer') +
                '\tld hl, $c4a0 + 20 * 13\n\tpush bc\n\tpush de\n\tld bc, 20 * 5\n\tld a, $7f\n\trst $28\n'
                '\tpop de\n\tpop bc\n\tld a, b\n\tld hl, $c4a0 + 20 * 14 + 1\n'
                f'\tcall {g.sym["FarPlaceString"][1]}\n')
        call_asm(g, code)
        screens.append(f'dex page 2 {i}\n' + text_rows(g, 12))
    out['printer pages'] = screens


def radio_shows():
    """The other radio shows' lines (uncompressed text, read byte by byte)."""
    for show, steps in (('OaksPKMNTalk', range(1, 15)), ('LuckyNumberShow', range(1, 14)),
                        ('BenMonMusic', range(1, 4))):
        g = Game(ROM, SYM, STATE)
        g.run_script('\topentext\n\tend\n')
        g.frames(60)
        screens = []
        for step in steps:
            if f'{show}{step}' not in g.sym.d:
                continue
            call_asm(g, far(g, f'{show}{step}'))
            g.frames(30)
            screens.append(f'{show}{step}\n' + text_rows(g, 12))
        out[f'radio {show}'] = screens


def main():
    dex_pages()
    radio_dex_show()
    journal()
    abilities()
    descriptions('item', list(range(1, 1804, 7)))
    descriptions('move', list(range(1, 374, 2)))
    printer_pages()
    radio_shows()
    json.dump(out, open(OUT, 'w'), indent=0)
    print(f'{sum(len(v) for v in out.values())} screens recorded')


main()
