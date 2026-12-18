"""Raids for any species: styles, ranks and RaidSpecies (data/battle/raid_styles.asm).

    python3 test_raid_styles.py ROM.gbc ROM.sym STATE [case ...]      (SHOW=1 prints every menu's log)

every      each RaidSpecies Pokemon in each of its styles at rank 3, to its catch (ONLY='JOLTEON ...')
ranks      each style at ranks 1 to 3, and rank 2 in Hard mode
picks      loadraid: the styles it picks, the levels
others     species that aren't in RaidSpecies
stats      which stats a style raises
priority   a raid boss's slow first move doesn't go early
test_room  the raid NPC's menus, and a raid from them
"""
import collections
import os
import re
import sys

import battle_test as bt
import test_raid as tr
from test_wild_doubles import WildBattle

STYLES = ['BRUTE', 'WALL', 'SPEEDSTER', 'ELEMENTALIST', 'PACK_LEADER', 'TRICKSTER']
HINTS = ['itching', 'guarding', 'darting', 'air around', 'companions', 'plotting']
# by style and rank, from the first bar to the last: (actions, guard, break moves: B its break attack, 1 and 2 its status moves)
BARS = {
    'BRUTE': [[(1, 100, ''), (1, 80, '')], [(1, 100, ''), (1, 100, 'B'), (2, 80, '')],
              [(1, 100, ''), (1, 100, 'B'), (2, 100, ''), (2, 80, 'B')]],
    'WALL': [[(1, 75, ''), (1, 100, '')], [(1, 75, ''), (1, 60, 'B'), (2, 100, '')],
             [(1, 75, ''), (1, 60, ''), (1, 60, 'B'), (2, 100, '')]],
    'SPEEDSTER': [[(1, 100, ''), (1, 125, '')], [(1, 100, ''), (2, 100, 'B'), (2, 125, '')],
                  [(1, 100, ''), (2, 100, ''), (2, 100, 'B'), (3, 125, '')]],
    'ELEMENTALIST': [[(1, 100, ''), (1, 100, '')], [(1, 100, ''), (1, 100, 'B'), (2, 100, '')],
                     [(1, 100, ''), (1, 100, 'B'), (2, 100, ''), (2, 100, 'B')]],
    'PACK_LEADER': [[(1, 100, ''), (1, 80, '')], [(1, 100, ''), (1, 75, ''), (2, 100, 'B')],
                    [(1, 100, ''), (1, 75, ''), (1, 75, 'B'), (2, 100, '')]],
    'TRICKSTER': [[(1, 100, ''), (1, 100, '1')], [(1, 100, ''), (1, 100, '1'), (2, 100, '2')],
                  [(1, 100, ''), (1, 100, '1'), (2, 100, '2'), (2, 100, 'B')]],
}
LEVELS = (2, 5, 8)
FIELDS = {'FIRE': 'WEATHER_SUN', 'WATER': 'WEATHER_RAIN', 'ICE': 'WEATHER_SNOW', 'ROCK': 'WEATHER_SANDSTORM', 'GROUND': 'WEATHER_SANDSTORM',
          'STEEL': 'WEATHER_SANDSTORM', 'ELECTRIC': 'TERRAIN_ELECTRIC', 'GRASS': 'TERRAIN_GRASSY', 'PSYCHIC_TYPE': 'TERRAIN_PSYCHIC',
          'FAIRY': 'TERRAIN_MISTY'}
E1, E2, E3 = tr.E1, tr.E2, tr.E3
CASES = {}
PARTY = [(sp, 100, None, mv) for sp, mv in (('STARMIE', ['SURF']), ('RAIKOU', ['THUNDERBOLT']), ('TYRANITAR', ['CRUNCH']),
                                            ('SNORLAX', ['ICE_PUNCH']), ('MACHAMP', ['CROSS_CHOP']), ('BLISSEY', ['ICE_BEAM']))]


def case(f):
    CASES[f.__name__] = f
    return f


def table():
    """RaidSpecies, from the source"""
    out = {}
    for line in open(os.path.join(os.environ['CSE'], 'data/battle/raid_styles.asm'), encoding='utf-8'):
        if line.startswith('\traid_species'):
            a = [x.strip() for x in line.split(None, 1)[1].split(',')]
            out[a[0]] = dict(styles=[s.strip()[5:] for s in a[1].split('|')], partner=a[2], moves=a[3:7], brk=a[7], tricks=a[8:10])
    return out


TABLE = table()


def game(R, party=PARTY, hard=False, wild=30, where='ROUTE_29, 10, 10', bag=(('GREAT_BALL', 2),)):
    g = bt.Game(*R)
    g.rom_path = R[0]
    g.seed()
    g.clear_bag()
    g.set_party(party, list(bag))
    g.wr('wHardMode', [0 if hard else 1])
    g.wr('wWildLevel', [wild])
    g.run_script(f'TestScript:\n\twarp {where}\n\tend\n')
    g.frames(400)
    g.wr('wOptions', [0x01 | bt.SCENE_OFF])
    g.wr('wWildLevel', [wild])
    return g


def special(g, name):
    """the `special` command, its index from the symbols (the harness assembles a script on its own)"""
    at, table = g.rom_addr(name + 'Special'), g.rom_addr('SpecialsPointers')
    n = (at - table) // 3
    return f"\tdb special_command\n\tdw {n}\n"


def load_raid(g, species, rank):
    """the loadraid macro"""
    return f"\tloadwildmon {species}, 0\n\tsetval {rank}\n" + special(g, 'LoadRaidRandomStyle')


def raid(R, species, style, rank, party=PARTY, hard=False, wild=30, max_menus=None, first=None, acts=()):
    """A raid from loadwildmon and LoadRaidRank (the Test Room's way), or loadraid (style None), to its end."""
    g = game(R, party, hard, wild)
    g.seed()
    if style:
        load = (f"\tloadwildmon {species}, 0\n\tloadmem ${g.sym['wBossID'][1]:04x}, {g.const('FIRST_STYLE_BOSS') + 3 * STYLES.index(style)}\n"
                f"\tsetval {rank}\n" + special(g, 'LoadRaidRank'))
    else:
        load = load_raid(g, species, rank)
    g.run_script(f'TestScript:\n{load}\tstartbattle\n\treloadmapafterbattle\n\tend\n')
    for _ in range(600):
        g.frames(2)
        if g.in_battle():
            break
    b = WildBattle(g, list(acts))
    tr.Picker(b, g, ['ball 0'])
    b.n = []
    at_menu = b.at_menu

    def menu():
        if not b.n and first:
            first(g)
        names = (('left', 'wBossBarsLeft'), ('acts', 'wBossActions'), ('guard', 'wBossGuard'), ('weather', 'wBattleWeather'), ('terrain', 'wBattleTerrain'),
                 ('lv', 'wEnemyMonLevel'), ('slot', 'wAreaSlots+1'), ('empty', 'wEmptyBattlerSlots'), ('raid', 'wRaidFlags'))
        m = {k: g.rd(w) for k, w in names}
        m['stats'] = list(g.rd('wEnemyStatLevels', 5))
        m['dvs'] = list(g.rd('wEnemyMonDVs', 2))
        m['moves'] = list(g.rd('wEnemyMonMoves', 4))
        b.n.append(m)
        at_menu()
        if max_menus and len(b.n) >= max_menus:
            raise StopIteration
    b.at_menu = menu
    b.error = None
    try:
        b.run()
    except StopIteration:
        pass
    except Exception as e:
        b.error = repr(e)[:300]
    b.log = ' | '.join(m for rec in b.records for m in rec.get('log') or [])
    b.boss = [m for m in b.n if m['slot'] == E2]
    if os.environ.get('SHOW'):
        print(species, style, rank, b.error)
        for i, rec in enumerate(b.records):
            print('  ', i, b.n[i] if i < len(b.n) else '', ' | '.join(rec.get('log') or [])[:1500])
    return g, b


def used(b, species):
    """the moves the boss used"""
    s = tr.squash(species)
    return {tr.squash(m.split(' used ')[1]) for rec in b.records for m in rec.get('log') or []
            if ' used ' in m and tr.squash(m.split(' used ')[0]).endswith(s)}


MOVE_NAMES = {'PSYCHIC_M': 'PSYCHIC', 'FAERIEGLEAM': 'DAZZLINGGLEAM', 'FLASHCANNON': 'FLASHCANNON'}


def name_of(g, move):
    """the squashed name of a move constant, from the ROM's names"""
    if not hasattr(g, 'move_names'):
        text = open(os.path.join(os.environ['CSE'], 'data/moves/names.asm'), encoding='utf-8').read()
        g.move_names = re.findall(r'^\s*li "([^"]*)"', text, re.M)
    return tr.squash(g.move_names[g.const16(move) - 1])


def check_raid(g, b, species, style, rank, hard=False):
    e = TABLE[species]
    want = BARS[style][rank - 1]
    bars = len(want) - 1 + hard  # extra bars; Hard mode's comes first, as the aura left it
    per = ([want[0]] if hard else []) + want
    bad = []

    def need(ok, what, info=''):
        if not ok:
            bad.append(f'{what} {info}')
    if not b.n:
        return [f'no battle {b.error} {g.screen_text()[-200:]}']
    need(b.error is None, 'error', b.error)
    need(HINTS[STYLES.index(style)] in b.log, 'no hint', b.log[:300])
    need(b.n[0]['raid'] & 1 and b.n[0]['left'] == bars, 'bars', b.n[0])
    need({m['lv'] for m in b.boss} == {30 + LEVELS[rank - 1]}, 'level', {m['lv'] for m in b.boss})
    need(all(m['dvs'][0] == 0xff for m in b.boss), 'DVs', b.boss and b.boss[0]['dvs'])
    for m in b.n:
        a, gd, _ = per[bars - m['left']]
        if (m['acts'], m['guard']) != (a, gd):
            bad.append(f"at {m['left']} left: {m['acts'], m['guard']}, not {a, gd}")
            break
    u = used(b, species)
    special = {'B': e['brk'], '1': (e['tricks'] + [0])[0], '2': (e['tricks'] + [0, 0])[1]}
    seen = {m['left'] for m in b.n}
    for i, (_, _, brk) in enumerate(per):
        if brk and bars - i in seen:  # (on the bar the fight ended on in the same turn, it may not come up)
            need(name_of(g, special[brk]) in u, 'break move not used', (special[brk], u))
    allowed = {name_of(g, x) for x in e['moves'] + [special[c] for _, _, s in per for c in s]}
    need(u <= allowed, 'another move', u - allowed)
    if style == 'ELEMENTALIST':
        types = [t for t in g.types if t in FIELDS]
        f = FIELDS[types[0]]
        k = 'weather' if f.startswith('W') else 'terrain'
        need(all(m[k] == g.const(f) for m in b.n), f, [m[k] for m in b.n])
    if style == 'PACK_LEADER':
        need(not b.n[0]['empty'] >> E1 & 1 or not b.n[0]['empty'] >> E3 & 1, 'no partner', b.log[:500])
        need(re.sub('[^a-z]', '', e['partner'].lower()) in tr.squash(b.log.split('joined')[0][-40:]), 'the partner', b.log[:500])
    return bad


def types_of(species):
    sys.path.insert(0, os.path.join(os.environ['CSE'], 'tools'))
    import trainer_audit
    if not hasattr(types_of, 'd'):
        types_of.d = trainer_audit.Data(os.environ['CSE'])
    return types_of.d.types[species]


@case
def every(R):
    for species in (os.environ.get('ONLY') or ' '.join(TABLE)).split():
        for style in TABLE[species]['styles']:
            g, b = raid(R, species, style, 3)
            g.types = types_of(species)
            bad = check_raid(g, b, species, style, 3)
            if not (b.records and 'end' in b.records[-1] and 'Gotcha' in b.log):
                bad.append('not caught ' + b.log[-300:])
            yield f'{species} {style}', not bad, bad


@case
def ranks(R):
    for style, species in zip(STYLES, ('SALAMENCE', 'AGGRON', 'AERODACTYL', 'LAPRAS', 'NIDOKING', 'GENGAR')):
        for rank, hard in ((1, False), (2, False), (2, True)):
            g, b = raid(R, species, style, rank, hard=hard)
            g.types = types_of(species)
            bad = check_raid(g, b, species, style, rank, hard)
            yield f'{style} rank {rank}{" Hard mode" if hard else ""}', not bad, bad


@case
def picks(R):
    g = game(R)
    for species in ('JOLTEON', 'TYRANITAR', 'MACHAMP'):
        got = collections.Counter()
        for i in range(30):
            rank = i % 3 + 1
            g.run_script(f'TestScript:\n{load_raid(g, species, rank)}\tend\n')
            g.frames(8 + i % 5)
            boss = g.rd('wBossID') - g.const('FIRST_STYLE_BOSS')
            got[STYLES[boss // 3]] += 1
            if boss % 3 != rank - 1 or g.rd('wCurPartyLevel') != 30 + LEVELS[rank - 1]:
                yield f'{species}: rank and level', False, (boss, rank, g.rd('wCurPartyLevel'))
        yield f'{species}: every style of its own comes up, and no other', set(got) == set(TABLE[species]['styles']), got
    g.wr('wWildLevel', 98)
    g.run_script(f'TestScript:\n{load_raid(g, "JOLTEON", 3)}\tend\n')
    g.frames(10)
    yield 'the level stops at 100', g.rd('wCurPartyLevel') == 100, g.rd('wCurPartyLevel')
    g.wr('wBossID', 0)


@case
def others(R):
    for species, style in (('FURRET', 'BRUTE'), ('JUMPLUFF', 'TRICKSTER'), ('ABSOL', 'PACK_LEADER'), ('NOCTOWL', 'ELEMENTALIST')):
        g, b = raid(R, species, style, 3)
        want = BARS[style][2]
        ok = b.n and all((m['acts'], m['guard']) == want[3 - m['left']][:2] for m in b.n) and 'Gotcha' in b.log and b.error is None
        u = used(b, species)
        yield f'{species} {style}: a raid with the moves it has', ok, (b.error, b.log[-400:])
        if style == 'TRICKSTER':
            yield f'{species}: Toxic and Confuse Ray as its status moves', {'toxic', 'confuseray'} <= u, u
    g, b = raid(R, 'FURRET', None, 1, max_menus=1)
    yield 'loadraid for one of them', b.n and b.n[0]['raid'] & 1 and b.n[0]['left'] == 1, b.error


@case
def stats(R):
    base = None
    for species, style, at, stat in (('GYARADOS', 'BRUTE', 1, 0), ('GENGAR', 'SPEEDSTER', None, 2), ('LAPRAS', 'ELEMENTALIST', 0, 3),
                                     ('STEELIX', 'WALL', 2, 4), ('UMBREON', 'WALL', 0, 3)):
        g, b = raid(R, species, style, 3, acts=())
        at = 3 if at is None else at
        m = [x for x in b.boss if x['left'] == at]
        up = [i for i, s in enumerate(m[0]['stats']) if s > 7] if m else None
        yield f'{species} {style}: raises stat {stat}', up is not None and stat in up and (stat != 0 or 3 not in up) and (stat != 3 or 0 not in up), (up, m and m[0])


@case
def priority(R):
    """The boss picked Vital Throw (it goes last) with three actions: none of its actions comes before a slower opponent's,
    and Vital Throw comes first of them. (The log has one line for several Tackles in a row.)"""
    for pick, early in (('VITAL_THROW', False), ('TACKLE', True)):
        r = tr.Raid(*R, tr.TANKS, [], [pick, 'TACKLE'], boss=dict(bars=1, aura=[tr.actions(3)]), speeds=(5, 5, 5), speed=900, max_menus=4)
        acts = r.acts(3)
        ours = [i for i, a in enumerate(acts) if a != 'Articuno']
        boss = [i for i, a in enumerate(acts) if a == 'Articuno']
        yield f'{pick}: {"before" if early else "after"} the slower ones', boss and len(ours) == 3 and \
            (max(boss) < min(ours) if early else min(boss) > max(ours)), (acts, r.log(3), r.error)
        mv = [m for m in r.log(3).split(' | ') if 'Articuno used' in m]
        yield f'{pick}: it comes first', mv and tr.squash(pick) in tr.squash(mv[0]), mv


def room(R, party=('MEW', 'GENGAR', 'SNORLAX')):
    g = game(R, [(p, 60, None, ['TACKLE']) for p in party], where='TESTROOM, 17, 14')
    g.press('U', hold=2, after=30)
    for _ in range(8):
        if 'LEGENDARY' in g.screen_text().upper():
            break
        g.press('A', hold=2, after=40)
    return g


def pick(g, n, after=60):
    for _ in range(n):
        g.press('D', hold=2, after=20)
    t = g.screen_text()
    g.press('A', hold=2, after=after)
    return t


@case
def test_room(R):
    g = room(R)
    pick(g, 1)
    yield 'Other: the list', 'Random' in g.screen_text() and 'Machamp' in g.screen_text(), g.screen_text()
    names = []
    for i in range(37):
        names += [x for x in g.screen_text().split() if x not in names]
        g.press('D', hold=2, after=15)
    names += [x for x in g.screen_text().split() if x not in names]
    yield 'every species is listed', all(s.capitalize() in names for s in TABLE), names
    g.press('B', hold=2, after=60)
    yield 'B leaves, with no boss set', not g.rd('wScriptRunning') and g.rd('wBossID') == 0, (g.screen_text(), g.rd('wBossID'))
    g = room(R)
    pick(g, 1)
    pick(g, 18, 80)  # Jolteon
    t = g.screen_text()
    yield 'its styles', all(x in t for x in ('Jolteon!', 'Random', 'Speedster', 'Elementalist', 'Cancel')) and 'Brute' not in t, t
    g.press('B', hold=2, after=80)
    yield 'B goes back to the list', 'Machamp' in g.screen_text(), g.screen_text()
    pick(g, 1, 80)  # Machamp
    t = g.screen_text()
    yield 'another one\'s', all(x in t for x in ('Machamp!', 'Brute', 'Pack leader')) and 'Speedster' not in t, t
    pick(g, 2, 60)
    pick(g, 3, 60)
    yield 'Never mind at the ranks leaves, with no boss set', not g.in_battle() and not g.rd('wScriptRunning') and g.rd('wBossID') == 0, g.rd('wBossID')
    seen = set()
    for wait in (0, 7, 19, 31, 44):
        g = room(R)
        g.frames(wait)
        pick(g, 1)
        g.seed(0x1234 + 0x0b0d * wait & 0xffff)
        pick(g, 0, 80)
        seen.add(g.screen_text().split('!')[0].split()[-1])
        g.frames(wait)
        pick(g, 0, 60)
        boss = g.rd('wBossID') - g.const('FIRST_STYLE_BOSS')
        if not 0 <= boss < 18 or boss % 3:
            yield 'Random: a style', False, boss
    yield 'Random: different Pokemon, all from the list', len(seen) > 1 and all(s.upper() in TABLE for s in seen), seen
    pick(g, 1, 60)
    for _ in range(200):
        g.frames(5)
        if g.in_battle():
            break
    yield 'the raid starts', g.in_battle() and g.rd('wBossID') == g.const('FIRST_STYLE_BOSS') + boss + 1, (g.rd('wBossID'), boss)


def main():
    args = tuple(sys.argv[1:4])
    passed = total = 0
    for name in sys.argv[4:] or list(CASES):
        for what, ok, *info in CASES[name](args):
            total += 1
            passed += bool(ok)
            print(('PASS ' if ok else 'FAIL ') + f'{name}: {what}' + (f'  [{info[0]}]' if info and not ok else ''), flush=True)
    print(f'{passed}/{total} passed')
    sys.exit(passed != total)


if __name__ == '__main__':
    main()
