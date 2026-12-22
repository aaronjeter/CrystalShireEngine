"""Level-up move lists, for every species, against the source files.

    python3 test_learnsets.py ROM SYM STATE

A species either has its own list or a learnset_of line naming another species' list.
For each of the species this runs the game's own code and compares with the lists in
data/pokemon/evos_attacks_*.asm (links followed by tools/trainer_audit.py):
  - where SkipEvolutions lands, and the list read from there
  - the moves FillMoves gives at several levels
  - the Move Reminder's list at two levels
"""
import os, re, sys
sys.path.insert(0, os.path.join(os.environ.get('CSE', '/root/cse_pc'), 'tools'))
import trainer_audit as A
from harness import H
from gb import LIB
from battle_test import assemble_block, free_space, SCRIPT_ORG

ROM, SYM, STATE = sys.argv[1:4]
CSE = os.environ.get('CSE', '/root/cse_pc')
FILL_LEVELS = (1, 12, 35, 100)
REMINDER_LEVELS = (25, 100)
RESULTS = []


def check(name, ok, info=''):
    RESULTS.append((name, bool(ok)))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''))


def fill_expected(lu, level):
    cur = []
    for lv, m in lu:
        if lv > level:
            break
        if m in cur:
            continue
        if len(cur) == 4:
            cur.pop(0)
        cur.append(m)
    return cur


def reminder_expected(lu, level):
    out = []
    for lv, m in lu:
        if lv <= level and m not in out:
            out.append(m)
    return out


def main():
    d = A.Data(CSE)
    g = H(ROM, None, SYM)
    g.load(STATE)
    LIB.GB_set_rendering_disabled(g.gb, True)
    sym = g.sym
    moves = sorted({m for lu in d.levelup.values() for _, m in lu})
    raw = assemble_block('\n'.join(f'\tdw {m}' for m in moves), 0, SCRIPT_ORG)
    index = {m: raw[2 * i] | raw[2 * i + 1] << 8 for i, m in enumerate(moves)}

    def far(name):
        b, a = sym[name]
        return f'\trst FarCall\n\tdb ${b:02x}\n\tdw ${a:04x}\n'

    try:
        skip = sym['FarSkipEvolutions'][1]
    except KeyError:
        skip = sym['SkipEvolutions'][1]
    eb, ea = sym['EvosAttacksPointers']
    body = f'''
	ld a, [wStringBuffer1 + 1]
	ld l, a
	ld a, [wStringBuffer1 + 2]
	ld h, a
	push hl
	call ${sym['GetPokemonIDFromIndex'][1]:04x}
	ld [wCurPartySpecies], a
	ld [wPartyMon1Species], a
	ld [wPartySpecies], a
	ld a, [wStringBuffer1 + 3]
	ld [wCurPartyLevel], a
	ld [wPartyMon1Level], a
	xor a
	ld [wCurPartyMon], a
	ld [wSkipMovesBeforeLevelUp], a
	ld hl, wPartyMon1Moves
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld hl, wTempMonMoves
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	pop bc
	ld hl, ${ea:04x}
	ld a, ${eb:02x}
	call ${sym['LoadDoubleIndirectPointer'][1]:04x}
	call ${skip:04x}
	ld a, b
	ld [wStringBuffer1 + 4], a
	ld a, l
	ld [wStringBuffer1 + 5], a
	ld a, h
	ld [wStringBuffer1 + 6], a
	ld de, wTempMonMoves
{far('FillMoves')}{far('GetRemindableMoves')}	ret
'''
    body = re.sub(r'\b(w\w+)', lambda m: f"${sym[m.group(1)][1]:04x}", body)
    body = body.replace('rst FarCall', f"rst ${sym['FarCall'][1]:02x}")
    mp = os.path.splitext(SYM)[0] + '.map'
    for bank in range(0x7f, 0, -1):
        try:
            org = free_space(mp, bank, 0x100)
            break
        except RuntimeError:
            continue
    code = assemble_block(body, bank, org)
    rom = bytes(g.rom())

    def rom_list(b, a):
        out = []
        while len(out) < 100:
            o = b * 0x4000 + a - 0x4000
            if rom[o] == 0:
                break
            out.append((rom[o], rom[o + 1] | rom[o + 2] << 8))
            a += 3
        return out

    def move_index(i):
        if i == 0:
            return 0
        lo, hi = g.rd(f'wMoveIndexTableEntries+{2 * (i - 1)}', 2)
        return lo | hi << 8

    def run(n, level):
        g.load(STATE)
        g.poke_rom(bank * 0x4000 + org - 0x4000, code)
        g.wr('wStringBuffer1', [0, n & 0xff, n >> 8, level, 0, 0, 0])
        g.wr('wd002', [0xee])
        g.run_script(f'T:\n\tdb callasm_command\n\tdb ${bank:02x}\n\tdw ${org:04x}\n\tend\n')
        for _ in range(60):
            g.frames(2)
            if g.rd('wd002') != 0xee and g.rd('wStringBuffer1+6'):
                break
        g.frames(4)
        b, lo, hi = g.rd('wStringBuffer1+4', 3)
        fill = [move_index(i) for i in g.rd('wTempMonMoves', 4)]
        cnt = g.rd('wd002')
        rem = [move_index(i) for i in g.rd('wd002+1', cnt + 2)[:cnt]] if cnt < 80 else None
        return (b, lo | hi << 8), [m for m in fill if m], rem

    bad = {'list': [], 'fill': [], 'reminder': []}
    starts = {}
    levels = sorted(set(FILL_LEVELS) | set(REMINDER_LEVELS))
    for n, s in enumerate(d.species, 1):
        lu = d.levelup[s]
        want = [(lv, index[m]) for lv, m in lu]
        for level in levels:
            (b, a), fill, rem = run(n, level)
            if level == levels[0]:
                starts[s] = (b, a)
                if not (0x4000 <= a < 0x8000) or rom_list(b, a) != want:
                    bad['list'].append(s)
            if level in FILL_LEVELS and fill != [index[m] for m in fill_expected(lu, level)]:
                bad['fill'].append(f'{s}@{level}')
            if level in REMINDER_LEVELS and rem != [index[m] for m in reminder_expected(lu, level)]:
                bad['reminder'].append(f'{s}@{level}')
    shared = len(starts) - len(set(starts.values()))
    other_bank = sum(1 for s, (b, a) in starts.items()
                     if b != sym['EvosAttacksPointers' + ('1' if d.sidx[s] <= 151 else '2' if d.sidx[s] <= 252
                                                          else '3' if d.sidx[s] <= 385 else '4' if d.sidx[s] <= 478
                                                          else 'Mega')][0])
    print(f'{len(d.species)} species; {shared} use another species\' list, {other_bank} of them in another bank')
    check(f'every species\' list in the ROM matches the source ({len(d.species)})', not bad['list'],
          ' '.join(bad['list'][:8]))
    check(f'FillMoves at levels {FILL_LEVELS}', not bad['fill'], ' '.join(bad['fill'][:8]))
    check(f'Move Reminder at levels {REMINDER_LEVELS}', not bad['reminder'],
          f"{len(bad['reminder'])}: " + ' '.join(bad['reminder'][:8]) if bad['reminder'] else '')
    ok = sum(r[1] for r in RESULTS)
    print(f'{ok}/{len(RESULTS)} passed')
    sys.exit(0 if ok == len(RESULTS) else 1)


if __name__ == '__main__':
    main()
