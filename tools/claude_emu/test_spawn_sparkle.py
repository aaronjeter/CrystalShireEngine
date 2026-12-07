"""A shiny overworld spawn sparkles (a yellow star with SFX_SHINE) once, the first
time it is visible on screen after it appears (engine/overworld/spawn_sparkle.asm).

usage: test_spawn_sparkle.py ROM SYM STATE [case ...]
"""
import sys
import ctypes as C
import test_spawns as S
from gb import LIB

check = S.check
SPARKLE_TILE = 0xf8
YELLOW = 31 | 26 << 5 | 2 << 10


def vram(g, start, n):
    size, bank = C.c_size_t(), C.c_uint16()
    p = LIB.GB_get_direct_access(g.gb, 3, C.byref(size), C.byref(bank))
    return bytes((C.c_uint8 * n).from_address(p + start))


def obj_pal(g, i):
    size, bank = C.c_size_t(), C.c_uint16()
    p = LIB.GB_get_direct_access(g.gb, 9, C.byref(size), C.byref(bank))
    raw = bytes((C.c_uint8 * 8).from_address(p + i * 8))
    return [raw[k] | raw[k + 1] << 8 for k in range(0, 8, 2)]


def sparkle_gfx(g):
    bk, ad = g.sym['SparkleEmoteGFX']
    rom = open(S.ROM, 'rb').read()
    off = bk * 0x4000 + ad - 0x4000
    return rom[off:off + 64]


def watch(g, frames):
    """Frame by frame: [(frame, emote object, wCurSFX)]
    for each frame the sparkle's tiles are loaded and a spawn emote is up (first frame of
    each showing only; one already up when the watch starts isn't counted)."""
    gfx = sparkle_gfx(g)
    seen = []
    up = g.rd('wSpawnEmoteObject') != 0 and vram(g, SPARKLE_TILE * 16, 64) == gfx  # already showing
    for f in range(frames):
        g.frames(1)
        on = g.rd('wSpawnEmoteObject') != 0 and vram(g, SPARKLE_TILE * 16, 64) == gfx
        if on and not up:
            seen.append((f, g.rd('wSpawnEmoteObject'), g.rd('wCurSFX')))
        up = on
    return seen


def oam(g):
    size, bank = C.c_size_t(), C.c_uint16()
    p = LIB.GB_get_direct_access(g.gb, 7, C.byref(size), C.byref(bank))  # OAM
    raw = bytes((C.c_uint8 * 160).from_address(p))
    return [tuple(raw[i:i + 4]) for i in range(0, 160, 4)]


def mods(g, t):
    return g.rd(S.addr(g, 'wMapObjects') + t['obj'] * S.MOLEN + 9)


def fresh():
    g = S.setup('ROUTE_29', 40, 10, follower=False)
    S.calm(g)
    return g


def case_shiny():
    g = fresh()
    t, _ = S.place_next(g, shiny=True)
    seen = [s for s in watch(g, 30) if s[1] == t['obj']]
    # place_next waits 60 frames after placing: the sparkle may already be up
    up = g.rd('wSpawnEmoteObject') == t['obj']
    check('a shiny spawn next to the player sparkles', bool(seen) or up, f'{seen} up={up}')
    flag = g.const('OW_SPARKLED_F')
    check('its OW_SPARKLED_F is set', mods(g, t) >> flag & 1, hex(mods(g, t)))
    later = [s for s in watch(g, 600) if s[1] == t['obj']]
    check('it sparkles only once (10 s more)', not later, str(later))


def case_look():
    """The sparkle's colour and sound, caught from the moment it shows."""
    g = fresh()
    t, _ = S.place_next(g, shiny=False)
    slot = t['sprite'] - g.const('SPRITE_MON_1')
    a = f'wMonSpriteSpecies+{slot * 2 + 1}'
    g.wr(a, g.rd(a) | 0x80)
    seen = watch(g, 60)
    s = [x for x in seen if x[1] == t['obj']]
    check('the slot made shiny: it sparkles within a second', bool(s), str(seen))
    if s:
        # still up (it shows for 90 frames): its sprite entries and their palette
        pals = {obj_pal(g, e[3] & 7)[2] for e in oam(g) if SPARKLE_TILE <= e[2] <= SPARKLE_TILE + 3 and e[0]}
        check('in yellow (colour 2 of its OBJ palette)', pals == {YELLOW},
              f'{pals} want {YELLOW}; tiles {[hex(e[2]) for e in oam(g) if e[0]]}')
        check('with SFX_SHINE', s[0][2] == g.const('SFX_SHINE'), str(s[0][2]))


def case_not_shiny():
    g = fresh()
    t, _ = S.place_next(g, shiny=False)
    slot = t['sprite'] - g.const('SPRITE_MON_1')
    a = f'wMonSpriteSpecies+{slot * 2 + 1}'
    g.wr(a, g.rd(a) & 0x7f)
    seen = watch(g, 300)
    check('a spawn that is not shiny never sparkles (5 s)', not seen, str(seen))
    check('and isn\'t marked', not mods(g, t) >> g.const('OW_SPARKLED_F') & 1, hex(mods(g, t)))


def case_hidden():
    """An invisible spawn (a hider before it shows itself) doesn't sparkle until it is visible."""
    g = fresh()
    t, _ = S.place_next(g, shiny=False)
    st = S.addr(g, 'wObjectStructs') + g.rd(S.addr(g, 'wMapObjects') + t['obj'] * S.MOLEN) * S.OLEN
    f1 = st + g.const('OBJECT_FLAGS1')
    inv = 1 << g.const('INVISIBLE_F')
    g.wr(f1, g.rd(f1) | inv)
    slot = t['sprite'] - g.const('SPRITE_MON_1')
    a = f'wMonSpriteSpecies+{slot * 2 + 1}'
    g.wr(a, g.rd(a) | 0x80)
    seen = []
    for _ in range(120):
        g.wr(f1, g.rd(f1) | inv)
        seen += watch(g, 1)
    check('hidden: no sparkle (2 s)', not seen, str(seen))
    g.wr(f1, g.rd(f1) & ~inv)
    seen = [s for s in watch(g, 60) if s[1] == t['obj']]
    check('visible again: it sparkles', bool(seen), str(seen))


def case_off_screen():
    """A shiny spawn 7 columns away (off screen) doesn't sparkle."""
    g = fresh()
    t = S.free_spawn(g)
    b = S.addr(g, 'wMapObjects') + t['obj'] * S.MOLEN
    px, py = g.rd('wXCoord'), g.rd('wYCoord')
    slot = t['sprite'] - g.const('SPRITE_MON_1')
    a = f'wMonSpriteSpecies+{slot * 2 + 1}'
    g.wr(a, g.rd(a) | 0x80)
    g.wr(b + 2, py + 4)
    g.wr(b + 3, px + 7 + 4)
    g.wr(b + 4, g.const('SPRITEMOVEDATA_STANDING_DOWN'))
    bk, ad = g.sym['InitializeVisibleSprites']
    g.run_script(f'TestScript:\n\tdb callasm_command\n\tdb ${bk:02x}\n\tdw ${ad:04x}\n\tend')
    seen = [s for s in watch(g, 200) if s[1] == t['obj']]
    check('a shiny spawn off screen (7 columns right) doesn\'t sparkle', not seen, str(seen))
    check('and isn\'t marked', not mods(g, t) >> g.const('OW_SPARKLED_F') & 1, hex(mods(g, t)))


CASES = [case_shiny, case_look, case_not_shiny, case_hidden, case_off_screen]

if __name__ == '__main__':
    names = sys.argv[4:]
    for c in CASES:
        if not names or c.__name__ in names:
            c()
    bad = [x for x, ok in S.RESULTS if not ok]
    print(f'{len(S.RESULTS) - len(bad)}/{len(S.RESULTS)} passed')
    sys.exit(1 if bad else 0)
