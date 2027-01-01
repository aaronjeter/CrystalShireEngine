"""Fixes for bugs reported after the 1.0 release.

usage: test_release_fixes.py ROM SYM STATE [case ...]   (cases: emote_font, talk_beside, pack_open, ot_name, vram_wait,
       dig_outside)

emote_font:  a wild spawn's emote that is up when the font is loaded (the start menu here) goes
             away; it must never be drawn with the font's digits in its tiles.
talk_beside: A with nothing in front talks to the following Pokemon on a tile beside the
             player (it walks behind): the player turns to it and gets its held item. Not with
             Turn to Talk off in the Options (facing it still works).
pack_open:   while the Pack opens, its picture box never shows anything but an empty box or
             the first item's picture.
ot_name:     the Name Rater's "is it yours?" check compares the OT name up to its terminator.
dig_outside: Dig used outside a cave shows "Can't use that here." (it was an empty box).
vram_wait:   a double battle still plays to its end when the wait for VRAM (VRAMWaitDI) never
             sees the LCD modes it waits for, as on an inaccurate emulator.
"""
import os
import sys
sys.argv, ARGS = sys.argv[:4], sys.argv[4:]
import test_follower_pickup as t
from harness import oam, vram
from gb import LIB

RESULTS = []


def check(name, ok, info=''):
    RESULTS.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''))


def case_emote_font():
    g = t.new()
    g.run_script('\twarp ROUTE_29, 40, 10\n\tend'); g.frames(200)
    g.wr('wFollowerFlags', g.rd('wFollowerFlags') & ~2)
    spawn = t.sleepy_spawn_nearby(g)
    tiles = lambda: vram(g)[0xf80:0xfc0]
    shown = lambda: [e for e in oam(g) if e[2] in range(t.EMOTE_TILE, t.EMOTE_TILE + 4) and 0 < e[0] < 160]
    gfx = tiles()
    check('a spawn emote is up', bool(spawn) and len(shown()) == 4, f'object {spawn}')
    bad = 0
    g.hold('START', True)
    for f in range(160):
        g.frames(1)
        if f == 4:
            g.hold('START', False)
        if f == 40:
            g.hold('B', True)
        if f == 44:
            g.hold('B', False)
        if shown() and tiles() != gfx:
            bad += 1
    check('the start menu opened and closed: the emote never shows other tiles', bad == 0, f'{bad} frames')
    for f in range(60):  # its 90 frames don't count down while the menu is open
        if not g.rd('wSpawnEmoteObject'):
            break
        g.frames(1)
    check('the emote is gone', not g.rd('wSpawnEmoteObject'))


def case_talk_beside():
    for key in 'LD':
        g = t.new(held=t.g_const16('POTION'))
        g.wr('wFollowerFlags', g.rd('wFollowerFlags') & ~2)
        t.step(g, key); t.step(g, key)
        g.frames(60)
        d0 = g.rd('wPlayerDirection')
        g.press('A', hold=2, after=10)
        text = []
        for _ in range(25):
            g.frames(20)
            text.append(' '.join(g.screen_text().split()))
            g.press('A', after=10)
        check(f'walking {key}, then A facing away from the follower: it gives its item',
              t.held(g) == 0 and any('holding something' in x for x in text) and g.rd('wPlayerDirection') != d0,
              f'held {t.held(g)}, facing {d0} -> {g.rd("wPlayerDirection")}')
    g = t.new(held=t.g_const16('POTION'))
    g.wr('wFollowerFlags', g.rd('wFollowerFlags') & ~2)
    t.step(g, 'L'); t.step(g, 'L')
    g.frames(60)
    g.wr('wFollowerFlags', g.rd('wFollowerFlags') | 1 << g.const('FOLLOWER_HIDDEN_BY_SCRIPT_F'))
    g.press('A', hold=2, after=30)
    check('a follower hidden by a script: A does nothing', t.held(g) != 0 and not g.rd('wScriptRunning'))
    g = t.new(held=t.g_const16('POTION'))
    g.wr('wFollowerFlags', g.rd('wFollowerFlags') & ~2)
    t.step(g, 'L'); t.step(g, 'L')
    g.frames(60)
    g.wr('wControlOptions', g.rd('wControlOptions') | 1 << g.const('NO_TURN_TO_TALK'))
    d0 = g.rd('wPlayerDirection')
    g.press('A', hold=2, after=30)
    check('Turn to Talk off (Options): A facing away from the follower does nothing',
          t.held(g) != 0 and not g.rd('wScriptRunning') and g.rd('wPlayerDirection') == d0)
    g.press('R', hold=2, after=20)
    g.press('A', hold=2, after=10)
    text = []
    for _ in range(25):
        g.frames(20)
        text.append(' '.join(g.screen_text().split()))
        g.press('A', after=10)
    check('Turn to Talk off: facing the follower, A still talks to it',
          t.held(g) == 0 and any('holding something' in x for x in text), f'held {t.held(g)}')


def case_pack_open():
    g = t.Game(t.ROM, t.SYM, t.STATE)
    LIB.GB_set_rendering_disabled(g.gb, False)
    g.run_script('\tgiveitem POTION\n\tend'); g.frames(20)
    box = lambda: tuple(g.buf[y * 160 + x] for y in range(64, 88) for x in range(8, 32))
    g.press('START', hold=4, after=30)
    g.press('D', hold=8, after=10)  # the Pack is the second entry
    seen = []
    g.hold('A', True)
    for f in range(80):
        g.frames(1)
        if f == 4:
            g.hold('A', False)
        if f > 13:  # the start menu is gone
            seen.append(box())
    final = seen[-1]
    odd = [i + 14 for i, b in enumerate(seen) if b != final and len(set(b)) > 1]
    check('the Pack is open with a picture', len(set(final)) > 1)
    check("the picture's cells show one flat colour or the picture, nothing else", not odd, f'frames {odd[:12]}')


def is_own(g, slot):
    """CheckIfMonIsYourOT for party slot `slot`: True if the Name Rater takes it as the player's."""
    g.wr('wCurPartyMon', slot)
    bk, ad = g.sym['CheckIfMonIsYourOT']
    fc = g.sym['FarCall'][1]
    g.run_script(f'\tdb callasm_command\n\tdb 0\n\tdw OwnCode\n\tend\nOwnCode:\n\trst ${fc:02X}\n\tdb ${bk:02x}\n'
                 f'\tdw ${ad:04x}\n\tld a, 0\n\trla\n\tld [${g.sym["wScriptVar"][1]:04x}], a\n\tret')
    g.frames(20)
    return g.rd('wScriptVar') == 0


def case_ot_name():
    g = t.Game(t.ROM, t.SYM, t.STATE)
    name = g.rd('wPlayerName', 11)
    end = name.index(0x50)
    check('the save\'s own Pokemon is the player\'s', is_own(g, 0))
    # what a new game's name page and a stay in storage leave after the terminators
    g.wr('wPlayerName', name[:end + 1] + [0x8a, 0x50, 0, 0, 0][:10 - end])
    g.wr('wPartyMonOTs', name[:end + 1] + [0x50] * (10 - end))
    check('other bytes after the names\' terminators: still the player\'s', is_own(g, 0))
    g.wr('wPartyMonOTs', [name[0] + 1] + name[1:])
    check('another OT name: not the player\'s', not is_own(g, 0))
    g.wr('wPartyMonOTs', name)
    g.wr('wPartyMon1ID', [(g.rd('wPlayerID') + 1) & 0xff])
    check('another ID: not the player\'s', not is_own(g, 0))
    g.wr('wPartyMon1ID', g.rd('wPlayerID', 2))
    g.wr('wPartyMonOTs', name[:end] + [0x80, 0x50] + [0x50] * (9 - end))
    check('a longer OT name with the same start: not the player\'s', not is_own(g, 0))


def case_vram_wait():
    """VRAMWaitDI on an emulator that never shows LCD modes 0 and 1 to it: its mode tests
    are patched to always read "mode 2 or 3" in a copy of the ROM, and a double battle (HP boxes,
    ability banners) must still play to its end."""
    import os, tempfile
    import test_doubles as td
    rom = bytearray(open(t.ROM, 'rb').read())
    g = t.Game(t.ROM, t.SYM, t.STATE)
    label = 'VRAMWaitDI' if 'VRAMWaitDI' in g.sym.d else 'VRAMWaitBounded'  # (the 1.0 branch's)
    bank, addr = g.sym[label]
    body = bytes(rom[addr:addr + 32])
    body = body[:body.index(0xc9) + 1]  # up to its ret
    at = [i for i in range(len(body) - 1) if body[i] == 0xe6 and body[i + 1] == 0x02]  # and rSTAT_MODE_2
    check(f'{label} is in ROM0 with its mode tests', bank == 0 and len(at) in (1, 2), f'{bank}:{addr:04x} {at}')
    for i in at:
        rom[addr + i] = 0xf6  # or 2: never z
    path = os.path.join(tempfile.mkdtemp(), 'nowait.gbc')
    open(path, 'wb').write(rom)
    for ext in ('sym', 'map'):
        os.symlink(os.path.abspath(t.SYM[:-3] + ext), path[:-3] + ext)
    for name in ('doubles_win',):
        try:
            problems, _ = td.run_case(path, path[:-3] + 'sym', t.STATE, name)
        except Exception as e:
            problems = [f'{type(e).__name__}: {e}']
        check(f'with the wait never satisfied, {name} still plays to its end', not problems, '; '.join(problems)[:200])


def case_dig_outside():
    """Dig chosen in the party menu outside a cave: its "Can't use that here." is on the screen
    (the text was only in the tilemap, behind an empty box), and a button goes back to the party."""
    g = t.Game(t.ROM, t.SYM, t.STATE)
    g.set_party([('SANDSLASH', 40, None, ['DIG', 'TACKLE'])], ())
    g.run_script('\twarp ROUTE_29, 40, 10\n\tend'); g.frames(260)
    for _ in range(4):
        g.press('B', after=10)
    g.press('START', hold=4, after=40)
    g.press('A', hold=4, after=80)   # Pokemon
    g.press('A', hold=4, after=60)   # the first one: its menu, Dig first
    check('the menu offers Dig', 'Dig' in g.screen_text())
    g.press('A', hold=4, after=90)
    row = vram(g)[0x1800 + 14 * 32 + 1:0x1800 + 14 * 32 + 19]  # the text box's first line on the BG map
    check('"Can\'t use that here." is in the tilemap', 'use that' in g.screen_text())
    check('and on the screen', any(c != 0x7f for c in row), bytes(row).hex())
    g.press('A', hold=4, after=90)
    after = vram(g)[0x1800 + 14 * 32 + 1:0x1800 + 14 * 32 + 19]
    check('a button closes it', after != row, bytes(after).hex())


def case_rock_smash_vr():
    """A rock in Victory Road is smashed (its script was in Silver Pass's file, in another bank:
    the rock ran whatever was at that address in Victory Road's bank)."""
    g = t.Game(t.ROM, t.SYM, t.STATE)
    g.set_party([('GEODUDE', 40, None, ['ROCK_SMASH', 'TACKLE'])], ())
    g.run_script('\tsetflag ENGINE_ZEPHYRBADGE\n\tgiveitem PICKAXE\n\twarp VICTORY_ROAD, 11, 7\n\tend'); g.frames(300)
    g.press('U', hold=2, after=30)
    check("the rock's script is in Victory Road's bank", g.sym['VictoryRoadWildRock'][0] == g.sym['VictoryRoad_MapScripts'][0])
    g.press('A', after=60)
    asked = g.screen_text()
    for _ in range(40):
        g.press('A', after=25)
        if g.rd('wBattleMode') or not g.rd('wScriptRunning'):
            break
    g.frames(120)
    check('A at the rock shows its text', 'breakable' in asked, ' '.join(asked.split()))
    check('the rock is smashed (a wild battle or nothing, and the game goes on)',
          g.rd('wBattleMode') or not g.rd('wScriptRunning'), (g.rd('wBattleMode'), g.rd('wScriptRunning')))


def case_unown_dex():
    """Unown seen with no letter on record (a gift's seen flag): the Pokedex shows it as letter A
    (the picture loader read before its table: a reset), and a gift now records its letter."""
    g = t.Game(t.ROM, t.SYM, t.STATE)
    n = g.sym['wEndPokedexSeen'][1] - g.sym['wPokedexSeen'][1]
    g.wr('wPokedexSeen', [0xff] * 65 + [0] * (n - 65))
    g.wr('wPokedexCaught', [0xff] * 65 + [0] * (n - 65))
    g.wr('wFirstUnownSeen', [0])
    g.run_script('\tsetflag ENGINE_POKEDEX\n\tend'); g.frames(40)
    g.press('START', after=40)
    rows = [r for r in g.screen_text().split('\n') if r.strip()]
    target = [k for k, r in enumerate(rows) if 'dex' in r][0] + 1
    for _ in range(14):
        if g.rd('wMenuCursorY') == target:
            break
        g.press('D', hold=6, after=14)
    g.press('A', after=200)
    at = 64   # Unown's place in the default order (data/pokemon/dex_order_new.asm, read when CSE is set)
    if os.environ.get('CSE'):
        order = [l.split()[1] for l in open(os.environ['CSE'] + '/data/pokemon/dex_order_new.asm', encoding='latin-1')
                 if l.strip().startswith('dw ')]
        at = order.index('UNOWN')
    for _ in range(at // 5):
        g.press('D', hold=3, after=22)
    for _ in range(at % 5):
        g.press('R', hold=3, after=22)
    g.frames(120)
    alive = lambda: bool(g.rd('hInMenu')) and 'Game Pak' not in g.screen_text()
    check('the list on Unown: its name, and the game goes on', alive() and 'Unown' in g.screen_text(), ' '.join(g.screen_text().split())[:60])
    check('... shown as letter A', g.rd('wUnownLetter') == 1, g.rd('wUnownLetter'))
    g.press('A', after=150)
    check('its entry opens', alive() and 'Unown' in g.screen_text() and 'Symbol' in g.screen_text(), ' '.join(g.screen_text().split())[:60])
    for _ in range(5):
        g.press('R', hold=3, after=110)
    g.press('B', after=200)
    check('through its pages and back to the list', alive())
    g = t.Game(t.ROM, t.SYM, t.STATE)
    g.set_party([('MEW', 30, None, ['TACKLE'])], ())
    g.wr('wFirstUnownSeen', [0])
    g.run_script('\tgivepoke UNOWN, 5\n\tend')
    for _ in range(30):
        g.frames(20); g.press('B', after=5)
    check('a gift Unown (to the party) records its letter', 1 <= g.rd('wFirstUnownSeen') <= 26, (g.rd('wFirstUnownSeen'), g.rd('wPartyCount')))


def case_teach_cancel():
    """B on the party screen of a TM (and a tutor) goes back when the last party member is an
    Egg (the Egg test ran on a cancel too, with the last Pokemon drawn: B did nothing)."""
    g = t.Game(t.ROM, t.SYM, t.STATE)
    g.clear_bag()
    g.set_party([('MEW', 30, None, ['TACKLE']), ('PIDGEY', 30, None, ['TACKLE']), ('RATTATA', 30, None, ['TACKLE'])],
                items=[('TM_DYNAMICPUNCH', 1)])
    g.wr('wPartySpecies+2', [g.const('EGG') & 0xff])
    g.frames(30)
    g.press('START', after=40)
    rows = [r for r in g.screen_text().split('\n') if r.strip()]
    target = [k for k, r in enumerate(rows) if 'Pack' in r][0] + 1
    for _ in range(14):
        if g.rd('wMenuCursorY') == target:
            break
        g.press('D', hold=6, after=14)
    g.press('A', after=120)
    in_tms = lambda: '01 ' in g.screen_text()   # the TM pocket numbers its rows
    for _ in range(9):
        if in_tms():
            break
        g.press('R', after=40)
    check('the Pack is on the TM pocket', in_tms())
    g.press('A', after=40)
    g.press('A', after=40)   # Use
    for _ in range(6):
        if any(w in g.screen_text() for w in ('Booted', 'contained', 'Teach')):
            g.press('A', after=40)
    g.frames(60)
    check('the party screen is up', not in_tms(), ' '.join(g.screen_text().split())[:50])
    g.press('B', after=120)
    check('B goes back to the Pack', in_tms(), ' '.join(g.screen_text().split())[:50])


def case_alpha_unown():
    """A wild Unown at the elite build tier (an alpha) with only the first letters unlocked: the
    battle starts (the tier's DVs are fixed, a letter that wasn't unlocked: drawn again forever).
    And when no draw can give an unlocked letter, the Unown comes with the letter it has."""
    for sets, name in ((1, 'A to K unlocked'), (0b1111, 'every letter unlocked'), (0x10, 'no letter can pass (an unused set bit)')):
        g = t.Game(t.ROM, t.SYM, t.STATE)
        g.set_party([('SNORLAX', 50, None, ['TACKLE'])], ())
        g.wr('wUnlockedUnowns', [sets])
        g.run_script(f"TestScript:\n\tloadwildmon UNOWN, 20\n\tloadmem ${g.sym['wWildAlpha'][1]:04x}, {1 << g.const('WILD_ALPHA_F')}\n\tstartbattle\n\treloadmapafterbattle\n\tend\n")
        menu = False
        for _ in range(120):
            g.frames(20)
            txt = g.screen_text()
            if 'Fight' in txt and 'Run' in txt:
                menu = True
                break
            g.press('B', hold=2, after=4)
        dvs = g.rd('wEnemyMonDVs', 2)
        four = [dvs[0] >> 4, dvs[0] & 15, dvs[1] >> 4, dvs[1] & 15]
        letter = sum((d >> 1 & 3) << s for d, s in zip(four, (6, 4, 2, 0))) // 10 + 1   # GetUnownLetter
        check(f'{name}: the battle menu comes up', menu, ' '.join(g.screen_text().split())[:50])
        if sets == 1:
            check('... its letter is one of A to K', menu and 1 <= letter <= 11, letter)
            check('... every DV is 9 or more', menu and all(d >= 9 for b in dvs for d in (b >> 4, b & 15)), [hex(b) for b in dvs])
        elif sets == 0b1111:
            check('... and it keeps the tier\'s DVs (15s, Special 14)', menu and dvs == [0xff, 0xfe], [hex(b) for b in dvs])


def case_species_items():
    """The Stick's +2 critical level for Farfetch'd and Sirfetch'd on top of a high-crit move's +2,
    the high-crit moves' own +2, and the Thick Club doubling Alolan Marowak's Attack. Counts of
    critical hits over 20 turns with a fixed seed (20 Slashes: its PP)."""
    import battle_test as bt

    def play(mon, turns):
        g = bt.Game(t.ROM, t.SYM, t.STATE)
        g.seed(); g.clear_bag(); g.set_party([mon], ()); g.seed()
        g.set_trainer('YOUNGSTER', 'Dummy', [(100, 'BLISSEY', None, ['SPLASH'])])
        g.seed()
        g.start_battle('YOUNGSTER', 0x01 | bt.SCENE_OFF)
        b = bt.Battle(g, [('move', 0)] * turns)
        hps, inner = [], b.at_menu

        def menu():
            hps.append(int.from_bytes(bytes(g.rd('wEnemyMonHP', 2)), 'big'))
            if len(hps) > turns:
                raise StopIteration
            inner()
        b.at_menu = menu
        try:
            b.run()
        except StopIteration:
            pass
        return hps, sum(m.count('critical hit') for r in b.records for m in r.get('log') or [])

    crits = {(sp, item, mv): play((sp, 8, item, [mv]), 20)[1]
             for sp, item, mv in (('FARFETCH_D', None, 'FALSE_SWIPE'), ('FARFETCH_D', None, 'SLASH'),
                                  ('FARFETCH_D', 'STICK', 'SLASH'), ('SIRFETCH_D', 'STICK', 'SLASH'))}
    plain, slash, stick, sir = crits.values()
    check('a high-crit move lands more critical hits than a plain one', slash >= plain + 3, crits)
    check("Farfetch'd's Stick adds to Slash's", stick >= slash + 3, crits)
    check("Sirfetch'd's Stick does too", sir >= slash + 3, crits)
    hit = {item: play(('AMAROWAK', 100, item, ['STRENGTH']), 1)[0] for item in (None, 'THICK_CLUB')}
    bare, club = (h[0] - h[1] for h in hit.values())
    check("the Thick Club doubles Alolan Marowak's damage", bare and 1.8 * bare <= club <= 2.2 * bare, (bare, club))


CASES = {'emote_font': case_emote_font, 'talk_beside': case_talk_beside, 'pack_open': case_pack_open,
         'ot_name': case_ot_name, 'vram_wait': case_vram_wait, 'dig_outside': case_dig_outside,
         'rock_smash_vr': case_rock_smash_vr, 'unown_dex': case_unown_dex,
         'teach_cancel': case_teach_cancel, 'alpha_unown': case_alpha_unown,
         'species_items': case_species_items}

if __name__ == '__main__':
    for name in ARGS or CASES:
        CASES[name]()
    print(f'{sum(RESULTS)}/{len(RESULTS)} passed')
    sys.exit(0 if all(RESULTS) else 1)
