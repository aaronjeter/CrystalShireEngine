"""Free movement (Options, Free Move; engine/overworld/free_movement.asm): python3 test_free_move.py ROM SYM STATE [case ...]

Cases: door sign talk menu edge ledge grass walk halves body axis coord trainer spawn downhill boulder surf follower off.
- walk: random held directions (with B) on several maps and on the bike; every frame the visible BG tiles and
  attributes must match the map, the offsets stay in -8..7 and the tiles the body overlaps are plain land.
  The checker only judges free movement: frames of a grid step or a map connection are skipped.
- door, sign, talk, menu, edge, ledge, grass: things started from between tiles (a door, a sign, an NPC, START,
  the map's edge, a ledge, a wild battle) must start on an aligned screen and work as on the grid.
- halves: at a grass edge the player's lower sprite tiles go behind the grass one by one (read from OAM).
- body: a walking NPC doesn't step into a tile the player's body reaches into.
- axis: a diagonal across a tile corner changes the home tile one axis at a time (the walks check it too).
- coord: a coord event on a tile crossed at its corner fires.
- trainer: a trainer sees a player running across the sight line between tiles.
- spawn: a charging spawn reaches a player leaning toward it; walking into a spawn from between tiles starts its battle.
- downhill: on Cycling Road the bike rolls down, and is slow up and sideways.
- boulder: a boulder falling through a hole while the player stands between tiles starts its script aligned.
- surf: the same screen check on open water (plain water tiles only), and landing from between tiles.
- follower: the following Pokemon walks the player's path a tile's length behind; its sprite must agree with its
  tile, it must be on its tile when a menu opens, and follow by steps again on the grid.
- off: with the option off the offsets stay 0 and diagonal steps work as before.
About 14 minutes.
"""
import sys, os, random, itertools
sys.path.insert(0, os.environ.get('PYTHONPATH', os.path.dirname(os.path.abspath(__file__))))
from harness import H, vram, warp_script

ROM, SYM, STATE = sys.argv[1:4]
FREE_MOVE = 1 << 2  # in wControlOptions

def s8(v): return v - 256 if v > 127 else v
def const(expr):
    from battle_test import assemble_block, SCRIPT_ORG
    return assemble_block(f'\tdb {expr}', 0, SCRIPT_ORG)[0]

class FM:
    def __init__(self, free=True):
        self.g = g = H(ROM, None, SYM)
        g.load(STATE)
        if free: g.wr('wControlOptions', g.rd('wControlOptions') | FREE_MOVE)
        self.rom = bytes(g.rom())
        self.bad = []
        self.frame = 0
    def a(self, name):
        b, ad = self.g.sym[name]
        return b * 0x1000 + (ad - 0xD000) if ad >= 0xD000 else ad - 0xC000
    def snap(self):
        self.w = bytes(self.g.wram_full())
    def R(self, name, n=1, off=0):
        i = self.a(name) + off
        return self.w[i] if n == 1 else self.w[i:i + n]
    def warp(self, m, x, y):
        self.g.run_script(warp_script(m, x, y)); self.g.frames(200)
    def state(self):
        self.snap()
        return dict(X=self.R('wXCoord'), Y=self.R('wYCoord'), ox=s8(self.R('wFreeOX')), oy=s8(self.R('wFreeOY')),
                    scx=self.g.rd(0xff43), scy=self.g.rd(0xff42), hscx=self.g.rd('hSCX'), hscy=self.g.rd('hSCY'))
    def expected_tile(self, tx, ty):
        W = self.R('wMapWidth')
        bx, by = tx >> 2, ty >> 2
        blk = self.R('wOverworldMapBlocks', off=(by + 3) * (W + 6) + bx + 3)
        if blk == 0: blk = self.R('wMapBorderBlock')
        o = blk * 16 + (ty & 3) * 4 + (tx & 3)
        return self.w[3 * 0x1000 + o], self.w[4 * 0x1000 + o]
    def collision(self, mx, my):
        """collision byte of map tile (16px) mx, my"""
        W = self.R('wMapWidth')
        blk = self.R('wOverworldMapBlocks', off=((my >> 1) + 3) * (W + 6) + (mx >> 1) + 3)
        if blk == 0: return 0xff
        lo, hi = self.R('wTilesetCollisionAddress', 2)
        bank = self.R('wTilesetCollisionBank')
        ad = (hi << 8 | lo) + blk * 4 + (my & 1) * 2 + (mx & 1)
        return self.rom[bank * 0x4000 + ad - 0x4000]
    def check_bg(self, tag=''):
        st = self.state()
        v = vram(self.g)
        prev = getattr(self, 'prev', None)
        self.prev = st
        if prev is None: return st
        res = None
        for ref in (prev, st, 'last'):
            if ref == 'last':
                if not getattr(self, 'lastK', None): continue
                k = self.lastK; ref = prev
                camx = (st['hscx'] + k[0]); camy = (st['hscy'] + k[1])
                # unwrap near the home tile
                bx = (st['X'] - 4) * 16; by = (st['Y'] - 4) * 16
                camx = (camx - bx + 128) % 256 - 128 + bx; camy = (camy - by + 128) % 256 - 128 + by
            else:
                camx = (ref['X'] - 4) * 16 + ref['ox']; camy = (ref['Y'] - 4) * 16 + ref['oy']
                k = ((camx - st['hscx']) & 255, (camy - st['hscy']) & 255)
            if (k[0] & 7) or (k[1] & 7): res = ('align', k); continue
            errs = []
            for j in range(19):
                py = j * 8
                if py - (st['scy'] & 7) >= 144: continue
                brow = ((st['scy'] + py) >> 3) & 31
                for i in range(21):
                    px = i * 8
                    if px - (st['scx'] & 7) >= 160: continue
                    bcol = ((st['scx'] + px) >> 3) & 31
                    wx = (bcol * 8 + k[0] - (camx - 48)) % 256 + camx - 48
                    wy = (brow * 8 + k[1] - (camy - 48)) % 256 + camy - 48
                    tx = wx >> 3; ty = wy >> 3
                    et, ea = self.expected_tile(tx, ty)
                    bt = v[0x1800 + brow * 32 + bcol]; ba = v[0x2000 + 0x1800 + brow * 32 + bcol]
                    if (bt, ba) != (et, ea): errs.append((i, j, tx, ty, bt, et, ba, ea))
            res = ('tiles', len(errs), errs[:4]) if errs else None
            if res is None:
                self.lastK = k; break
        grid = (prev['ox'], prev['oy'], st['ox'], st['oy']) == (0, 0, 0, 0) and (res and res[0] == 'align' or (prev['hscx'], prev['hscy']) != (st['hscx'], st['hscy']))
        edge = max(st['X'], st['Y'], prev['X'], prev['Y']) >= 250
        if res and not grid and not edge:
            self.bad.append((self.frame, tag, st, res))
        return st
    def check_place(self, st):
        """the tiles the body overlaps are plain land"""
        X, Y, ox, oy = st['X'], st['Y'], st['ox'], st['oy']
        if not (-8 <= ox <= 7 and -8 <= oy <= 7):
            # a frame that ran long can be read between the move and the tile change; two in a row is an error
            if getattr(self, 'ranged', False): self.bad.append((self.frame, 'range', st))
            self.ranged = True; return
        self.ranged = False
        xs = [0] + ([1] if ox > 0 else [-1] if ox < 0 else []); ys = [0] + ([1] if oy > 0 else [-1] if oy < 0 else [])
        if ox == 0 and oy == 0: return
        if self.g.rd('wPlayerStepFlags'): return  # the coords are updated later in a frame that changes the tile
        for dx in xs:
            for dy in ys:
                c = self.collision(X + dx, Y + dy)
                plain = 0x20 <= c < 0x30 if self.g.rd('wPlayerState') in (4, 8) else c < 0x20
                if not plain: self.bad.append((self.frame, 'wall', st, (dx, dy, hex(c))))
    def step(self, tag=''):
        self.g.frames(1); self.frame += 1
        st = self.check_bg(tag)
        self.check_place(st)
        # the home tile changes one axis at a time, so that every tile on the way gets its events
        xy = (st['X'], st['Y']); last = getattr(self, 'lastxy', None); self.lastxy = xy
        if last and abs(xy[0] - last[0]) == 1 and abs(xy[1] - last[1]) == 1 and self.g.rd('wControlOptions') & FREE_MOVE:
            self.bad.append((self.frame, 'two axes', st, last))
        return st
    def keys(self, ks):
        for k in 'UDLR':
            self.g.hold(k, k in ks)
        self.g.hold('B', 'B' in ks)

def busy(f):
    return f.g.rd('wScriptRunning') != 0 or f.g.rd('wScriptMode') != 0

def clear_text(f, n=60):
    for _ in range(n):
        if not busy(f): break
        f.g.press('B', after=20)


res = []
def check(name, ok, info=''):
    res.append(ok); print('PASS' if ok else 'FAIL', name, info if not ok else '')
def setup(m, x, y, free=True):
    f = FM(free); f.warp(m, x, y)
    # get Elm's phone call out of the way: cross a tile, answer, come back
    for k in 'DULR':
        f.g.hold(k, True); f.g.frames(24); f.g.hold(k, False); f.g.frames(40)
        n = 0
        while busy(f) and n < 80: f.g.press('A', after=20); n += 1
    f.g.frames(30); f.warp(m, x, y); f.g.frames(30)
    f.snap(); f.prev = None; f.lastK = None
    return f
def pos(f):
    st = f.state(); return st['X'], st['Y'], st['ox'], st['oy']
def mapid(f): return f.g.rd('wMapGroup'), f.g.rd('wMapNumber')
def hold(f, ks, n, chk=True):
    f.keys(ks)
    for _ in range(n):
        if chk: f.step(ks)
        else: f.g.frames(1)
    f.keys('')
def aligned(f):
    st = f.state()
    return st['ox'] == 0 and st['oy'] == 0 and st['hscx'] % 8 == 0 and st['hscy'] % 8 == 0

which = sys.argv[4:]
def want(n): return not which or n in which

if want('door'):
    for off, key in ((3, 'R'), (5, 'L'), (0, '')):
        f = setup('NEW_BARK_TOWN', 6, 4); m0 = mapid(f)
        if key: hold(f, key, off)
        p = pos(f)
        f.keys('U'); n = 0
        while mapid(f) == m0 and n < 200: f.g.frames(1); n += 1
        f.keys(''); f.g.frames(120)
        check(f'door from x offset {p[2]}: enters Elm\'s lab', mapid(f) != m0 and aligned(f), (p, pos(f), n))
if want('sign'):
    f = setup('NEW_BARK_TOWN', 9, 10)
    hold(f, 'R', 2); p = pos(f)
    hold(f, 'U', 12); p2 = pos(f)
    check('pushing at a sign 2 px off slides to its tile', p[2] == 2 and p2[2:] == (0, 0) and f.g.rd('wPlayerDirection') == 4, (p, p2))
    f.g.press('A', after=40)
    check('A reads the sign', busy(f) and aligned(f))
    n = 0
    while busy(f) and n < 40: f.g.press('B', after=20); n += 1
    hold(f, 'L', 20); check('the screen is right after the text', not f.bad, f.bad[:2])
if want('talk'):
    f = setup('NEW_BARK_TOWN', 6, 10)
    # the teacher stands at 6, 8
    hold(f, 'U', 30); p = pos(f)
    hold(f, 'D', 5); hold(f, 'U', 2); p2 = pos(f)
    f.g.press('A', after=40)
    check('A beside an NPC from between tiles talks to her', p[:2] == (6, 9) and p2[3] == 3 and busy(f) and aligned(f), (p, p2, pos(f), busy(f)))
if want('menu'):
    f = setup('NEW_BARK_TOWN', 8, 10)
    hold(f, 'R', 5); hold(f, 'D', 3); p = pos(f)
    f.g.press('START', after=40)
    check('START between tiles opens the menu on an aligned screen', p[2] != 0 and p[3] != 0 and aligned(f) and busy(f), (p, pos(f)))
    f.g.shot('menu.png')
    f.g.press('B', after=40)
    hold(f, 'DR', 30); check('the screen is right after the menu', not f.bad, f.bad[:2])
if want('edge'):
    f = setup('NEW_BARK_TOWN', 4, 8); m0 = mapid(f)
    f.g.wr('wNewBarkTownSceneID', 1)
    hold(f, 'D', 3)
    f.keys('L'); n = 0
    while mapid(f) == m0 and n < 300: f.step('L'); n += 1
    for _ in range(60): f.g.frames(1)
    f.snap(); f.prev = None; f.lastK = None
    f.bad = []
    for _ in range(40): f.step('L')
    f.keys('')
    check('walking off the west edge between rows enters Route 29', mapid(f) != m0 and not f.bad, (pos(f), n, f.bad[:2]))
if want('ledge') or want('grass'):
    f = setup('ROUTE_29', 50, 8)
    W, Hh = f.R('wMapWidth') * 2, f.R('wMapHeight') * 2
    col = {(x, y): f.collision(x, y) for x in range(W) for y in range(Hh)}
    if want('ledge'):
        hops = {c for c in col.values() if 0xa0 <= c < 0xa8}
        done = False
        for cc in [0xa3]:
            sp = [(x, y) for (x, y), c in col.items() if c == cc and col.get((x, y - 1), 255) < 0x20 and col.get((x + 1, y - 1), 255) < 0x20 and col.get((x, y + 2), 255) < 0x20]
            if not sp: continue
            x, y = sp[0]
            f = setup('ROUTE_29', x, y - 1)
            hold(f, 'R', 3); p = pos(f)
            hold(f, 'D', 90, chk=False); p2 = pos(f)
            check(f'a ledge from a few px to the side: the player lines up and hops', p[2] > 0 and p2[0] == x and p2[1] >= y + 1, (hex(cc), (x, y), p, p2)); done = True; break
        if not done: check('found a hop-down ledge', False, hops)
    if want('grass'):
        g = [(x, y) for (x, y), c in col.items() if c == 0x18 and all(col.get((x + dx, y + dy)) == 0x18 for dx in (0, 1, 2) for dy in (0, 1, 2))]
        x, y = g[len(g) // 2]
        f = setup('ROUTE_29', x, y)
        f.g.wr('wRepelEffect', 0)
        n = 0; battle = False
        # Route 29's rate is about 1 in 85 a tile here: run, for a tile change every 8 frames or so
        for ks in itertools.cycle(['RB', 'DRB', 'LB', 'ULB', 'DB', 'UB']):
            f.keys(ks)
            for _ in range(14):
                f.g.frames(1); n += 1
                if f.g.rd('wBattleMode'): battle = True; break
            if battle or n > 9000: break
        f.keys('')
        check('walking about in tall grass starts a wild battle', battle, n)
if want('walk'):
    for m, x, y, seed, bike in (('NEW_BARK_TOWN', 8, 9, 3, False), ('CHERRYGROVE_CITY', 20, 10, 6, True), ('VIOLET_CITY', 20, 20, 7, False), ('GOLDENROD_CITY', 20, 20, 25, False)):
        f = setup(m, x, y)
        if bike: f.g.wr('wPlayerState', 1)
        rnd = random.Random(seed); moved = 0; last = None
        while f.frame < 1500:
            ks = rnd.choice(['U', 'D', 'L', 'R', 'UL', 'UR', 'DL', 'DR', '']) + ('B' if rnd.random() < 0.4 else '')
            f.keys(ks)
            for _ in range(rnd.choice([1, 2, 3, 5, 8, 13, 21, 40])):
                st = f.step(ks); p = (st['X'], st['Y'], st['ox'], st['oy'])
                moved += p != last; last = p
                if f.g.rd('wBattleMode') or busy(f): break
            if f.g.rd('wBattleMode') or busy(f): break
        f.keys('')
        check(f'random walk, {m}{" on the bike" if bike else ""}: the screen matches the map on every frame ({f.frame} frames)', not f.bad and moved > f.frame // 3, (moved, f.bad[:3]))
if want('halves'):
    from harness import oam
    f = setup('ROUTE_29', 50, 8)
    W, Hh = f.R('wMapWidth') * 2, f.R('wMapHeight') * 2
    col = {(x, y): f.collision(x, y) for x in range(W) for y in range(Hh)}
    G = lambda p: col.get(p) == 0x18
    spots = [(x, y) for (x, y), c in col.items() if c == 0 and col.get((x - 1, y)) == 0 and G((x + 1, y)) and G((x + 2, y))]
    x, y = spots[len(spots) // 2]
    f.warp('ROUTE_29', x, y); f.g.frames(40)
    def feet(f):
        o = {(e[0], e[1]): e[3] >> 7 for e in oam(f.g)}
        return o.get((84, 72)), o.get((84, 80))  # the player's lower left and lower right sprite tiles: behind the BG?
    seen = {}
    f.keys('R')
    for _ in range(40):
        f.g.frames(1); st = f.state()
        if busy(f) or f.g.rd('wBattleMode'): break
        f.g.frames(0)
        seen[(st['X'] - x, st['ox'])] = feet(f)
    f.keys('')
    # one frame later than the state read: look at clear cases only
    on_floor = [v for (dx, ox), v in seen.items() if dx == 0 and 0 <= ox <= 5]
    entering = [v for (dx, ox), v in seen.items() if dx == 1 and -6 <= ox <= -2]
    inside = [v for (dx, ox), v in seen.items() if dx == 1 and 2 <= ox <= 6]
    check('grass: on the floor beside it, nothing is behind the grass', on_floor and all(v == (0, 0) for v in on_floor), on_floor)
    check('grass: with the centre in but the left side still out, only the right quarter is behind it', entering and all(v == (0, 1) for v in entering), entering)
    check('grass: fully in, both quarters are behind it', inside and all(v == (1, 1) for v in inside), inside)
if want('body'):
    # the fisher of New Bark walks up and down column 12; lean 6 px into his column from each row beside it
    f = setup('NEW_BARK_TOWN', 10, 12)
    g = f.g; a = g.sym['wObjectStructs'][1]; L = g.sym['wObject1Struct'][1] - a
    def fisher():
        w = bytes(g.wram_full()); p = 0x1000 + a - 0xd000
        for i in range(1, 20):
            o = p + i * L
            if w[o] and w[o + 0x10] - 4 == 12 and 7 <= w[o + 0x11] - 4 <= 11:
                return w[o + 0x11] - 4, w[o + 0x13] - 4, s8((w[o + 0x17] - w[p + 0x17]) & 255), s8((w[o + 0x18] - w[p + 0x18]) & 255)
    worst = 0; leaned = 0
    for row in (8, 9):
        f.warp('NEW_BARK_TOWN', 11, row); g.frames(20)
        g.wr('wOptions2', g.rd('wOptions2') | 2)  # no following Pokemon
        for _ in range(600):
            fz = fisher()
            if fz and row not in fz[:2]: break
            g.frames(1)
        hold(f, 'R', 7, chk=False); g.frames(2)
        leaned += 0 < s8(g.rd('wFreeOX')) < 8
        for _ in range(700):
            g.frames(1); fz = fisher()
            if fz and abs(fz[2]) < 15 and abs(fz[3]) < 15: worst = max(worst, 16 - max(abs(fz[2]), abs(fz[3])))
    check('a walking NPC stays out of the tile the player leans into', leaned == 2 and worst == 0, (leaned, worst))
if want('axis'):
    # with every margin strip drawn (a wiggle), a diagonal from the centre would reach both tile lines on one frame
    f = setup('NEW_BARK_TOWN', 8, 9)
    col = {(x, y): f.collision(x, y) for x in range(20) for y in range(18)}
    x, y = next((x, y) for (x, y) in sorted(col) if all(col.get((x + i, y + j)) == 0 for i in range(4) for j in range(4)))
    worst = []
    for ks, back in (('DR', 'UL'), ('DRB', 'ULB')):
        f.warp('NEW_BARK_TOWN', x + 1, y + 1); f.g.frames(30); f.snap(); f.prev = None; f.lastK = None; f.lastxy = None
        hold(f, ks[:2], 3); hold(f, back[:2], 6); hold(f, ks[:2], 3); hold(f, '', 2)
        for _ in range(16):  # level the two offsets, a pixel at a time
            ox, oy = pos(f)[2:]
            if ox == oy and (ox % 2 == 0 or 'B' not in ks): break
            hold(f, 'R' if ox < oy else 'D' if ox > oy else 'DR', 1); hold(f, '', 1)
        centred = ox == oy
        hold(f, ks, 40); hold(f, '', 2)
        worst.append((centred, [b for b in f.bad if b[1] == 'two axes'][:2])); f.bad = []
    check('a diagonal across a tile corner changes the home tile one axis at a time', all(c and not b for c, b in worst), worst)
if want('coord'):
    # New Bark's teacher: coord events at (1, 8) and (1, 9). Cross one diagonally, so that it is the home tile for a frame only.
    f = setup('NEW_BARK_TOWN', 8, 9); g = f.g
    out = []
    for wiggle in (False, True):
        g.wr('wNewBarkTownSceneID', 0)
        f.warp('NEW_BARK_TOWN', 4, 7); g.frames(30)
        col = {(x, y): f.collision(x, y) for x in range(20) for y in range(18)}
        sx, sy, ks, back = (1, 7, 'DR', 'UL') if col[(1, 7)] == 0 and col[(2, 7)] == 0 else (1, 10, 'UR', 'DL')
        f.warp('NEW_BARK_TOWN', sx, sy); g.frames(30)
        g.wr('wNewBarkTownSceneID', 0)
        if wiggle:
            hold(f, ks, 3, chk=False); hold(f, back, 6, chk=False); hold(f, ks, 3, chk=False); hold(f, '', 2, chk=False)
            for _ in range(16):  # level the two offsets' sizes
                ox, oy = (abs(v) for v in pos(f)[2:])
                if ox == oy: break
                hold(f, ks[1] if ox < oy else ks[0], 1, chk=False); hold(f, '', 1, chk=False)
        f.keys(ks); hit = None; seen = []
        for _ in range(40):
            g.frames(1); seen.append((g.rd('wXCoord'), g.rd('wYCoord')))
            if busy(f): hit = (g.rd('wXCoord'), g.rd('wYCoord'), s8(g.rd('wFreeOX')), s8(g.rd('wFreeOY'))); break
        f.keys('')
        out.append((hit, sorted(set(seen), key=seen.index)))
        clear_text(f, 120); g.frames(60)
    check('a coord event on a tile crossed at its corner still fires', all(h and h[0] == 1 and h[1] in (8, 9) for h, _ in out), out)
if want('trainer'):
    # a trainer's sight line, crossed at a run from between rows or columns
    KEY = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}
    done = False
    for m, x, y in (('ROUTE_30', 5, 30), ('ROUTE_31', 20, 10), ('ROUTE_32', 10, 30), ('ROUTE_29', 30, 8)):
        f = setup(m, x, y); g = f.g
        W, Hh = f.R('wMapWidth') * 2, f.R('wMapHeight') * 2
        col = {(x, y): f.collision(x, y) for x in range(W) for y in range(Hh)}
        P = lambda p: col.get(p) == 0
        cands = []
        for i in range(1, 16):
            o = bytes(g.rd(f'wMapObjects+{i * 16}', 16))
            if not o[1] or o[8] != const('OBJECTTYPE_TRAINER'): continue
            ty, tx, rng = o[2] - 4, o[3] - 4, o[9]
            face = {const('SPRITEMOVEDATA_STANDING_DOWN'): (0, 1), const('SPRITEMOVEDATA_STANDING_UP'): (0, -1),
                    const('SPRITEMOVEDATA_STANDING_LEFT'): (-1, 0), const('SPRITEMOVEDATA_STANDING_RIGHT'): (1, 0)}.get(o[4])
            if not face or rng < 2: continue
            dx, dy = face
            for d in range(2, rng + 1):
                lx, ly = tx + dx * d, ty + dy * d
                if not all(P((tx + dx * k, ty + dy * k)) for k in range(1, d + 1)): break
                px, py = -dy, dx  # across the line
                for sgn in (1, -1):
                    a1, a2 = (lx + px * sgn, ly + py * sgn), (lx + px * 2 * sgn, ly + py * 2 * sgn)
                    b1 = (lx - px * sgn, ly - py * sgn)
                    side = (a2[0] + dx, a2[1] + dy), (a1[0] + dx, a1[1] + dy), (b1[0] + dx, b1[1] + dy)
                    if all(P(t) for t in (a1, a2, b1) + side):
                        cands.append((a2, (lx, ly), (-px * sgn, -py * sgn), (dx, dy), i))
        for start, line, move, toward, obj in cands:
            f.warp(m, *start); g.frames(30)
            o = bytes(g.rd(f'wMapObjects+{obj * 16}', 16))
            if o[0] == 0xff: continue  # hidden by its event flag
            # the trainer's beaten flag is the first word of its script
            ad = g.rd('wMapScriptsBank') * 0x4000 + (o[10] | o[11] << 8) - 0x4000
            g.run_script(f'\tclearevent {f.rom[ad] | f.rom[ad + 1] << 8}\n\tend'); g.frames(20)
            # 5 px toward the trainer first, then across the line at a run
            hold(f, KEY[toward], 5, chk=False); hold(f, '', 2, chk=False)
            off0 = pos(f)[2:]
            f.keys(KEY[move] + 'B'); seen = None
            for _ in range(60):
                g.frames(1)
                if busy(f) or g.rd('wBattleMode'): seen = (g.rd('wXCoord'), g.rd('wYCoord')); break
            f.keys('')
            ok_line = seen is not None and (seen[0] == line[0] if toward[0] == 0 else seen[1] == line[1])
            for n in range(600):
                g.frames(1)
                if g.rd('wBattleMode'): break
                if n % 20 == 0: g.press('A', after=1)
            check('a trainer sees a player who runs across the sight line between tiles, and the battle starts',
                  ok_line and off0 != (0, 0) and g.rd('wBattleMode') != 0, (m, start, line, move, toward, obj, off0, seen, g.rd('wBattleMode')))
            done = True; break
        if done: break
    if not done: check('trainer: found a sight line with room to cross it', False)
if want('spawn'):
    import test_spawns as ts
    def spawn_setup(): return ts.setup('ROUTE_29', 20, 10, follower=False)
    def free_on(g): g.wr('wControlOptions', g.rd('wControlOptions') | FREE_MOVE)  # the helpers place a spawn with grid steps
    DIR = {'U': (0, -1), 'D': (0, 1), 'L': (-1, 0), 'R': (1, 0)}
    # a charging spawn two tiles from the player's tile, the player leaning 6 px toward it: it is beside the body
    got = False; lean = None
    for i in range(3):
        g = spawn_setup(); g.frames(i * 37)
        g.wr('wRepelEffect', 0)
        t, d = ts.place_line(g, ts.SLEEPY, dist=3)
        free_on(g)
        back = ts.OPP[d]
        g.hold(back, True); g.frames(6); g.hold(back, False); g.frames(1)
        lean = (s8(g.rd('wFreeOX')), s8(g.rd('wFreeOY')))
        if g.rd('wBattleMode') or ts.manhattan(g, t) != 3: continue
        g.wr(t['b'] + 15, ts.AGGRESSIVE)
        if ts.watch(g, 1500): got = True; break
    check('spawn: a charging spawn reaches a player who leans toward it from between tiles', got and lean != (0, 0), (lean,))
    # walking into a standing spawn from 3 px to the side
    g = spawn_setup()
    t, d = ts.place_next(g)
    free_on(g)
    side = 'L' if d in 'UD' else 'U'
    x0 = (g.rd('wXCoord'), g.rd('wYCoord'))
    g.hold(side, True); g.frames(3); g.hold(side, False); g.frames(2)
    off = (s8(g.rd('wFreeOX')), s8(g.rd('wFreeOY')))
    g.hold(d, True); hit = ts.watch(g, 200); g.hold(d, False)
    check('spawn: walking into a standing spawn from between tiles starts its battle', hit, (off, d))
if want('downhill'):
    f = setup('ROUTE_17', 10, 20); g = f.g
    W, Hh = f.R('wMapWidth') * 2, f.R('wMapHeight') * 2
    col = {(x, y): f.collision(x, y) for x in range(W) for y in range(Hh)}
    spots = [(x, y) for (x, y) in col if 10 < y < Hh - 30 and all(col.get((x + i, y + j)) == 0 for i in (-1, 0, 1) for j in range(-3, 12))]
    if not spots:
        check('downhill: found open road on Route 17', False)
    else:
        x, y = spots[len(spots) // 2]
        g.wr('wPlayerState', 1)
        def travel(ks, n=24):
            # the bike rolls as soon as the warp is over
            g.run_script(warp_script('ROUTE_17', x, y))
            for _ in range(300):
                g.frames(1)
                if not busy(f) and g.rd('wYCoord') in (y, y + 1, y + 2) and g.rd('wXCoord') == x: break
            a = (g.rd('wXCoord') * 16 + s8(g.rd('wFreeOX')), g.rd('wYCoord') * 16 + s8(g.rd('wFreeOY')))
            f.keys(ks); g.frames(n); f.keys('')
            b = (g.rd('wXCoord') * 16 + s8(g.rd('wFreeOX')), g.rd('wYCoord') * 16 + s8(g.rd('wFreeOY')))
            return b[0] - a[0], b[1] - a[1]
        flag = g.rd('wBikeFlags')
        rolled, down, up, side = travel(''), travel('D'), travel('U'), travel('L')
        check('downhill on the bike: rolls down untouched, fast straight down, slow up and sideways',
              rolled[1] > 40 and down[1] > 60 and -30 <= up[1] < 0 and -30 <= side[0] < 0, (flag, rolled, down, up, side))
if want('boulder'):
    # Blackthorn Gym 2F: a boulder pushed into a hole starts its script from the stone queue, not from the player's events
    f = FM(); g = f.g
    g.run_script('\tclearevent EVENT_BOULDER_IN_BLACKTHORN_GYM_1\n\tend'); g.frames(20)
    f.warp('BLACKTHORN_GYM_2F', 8, 1); g.frames(30)
    f.snap(); f.prev = None; f.lastK = None
    g.wr('wBikeFlags', g.rd('wBikeFlags') | 1 << const('BIKEFLAGS_STRENGTH_ACTIVE_F'))
    col = {(x, y): f.collision(x, y) for x in range(12) for y in range(6)}
    side = 'L' if col.get((7, 1)) == 0 else 'R' if col.get((9, 1)) == 0 else None
    hold(f, 'D', 8, chk=False)
    f.keys(side or ''); started = None
    for n in range(90):
        g.frames(1)
        if busy(f): started = n; break
        if n == 5: f.keys('')  # stand between tiles while the boulder rolls
    between = pos(f)[2:]
    f.keys(''); g.frames(10)
    check('a boulder falling through a hole while the player is between tiles: its script starts on an aligned screen',
          side is not None and started is not None and busy(f) and aligned(f), (side, started, between, pos(f), col.get((8, 1))))
if want('surf'):
    f = setup('CHERRYGROVE_CITY', 20, 10)
    W, Hh = f.R('wMapWidth') * 2, f.R('wMapHeight') * 2
    col = {(x, y): f.collision(x, y) for x in range(W) for y in range(Hh)}
    open_water = [(x, y) for (x, y), c in col.items() if all(col.get((x + dx, y + dy)) == 0x29 for dx in (-1, 0, 1) for dy in (-1, 0, 1))]
    shore = [(x, y) for (x, y), c in col.items() if c == 0x29 and col.get((x + 1, y)) == 0x29 and col.get((x, y - 1)) == 0 and col.get((x + 1, y - 1)) == 0]
    if not open_water or not shore:
        check('surf: found water and a shore in Cherrygrove', False, (len(open_water), len(shore)))
    else:
        x, y = open_water[len(open_water) // 2]
        # a wild battle or a landing ends a run; start again from the open water until there are enough frames
        total = moved = 0; bad = []
        for seed in range(12, 20):
            if seed > 12: f = setup('CHERRYGROVE_CITY', 20, 10)
            f.g.wr('wPlayerState', 4); f.warp('CHERRYGROVE_CITY', x, y); f.g.frames(30)
            f.snap(); f.prev = None; f.lastK = None
            rnd = random.Random(seed); last = None
            while f.frame < 600:
                ks = rnd.choice(['U', 'D', 'L', 'R', 'UL', 'UR', 'DL', 'DR', '']) + ('B' if rnd.random() < 0.4 else '')
                f.keys(ks)
                for _ in range(rnd.choice([1, 2, 3, 5, 8, 13, 21, 40])):
                    st = f.step(ks); p = (st['X'], st['Y'], st['ox'], st['oy'])
                    moved += p != last; last = p
                    if f.g.rd('wBattleMode') or busy(f) or f.g.rd('wPlayerState') != 4: break
                if f.g.rd('wBattleMode') or busy(f) or f.g.rd('wPlayerState') != 4: break
            f.keys(''); total += f.frame; bad += f.bad
            if total >= 600: break
        check(f'surf: random movement on the water, the screen matches the map on every frame ({total} frames)', not bad and moved > total // 3 and total >= 300, (total, moved, bad[:3]))
        x, y = shore[len(shore) // 2]
        f = setup('CHERRYGROVE_CITY', 20, 10)
        f.g.wr('wPlayerState', 4); f.warp('CHERRYGROVE_CITY', x, y); f.g.frames(30)
        hold(f, 'R', 4, chk=False); p = pos(f)
        hold(f, 'U', 70, chk=False); f.g.frames(20); p2 = pos(f)
        check('surf: pushing at the shore from between tiles lines up and lands', p[2] > 0 and f.g.rd('wPlayerState') == 0 and p2[0] == x and p2[1] < y, (p, p2, f.g.rd('wPlayerState')))
if want('follower'):
    def fol(f):
        g = f.g; i = g.rd('wObjectFollow_Follower')
        if i == 255: return None
        a = g.sym['wObjectStructs'][1]; L = g.sym['wObject1Struct'][1] - a
        w = bytes(g.wram_full()); o = 0x1000 + a + i * L - 0xd000; p = 0x1000 + a - 0xd000
        return dict(mx=w[o + 0x10], my=w[o + 0x11], sx=w[o + 0x17], sy=w[o + 0x18], pmx=w[p + 0x10], pmy=w[p + 0x11], psx=w[p + 0x17], psy=w[p + 0x18],
                    fx=s8(g.rd('wFreeFollowX')), fy=s8(g.rd('wFreeFollowY')), on=g.rd('wFreeFollow'), q=g.rd('wFollowerMovementQueueLength'))
    for m, x, y, seed in (('CHERRYGROVE_CITY', 20, 10, 5), ('GOLDENROD_CITY', 20, 20, 7)):
        f = setup(m, x, y)
        hold(f, 'L', 40, chk=False); f.g.frames(40)  # the following Pokemon comes out with the first steps
        rnd = random.Random(seed); n = 0; off = 0; far = 0; trail = 0; stopped = False; was_bad = False
        while n < 1500 and not stopped:
            f.keys(rnd.choice(['U', 'D', 'L', 'R', 'UL', 'UR', 'DL', 'DR', '', '']) + ('B' if rnd.random() < 0.4 else ''))
            for _ in range(rnd.choice([3, 8, 13, 21, 40])):
                f.g.frames(1); n += 1
                if busy(f) or f.g.rd('wBattleMode'): stopped = True; break
                d = fol(f)
                if not d or not d['on'] or f.g.rd('wPlayerStepFlags'): continue
                trail += 1
                gx = s8((d['sx'] - d['psx']) & 255); gy = s8((d['sy'] - d['psy']) & 255)
                ex = (d['mx'] - d['pmx']) * 16 + d['fx'] - s8(f.g.rd('wFreeOX')); ey = (d['my'] - d['pmy']) * 16 + d['fy'] - s8(f.g.rd('wFreeOY'))
                # a frame that ran long can be read between the player's move and the follower's: two in a row is an error
                bad = abs(ex - gx) > 1 or abs(ey - gy) > 1
                off += bad and was_bad; was_bad = bad
                far += max(abs(gx), abs(gy)) > 22
        f.keys(''); f.g.frames(40)
        check(f'following Pokemon, {m}: on the trail its sprite agrees with its tile and stays within reach ({trail} frames)', trail > 300 and not off and not far, (trail, off, far))
        if stopped: continue
        f.g.press('START', after=50); d = fol(f)
        check(f'following Pokemon, {m}: on its tile when the menu opens, a step from the player', (d['fx'], d['fy'], d['on']) == (0, 0, 0)
              and (d['sx'] - d['psx']) % 16 == 0 and (d['sy'] - d['psy']) % 16 == 0 and max(abs(d['mx'] - d['pmx']), abs(d['my'] - d['pmy'])) <= 1, d)
        f.g.press('B', after=40)
        f.g.wr('wControlOptions', f.g.rd('wControlOptions') & ~FREE_MOVE)
        for ks in ('L', 'U', 'R', 'D'):
            hold(f, ks, 48, chk=False); f.g.frames(24)
        d = fol(f)
        check(f'following Pokemon, {m}: back on the grid it follows a step behind', (d['fx'], d['fy']) == (0, 0) and abs(d['mx'] - d['pmx']) + abs(d['my'] - d['pmy']) == 1
              and (abs(s8((d['sx'] - d['psx']) & 255)), abs(s8((d['sy'] - d['psy']) & 255))) in ((16, 0), (0, 16)), d)
if want('off'):
    f = setup('CHERRYGROVE_CITY', 20, 10, free=False)
    g = f.g; p0 = (g.rd('wXCoord'), g.rd('wYCoord'))
    f.keys('DR'); g.frames(60); f.keys('L'); g.frames(40); f.keys('')
    g.frames(20)
    check('Free Move off: the offsets stay 0 and the player still walks', (g.rd('wFreeOX'), g.rd('wFreeOY')) == (0, 0) and (g.rd('wXCoord'), g.rd('wYCoord')) != p0, p0)
print(sum(res), 'of', len(res), 'passed')
sys.exit(0 if all(res) else 1)
