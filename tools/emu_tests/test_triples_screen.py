"""The triples and raid screens before their battles exist (step 4 of triples and raids).

Starts a double battle, stops at the first battle menu, then fakes the rest: the layout bits
in hDoublesScreen, the third slots opened and filled with copies of the second slots' blocks
(species, nickname, party index and HP changed), and the screen's own routines called through
a hook on the battle menu's loop. Checks the tiles and palettes of both layouts, the bars'
colors, the HP bar's animation, the target menu and the weather box; screenshots in OUTDIR.

    python3 test_triples_screen.py ROM.gbc ROM.sym STATE OUTDIR [shots]
"""
import os
import sys

import ctypes as C

import battle_test as bt
import test_doubles as td
from battle_test import assemble_block

STUB = 0x0063  # the script area in the ROM0 header gap (the battle's script: the battle can't end after this)
HOOK = 'UpdateTimeAndPals'  # called over and over while a 2D menu waits for a button


class Stop(Exception):
    pass


def hook(g):
    """A Screen for a battle already at a battle menu (its call, slot_wr, set_hp...)."""
    s = Screen.__new__(Screen)
    s.g = g
    s.size = g.slot_size()
    s.c = lambda e: g.const(e)
    s.hook = g.sym[HOOK][1]
    s.hooked = list(g.rom()[s.hook:s.hook + 3])
    s.flag = g.sym['wStringBuffer2'][1]
    return s


class Screen:
    def __init__(self, rom, sym, state, party, trainer):
        g = self.g = bt.Game(rom, sym, state)
        g.seed()
        g.clear_bag()
        g.set_party(party, ())
        g.seed()
        g.set_trainer('LASS', 'Triples', trainer, doubles=True)
        g.seed()
        g.start_battle('LASS', 0x01 | bt.SCENE_OFF)

        def first():
            raise Stop
        try:
            td.DoublesBattle(g, [('move', 0, 0)] * 4, first).run()
        except Stop:
            pass
        self.size = g.slot_size()
        self.c = lambda e: g.const(e)
        self.hook = g.sym[HOOK][1]
        self.hooked = list(g.rom()[self.hook:self.hook + 3])
        self.flag = g.sym['wStringBuffer2'][1]

    # --- calling the game's routines
    def call(self, label, a=0, c=0, frames=400, film=None, during=None, b=0):
        """Run `label` with a, b and c set, from the battle menu's loop. Returns its a."""
        g = self.g
        bank, addr = g.sym[label]
        delay = self.hook
        far = f'\trst $08\n\tdb ${bank:02x}\n\tdw ${addr:04x}\n' if bank else f'\tcall ${addr:04x}\n'
        code = assemble_block(f'''Stub:
	push af
	push bc
	push de
	push hl
	ld a, 1
	ld [${self.flag:04x}], a
.wait
	ld a, [${self.flag:04x}]
	dec a
	jr z, .wait
	ld a, ${a:02x}
	ld b, ${b:02x}
	ld c, ${c:02x}
{far}	ld [${self.flag + 1:04x}], a
	ld a, 3
	ld [${self.flag:04x}], a
	pop hl
	pop de
	pop bc
	pop af
	jp ${delay:04x}
''', 0, STUB)
        assert len(code) <= 0x80
        g.poke_rom(STUB, code)
        g.wr('wStringBuffer2', 0)  # (by label: an address would go to the WRAM bank selected at that moment)
        g.poke_rom(delay, [0xC3, STUB & 0xFF, STUB >> 8])
        for _ in range(frames):
            g.frames(1)
            if g.rd('wStringBuffer2') == 1:
                break
        else:
            raise RuntimeError('the game is not at a battle menu')
        g.poke_rom(delay, self.hooked)
        g.wr('wStringBuffer2', 2)
        if during:  # the routine waits for buttons: during(self) presses them
            during(self)
        for i in range(frames):
            if film:  # a screenshot per frame while the routine runs
                bt.LIB.GB_set_rendering_disabled(g.gb, False)
            g.frames(1)
            if film:
                g.shot(f'{film}_{i:03d}.png', scale=1)
                bt.LIB.GB_set_rendering_disabled(g.gb, True)
            if g.rd('wStringBuffer2') == 3:
                return g.rd('wStringBuffer2+1')
        raise RuntimeError(f'{label} did not return')

    # --- the stored slots
    def block(self, slot, off=0):
        return f'wBattlerSlots+{bt.slot_index(slot) * self.size + off}'

    def slot_rd(self, slot, off, n=1):
        return self.g.rd(self.block(slot, off), n)

    def slot_wr(self, slot, off, vals):
        self.g.wr(self.block(slot, off), vals)

    def fill(self, slot, like, party_index, enemy):
        """Slot's block = a copy of `like`'s, as party mon `party_index` of its side."""
        g, c = self.g, self.c
        g.wr(self.block(slot), g.rd(self.block(like), self.size))
        side = 'OT' if enemy else ''
        psize = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
        mon = lambda field: f'w{side}PartyMon1+{party_index * psize + c(field)}'
        species = g.rd(f'w{side}PartySpecies+{party_index}')
        bm = c('BSLOT_MON')
        self.slot_wr(slot, bm + c('BATTLEMON_SPECIES'), species)
        self.slot_wr(slot, c('BSLOT_TEMP_SPECIES'), species)
        self.slot_wr(slot, c('BSLOT_PARTY_INDEX'), party_index)
        self.slot_wr(slot, bm + c('BATTLEMON_DVS'), g.rd(mon('MON_DVS'), 2))
        self.slot_wr(slot, bm + c('BATTLEMON_LEVEL'), g.rd(mon('MON_LEVEL')))
        self.slot_wr(slot, bm + c('BATTLEMON_STATUS'), 0)
        self.slot_wr(slot, bm + c('BATTLEMON_HP'), g.rd(mon('MON_HP'), 4))
        if not enemy:  # (a trainer's Pokemon are named when they're sent out)
            nick = g.rd(f'wPartyMonNicknames+{party_index * c("MON_NAME_LENGTH")}', c('MON_NAME_LENGTH'))
            self.slot_wr(slot, c('BSLOT_NICKNAME'), nick)

    def name(self, slot, text):
        """The nickname of the battler stored in `slot`."""
        codes = {ch: code for code, ch in bt.CHARS.items()}
        self.slot_wr(slot, self.c('BSLOT_NICKNAME'), [codes[ch] for ch in text] + [0x50])

    def open(self, slot):
        g = self.g
        g.wr('wEmptyBattlerSlots', g.rd('wEmptyBattlerSlots') & ~(1 << slot))
        g.wr('wDoublesShown', g.rd('wDoublesShown') | 1 << slot)

    def close(self, slot):
        g = self.g
        g.wr('wEmptyBattlerSlots', g.rd('wEmptyBattlerSlots') | 1 << slot)
        g.wr('wDoublesShown', g.rd('wDoublesShown') & ~(1 << slot))

    def layout(self, name):
        g = self.g
        h = g.rd('hDoublesScreen') & ~self.c('DOUBLES_LAYOUT_MASK')
        g.wr('hDoublesScreen', h | self.c(f'DOUBLES_LAYOUT_{name}'))

    def redraw(self):
        self.call('DoublesRestoreScreenGfx')
        self.call('DoublesRefreshScreen')

    def set_hp(self, slot, hp, status=None):
        """HP (and status) of the battler in `slot`, loaded or stored."""
        g, c = self.g, self.c
        areas = g.rd('wAreaSlots', 2)
        if slot in areas:
            live = 'wBattleMon' if areas.index(slot) == 0 else 'wEnemyMon'
            g.wr16(f'{live}HP', hp)
            if status is not None:
                g.wr(f'{live}Status', status)
        else:
            bm = c('BSLOT_MON')
            self.slot_wr(slot, bm + c('BATTLEMON_HP'), [hp >> 8, hp & 0xFF])
            if status is not None:
                self.slot_wr(slot, bm + c('BATTLEMON_STATUS'), status)

    def max_hp(self, slot):
        g, c = self.g, self.c
        areas = g.rd('wAreaSlots', 2)
        if slot in areas:
            return g.rd16(('wBattleMon' if areas.index(slot) == 0 else 'wEnemyMon') + 'MaxHP')
        v = self.slot_rd(slot, c('BSLOT_MON') + c('BATTLEMON_MAX_HP'), 2)
        return v[0] << 8 | v[1]

    # --- looking at the screen
    def shot(self, path, scale=2):
        g = self.g
        bt.LIB.GB_set_rendering_disabled(g.gb, False)
        g.frames(3)
        bt.LIB.GB_set_rendering_disabled(g.gb, True)
        g.shot(path, scale=scale)

    def bg(self):
        """(tiles, attrs): the 18 x 20 visible cells of the BG map in VRAM (both banks)."""
        g = self.g
        n = C.c_size_t()
        bank = C.c_uint16()
        p = bt.LIB.GB_get_direct_access(g.gb, 3, C.byref(n), C.byref(bank))
        v = C.cast(p, C.POINTER(C.c_uint8 * n.value)).contents
        tiles = [[v[0x1800 + y * 32 + x] for x in range(20)] for y in range(18)]
        attrs = [[v[0x2000 + 0x1800 + y * 32 + x] for x in range(20)] for y in range(18)]
        return tiles, attrs

    def pal_map(self):
        return '\n'.join(''.join(str(a & 7) if not a & 8 else 'abcdefgh'[a & 7] for a in row) for row in self.bg()[1])


PARTY = [('TYRANITAR', 55, None, ['CRUNCH']), ('PIKACHU', 50, None, ['THUNDERBOLT']),
         ('FERALIGATR', 52, None, ['SURF'])]
TRAINER = [(40, 'MUK', None, ['TACKLE']), (40, 'GYARADOS', None, ['BITE']), (42, 'ARCANINE', None, ['BITE'])]
RAID_TRAINER = [(40, 'GOLBAT', None, ['BITE']), (70, 'LUGIA', None, ['GUST']), (40, 'GRIMER', None, ['TACKLE'])]


P3, E3 = bt.SLOT_P1 + 2, bt.SLOT_E1 + 2
PSN, PAR, SLP = 1 << 3, 1 << 6, 2


def triples(rom, sym, state):
    s = Screen(rom, sym, state, PARTY, TRAINER)
    s.fill(P3, bt.SLOT_P2, 2, False)
    s.fill(E3, bt.SLOT_E2, 2, True)
    s.name(E3, 'ARCANINE')
    s.open(P3)
    s.open(E3)
    s.layout('TRIPLES')
    s.redraw()
    return s


def raid(rom, sym, state):
    """The boss in E2; E1 and E3 start closed (reinforcements come later)."""
    s = Screen(rom, sym, state, PARTY, RAID_TRAINER)
    s.fill(P3, bt.SLOT_P2, 2, False)
    s.fill(E3, bt.SLOT_E2, 2, True)
    s.open(P3)
    s.layout('RAID')
    return s


def scenes(rom, sym, state, out, names):
    def shot(s, name):
        s.shot(os.path.join(out, name + '.png'))
        open(os.path.join(out, name + '.txt'), 'w').write(s.pal_map() + '\n')

    if not names or 'triples' in names:
        s = triples(rom, sym, state)
        shot(s, 'triples')
        s.g.save(os.path.join(out, 'triples.state'))
        # each bar color, statuses, a level of three digits, an empty slot
        s.set_hp(bt.SLOT_E1, s.max_hp(bt.SLOT_E1) * 2 // 5, SLP)
        s.set_hp(E3, s.max_hp(E3) // 10)
        s.slot_wr(E3, s.c('BSLOT_MON') + s.c('BATTLEMON_LEVEL'), 100)
        s.close(bt.SLOT_E2)
        s.set_hp(bt.SLOT_P2, s.max_hp(bt.SLOT_P2) * 2 // 5, PAR)
        s.set_hp(P3, s.max_hp(P3) // 10, PSN)
        s.redraw()
        shot(s, 'triples_mix')
    if not names or 'raid' in names:
        s = raid(rom, sym, state)
        s.g.wr('wEmptyBattlerSlots', s.g.rd('wEmptyBattlerSlots') | 1 << bt.SLOT_E1)
        s.g.wr('wDoublesShown', s.g.rd('wDoublesShown') & ~(1 << bt.SLOT_E1))
        s.redraw()
        shot(s, 'raid')
        s.g.save(os.path.join(out, 'raid.state'))
        # two extra bars, both reinforcements out
        g = s.g
        g.wr('wBossID', 1)
        g.wr('wBossSlot', 1)
        g.wr('wBossBarsLeft', 2)
        s.set_hp(bt.SLOT_E2, s.max_hp(bt.SLOT_E2) * 2 // 5)
        s.open(bt.SLOT_E1)
        s.open(E3)
        s.set_hp(E3, s.max_hp(E3) // 10)
        s.set_hp(bt.SLOT_P2, s.max_hp(bt.SLOT_P2) * 2 // 5)
        s.redraw()
        shot(s, 'raid_allies')


TRIPLES_PALS = """gggggggg666666666666
gggggggg111144445555
gggggggg111144445555
gggggggg111144445555
gggggggg111144445555
gggggggg666666666666
66666666666666666666
666666666666gggggggg
666666666666gggggggg
000022223333gggggggg
000022223333gggggggg
000022223333gggggggg
00002222333366666666""".split()
RAID_PALS = """66666666666661111111
66666666666661111111
hhhhhhhhhhh661111111
6666eeeeffff61111111
6666eeeeffff61111111
6666eeeeffff61111111
6666eeeeffff61111111
6666gggggggggggggggg
666666666666gggggggg
000022223333gggggggg
000022223333gggggggg
000022223333gggggggg
00002222333366666666""".split()
# cells: slot -> (x, y, first tile, VRAM bank); boxes: slot -> (x, its first own row, width, the tile
# there, its VRAM bank, how many rows are its own, the step to the next column's tile, the pixel row
# of its top, its height in pixels)
TRIPLES_CELLS = {0: (0, 9, 0x00, 0), 1: (4, 9, 0x10, 0), 2: (8, 9, 0x20, 0),
                 4: (8, 1, 0x30, 0), 5: (12, 1, 0x40, 0), 6: (16, 1, 0x50, 0)}
TRIPLES_BOXES = {0: (12, 7, 8, 0x57, 1, 2, 5, 57, 11), 1: (12, 9, 8, 0x59, 1, 2, 5, 70, 11), 2: (12, 11, 8, 0x5b, 1, 1, 5, 83, 11),
                 4: (0, 0, 8, 0x27, 1, 2, 6, 1, 11), 5: (0, 2, 8, 0x29, 1, 2, 6, 17, 11), 6: (0, 4, 8, 0x2b, 1, 2, 6, 33, 11)}
RAID_CELLS = {0: (0, 9, 0x31, 0), 1: (4, 9, 0x41, 0), 2: (8, 9, 0x51, 0), 4: (4, 3, 0xd5, 1), 6: (8, 3, 0xe5, 1)}
RAID_BOXES = {0: (12, 7, 8, 0x57, 1, 2, 5, 57, 11), 1: (12, 9, 8, 0x59, 1, 2, 5, 70, 11), 2: (12, 11, 8, 0x5b, 1, 1, 5, 83, 11),
              4: (4, 7, 4, 0xcd, 1, 1, 1, 57, 5), 5: (0, 1, 12, 0x61, 0, 1, 1, 8, 8), 6: (8, 7, 4, 0xd1, 1, 1, 1, 57, 5)}
GREEN, YELLOW, RED = (0, 189, 0), (255, 173, 0), (255, 0, 0)


def bar_color(s, box):
    """The color of the first pixel of the bar of an HP box, from the picture."""
    p = s.g.buf[(box[7] + box[8] - 3) * 160 + box[0] * 8 + 2]
    return (p >> 16 & 255, p >> 8 & 255, p & 255)


def field_colors(g):
    """The picture's colors of the battle field's background: white, and the bands of its gradient."""
    cols = {(255, 255, 255)}
    try:
        g.sym['wFieldGradientTable']
    except KeyError:  # a build without the gradient
        return cols
    if g.rd('wFieldGradientState'):
        at = g.rd('wFieldGradientTable') | g.rd('wFieldGradientTable+1') << 8
        off = at - g.sym['FieldGradients'][1]
        for band in range(36):
            lo, hi = g.rd(f'FieldGradients+{off + band * 4}', 2)
            c = (lo | hi << 8) & 0x7fff
            cols.add(tuple((v << 3 | v >> 2) for v in (c & 31, c >> 5 & 31, c >> 10 & 31)))
    return cols


def checks(rom, sym, state, out):
    bad = []

    def check(name, ok, info=''):
        print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''))
        if not ok:
            bad.append(name)

    def layout(s, what, pals, cells, boxes, closed=()):
        tiles, attrs = s.bg()
        got = s.pal_map().split()[:13]
        check(f'{what}: the palette of every tile of the field', got == pals,
              '; '.join(f'row {i}: {a} != {b}' for i, (a, b) in enumerate(zip(got, pals)) if a != b))
        for slot, (x, y, first, bank) in cells.items():
            want = [[0x7f] * 4] * 4 if slot in closed else [[first + r * 4 + c for c in range(4)] for r in range(4)]
            check(f'{what}: slot {slot}\'s cell', [tiles[y + r][x:x + 4] for r in range(4)] == want
                  and all(a >> 3 & 1 == bank for r in range(4) for a in attrs[y + r][x:x + 4]))
        for slot, (x, y, w, first, bank, rows, step, top, height) in boxes.items():
            for r in range(rows):
                want = [first + r + c * step for c in range(w)]
                if slot in closed:  # (the top of the next box can be in its tiles)
                    ok = all(t in (0x7f, v) for t, v in zip(tiles[y + r][x:x + w], want))
                else:
                    ok = tiles[y + r][x:x + w] == want
                check(f'{what}: slot {slot}\'s HP box, row {r}', ok and all(a >> 3 & 1 == bank for a in attrs[y + r][x:x + w]),
                      str(tiles[y + r][x:x + w]))
            if slot in closed:
                field = {r << 16 | g_ << 8 | b for r, g_, b in field_colors(s.g)}
                check(f'{what}: slot {slot}\'s HP box is blank', all(s.g.buf[j * 160 + i] & 0xffffff in field
                      for j in range(top, top + height) for i in range(x * 8, (x + w) * 8)))

    s = triples(rom, sym, state)
    s.shot(os.path.join(out, 'triples.png'))
    layout(s, 'triples', TRIPLES_PALS, TRIPLES_CELLS, TRIPLES_BOXES)
    check('triples: every bar is green', all(bar_color(s, b) == GREEN for b in TRIPLES_BOXES.values()))
    base = s.pal_map()
    s.g.save(os.path.join(out, 'triples.state'))

    # each bar color, statuses, a level of three digits, an empty slot
    s.set_hp(bt.SLOT_E1, s.max_hp(bt.SLOT_E1) * 2 // 5, SLP)
    s.set_hp(E3, s.max_hp(E3) // 10)
    s.slot_wr(E3, s.c('BSLOT_MON') + s.c('BATTLEMON_LEVEL'), 100)
    s.close(bt.SLOT_E2)
    s.set_hp(bt.SLOT_P2, s.max_hp(bt.SLOT_P2) * 2 // 5, PAR)
    s.set_hp(P3, s.max_hp(P3) // 10, PSN)
    s.redraw()
    s.shot(os.path.join(out, 'triples_mix.png'))
    pals = list(TRIPLES_PALS)
    pals[4] = 'hhhhhhhh' + pals[4][8:]
    pals[5] = 'hhhhhhhh' + pals[5][8:]
    pals[11] = pals[11][:12] + 'hhhhhhhh'
    layout(s, 'mixed bars', pals, TRIPLES_CELLS, TRIPLES_BOXES, closed=(bt.SLOT_E2,))
    want = {0: GREEN, 1: YELLOW, 2: RED, 4: YELLOW, 6: RED}
    got = {slot: bar_color(s, TRIPLES_BOXES[slot]) for slot in want}
    check('mixed bars: green, yellow and red where they belong', got == want, str(got))

    # the HP bar's animation: no frame with a wrong color, nothing else on the screen changes
    s.g.load(os.path.join(out, 'triples.state'))
    g = s.g
    mx = g.rd16('wBattleMonMaxHP')
    le = lambda v: [v & 255, v >> 8]
    g.wr('wHPBuffer1', le(mx)); g.wr('wHPBuffer2', le(mx)); g.wr('wHPBuffer3', le(mx // 20))
    g.wr16('wBattleMonHP', mx // 20)
    film = os.path.join(out, 'hp')
    s.call('DoublesAnimateAreaHPBar', a=0, film=film, frames=600)
    from PIL import Image
    seen, rest, odd = [], None, 0
    field = field_colors(g)
    bands, slips = None, 0
    for f in sorted(f for f in os.listdir(out) if f.startswith('hp_')):
        im = Image.open(os.path.join(out, f)).convert('RGB')
        # the field's bands as drawn, the bar's lines aside: every frame has them on the
        # same lines
        drawn = [p if p in field and not 63 * 160 <= i < 68 * 160 else None for i, p in enumerate(im.getdata())]
        if bands is None:
            bands = drawn
        slips += drawn != bands
        # (the field's bands count as white: a band's edge can be a line off for a frame)
        im.putdata([(255, 255, 255) if p in field else p for p in im.getdata()])
        cols = set(im.crop((96, 63, 160, 68)).getdata()) - {(255, 255, 255), (0, 0, 0)}
        other = im.crop((0, 0, 160, 63)).tobytes() + im.crop((0, 68, 160, 144)).tobytes()
        odd += len(cols) != 1 or (rest is not None and other != rest)
        rest = other
        if cols and (not seen or seen[-1] != min(cols)):
            seen.append(min(cols))
        os.remove(os.path.join(out, f))
    check('HP bar animation: green, then yellow, then red, one color a frame', seen == [GREEN, YELLOW, RED] and not odd,
          f'{seen}, {odd} odd frames')
    check('HP bar animation: the field\'s bands stay on their lines', not slips, f'{slips} frames')
    check('HP bar animation: the box ends on the red palette', s.pal_map().split()[7:9] == ['666666666666hhhhhhhh'] * 2)

    # the target menu
    def target(s, keys, start=bt.SLOT_E2):
        g = s.g
        g.wr('wCurPlayerMove', g.rd('wBattleMonMoves'))
        got = []

        def during(s):
            g.frames(20)
            got.append(g.rd('wMenuCursorY') - 1)
            for k in keys:
                g.press(k, hold=3, after=20)
                got.append(g.rd('wMenuCursorY') - 1)
            g.press('A', hold=3, after=10)
        s.call('DoublesTargetMenu', a=start, during=during, frames=900)
        return got

    s.g.load(os.path.join(out, 'triples.state'))
    got = target(s, 'LLRRRDRLUDU')
    check('triples target menu: left and right, down to the allies, up back', got == [5, 4, 4, 5, 6, 6, 1, 2, 1, 6, 1, 6], str(got))

    # the move menu's weather box
    for name, make in (('triples', triples), ('raid', raid)):
        s = make(rom, sym, state)
        g = s.g
        if name == 'raid':
            s.open(bt.SLOT_E1)
            s.open(E3)
            s.redraw()
            s.shot(os.path.join(out, 'raid_allies.png'))
            layout(s, 'raid', RAID_PALS, RAID_CELLS, RAID_BOXES)
            tiles, attrs = s.bg()
            check('raid: the state row of the boss\'s panel', tiles[2][:11] == list(range(0xf5, 0x100)), str(tiles[2][:11]))
            check('raid: the boss\'s name in its panel', tiles[0][0] == 0x80 + ord('L') - ord('A') and tiles[0][10] == 0x80 + ord('L') - ord('A'), str(tiles[0][:13]))
            check('raid: the boss\'s pic', [tiles[r][13:20] for r in range(7)] == [[c * 7 + r for c in range(7)] for r in range(7)])
        base = s.pal_map()
        g.wr('wBattleWeather', g.const('WEATHER_SANDSTORM'))
        g.wr('wWeatherCount', 5)
        g.press('A', hold=4, after=60)
        s.shot(os.path.join(out, f'{name}_moves.png'))
        row, wide = (5, 6) if name == 'triples' else (4, 4)
        tiles, attrs = s.bg()
        check(f'{name}: the weather box is on rows {row}-{row + 3} at the left',
              all(a & 15 == 7 for r in range(row, row + 4) for a in attrs[r][:wide]) and tiles[row][1] == tiles[row][wide - 2] != 0x7f)
        check(f'{name}: the weather box covers no Pokemon', all(tiles[y][x] == 0xd5 + y * 4 - 12 for x in (4,) for y in range(3, 7)) if name == 'raid' else True)
        g.press('B', hold=4, after=60)
        check(f'{name}: the attributes are back after the move menu', s.pal_map() == base)
        if name == 'raid':
            got = target(s, 'LLRRRDU')
            check('raid target menu: by where the pics are', got == [5, 6, 4, 6, 5, 5, 1, 5], str(got))
    print(f'{len(bad)} failed' if bad else 'all passed')
    return bad


def main():
    rom, sym, state, out = sys.argv[1:5]
    os.makedirs(out, exist_ok=True)
    if sys.argv[5:] == ['shots']:
        scenes(rom, sym, state, out, [])
    else:
        sys.exit(1 if checks(rom, sym, state, out) else 0)


if __name__ == '__main__':
    main()
