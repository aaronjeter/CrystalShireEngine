"""Saved Pokémon from older builds: MON_FLAGS (the byte that was Pokérus) is cleaned,
and a Pokémon that was shiny by its DVs gets MON_SHINY_F.

- (EV gain ignoring the byte is checked in test_held_items.py)
- Continue on a save without wMonFlagsFormat clears the byte in the party, the
  Day-Care Pokémon and the egg, once; a save that has it keeps the byte
- PC storage: a Pokémon stored now keeps the byte; one stored before (no
  SAVEMON_FORMAT_F in its species high byte) comes back with 0, and with the
  right species either way

usage: test_mon_flags.py ROM SYM STATE   (the .map next to the .sym)
"""
import os
import sys
import tempfile
from battle_test import Game
from harness import H

ROM, SYM, STATE = sys.argv[1:4]
RESULTS = []


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''))


def bank5(g, label, value=None):
    """wSaveExtension is in WRAM bank 5: read or write it through the whole-RAM view."""
    b, a = g.sym[label]
    w = g.wram_full()
    i = b * 0x1000 + a - 0xD000
    if value is not None:
        w[i] = value
    return w[i]


def flags_addrs(g):
    size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    party = [g.sym['wPartyMon1Flags'][1] + i * size for i in range(g.rd('wPartyCount'))]
    return party + [g.sym[n][1] for n in ('wBreedMon1Flags', 'wBreedMon2Flags', 'wEggMonFlags')]


def save_and_continue(g):
    """Save in the game, boot a new emulator from that save and Continue."""
    g.press('START', after=40)
    for _ in range(9):
        if 'Save your' in g.screen_text():
            break
        g.press('D', after=12)
    g.press('A', after=60)
    for _ in range(12):
        g.press('A', after=60)
    g.frames(200)
    path = os.path.join(tempfile.mkdtemp(), 't.sav')
    open(path, 'wb').write(bytes(g.cart_ram()))
    g2 = H(ROM, path, SYM)
    g2.frames(400)
    for _ in range(14):
        g2.press('A', after=50)
    g2.frames(200)
    return g2


def new_game():
    g = Game(ROM, SYM, STATE)
    g.frames(30)
    return g


def main():
    # the boot state came from Continue on the repo's old start save
    g = new_game()
    FORMAT = g.const('MON_FLAGS_FORMAT')
    check('the boot state (Continue on the old start save) has wMonFlagsFormat set',
          bank5(g, 'wMonFlagsFormat') == FORMAT, str(bank5(g, 'wMonFlagsFormat')))

    # an old save: bytes set, no format marker
    g = new_game()
    addrs = flags_addrs(g)
    for a in addrs:
        g.wr(a, 0x13)
    bank5(g, 'wMonFlagsFormat', 0)
    g2 = save_and_continue(g)
    got = [g2.rd(a) for a in addrs]
    check('Continue on a save without the marker: party, Day-Care and egg bytes cleared, marker set',
          g2.rd('wPartyCount') == g.rd('wPartyCount') and not any(got) and bank5(g2, 'wMonFlagsFormat') == FORMAT,
          f'{got} marker {bank5(g2, "wMonFlagsFormat")}')

    # a save with the marker: the bytes are data now and stay
    g = new_game()
    for a in addrs:
        g.wr(a, 0x13)
    g2 = save_and_continue(g)
    got = [g2.rd(a) for a in addrs]
    check('Continue on a save with the marker: the bytes are kept', all(v == 0x13 for v in got), str(got))

    # shininess: a save from before MON_SHINY_F (format 1): shiny by the spd/spc DV byte
    def shiny_setup(fmt):
        g = new_game()
        for i, (dv, bit) in enumerate([(0xff, 0), (0x12, 0), (0x34, 0x80)]):
            g.wr(f'wPartyMon{i + 1}DVs+1', dv)
            a = f'wPartyMon{i + 1}AbilitySlot'
            g.wr(a, (g.rd(a) & 0x7f) | bit)
        bank5(g, 'wMonFlagsFormat', fmt)
        g2 = save_and_continue(g)
        return [g2.rd(f'wPartyMon{i + 1}AbilitySlot') >> 7 for i in range(3)], bank5(g2, 'wMonFlagsFormat'), \
            [g2.rd(f'wPartyMon{i + 1}Flags') for i in range(3)]
    got, marker, flags = shiny_setup(1)
    check('Continue on a format 1 save: the DV-shiny Pokémon gets the shiny bit, the others keep theirs',
          got == [1, 0, 1] and marker == FORMAT, f'{got} marker {marker}')
    got, marker, flags = shiny_setup(FORMAT)
    check('Continue on a current save: DVs no longer make a Pokémon shiny', got == [0, 0, 1], str(got))

    # PC storage
    def swap(g, b_, c_, d_, e_):
        fb, fa = g.sym['SwapStorageBoxSlots']
        rst = 0xc7 | g.sym['FarCall'][1]
        sv = g.sym['wScriptVar'][1]
        g.wr('wScriptVar', 0xee)
        g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb 1\n\tdw .r\n\tend\n.r\n'
                     f'\tld bc, {b_ << 8 | c_}\n\tld de, {d_ << 8 | e_}\n\tdb {rst}, {fb}\n\tdw {fa}\n'
                     f'\tld [${sv:04x}], a\n\tret')
        g.frames(40)
        return g.rd('wScriptVar')

    for legacy in (False, True):
        g = new_game()
        g.seed()
        g.set_party([('SNORLAX', 50, None, ['TACKLE']), ('PIDGEOT', 20, None, ['TACKLE'])])
        species = g.rd('wPartyMon2Species')
        g.wr('wPartyMon2Flags', 0x5a)
        if legacy:  # store it the old way: without the format bit
            a = g.rom_addr('EncodeBufferMon')
            rom = bytes(g.rom()[a:a + 64])
            i = a + rom.index(bytes([0xf6, g.const('SAVEMON_FORMAT_MASK')]))
            g.poke_rom(i + 1, [0])
        r1 = swap(g, 1, 0, 0, 2)
        if legacy:
            g.poke_rom(i + 1, [g.const('SAVEMON_FORMAT_MASK')])
        r2 = swap(g, 0, 0, 1, 1)
        got = g.rd('wPartyMon2Flags')
        ok = r1 == 0 and r2 == 0 and g.rd('wPartyCount') == 2 and g.rd('wPartyMon2Species') == species
        if legacy:
            check('PC: a Pokémon stored the old way comes back with the byte cleared, same species',
                  ok and got == 0, f'{r1} {r2} byte {got:#x} species {g.rd("wPartyMon2Species")} want {species}')
        else:
            check('PC: a Pokémon stored now keeps the byte, same species',
                  ok and got == 0x5a, f'{r1} {r2} byte {got:#x} species {g.rd("wPartyMon2Species")} want {species}')

    # PC storage and shininess: stored with only the flags mark (the build before
    # MON_SHINY_F), a DV-shiny Pokémon comes back shiny; stored now, the bit is kept as it is
    for mark, dv, bit, want, what in [
            (0x80, 0xff, 0, 1, 'stored before the shiny bit, shiny DVs: comes back shiny'),
            (0x80, 0x12, 0, 0, 'stored before the shiny bit, other DVs: not shiny'),
            (0xc0, 0xff, 0, 0, 'stored now with DVs 15/15 and no bit: not shiny'),
            (0xc0, 0x12, 0x80, 1, 'stored now with the bit: shiny')]:
        g = new_game()
        g.seed()
        g.set_party([('SNORLAX', 50, None, ['TACKLE']), ('PIDGEOT', 20, None, ['TACKLE'])])
        species = g.rd('wPartyMon2Species')
        g.wr('wPartyMon2DVs+1', dv)
        g.wr('wPartyMon2AbilitySlot', (g.rd('wPartyMon2AbilitySlot') & 0x7f) | bit)
        a = g.rom_addr('EncodeBufferMon')
        rom = bytes(g.rom()[a:a + 64])
        i = a + rom.index(bytes([0xf6, g.const('SAVEMON_FORMAT_MASK')]))
        g.poke_rom(i + 1, [mark])
        r1 = swap(g, 1, 0, 0, 2)
        r2 = swap(g, 0, 0, 1, 1)
        got = g.rd('wPartyMon2AbilitySlot') >> 7
        check(f'PC: {what}', r1 == 0 and r2 == 0 and got == want and g.rd('wPartyMon2Species') == species and
              g.rd('wPartyMon2DVs+1') == dv, f'{r1} {r2} shiny {got} species {g.rd("wPartyMon2Species")}')

    bad = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(bad)}/{len(RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
