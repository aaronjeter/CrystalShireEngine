"""MaskObject and UnmaskObject only write wObjectMasks bytes of map objects 0 to
NUM_OBJECTS - 1: for a larger index (such as LAST_TALKED, -2) nothing is written
(the Pack's lists come after wObjectMasks), and CheckObjectMask returns -1.

usage: test_object_masks.py ROM SYM STATE
"""
import sys
import test_facility as T

ROM, SYM, STATE = sys.argv[1:4]
check = T.check


def mask_call(g, index, routine):
    bk, ad = g.sym[routine]
    out = g.sym['wScriptVar'][1]
    hm = g.sym['hMapObjectIndex'][1]
    g.run_script(f'''\tdb callasm_command
\tdb 0
\tdw MaskCode
\tend
MaskCode:
\tld a, {index}
\tldh [${hm:04X}], a
\tcall ${ad:04X}
\tld [${out:04X}], a
\tret''')
    g.frames(8)
    return g.rd('wScriptVar')


def main():
    g = T.G(ROM, None, SYM)
    g.load(STATE)
    g.frames(30)
    n = g.const('NUM_OBJECTS')
    masks = g.sym['wObjectMasks'][1]
    pack = (g.sym['wNumItems'][1], g.sym['wPCItems'][1])
    span = pack[1] - masks
    before = g.rd('wObjectMasks', span)
    for index in (n, 0xfe, 0xff, pack[0] - masks, g.sym['wNumBerries'][1] - masks + 1):
        mask_call(g, index, 'UnmaskObject')
        mask_call(g, index, 'MaskObject')
        mask_call(g, index, 'UnmaskObject')
        got = mask_call(g, index, 'CheckObjectMask')
        after = g.rd('wObjectMasks', span)
        changed = [hex(masks + k) for k in range(span) if after[k] != before[k]]
        check(f'index {index}: nothing written, CheckObjectMask -1', not changed and got == 0xff,
              f'{changed[:4]} check={got:#x}')
    # a real map object still works
    obj = n - 1
    old = g.rd(f'wObjectMasks+{obj}')
    mask_call(g, obj, 'MaskObject')
    m1 = mask_call(g, obj, 'CheckObjectMask')
    mask_call(g, obj, 'UnmaskObject')
    m2 = mask_call(g, obj, 'CheckObjectMask')
    g.wr(f'wObjectMasks+{obj}', old)
    check(f'object {obj}: masked then unmasked', (m1, m2) == (0xff, 0), f'{m1:#x} {m2:#x}')
    bad = [x for x, ok in T.RESULTS if not ok]
    print(f'{len(T.RESULTS) - len(bad)}/{len(T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
