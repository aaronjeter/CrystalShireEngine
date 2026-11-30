"""ReceiveItem / TossItem / CheckItem work whatever WRAM bank the caller left active.

A playtester's save had EVENT_GOT_HM04_STRENGTH set (wEventFlags+2, 02:DA02) to exactly
the value of their 9th Key Item (01:DA02, the S.S. Ticket): a Key Items write made while
WRAM bank 2 was active. The item routines now switch to the Pack's bank themselves.

Each case calls the routine from a tiny ROM-header stub with rSVBK = 2.

usage: test_item_wram_bank.py ROM SYM STATE
"""
import sys
import test_region_travel as R

check = R.check
STUB = 0xF0  # free ROM0 header bytes after the harness's script area


def stub(g, routine, after=()):
    a = lambda n: g.sym[n][1]
    code = [0x3E, 0x02, 0xE0, 0x70,                                   # ld a, 2 / ldh [rSVBK], a
            0x21, a('wNumItems') & 0xff, a('wNumItems') >> 8,       # ld hl, wNumItems
            0xCD, a(routine) & 0xff, a(routine) >> 8,               # call routine
            0x9F,                                                   # sbc a (carry -> $ff)
            0xEA, a('wScriptVar') & 0xff, a('wScriptVar') >> 8,     # ld [wScriptVar], a
            0x3E, 0x01, 0xE0, 0x70, 0xC9]                           # ld a, 1 / ldh [rSVBK], a / ret
    g.poke_rom(STUB, code)


def run(g, item, routine, qty=1):
    """wCurItem = item (via checkitem), wItemQuantityChange = qty, then the stub."""
    stub(g, routine)
    q = g.sym['wItemQuantityChange'][1]
    pos = g.sym['wCurItemQuantity'][1]  # -1: Key Items are tossed by item, not by position
    g.script(f'\tcheckitem {item}\n\tloadmem ${q:04x}, {qty}\n\tloadmem ${pos:04x}, -1\n\tdb callasm_command\n\tdb $00\n\tdw ${STUB:04x}', 30)
    return g.rd('wScriptVar') != 0


def bank2(g):
    w = g.wram_full()
    return bytes(w[0x2000 + 0xA00:0x2000 + 0xC21])  # wPlayerData2: the event flags onward


def main():
    g = R.setup(badges=4)
    before = bank2(g)
    for item in ('S_S_TICKET', 'HM_STRENGTH', 'POTION'):  # a Key Item, an HM, a list pocket
        while R.has(g, item):
            g.script(f'\ttakeitem {item}', 20)
        ok = run(g, item, 'ReceiveItem')
        check(f'ReceiveItem with WRAM bank 2 active: {item} reaches the Pack', ok and R.has(g, item))
        found = run(g, item, 'CheckItem')
        check(f'CheckItem with WRAM bank 2 active: {item} found', found)
        tossed = run(g, item, 'TossItem')
        check(f'TossItem with WRAM bank 2 active: {item} leaves the Pack', tossed and not R.has(g, item))
    check('bank 2 (event flags etc.) untouched', bank2(g) == before)
    bad = [n for n, ok in R.T.RESULTS if not ok]
    print(f'{len(R.T.RESULTS) - len(bad)}/{len(R.T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
