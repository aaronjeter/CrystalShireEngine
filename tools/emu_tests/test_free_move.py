"""Free movement (Options, Free Move; engine/overworld/free_movement.asm): python3 test_free_move.py ROM SYM STATE [case ...]

Cases: door sign talk menu edge ledge grass walk halves body surf follower off.
- walk: random held directions (with B) on several maps and on the bike; every frame the visible BG tiles and
  attributes must match the map, the offsets stay in -8..7 and the tiles the body overlaps are plain land.
  The checker only judges free movement: frames of a grid step or a map connection are skipped.
- door, sign, talk, menu, edge, ledge, grass: things started from between tiles (a door, a sign, an NPC, START,
  the map's edge, a ledge, a wild battle) must start on an aligned screen and work as on the grid.
- halves: at a grass edge the player's lower sprite tiles go behind the grass one by one (read from OAM).
- body: a walking NPC doesn't step into a tile the player's body reaches into.
- surf: the same screen check on open water (plain water tiles only), and landing from between tiles.
- follower: the following Pokemon walks the player's path a tile's length behind; its sprite must agree with its
  tile, it must be on its tile when a menu opens, and follow by steps again on the grid.
- off: with the option off the offsets stay 0 and diagonal steps work as before.
About 10 minutes.
"""
import sys, os, random, itertools
sys.path.insert(0, os.environ.get('PYTHONPATH', os.path.dirname(os.path.abspath(__file__))))
from harness import H, vram, warp_script

ROM, SYM, STATE = sys.argv[1:4]
FREE_MOVE = 1 << 2  # in wControlOptions

def s8(v): return v - 256 if v > 127 else v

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
        g = [(x, y) for (x, y), c in col.items() if c == 0x18 and all(col.get((x + dx, y + dy)) == 0x18 for dx in (0, 1) for dy in (0, 1))]
        x, y = g[len(g) // 2]
        f = setup('ROUTE_29', x, y)
        f.g.wr('wRepelEffect', 0)
        n = 0; battle = False
        for ks in itertools.cycle(['R', 'DR', 'L', 'UL', 'D', 'U']):
            f.keys(ks)
            for _ in range(14):
                f.g.frames(1); n += 1
                if f.g.rd('wBattleMode'): battle = True; break
            if battle or n > 3000: break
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
        rnd = random.Random(seed); n = 0; off = 0; far = 0; trail = 0; stopped = False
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
                off += abs(ex - gx) > 1 or abs(ey - gy) > 1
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
