"""The Test Room's NPCs, talked to from the tile below each.

    python3 test_testroom.py ROM.gbc ROM.sym STATE     (SHOTS=DIR: a screenshot of every menu)

The Pokemon giver's groups (every Pokemon of each, in the party or the box), the item giver, the
raid and triples NPCs (too few Pokemon, backing out, the healing, the battle that starts, what a
loss leaves), the welcome text.
(The raids to their end: test_raid.py; the random party: test_testroom_party.py; the facility:
test_facility.py; the recruits: test_recruit.py.)
"""
import os
import sys

import battle_test as bt
from battle_test import Game, SCENE_OFF

ROM, SYM, STATE = sys.argv[1:4]
results = []
MON = lambda sp: (sp, 60, None, ['TACKLE'])
GUY, ITEMS, POKEMON, RAID, TRIPLES, FACILITY = (18, 17, 'R'), (17, 17, 'U'), (15, 17, 'U'), (17, 14, 'U'), (15, 14, 'U'), (13, 14, 'U')


def check(name, ok, info=''):
    results.append(bool(ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''), flush=True)


def start(where, party=('MEW',), starter=True):
    g = Game(ROM, SYM, STATE)
    g.seed()
    g.clear_bag()
    g.set_party([MON(p) for p in party], ())
    x, y, d = where
    g.wr('wLevelCap', 40)
    flag = 'setevent' if starter else 'clearevent'
    g.run_script(f'TestScript:\n\tsetevent EVENT_LEVELCAPS_ENABLED\n\t{flag} EVENT_GOT_A_POKEMON\n\twarp TESTROOM, {x}, {y}\n\tend\n')
    g.frames(500)
    g.wr('wOptions', [0x01 | SCENE_OFF])
    g.press(d, hold=2, after=30)
    return g


def until(g, words, n=14):
    """A presses until `words` are on screen"""
    for _ in range(n):
        if words in g.screen_text():
            return True
        g.press('A', hold=2, after=40)
    return words in g.screen_text()


def shot(g, name):
    bt.LIB.GB_set_rendering_disabled(g.gb, False)
    g.frames(3)
    g.shot(f'{os.environ["SHOTS"]}/{name}.png')


def pick(g, n):
    if os.environ.get('SHOTS'):
        pick.n = getattr(pick, 'n', 0) + 1
        shot(g, f'{pick.n:02d}')
    for _ in range(n):
        g.press('D', hold=2, after=20)
    g.press('A', hold=2, after=40)


def species(g):
    """how many species are registered as caught"""
    n = g.sym['wEndPokedexCaught'][1] - g.sym['wPokedexCaught'][1]
    return sum(bin(b).count('1') for b in g.rd('wPokedexCaught', n))


def finish(g, n=40):
    """B through nicknames and texts until the script ends"""
    for _ in range(n):
        g.press('B', hold=2, after=40)
        if not g.rd('wScriptRunning'):
            return True
    return False


# the Pokemon giver
# (the last two: before the player has a starter, at level 5)
for name, path, count, starter in (('Kanto', (0, 0), 4, True), ('Johto', (0, 1), 5, True), ('Hoenn', (0, 2), 5, True),
                                   ('Mythicals', (1,), 3, True), ('Djinn', (2,), 4, True),
                                   ('Johto, no starter yet', (0, 1), 5, False), ('Djinn, no starter yet', (2,), 4, False)):
    g = start(POKEMON, ('RATTATA',), starter)
    g.wr('wPokedexCaught', [0] * (g.sym['wEndPokedexCaught'][1] - g.sym['wPokedexCaught'][1]))
    ok = until(g, 'Rare')
    pick(g, 0)
    ok = until(g, 'Djinn') and ok
    pick(g, path[0])
    if len(path) > 1:
        ok = until(g, 'Johto') and ok
        pick(g, path[1])
    done = finish(g, 60)
    size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    levels = [g.rd(f'wPartyMon1Level+{i * size}') for i in range(1, g.rd('wPartyCount'))]
    want = 40 - g.const('GIFT_CAP_GAP') if starter else 5
    check(f'Pokemon giver: {name} at ' + ('the scaled level' if starter else 'level 5'), set(levels) == {want}, (levels, want))
    check(f'Pokemon giver: {name} gives {count}', ok and done and species(g) == count and g.rd('wPartyCount') == min(6, 1 + count),
          (ok, done, species(g), g.rd('wPartyCount'), g.screen_text()))
for back in ((3,), (0, 3)):
    g = start(POKEMON, ('RATTATA',))
    until(g, 'Rare')
    pick(g, 0)
    until(g, 'Djinn')
    pick(g, back[0])
    if len(back) > 1:
        until(g, 'Johto')
        pick(g, back[1])
    check(f'Pokemon giver: Never mind {back}', finish(g, 4) and g.rd('wPartyCount') == 1)
g = start(POKEMON, ('RATTATA',))
until(g, 'Rare')
pick(g, 2)
check('Pokemon giver: Never mind on the first menu', finish(g, 4) and g.rd('wPartyCount') == 1)

# the Pokemon giver's Pokedex choices
def dex_bits(g, label):
    n = g.sym['wEnd' + label[1:]][1] - g.sym[label][1]
    return sum(bin(b).count('1') for b in g.rd(label, n))


ALL = None
for name, choice, sure, before, want in (
        ('Seen: all', 0, 0, 0, ('all', 0)), ('Caught: all', 1, 0, 0, ('all', 'all')),
        ('Clear it', 2, 0, 0xff, (0, 0)), ('Caught: all, then No', 1, 1, 0, (0, 0)),
        ('Clear it, then No', 2, 1, 0xff, ('full', 'full')), ('Never mind', 3, None, 0, (0, 0))):
    g = start(POKEMON, ('RATTATA',))
    ALL = ALL or g.const16('NUM_POKEMON')
    size = g.sym['wEndPokedexCaught'][1] - g.sym['wPokedexCaught'][1]
    for label in ('wPokedexSeen', 'wPokedexCaught'):
        g.wr(label, [before] * size)
    ok = until(g, 'Rare')
    pick(g, 1)
    ok = until(g, 'Seen: all') and ok
    pick(g, choice)
    if sure is not None:
        ok = until(g, 'Yes.') and ok
        pick(g, sure)
    done = finish(g, 8)
    got = (dex_bits(g, 'wPokedexSeen'), dex_bits(g, 'wPokedexCaught'))
    num = {'all': ALL, 'full': size * 8}
    check(f'Pokedex: {name}', ok and done and got == tuple(num.get(w, w) for w in want), (ok, done, got, ALL))

# the item giver
g = start(ITEMS)
for n, name, items in ((0, 'Rare Candies', ['RARE_CANDY']), (1, 'Mints, abilities', ['MINT', 'ABILITY_CAPSULE', 'ABILITY_PATCH'])):
    ok = until(g, 'Every boon')
    pick(g, n)
    done = finish(g)
    text = [g.item_count(i) for i in items] if hasattr(g, 'item_count') else None
    check(f'item giver: {name}', ok and done and (text is None or text == [99] * len(items)), (ok, done, text))
ok = until(g, 'Every boon')
pick(g, 2)
finish(g)
check('item giver: every boon', ok and g.rd('wBoonsOwned', 4) != [0] * 4, g.rd('wBoonsOwned', 4))

# the battles
for name, where, menu, words in (('raid', RAID, 'Legendary', 'You need three'), ('triples', TRIPLES, 'Ready?', 'You need three')):
    g = start(where, ('MEW', 'GENGAR'))
    check(f'{name}: two Pokemon are too few', until(g, words, 4) and finish(g) and not g.in_battle(), g.screen_text())
    g = start(where, ('MEW', 'GENGAR', 'SNORLAX'))
    g.wr('wPartySpecies+1', g.const('EGG'))
    check(f'{name}: an egg does not count', until(g, words, 4) and finish(g), g.screen_text())
    g = start(where, ('MEW', 'GENGAR', 'SNORLAX'))
    ok = until(g, menu)
    g.frames(60)
    pick(g, 2 if name == 'raid' else 1)
    check(f'{name}: backing out', ok and finish(g) and not g.in_battle(), g.screen_text())
    g = start(where, ('MEW', 'GENGAR', 'SNORLAX'))
    size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    for i in range(3):
        g.wr(f'wPartyMon1HP+{i * size}', [0, i])
    nuz = g.rd('wOptions2') | 1 << g.const('NUZLOCKE_ON')
    g.wr('wOptions2', nuz)
    money = g.rd('wMoney', 3)
    ok = until(g, menu)
    g.press('A', hold=2, after=40)
    for _ in range(20):
        if g.in_battle():
            break
        g.press('A', hold=2, after=40)
    check(f'{name}: the battle starts', ok and g.in_battle() and g.rd('wDoubleBattle') == 2 and bool(g.rd('wRaidFlags')) == (name == 'raid'),
          (ok, g.in_battle(), g.rd('wDoubleBattle'), g.rd('wRaidFlags')))
    hp = [g.rd16(f'wPartyMon1HP+{i * size}') for i in range(3)]
    top = [g.rd16(f'wPartyMon1MaxHP+{i * size}') for i in range(3)]
    check(f'{name}: the party was healed first', hp == top, (hp, top))
    # lose: every Pokemon of the player's at 1 HP, loaded or not, at the first menu
    where_to = (g.rd('wMapGroup'), g.rd('wMapNumber'), g.rd('wXCoord'), g.rd('wYCoord'))
    off = g.const('BSLOT_MON') + g.const('BATTLEMON_HP')
    weak = False
    for n in range(900):
        if not g.in_battle():
            break
        if not weak and 'FIGHT' in g.screen_text().upper():
            weak = True
            g.wr('wBattleMonHP', [0, 1])
            for slot in range(3):
                g.wr(f'wBattlerSlots+{bt.slot_index(slot) * g.slot_size() + off}', [0, 1])
            for i in range(3):
                g.wr(f'wPartyMon1HP+{i * size}', [0, 1])
        if os.environ.get('SHOTS') and n > 30 and g.rd('wBattleEnded'):
            shot(g, f'{name}_lost')
        g.press('A', hold=2, after=20)
    lost = g.rd('wBattleResult') & 0xf
    g.frames(200)
    said = until(g, 'Tough one', 6) if name == 'raid' else True
    done = finish(g)
    now = (g.rd('wMapGroup'), g.rd('wMapNumber'), g.rd('wXCoord'), g.rd('wYCoord'))
    hp = [g.rd16(f'wPartyMon1HP+{i * size}') for i in range(3)]
    check(f'{name}: after a loss the player is still there, healed, with the same money', lost == 1 and said and done and now == where_to
          and hp == top and g.rd('wMoney', 3) == money, (lost, said, done, now, where_to, hp, g.rd('wMoney', 3), money, g.screen_text()))
    check(f'{name}: a loss leaves Nuzlocke mode and the party alone', g.rd('wOptions2') == nuz and g.rd('wPartyCount') == 3,
          (g.rd('wOptions2'), nuz, g.rd('wPartyCount')))

# winning the triple battle
g = start(TRIPLES)
g.set_party([(sp, 100, None, ['SURF']) for sp in ('KYOGRE', 'LUGIA', 'SUICUNE')], ())
g.wr('wBaseLevel', 5)
until(g, 'Ready?')
for n in range(600):
    if n > 20 and not g.in_battle():
        break
    g.press('A', hold=2, after=20)
result = g.rd('wBattleResult') & 0xf
g.frames(200)
check('triples: after a win the player is still there', n > 20 and result == 0 and finish(g) and (g.rd('wXCoord'), g.rd('wYCoord')) == TRIPLES[:2],
      (n, result, g.rd('wXCoord'), g.rd('wYCoord')))

for name, where, words in (('welcome', GUY, 'Test Room'), ('facility', FACILITY, 'Facility test')):
    g = start(where)
    check(f'{name}: talks', until(g, words, 4) and finish(g), g.screen_text())

print(f'{sum(results)}/{len(results)} passed')
