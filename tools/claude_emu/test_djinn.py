"""The Djinn (Ivy, Rime, ...): recruits with RECRUIT_ASK | RECRUIT_PORTRAIT (the recruit
macro, engine/events/recruit.asm). For each one: its map, then its script run directly
(as if talked to): its text with its portrait, Yes / No, then it joins at its scaled level
(level 0: GIFT_CAP_GAP 3 under the level cap; a different cap for each),
held item, nickname and OT, and its flag is set. One of them (Ivy) first gets
"No": its Leave text, nothing given.

usage: test_djinn.py ROM SYM STATE
"""
import sys
from battle_test import Game
from harness import CHARS
from test_facility import check, RESULTS

ROM, SYM, STATE = sys.argv[1:4]

# script, map, x and y to stand on (a warp's, or below it), species, level (0: scaled), item, flag,
# nickname, OT
DJINN = [
    ('Djinn_IvyScript', 'PETALBURG_WOODS', 10, 0, 'VENUS', 0, 'SOFT_SAND', 'EVENT_GOT_IVY', 'Ivy', 'Felix'),
    ('Djinn_RimeScript', 'GRANITE_CAVE_B2F', 23, 43, 'MERCURY', 0, 'MYSTIC_WATER', 'EVENT_GOT_RIME', 'Rime', 'Mia'),
    ('Djinn_PetraScript', 'EVERGRANDE_DUNGEON_B2F', 7, 35, 'VENUS', 0, 'LEFTOVERS', 'EVENT_GOT_PETRA', 'Petra', 'Felix'),
    ('Djinn_AuroraScript', 'METEOR_FALLS', 29, 25, 'MARS', 0, 'BRIGHTPOWDER', 'EVENT_GOT_AURORA', 'Aurora', 'Jenna'),
    ('Djinn_CoronaScript', 'PETALBURG_CITY', 5, 29, 'MARS', 0, 'CHARCOAL', 'EVENT_GOT_CORONA', 'Corona', 'Jenna'),
    ('Djinn_KiteScript', 'ROUTE_115', 29, 25, 'JUPITER', 0, 'MAGNET', 'EVENT_GOT_KITE', 'Kite', 'Ivan'),
    ('Djinn_FlintScript', 'DARK_CAVE_VIOLET_ENTRANCE', 3, 15, 'VENUS', 0, 'SOFT_SAND', 'EVENT_GOT_FLINT', 'Flint', 'Isaac'),
    ('Djinn_ForgeScript', 'ILEX_EAST', 0, 26, 'MARS', 0, 'FIRE_STONE', 'EVENT_GOT_FORGE', 'Forge', 'Jenna'),
    ('Djinn_FeverScript', 'MOUNT_MORTAR_2F_INSIDE', 17, 33, 'MARS', 0, 'QUICK_CLAW', 'EVENT_GOT_FEVER', 'Fever', 'Garet'),
    ('Djinn_FizzScript', 'UNION_CAVE_B1F', 3, 3, 'MERCURY', 0, 'MYSTIC_WATER', 'EVENT_GOT_FIZZ', 'Fizz', 'Mia'),
    ('Djinn_ZephyrScript', 'TIN_TOWER_5F', 11, 15, 'JUPITER', 0, 'SCOPE_LENS', 'EVENT_GOT_ZEPHYR', 'Zephyr', 'Sheba'),
    ('Djinn_SpritzScript', 'ROUTE_41', 12, 17, 'MERCURY', 0, 'NEVERMELTICE', 'EVENT_GOT_SPRITZ', 'Spritz', 'Piers'),
    ('Djinn_EchoScript', 'ROUTE_45', 2, 5, 'VENUS', 0, 'LEFTOVERS', 'EVENT_GOT_ECHO', 'Echo', 'Felix'),
    ('Djinn_BreezeScript', 'VIOLET_CITY', 9, 17, 'JUPITER', 0, 'MAGNET', 'EVENT_GOT_BREEZE', 'Breeze', 'Ivan'),
    ('Djinn_WispScript', 'CELADON_MANSION_ROOF', 1, 1, 'JUPITER', 0, 'KINGS_ROCK', 'EVENT_GOT_WISP', 'Wisp', 'Sheba'),
    ('Djinn_QuartzScript', 'MT_MOON_B2F', 25, 15, 'VENUS', 0, 'SOFT_SAND', 'EVENT_GOT_QUARTZ', 'Quartz', 'Isaac'),
    ('Djinn_CinderScript', 'ROUTE_12', 11, 33, 'MARS', 0, 'LUCKY_EGG', 'EVENT_GOT_CINDER', 'Cinder', 'Jenna'),
    ('Djinn_SleetScript', 'VIRIDIAN_CITY', 32, 7, 'MERCURY', 0, 'MYSTIC_WATER', 'EVENT_GOT_SLEET', 'Sleet', 'Mia'),
]


def species_index(g, mon_id):
    b = g.rd(f'wPokemonIndexTableEntries+{(mon_id - 1) * 2}', 2)
    return b[0] | b[1] << 8


def item_index(g, item_id):
    b = g.rd(f'wItemIndexTableEntries+{(item_id - 1) * 2}', 2)
    return b[0] | b[1] << 8


def party(g):
    n = g.rd('wPartyCount')
    ids = g.rd('wPartySpecies', n) if n > 1 else [g.rd('wPartySpecies')] if n else []
    return [species_index(g, i) for i in ids]


def name(g, label, k):
    b = g.rd(f'{label}+{k * 11}', 11)
    return ''.join(CHARS.get(c, '?') for c in b[:b.index(0x50)]) if 0x50 in b else b


def flag_set(g, flag):
    e = g.const16(flag)
    return bool(g.rd(f'wEventFlags+{e // 8}') >> (e % 8) & 1)


def text(g):
    return ' '.join(' '.join(g.screen_text().split('\n')[12:18]).split())


def set_cap(g, cap):
    n = g.const16('EVENT_LEVELCAPS_ENABLED')
    g.wr(f'wEventFlags+{n // 8}', g.rd(f'wEventFlags+{n // 8}') | 1 << (n % 8))
    g.wr('wLevelCap', cap)


def start(script, mapc, x, y, cap=30):
    g = Game(ROM, SYM, STATE)
    g.seed()
    g.set_party([('MEW', 30, None, ['TACKLE'])], ())
    g.run_script(f'\twarp {mapc}, {x}, {y}\n\tend')
    g.frames(240)
    set_cap(g, cap)
    bank, addr = g.sym[script]
    g.run_script(f'\tdb farscall_command\n\tdb {bank}\n\tdw {addr}\n\tend')
    g.frames(30)
    return g


def to_choices(g):
    """Through its text to the choices: (reached, the portrait's first tile then)."""
    for i in range(80):
        g.frames(10)
        s = g.screen_text()
        if 'Yes' in s and 'No' in s and 'party?' in s:
            g.frames(20)
            return True, g.rd(f'wTilemap+{8 * 20}')
        if i % 5 == 4:
            g.press('A', hold=2, after=10)
    return False, None


def finish(g):
    for _ in range(60):
        g.frames(10)
        if not g.rd('wScriptRunning'):
            g.frames(30)
            return
        g.press('B', hold=2, after=10)


def main():
    script, mapc, x, y, sp, lv, item, flag, nick, ot = DJINN[0]
    g = start(script, mapc, x, y)
    ok, _ = to_choices(g)
    g.press('D', hold=2, after=12)
    g.press('A', hold=2, after=60)
    left = False
    for _ in range(30):
        g.frames(10)
        if 'next time' in g.screen_text():
            left = True
            break
    finish(g)
    check(f'{nick}: "No": its Leave text, nothing given, its flag clear',
          ok and left and len(party(g)) == 1 and not flag_set(g, flag))
    for k, (script, mapc, x, y, sp, lv, item, flag, nick, ot) in enumerate(DJINN):
        cap = 20 + 3 * k
        lv = cap - 3 if lv == 0 else lv
        g = start(script, mapc, x, y, cap)
        ok, tile = to_choices(g)
        check(f'{nick} ({mapc}): its question and Yes / No, with its portrait', ok and tile >= 0x80,
              (ok, tile, text(g)))
        g.press('A', hold=2, after=60)
        finish(g)
        p = party(g)
        joined = len(p) == 2 and p[1] == g.const16(sp)
        check(f'{nick}: joins: {sp} at level {lv} (cap {cap}), holding {item}, named {nick}, OT {ot}',
              joined and g.rd('wPartyMon2Level') == lv and item_index(g, g.rd('wPartyMon2Item')) == g.const16(item)
              and name(g, 'wPartyMonNicknames', 1) == nick and name(g, 'wPartyMonOTs', 1) == ot,
              (p, g.rd('wPartyMon2Level'), name(g, 'wPartyMonNicknames', 1), name(g, 'wPartyMonOTs', 1)))
        others = [f for _, _, _, _, _, _, _, f, _, _ in DJINN if f != flag and flag_set(g, f)]
        check(f'{nick}: {flag} set (its object hides), no other Djinn flag', flag_set(g, flag) and not others, others)
    n = sum(ok for _, ok in RESULTS)
    print(f'{n}/{len(RESULTS)} passed')
    sys.exit(0 if n == len(RESULTS) else 1)


if __name__ == '__main__':
    main()
