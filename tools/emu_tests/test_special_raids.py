"""The one-off raids: the Red Gyarados, Snorlax, Unown X, Joey's Rattata, Delibird and Iron Bundle, on their maps.

    python3 test_special_raids.py ROM.gbc ROM.sym STATE [case ...]      (SHOW=1 prints each menu's log; SHOTS=dir)

raids      each one, bar by bar: the warning, No, the actions, guard and moves, its end and what the map does after
           (ONLY='SNORLAX ...')
joey       when Joey asks, his gift (perfect DVs, also in the box, or no room), another go
iron       Iron Bundle comes back after each League
test_room  the Test Room's Special menus
sleep      Snorlax sleeps, and wakes when its bar breaks
"""
import os
import re
import sys

import battle_test as bt
import test_raid as tr
from test_wild_doubles import WildBattle

CASES = {}
RAIN, SNOW = 'WEATHER_RAIN', 'WEATHER_SNOW'
JOHTO = '\tsetevent EVENT_BEAT_JOHTO_LEAGUE\n'
# map, x, y, direction or a script label, events first, its event, level, actions and guard by bars left, break attacks, moves, allies
RAIDS = {
    'GYARADOS': dict(at=('LAKE_OF_RAGE', 18, 23, 'U'), event='EVENT_LAKE_OF_RAGE_RED_GYARADOS', boss='GYARADOS', lv=12, bars=[(2, 130), (1, 100), (1, 100)], breaks=['SURF'],
                     moves='Aqua Tail, Bite, Ice Fang, Twister, Waterfall, Crunch, Dragon Claw, ThunderFang, Thunder Fang', allies=0),
    'SNORLAX': dict(at=('ROUTE_11', 25, 8, 'Route11Snorlax.Awake'), event='EVENT_FOUGHT_SNORLAX', boss='SNORLAX', lv=10,
                    bars=[(1, 100), (2, 100), (1, 50)], breaks=['BELLY_DRUM'],
                    moves='Snore, Sleep Talk, Body Slam, Crunch, Earthquake, Ice Punch, Heavy Slam', allies=0),
    'UNOWN_X': dict(at=('DESERT_SHRINE', 13, 3, 'U'), event='EVENT_BEAT_DESERT_SHRINE_UNOWN', boss='UNOWN', lv=16,
                    bars=[(2, 100), (1, 65), (1, 100)], breaks=['SHADOW_FORCE'],
                    moves='Confuse Ray, Will-O-Wisp, Hex, Dark Pulse, Shadow Ball, Psychic, Power Gem, Night Slash, Shadow Claw', allies=1),
    'RATTATA': dict(at=('ROUTE_30', 3, 28, 'L'), setup=JOHTO + '\tsetevent EVENT_START_JOHTO\n\tsetevent EVENT_ROUTE_30_BATTLE\n\tclearevent EVENT_ROUTE_30_YOUNGSTER_JOEY\n\tsetevent EVENT_BEAT_YOUNGSTER_JOEY\n',
                    event='EVENT_BEAT_JOEYS_RATTATA', boss='RATTATA', lv=20, bars=[(2, 75), (3, 35), (2, 35), (1, 25)],
                    breaks=['SUPER_FANG'], moves='Tackle, Tail Whip, Hyper Fang, Crunch, Sucker Punch, Quick Attack, Fire Fang, Ice Fang, '
                    'ThunderFang, Thunder Fang, Poison Fang, ExtremeSpeed, Double-Edge', allies=0, catch=False),
    'DELIBIRD': dict(at=('ICE_PATH_B3F', 13, 8, 'D'), event='EVENT_FOUGHT_DELIBIRD', boss='DELIBIRD', lv=12,
                     bars=[(2, 90), (1, 60), (1, 75)], breaks=['SPIKES', 'BLIZZARD'],
                     moves='Present, Icy Wind, Aurora Beam, Wing Attack, Icicle Crash, Drill Peck, Ice Beam', allies=1),
    'IRONBUNDLE': dict(at=('MOSSDEEP_SPACE_CENTER', 4, 3, 'U'), setup='\tsetevent EVENT_BEAT_HOENN_LEAGUE\n', event='EVENT_GOT_IRON_BUNDLE',
                       boss='IRONBUNDLE', lv=15, bars=[(2, 130), (3, 100), (2, 75), (1, 60)], breaks=['ELECTERRAIN', 'HYDRO_PUMP'],
                       moves='Powder Snow, Whirlpool, Aurora Beam, Drill Peck, Freeze-Dry, Scald, Tri Attack, Blizzard, Hydro Pump, Hyper Voice', allies=0),
}
PARTY = [(sp, 100, None, mv) for sp, mv in (('RAIKOU', ['THUNDERBOLT']), ('TYRANITAR', ['CRUNCH']), ('MACHAMP', ['CROSS_CHOP']),
                                            ('METAGROSS', ['METEOR_MASH']), ('BLISSEY', ['FLAMETHROWER']))]


def case(f):
    CASES[f.__name__] = f
    return f


def at(R, name, party=PARTY, setup='', bag=(('GREAT_BALL', 2),)):
    """The player in front of it, on its map, with a map wild level of 30."""
    d = RAIDS[name]
    g = bt.Game(*R)
    g.rom_path = R[0]
    g.seed()
    g.clear_bag()
    g.set_party(party, list(bag))
    g.wr('wHardMode', [1])
    g.wr('wWildLevel', [30])
    g.wr('wStatusFlags', g.rd('wStatusFlags') | 1 << g.const('STATUSFLAGS_NO_WILD_ENCOUNTERS_F'))
    mapc, x, y, _ = d['at']
    ev = f'\tclearevent {d["event"]}\n' if d.get('event') else ''
    g.run_script(f'TestScript:\n{d.get("setup", "")}{setup}{ev}\twarp {mapc}, {x}, {y}\n\tend\n')
    g.frames(500)
    g.wr('wOptions', [0x01 | bt.SCENE_OFF])
    return g


def talk(g, name, yes=True):
    how = RAIDS[name]['at'][3]
    if len(how) == 1:
        g.press(how, hold=4, after=30)
        g.press('A', after=40)
    else:
        bank, addr = g.sym[how]
        g.run_script(f'TestScript:\n\tdb farsjump_command\n\tdb {bank}\n\tdw ${addr:04x}')
    seen = ''
    for _ in range(40):
        t = g.screen_text()
        seen += t
        if 'YES' in t.upper():
            break
        g.press('A', after=30)
    if not yes:
        g.press('D', after=10)
    for _ in range(12):
        g.press('A', after=40)
        if g.in_battle() or not yes:
            break
    return seen


def fight(g, acts=()):
    b = WildBattle(g, list(acts))
    b.shots = os.environ.get('SHOTS')
    tr.Picker(b, g, ['ball 0'])
    b.seen = []
    at_menu = b.at_menu

    def menu():
        m = {k: g.rd(w) for k, w in (('left', 'wBossBarsLeft'), ('acts', 'wBossActions'), ('guard', 'wBossGuard'), ('slot', 'wAreaSlots+1'),
                                     ('lv', 'wEnemyMonLevel'), ('status', 'wEnemyMonStatus'), ('weather', 'wBattleWeather'))}
        m['shiny'] = bt and g.rd('wBattleType') == g.const('BATTLETYPE_FORCESHINY')
        b.seen.append(m)
        at_menu()
    b.at_menu = menu
    b.screens = []   # (the driver presses through the first text after the battle)
    press = g.press

    def pressed(*a, **k):
        b.screens.append(' '.join(g.screen_text().split()))
        return press(*a, **k)
    g.press = pressed
    b.run()
    g.press = press
    b.alltext = ' | '.join(m for rec in b.records for m in rec.get('log') or [])
    if os.environ.get('SHOW'):
        for i, rec in enumerate(b.records):
            print('  ', i, b.seen[i] if i < len(b.seen) else '', ' | '.join(rec.get('log') or [])[:1400])
    return b


def after(g, n=8, key='A'):
    seen = ''
    g.frames(400)
    for _ in range(n):
        seen += g.screen_text()
        if not g.in_battle() and not g.rd('wScriptRunning'):
            break
        g.press(key, after=40)
    return seen


@case
def raids(R):
    for name in os.environ.get('ONLY', ' '.join(RAIDS)).split():
        yield from one(R, name)


def one(R, name):
    d = RAIDS[name]
    g = at(R, name)
    seen = talk(g, name, False)
    g.frames(60)
    for _ in range(4):
        g.press('B', after=40)
    yield f'{name}: the warning, and No leaves', 'first three' in seen and not g.in_battle() and not g.rd('wScriptRunning'), seen[-400:] + g.screen_text()
    talk(g, name)
    yield f'{name}: Yes: the raid', g.in_battle() and g.rd('wBossID') == g.const(f'BOSS_RAID_{name}'), g.screen_text()
    b = fight(g)
    n = b.seen
    boss = [m for m in n if m['slot'] == tr.E2]
    yield f'{name}: level {30 + d["lv"]}', {m['lv'] for m in boss} == {30 + d['lv']}, boss[:1]
    yield f'{name}: every bar is seen, with its actions and guard', {m['left'] for m in n} == set(range(len(d['bars']))) and \
        all((m['acts'], m['guard']) == d['bars'][m['left']] for m in n), [(m['left'], m['acts'], m['guard']) for m in n]
    short = tr.squash(d['boss'].lower())
    used = {tr.squash(m.split(' used ')[1]) for rec in b.records for m in rec.get('log') or []
            if ' used ' in m and tr.squash(m.split(' used ')[0]).endswith(short)}
    yield f'{name}: its break attacks', all(tr.squash(x) in used for x in d['breaks']), used
    allies = {'DELIBIRD': {'razorwind', 'gust', 'quickattack'}, 'UNOWN_X': {'snarl'}}.get(name, set())  # (a called ally's, of the same name)
    yield f'{name}: no other moves', used - allies <= {tr.squash(x) for x in d['breaks'] + d['moves'].split(', ')}, used
    yield f'{name}: its allies', ('joined' in b.alltext) == bool(d['allies']), b.alltext[-900:]
    catch = d.get('catch', True)
    yield f'{name}: {"caught" if catch else "it faints"}', ('Gotcha' in b.alltext) == catch and (catch or 'Rattata fainted' in b.alltext), b.alltext[-400:]
    if name == 'GYARADOS':
        yield f'{name}: it is red', all(m['shiny'] for m in n), n[0]
        after(g, 30)
        yield f'{name}: the Red Scale', has(g, 'RED_SCALE'), g.screen_text()
    text = after(g, 30)
    if d.get('event'):
        yield f'{name}: its event is set', tr.event_set(g, d['event']), text[-300:]
    for _ in range(30):
        if not g.rd('wScriptRunning'):
            break
        g.press('B', after=40)
    yield f'{name}: the map goes on', not g.in_battle() and not g.rd('wScriptRunning'), g.screen_text()
    if name == 'DELIBIRD':
        yield 'DELIBIRD: its presents', all(has(g, x) for x in ('RARE_CANDY', 'PP_UP', 'STAR_PIECE')), text[-600:]


def has(g, item):
    r = g.run_script(f'TestScript:\n\tcheckitem {item}\n\tend\n')
    g.frames(30)
    return g.rd('wScriptVar') != 0


def party_mon(g, i):
    base = g.sym['wPartyMon1'][1] + i * g.const('PARTYMON_STRUCT_LENGTH')
    return base


def gift_text(g):
    """Through Joey's gift to the end of his script"""
    seen = ''
    for _ in range(60):
        t = g.screen_text()
        if t not in seen:
            seen += t
        if not g.rd('wScriptRunning'):
            break
        g.press('A', after=40)
    return seen


@case
def joey(R):
    d = RAIDS['RATTATA']
    keep = d['setup']
    try:
        d['setup'] = keep.replace(JOHTO, '')
        clear = ''.join(f'\tclearevent EVENT_BEAT_{x}_LEAGUE\n' for x in ('JOHTO', 'INDIGO', 'HOENN'))
        g = at(R, 'RATTATA', setup=clear)
        g.press('L', hold=4, after=30)
        g.press('A', after=60)
        t = g.screen_text()
        yield 'before any League: his old words', 'more' in t and 'Remember' not in t, t
        for league in ('JOHTO', 'INDIGO', 'HOENN'):
            g = at(R, 'RATTATA', setup=clear + f'\tsetevent EVENT_BEAT_{league}_LEAGUE\n')
            g.press('L', hold=4, after=30)
            g.press('A', after=60)
            t = g.screen_text()
            yield f'after the {league} League: his Rattata', 'Hey, it' in t, t
    finally:
        d['setup'] = keep
    beaten = '\tclearevent EVENT_GOT_JOEYS_RATTATA\n'
    d2 = dict(d, event=None, setup=d['setup'] + '\tsetevent EVENT_BEAT_JOEYS_RATTATA\n')
    RAIDS['JOEY2'] = d2
    for what, size in (('party', 2), ('box', 6)):
        g = at(R, 'JOEY2', party=(PARTY + PARTY)[:size], setup=beaten)
        g.press('L', hold=4, after=30)
        g.press('A', after=60)
        if os.environ.get('SHOTS'):
            g.shot(f'{os.environ["SHOTS"]}/joey_{what}.png')
        t = ''
        card = None
        for k in range(60):
            s = g.screen_text()
            t += s
            if 'Received' in s and card is None:
                g.frames(60)
                card = g.screen_text()
                if os.environ.get('SHOTS'):
                    g.shot(f'{os.environ["SHOTS"]}/joey_card_{what}.png')
            if not g.rd('wScriptRunning'):
                break
            g.press('A', after=40)
        yield f'the gift ({what}): its card', card is not None, t[-500:]
        yield f'the gift ({what}): his event is set', tr.event_set(g, 'EVENT_GOT_JOEYS_RATTATA'), t[-500:]
        if what == 'party':
            p = party_mon(g, size)
            dv = [g.rd(p + g.const('MON_DVS') + i) for i in (0, 1)]
            yield 'the gift: perfect DVs, Guts', g.rd('wPartyCount') == size + 1 and dv == [255, 255] and \
                g.rd(p + g.const('MON_ABILITY_SLOT')) & 3 == 0, (g.rd('wPartyCount'), dv)
        else:
            dv = [g.rd(g.sym['wBufferMonDVs'][1] + i) if 0 else g.rd(f'wBufferMonDVs+{i}') for i in (0, 1)]
            yield 'the gift to the box: perfect DVs', dv == [255, 255], dv
        yield f'({what}) the next new Pokemon is ordinary', g.rd('wAbilitySlotOverride') == 0, g.rd('wAbilitySlotOverride')
    g = at(R, 'JOEY2', setup='\tsetevent EVENT_GOT_JOEYS_RATTATA\n')
    g.press('L', hold=4, after=30)
    g.press('A', after=60)
    t = g.screen_text()
    for _ in range(8):
        if 'YES' in g.screen_text().upper():
            break
        g.press('A', after=30)
    t += g.screen_text()
    for _ in range(8):
        g.press('A', after=40)
        if g.in_battle():
            break
    yield 'another go', 'another go' in t and g.in_battle() and g.rd('wBossID') == g.const('BOSS_RAID_RATTATA'), t
    b = fight(g)
    t = ' '.join(b.screens[-40:]) + after(g, 10)
    for _ in range(8):
        g.press('B', after=40)
    yield 'another go: no second gift', 'Still the top' in t and g.rd('wPartyCount') == len(PARTY) and not g.rd('wScriptRunning'), t


@case
def iron(R):
    g = at(R, 'IRONBUNDLE', setup='\tclearevent EVENT_BEAT_HOENN_LEAGUE\n')
    g.press('U', hold=4, after=30)
    g.press('A', after=60)
    yield 'before the Hoenn League: only a signal', 'picking' in g.screen_text(), g.screen_text()
    rom = open(R[0], 'rb').read()
    flag = g.const16('EVENT_GOT_IRON_BUNDLE')
    clear = bytes([g.const('clearevent_command'), flag & 255, flag >> 8])
    for label in ('SilverLeagueLancesRoom_MapScripts', 'StevensRoomLevelcap', 'HallOfFameLevelcap'):
        start = g.rom_addr(label)
        yield f'{label}: the League clears its event', clear in rom[start:start + 900], label


@case
def sleep(R):
    g = at(R, 'SNORLAX', party=[(s, 60, None, ['SPLASH']) for s in ('SHUCKLE', 'STEELIX', 'SKARMORY')])
    talk(g, 'SNORLAX')
    b = fight(g, [('move', 0)] * 12)
    st = [m['status'] & 7 for m in b.seen]
    yield 'it starts asleep', st and st[0] == 7, st
    yield 'it stays asleep for its first turns', sorted(set(st), reverse=True)[:7] == [7, 6, 5, 4, 3, 2, 1], st
    yield 'it attacks in its sleep', 'used Sleep Talk' in b.alltext or 'used Snore' in b.alltext, b.alltext[:900]


@case
def test_room(R):
    from test_raid_styles import room, pick
    for n, names in ((0, ['GYARADOS', 'SNORLAX', 'UNOWN_X']), (1, ['RATTATA', 'DELIBIRD', 'IRONBUNDLE'])):
        for i, name in enumerate(names):
            g = room(R)
            pick(g, 2)
            if n:
                pick(g, 3)
            t = pick(g, i, 200)
            for _ in range(20):
                if g.in_battle():
                    break
                g.press('A', after=30)
            yield f'{name}', g.in_battle() and g.rd('wBossID') == g.const(f'BOSS_RAID_{name}'), t


def main():
    R = tuple(sys.argv[1:4])
    passed = total = 0
    for name in sys.argv[4:] or list(CASES):
        try:
            for what, ok, *info in CASES[name](R):
                total += 1
                passed += bool(ok)
                print(('PASS ' if ok else 'FAIL ') + f'{name}: {what}' + (f'  [{info[0]}]' if info and not ok else ''), flush=True)
        except Exception as e:
            total += 1
            print(f'FAIL {name}: {e!r}'[:400], flush=True)
    print(f'{passed}/{total} passed')
    sys.exit(0 if passed == total else 1)


if __name__ == '__main__':
    main()
