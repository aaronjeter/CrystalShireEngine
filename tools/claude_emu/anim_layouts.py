"""Every battle animation on the triples and raid screens, checked frame by frame (step 7 of
triples and raids).

    python3 anim_layouts.py ROM.gbc ROM.sym STATE [options] [MOVE or ANIM_... or number ...]

A real triple battle and a real raid (with two allies out), or a double battle, stop at the first battle menu; each
animation is then played from the menu's loop (test_triples_screen.hook) for several user ->
target pairs, always from the same state. Without names: all of them. Checks:
  tiles    - a tile on the field (rows 0-12) that is neither what was there, a blank, nor one of
             the same pic's own (inside its box)
  left     - the field isn't back as it was at the end: tiles, attributes, the pics' tile data,
             scroll, window, palettes (the user's HP box may be cleared: the engine redraws it; "gone":
             its pic is, "newpic": its tiles changed, for Substitute and the like)
  moved    - another battler's pic or HP box (while it is shown) changed on the background (no sprites) while the
             palettes were normal: how many frames (screen-wide effects are listed apart)
Options: --pairs raid:0-5,triples:4-1,doubles:1-5 ; --param N (wBattleAnimParam) ; --part I/N (a share of
the animations) ; --sheet DIR (a contact sheet per animation, a row per pair) ; --spread (as a spread move) ; --out FILE.json
"""
import ctypes as C
import functools
import json
import os
import sys

import battle_test as bt
import test_triples_screen as ts

ts.assemble_block = functools.lru_cache(None)(ts.assemble_block)

PAIRS = ['raid:0-5', 'raid:1-4', 'raid:2-6', 'raid:5-1', 'raid:4-2', 'raid:6-0',
         'triples:0-5', 'triples:1-6', 'triples:2-4', 'triples:4-0', 'triples:5-2', 'triples:6-1']
CELLS = {'triples': ts.TRIPLES_CELLS, 'raid': ts.RAID_CELLS,
         'doubles': {0: (0, 7, 0x31, 0), 1: (6, 7, 0xdc, 1), 4: (6, 0, 0x00, 0), 5: (13, 0, 0xab, 1)}}
BOXES = {'triples': ts.TRIPLES_BOXES, 'raid': ts.RAID_BOXES,
         'doubles': {0: (12, 9, 8, 0x55, 0, 2, 3, 72, 11), 1: (12, 11, 8, 0x57, 0, 1, 3, 85, 11),
                     4: (0, 1, 6, 0x6d, 1, 2, 3, 8, 11), 5: (0, 3, 6, 0x6f, 1, 1, 3, 21, 11)}}
BOSS = (13, 0, 0x00, 0)  # x, y, first tile, bank; 7 x 7
BOSS_PANEL = (0, 0, 104, 24)  # x, y, width, height in pixels
NAMES = {0: 'P1', 1: 'P2', 2: 'P3', 4: 'E1', 5: 'E2', 6: 'E3'}
ROWS = 13


def pic(layout, slot):
    """x, y, size, first tile, bank"""
    if layout == 'raid' and slot == 5:
        return BOSS[0], BOSS[1], 7, BOSS[2], BOSS[3]
    x, y, t, b = CELLS[layout][slot]
    return x, y, (6 + (slot >> 2) if layout == 'doubles' else 4), t, b


class Stage:
    """A battle at its first menu, saved; play() runs one animation from there."""
    def __init__(self, rom, sym, state, layout, tmp):
        self.layout = layout
        if layout == 'raid':
            sys.argv = ['x', rom, sym, state]
            import test_raid as tr

            def patch(g):
                tr.patch_boss(g, bars=1, aura=[tr.ally(g, 'PIDGEOT', 45), tr.ally(g, 'GRIMER', 45, 4)], phases=((),))
            r = tr.Raid(rom, sym, state, tr.TANKS, moves=['SPLASH'], patch=patch, max_menus=1, first=self.stop)
        elif layout == 'doubles':
            import types
            import test_triples as tt
            r = types.SimpleNamespace(g=ts.Screen(rom, sym, state, tt.SPLASH[:2], tt.EVEN[:2]).g)
        else:
            import test_triples as tt
            r = tt.Run(rom, sym, state, tt.SPLASH, tt.EVEN, [], first=self.stop)
        g = self.g = r.g
        self.s = ts.hook(g)
        g.frames(30)
        self.state = f'{tmp}/{layout}.state'
        n = C.c_size_t()
        b = C.c_uint16()
        p = bt.LIB.GB_get_direct_access(g.gb, 3, C.byref(n), C.byref(b))
        self.vram = C.cast(p, C.POINTER(C.c_uint8 * n.value)).contents
        p = bt.LIB.GB_get_direct_access(g.gb, 8, C.byref(n), C.byref(b))
        self.bgp = C.cast(p, C.POINTER(C.c_uint8 * 64)).contents
        g.wr('wOptions', [0x01])
        g.save(self.state)
        self.pairs = {}

    spread = False

    @staticmethod
    def stop(g):
        raise StopIteration

    def field(self):
        v = self.vram
        out = []
        for y in range(ROWS):
            o = 0x1800 + y * 32
            out.append(bytes(v[o:o + 20]) + bytes(v[0x2000 + o:0x2000 + o + 20]))
        return b''.join(out)

    def pics(self):
        """the pics' tile data"""
        out = []
        for slot in BOXES[self.layout]:
            x, y, size, t, b = pic(self.layout, slot)
            n = size * size
            o = (0x1000 + t * 16 if t < 0x80 else t * 16) + 0x2000 * b
            out.append(bytes(self.vram[o:o + n * 16]))
        return out

    def ready(self, user, target):
        """the state with both loaded, for this pair"""
        if (user, target) not in self.pairs:
            g = self.g
            g.load(self.state)
            self.s.call('SwapInBattlerSlot', user)
            self.s.call('SwapInBattlerSlot', target)
            path = f'{self.state}.{user}{target}'
            g.save(path)
            self.pairs[user, target] = path
        self.g.load(self.pairs[user, target])

    def setup(self, anim, user):
        """what the move's effect has done to the user before its animation"""
        g, side = self.g, 'Enemy' if user >> 2 else 'Player'
        if self.spread:
            g.wr('wDoublesSpread', 1 << g.const('DOUBLES_SPREAD_ACTIVE_F'))
        if anim == g.const('SUBSTITUTE'):
            g.wr(f'w{side}SubStatus4', g.rd(f'w{side}SubStatus4') | 1 << g.const('SUBSTATUS_SUBSTITUTE'))
        elif anim == g.const('MINIMIZE'):
            g.wr(f'w{side}Minimized', 1)
        elif anim == g.const('TRANSFORM'):
            a, b = ('wEnemyMon', 'wBattleMon') if user >> 2 else ('wBattleMon', 'wEnemyMon')
            g.wr(f'{a}Species', g.rd(f'{b}Species'))

    def play(self, anim, user, target, param=0, keep=False):
        g = self.g
        self.ready(user, target)
        g.wr('wFXAnimID', [anim & 0xff, anim >> 8])
        g.wr('wBattleAnimParam', param)
        g.wr('wNumHits', 0)
        g.wr('hBattleTurn', user >> 2)
        self.setup(anim, user)
        lib, gb = bt.LIB, g.gb
        lib.GB_set_object_rendering_disabled(gb, True)
        rec = dict(tiles={}, moved={}, wide=0, n=0)
        orig = g.frames
        first = {}
        last_field = [None]
        last_buf = [None, []]
        layout = self.layout
        boxes = [(NAMES[s], tuple(v * 8 for v in pic(layout, s)[:2] + (pic(layout, s)[2],) * 2)) for s in BOXES[layout] if s not in (user, target)]
        boxes += [(NAMES[s] + ' box', BOSS_PANEL if (layout, s) == ('raid', 5) else (BOXES[layout][s][0] * 8, BOXES[layout][s][7], BOXES[layout][s][2] * 8, BOXES[layout][s][8]))
                  for s in BOXES[layout] if s != user]
        shots = []

        def crop(buf, x, y, w, h):
            return b''.join(buf[((y + r) * 160 + x) * 4:((y + r) * 160 + x + w) * 4] for r in range(h))

        def hidden(f, x, y, w, h):
            # the box isn't in the tilemap (a move's animation hides them all)
            return all(f[(y + h - 2) // 8 * 40 + i] == 0x7f for i in range(x // 8, (x + w) // 8))

        def check():
            buf = bytes(g.buf)
            f = self.field()
            pal = bytes(self.bgp)
            if not first:
                first.update(field=f, pal=pal, pics=self.pics(), buf=buf,
                             crops={n: crop(buf, *b) for n, b in boxes})
                return
            rec['n'] += 1
            if f != last_field[0]:
                last_field[0] = f
                for i in range(ROWS * 40):
                    y, x = divmod(i, 40)
                    if x >= 20:
                        continue
                    t, a = f[i], f[i + 20]
                    t0, a0 = first['field'][i], first['field'][i + 20]
                    if (t, a) == (t0, a0) or t == 0x7f:
                        continue
                    ok = False
                    for s in BOXES[layout]:
                        px, py, size, pt, pb = pic(layout, s)
                        if px <= x < px + size and py <= y < py + size and pt <= t < pt + size * size and (a >> 3 & 1) == pb:
                            ok = True
                    if not ok:
                        rec['tiles'].setdefault(f'{x},{y}', f'{t:02x}/{a:02x}')
            if pal == first['pal']:
                if buf != last_buf[0]:
                    last_buf[:] = buf, [n for n, b in boxes if buf != first['buf'] and crop(buf, *b) != first['crops'][n]
                                         and not (n.endswith(' box') and hidden(f, *b))]
                ch = last_buf[1]
                if len(ch) == len(boxes):
                    rec['wide'] += 1
                else:
                    for n in ch:
                        rec['moved'][n] = rec['moved'].get(n, 0) + 1

        def frames(n=1):
            for _ in range(n):
                orig(1)
                if g.rd('wStringBuffer2') == 2:
                    check()
                    if keep:
                        lib.GB_set_object_rendering_disabled(gb, False)
        g.frames = frames
        lib.GB_set_rendering_disabled(gb, False)
        orig(2)
        check_first = check
        check_first()
        err = None
        try:
            self.s.call('PlayBattleAnim', frames=2400)
            g.frames = orig
            orig(3)
        except RuntimeError as e:
            err = str(e)
        g.frames = orig
        left = []
        f = self.field()
        for i in range(ROWS * 40):
            y, x = divmod(i, 40)
            if x >= 20:
                continue
            if f[i] != first['field'][i]:
                left.append(f'{x},{y}:{f[i]:02x}')
            elif f[i + 20] != first['field'][i + 20]:
                left.append(f'{x},{y}:attr {f[i + 20]:02x}')
        px, py, size = pic(layout, user)[:3]
        gone = {f'{x},{y}:7f' for x in range(px, px + size) for y in range(py, py + size)}
        if left and set(left) <= gone:  # (Teleport, Baton Pass: the user has left)
            rec['gone'], left = True, []
        rec['left'] = left
        changed = [NAMES[s] for s, a, b in zip(BOXES[layout], self.pics(), first['pics']) if a != b]
        if anim in [g.const(m) for m in ('SUBSTITUTE', 'MINIMIZE', 'TRANSFORM')]:
            rec['newpic'], changed = NAMES[user] in changed, [n for n in changed if n != NAMES[user]]
        rec['pics'] = changed
        if bytes(self.bgp) != first['pal']:
            rec['pal'] = [i // 8 for i in range(0, 64, 8) if bytes(self.bgp)[i:i + 8] != first['pal'][i:i + 8]]
        rec['regs'] = {k: g.rd(a) for k, a in (('SCY', 0xff42), ('SCX', 0xff43), ('WY', 0xff4a)) if g.rd(a) != {'WY': 0x90}.get(k, 0)}
        rec['err'] = err
        lib.GB_set_object_rendering_disabled(gb, False)
        return rec

    def film(self, anim, user, target, param=0, count=8):
        """`count` frames spread over the animation, sprites and all"""
        from PIL import Image
        g = self.g
        self.ready(user, target)
        g.wr('wFXAnimID', [anim & 0xff, anim >> 8])
        g.wr('wBattleAnimParam', param)
        g.wr('wNumHits', 0)
        g.wr('hBattleTurn', user >> 2)
        self.setup(anim, user)
        bt.LIB.GB_set_rendering_disabled(g.gb, False)
        orig, out = g.frames, []

        def frames(n=1):
            for _ in range(n):
                orig(1)
                if g.rd('wStringBuffer2') == 2:
                    d = bytes(g.buf)[:160 * 104 * 4]
                    if not out or d != out[-1]:
                        out.append(d)
        g.frames = frames
        try:
            self.s.call('PlayBattleAnim', frames=2400)
        except RuntimeError:
            pass
        g.frames = orig
        n = min(count, len(out))
        pick = [out[round((i + .5) * (len(out) - 1) / n)] for i in range(n)]
        return [Image.frombuffer('RGB', (160, 104), d, 'raw', 'BGRX') for d in pick]


def animations(g):
    """{number: name} of every move and the other animations"""
    out = {}
    for line in open(f'{bt.CSE}/constants/move_constants.asm'):
        w = line.split(';')[0].split()
        if len(w) == 2 and w[0] == 'const':
            out[w[1]] = None
    names = [n for n in out if n != 'NO_MOVE' and not n.startswith('ANIM_SWEET') and n not in
             ('ANIM_SEND_OUT_MON', 'ANIM_RETURN_MON', 'ANIM_THROW_POKE_BALL')]
    code = bt.assemble_block(''.join(f'\tdw {n}\n' for n in names), 1, 0x4000)
    return {code[2 * i] | code[2 * i + 1] << 8: n for i, n in enumerate(names)}


def main():
    a = sys.argv[1:]
    rom, sym, state = a[:3]
    opt, names, i = {}, [], 3
    while i < len(a):
        if a[i] == '--spread':
            Stage.spread = True
            i += 1
        elif a[i].startswith('--'):
            opt[a[i][2:]] = a[i + 1]
            i += 2
        else:
            names.append(a[i])
            i += 1
    import tempfile
    tmp = tempfile.mkdtemp()
    pairs = opt.get('pairs', ','.join(PAIRS)).split(',')
    stages = {l: Stage(rom, sym, state, l, tmp) for l in dict.fromkeys(p.split(':')[0] for p in pairs)}
    anims = animations(next(iter(stages.values())).g)
    todo = [k for k, n in anims.items() if not names or n in names]
    if 'part' in opt:
        k, n = map(int, opt['part'].split('/'))
        todo = todo[k::n]
    res = {}
    for k in todo:
        rows = []
        for p in pairs:
            layout, ut = p.split(':')
            u, t = map(int, ut.split('-'))
            r = stages[layout].play(k, u, t, int(opt.get('param', 0)))
            res[f'{anims[k]} {p}'] = r
            bad = [f'{x}: {r[x]}' for x in ('tiles', 'left', 'pics', 'pal', 'regs', 'err') if r.get(x)]
            mv = {n: c for n, c in r['moved'].items()}
            print(f"{anims[k]} {p} ({r['n']} frames)", 'BAD ' + '; '.join(bad)[:300] if bad else 'ok',
                  f'moved {mv}' if mv else '', *[w for w in ('gone', 'newpic') if r.get(w)], flush=True)
            if 'sheet' in opt:
                rows.append((p, stages[layout].film(k, u, t, int(opt.get('param', 0)))))
        if rows:
            from PIL import Image, ImageDraw
            os.makedirs(opt['sheet'], exist_ok=True)
            W = Image.new('RGB', (160 * 8, 116 * len(rows)), 'white')
            d = ImageDraw.Draw(W)
            for j, (p, ims) in enumerate(rows):
                layout, ut = p.split(':')
                u, t = ut.split('-')
                d.text((2, 116 * j), f'{anims[k]} {layout} {NAMES[int(u)]} -> {NAMES[int(t)]}', fill='black')
                for i, im in enumerate(ims):
                    W.paste(im, (160 * i, 116 * j + 12))
            W.save(os.path.join(opt['sheet'], anims[k] + '.png'))
    if 'out' in opt:
        json.dump(res, open(opt['out'], 'w'))


if __name__ == '__main__':
    main()
