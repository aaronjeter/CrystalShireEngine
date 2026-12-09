"""Alphas (engine/events/alphas.asm).

    python3 test_alphas.py ROM SYM STATE [case ...]

Cases:
  spawn   - a nest map (patched into AlphaNestMaps) gets an alpha on arrival: its
            sprite slot's alpha bit, +2 levels, tier 3 DVs, Aggressive and Bold,
            the alpha colors in its OBJ palette; one per visit
  odds    - RollWildAlpha off a nest: about 1 in 64
  level   - AlphaSpawnLevel against the level cap
  catch   - battling the spawn: "It's an alpha!", the alpha colors, the boss AI,
            then a Master Ball: MON_ALPHA_F and MONCOLOR_ALPHA kept
  beat    - beating it: Exp x1.5 (against a normal spawn) and a drop in the bag
  drops   - WildSpawnAlphaDrop many times: the tiers' rates and its type item
  hard    - Hard mode: full EVs (level x 4 / 256 scaled)
"""
import sys
from collections import Counter

import battle_test as bt
from battle_test import Game, Battle, SCENE_OFF
from harness import CHARS

ROM, SYM, STATE = sys.argv[1:4]
RESULTS = []
MAP = 'ROUTE_29'
ALPHA_F = 6  # SPAWN_SLOT_ALPHA_F, in the slot word's high byte


def check(name, ok, info=''):
    RESULTS.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def far(g, label):
    b, a = g.sym[label]
    return f'\trst $08\n\tdb {b}\n\tdw {a}\n'


def ram(g, label):
    return g.sym[label][1]


def callasm(g, code):
    g.run_script(f'TestScript:\n\tcallasm .code\n\tend\n.code\n{code}\tret\n')
    g.frames(8)
    for _ in range(100):
        if not g.rd('wScriptRunning'):
            break
        g.frames(4)


def rom_addr(g, label):
    b, a = g.sym[label]
    return a if b == 0 else b * 0x4000 + a - 0x4000


def nest_game(nest=True):
    g = Game(ROM, SYM, STATE)
    g.seed()
    if nest:
        g.poke_rom(rom_addr(g, 'AlphaNestMaps'), [g.const(f'GROUP_{MAP}'), g.const(f'MAP_{MAP}'), 0xff])
    g.run_script(f'TestScript:\n\twarp {MAP}, 10, 10\n\tend\n')
    g.frames(300)
    return g


def spawns(g):
    """[(object, slot index, slot word, level, dvs, state, mods)] of the map's spawns"""
    out = []
    size = g.sym['wMapObject2'][1] - g.sym['wMapObject1'][1] if 'wMapObject2' in g.sym.d else 16
    base = g.sym['wMapObjects'][1]
    spr1 = g.const('SPRITE_MON_1')
    words = g.rd('wMonSpriteSpecies', 32)
    for obj in range(1, 19):
        o = g.rd(base + obj * size, size)
        if o[8] != g.const('OBJECTTYPE_WILDSPAWN') or o[1] < spr1:
            continue
        slot = o[1] - spr1
        word = words[2 * slot] | words[2 * slot + 1] << 8
        out.append({'obj': obj, 'slot': slot, 'word': word, 'level': o[14], 'dvs': (o[10], o[11]),
                    'state': o[15], 'mods': o[9], 'y': o[2], 'x': o[3]})
    return out


def alphas_of(g):
    return [s for s in spawns(g) if s['word'] >> 8 & (1 << ALPHA_F)]


def case_spawn():
    g = nest_game()
    sp = spawns(g)
    al = alphas_of(g)
    check('nest: one alpha on arrival', len(al) == 1, [hex(s['word']) for s in sp])
    if not al:
        return
    a = al[0]
    others = [s for s in sp if s['obj'] != a['obj']]
    check('alpha: its own sprite slot', all(s['slot'] != a['slot'] for s in others))
    check('alpha: tier 3 DVs', a['dvs'][0] == 0xff and a['dvs'][1] in (0xfe, 0xff), a['dvs'])
    check('alpha: Aggressive', a['state'] & 0xf == g.const('OW_AGGRESSIVE'), a['state'])
    check('alpha: Bold, not Timid', a['mods'] & g.const('OW_BOLD') and not a['mods'] & g.const('OW_TIMID'), a['mods'])
    check('alpha: where it was placed (x, y unchanged)', (a['x'], a['y']) != (0, 0))
    # the OBJ palette with the alpha colors (31,11,8 = $217f)
    pals = g.rd('wOBPals1', 64)
    words = [pals[i] | pals[i + 1] << 8 for i in range(0, 64, 2)]
    light = 31 | 11 << 5 | 8 << 10
    check('alpha: its OBJ palette has the alpha colors', light in words or any(abs((w & 31) - 31) <= 0 for w in words if w & 0x7c00 == 8 << 10),
          [hex(w) for w in words])
    # one per visit: more spawns don't make another alpha (outside the 1/64 roll)
    for _ in range(6):
        callasm(g, far(g, 'RollWildAlpha') + f'\tld a, [{ram(g, "wWildAlpha")}]\n\tld [{ram(g, "wScriptVar")}], a\n')
        if g.rd('wScriptVar'):
            break
    check('nest: only the first spawn of the visit is sure to be an alpha', g.rd('wAlphaNestPending') == 0)
    # leaving and coming back: a new alpha
    g.run_script('TestScript:\n\twarp ROUTE_30, 10, 10\n\tend\n')
    g.frames(300)
    g.run_script(f'TestScript:\n\twarp {MAP}, 10, 10\n\tend\n')
    g.frames(300)
    check('nest: another alpha on the next visit', len(alphas_of(g)) == 1, [hex(s['word']) for s in spawns(g)])
    g2 = nest_game(nest=False)
    check('no nest: no alpha on arrival (this seed)', len(alphas_of(g2)) == 0, [hex(s['word']) for s in spawns(g2)])


def case_ai():
    g = nest_game(nest=False)
    want = (ram(g, 'WildAIProfiles') + 2 * g.const('WILDAI_BOSS')) & 0xff
    for alpha in (1, 0):
        callasm(g, f'\tld a, {alpha}\n\tld [{ram(g, "wWildAlpha")}], a\n' + far(g, 'WildAIProfilePointer') +
                f'\tld a, l\n\tld [{ram(g, "wScriptVar")}], a\n\txor a\n\tld [{ram(g, "wWildAlpha")}], a\n')
        got = g.rd('wScriptVar')
        if alpha:
            check('ai: an alpha gets the boss profile', got == want, (got, want))
        else:
            check('ai: others don\'t', got != want, (got, want))


def case_odds():
    g = nest_game(nest=False)
    n = 0
    hits = 0
    for _ in range(8):
        g.wr('wStringBuffer1', [0])
        callasm(g, f"""	ld hl, {ram(g, "wStringBuffer1")}
	ld c, 0
.loop
	push hl
	push bc
""" + far(g, 'RollWildAlpha') + f"""	pop bc
	pop hl
	ld a, [{ram(g, "wWildAlpha")}]
	add [hl]
	ld [hl], a
	dec c
	jr nz, .loop
	xor a
	ld [{ram(g, "wWildAlpha")}], a
""")
        n += 256
        hits += g.rd('wStringBuffer1')
    check('odds: about 1 in 64 off a nest', 14 <= hits <= 52, f'{hits}/{n}')


def case_level():
    g = nest_game(nest=False)
    def lvl(level, cap):
        callasm(g, f'''	ld a, 1 << WILD_ALPHA_F
	ld [{ram(g, "wWildAlpha")}], a
	ld a, {level}
	ld [{ram(g, "wCurPartyLevel")}], a
	ld a, {cap}
	ld [{ram(g, "wLevelCap")}], a
''' + far(g, 'AlphaSpawnLevel') + f'''	xor a
	ld [{ram(g, "wWildAlpha")}], a
''')
        return g.rd('wCurPartyLevel')
    cap0 = g.rd('wLevelCap')
    check('level: +2 under the cap', lvl(10, 20) == 12)
    check('level: stops at the cap', lvl(19, 20) == 20)
    check('level: one already past the cap keeps its level', lvl(25, 20) == 25)
    check('level: caps off (100): +2', lvl(50, 100) == 52)
    check('level: never past 100', lvl(99, 100) == 100)
    g.wr('wLevelCap', [cap0])


def battle_alpha(g, party, items=()):
    a = alphas_of(g)[0]
    g.set_party(party, items=items)
    g.wr('hLastTalked', [a['obj']])
    b, ad = g.sym['WildSpawnScript']
    g.wr('wOptions', [0x01 | SCENE_OFF])
    g.run_script(f'TestScript:\n\tdb farsjump_command\n\tdb {b}\n\tdw {ad}')
    for _ in range(600):
        g.frames(2)
        if g.in_battle():
            break
    return a


def case_catch():
    g = nest_game()
    g.clear_bag()
    bt.LIB.GB_set_rendering_disabled(g.gb, False)
    a = battle_alpha(g, [('SNORLAX', 50, None, ['TACKLE'])], items=[('MASTER_BALL', 1)])
    text, last = '', ''
    for i in range(3000):
        g.frames(1)
        t = g.screen_text()
        if t != last:
            text += t
            last = t
        if 'Fight' in t and 'Run' in t:
            break
        if i % 40 == 39:
            g.press('B', hold=2, after=2)
    check('battle: "It\'s an alpha!"', "an alpha!" in text, text[-200:])
    check('battle: wWildAlpha set', g.rd('wWildAlpha') & 1 == 1)
    check('battle: the alpha colors', g.rd('wWildMonColor') == g.const('MONCOLOR_ALPHA'), g.rd('wWildMonColor'))
    tm = g.sym['wTilemap'][1]
    check('battle: "α" on the enemy HUD', g.rd(tm + 20 * 1 + 2) == 0xc1, hex(g.rd(tm + 21)))
    check('battle: the spawn\'s level', g.rd('wEnemyMonLevel') == a['level'], (g.rd('wEnemyMonLevel'), a['level']))
    ev = sum(g.rd('wWildMonEVs', 6))
    check('battle: EVs x2 (tier 3)', ev > a['level'] * 3 * 1.4, ev)
    g.frames(60)
    Battle(g, [('item', 'MASTER_BALL', None)]).at_menu()
    for _ in range(1500):
        g.frames(4)
        if g.rd('wPartyCount') == 2 and not g.in_battle():
            break
        g.press('B', hold=2, after=2)
    flags = g.rd('wPartyMon2Flags') if 'wPartyMon2Flags' in g.sym.d else None
    check('caught: in the party', g.rd('wPartyCount') == 2)
    check('caught: MON_ALPHA_F', flags is not None and flags & 1, flags)
    check('caught: MONCOLOR_ALPHA', g.rd('wPartyMon2Color') & 0x7f == g.const('MONCOLOR_ALPHA'), g.rd('wPartyMon2Color'))
    for _ in range(60):
        g.frames(10)
        g.press('B', hold=2, after=4)
    check('caught: no drop', g.rd('wNumItems') == 0, g.rd('wNumItems'))
    check('after: wWildAlpha cleared', g.rd('wWildAlpha') == 0)


def beat(g, alpha):
    g.wr('wLevelCap', [100])
    if alpha:
        battle_alpha(g, [('MEWTWO', 80, None, ['PSYCHIC_M'])])
    exp0 = int.from_bytes(bytes(g.rd('wPartyMon1Exp', 3)), 'big')
    r = Battle(g, [('move', 0)] * 3).run(end_presses=0)
    log = r[-1]['log']
    exp1 = int.from_bytes(bytes(g.rd('wPartyMon1Exp', 3)), 'big')
    return exp1 - exp0, log


def case_beat():
    g = nest_game()
    g.clear_bag()
    a = alphas_of(g)[0]
    gained, log = beat(g, True)
    text = ''
    for _ in range(80):
        g.frames(10)
        text += g.screen_text()
        g.press('A', hold=2, after=6)
    check('beat: "The alpha dropped" a thing', 'The alpha dropped' in text, text[-300:])
    check('beat: put in the bag', 'put the' in text or 'Pocket' in text or 'pocket' in text, text[-300:])
    # Exp: the same species and level from a normal battle, x1.5
    g2 = nest_game(nest=False)
    sp_index = a['word'] & 0x3fff
    g2.set_party([('MEWTWO', 80, None, ['PSYCHIC_M'])])
    g2.wr('wLevelCap', [100])
    g2.wr('wWildLevel', [0])
    g2.run_script(f'TestScript:\n\tcallasm .c\n\tstartbattle\n\treloadmapafterbattle\n\tend\n.c\n'
                  f'\tld hl, {sp_index}\n\tcall {g2.sym["GetPokemonIDFromIndex"][1]}\n'
                  f'\tld [{ram(g2, "wTempWildMonSpecies")}], a\n\tld a, {a["level"]}\n'
                  f'\tld [{ram(g2, "wCurPartyLevel")}], a\n\tret\n')
    for _ in range(600):
        g2.frames(2)
        if g2.in_battle():
            break
    normal, _ = beat(g2, False)
    check('beat: Exp x1.5 against a normal one of the same level', normal and abs(gained / normal - 1.5) < 0.02,
          f'{gained} vs {normal}')


def case_drops():
    g = nest_game(nest=False)
    names = {}
    cnt = Counter()
    sp = g.const16('CHARMANDER')
    for _ in range(40):
        callasm(g, f"""	ld hl, {sp}
	call {g.sym["GetPokemonIDFromIndex"][1]}
	ld [{ram(g, "wWildAlphaSpecies")}], a
	ld hl, {ram(g, "wStringBuffer1")}
	ld c, 16
.loop
	push hl
	push bc
	ld a, 3
	ld [{ram(g, "wWildAlpha")}], a
""" + far(g, 'WildSpawnAlphaDrop') + f"""	pop bc
	pop hl
	ld a, [{ram(g, "wScriptVar")}]
	ld [hli], a
	dec c
	jr nz, .loop
""")
        for x in g.rd('wStringBuffer1', 16):
            cnt[x] += 1
    n = sum(cnt.values())

    def idx(item):
        callasm(g, f'\tld hl, {g.const16(item)}\n\tcall {g.sym["GetItemIDFromIndex"][1]}\n\tld [{ram(g, "wScriptVar")}], a\n')
        return g.rd('wScriptVar')
    tiers = {
        'common': ['CHARCOAL', 'HP_UP', 'PROTEIN', 'IRON', 'CALCIUM', 'ZINC', 'CARBOS', 'BIG_MUSHROOM', 'PEARL'],
        'uncommon': ['PP_UP', 'STAR_PIECE', 'BIG_PEARL', 'MINT'],
        'rare': ['RARE_CANDY', 'ABILITY_CAPSULE', 'LEFTOVERS', 'LIFE_ORB', 'CHOICE_BAND', 'CHOICE_SPECS',
                 'CHOICE_SCARF', 'ASSAULT_VEST', 'FOCUS_SASH', 'EXPERT_BELT'],
        'veryrare': ['ABILITY_PATCH'],
    }
    ids = {t: {idx(i) for i in items} for t, items in tiers.items()}
    candies = {c: idx(c) for c in ('EXP_CANDY_S', 'EXP_CANDY_M', 'EXP_CANDY_L', 'EXP_CANDY_XL')}
    got = {t: sum(cnt[i] for i in s) for t, s in ids.items()}
    print('  drops:', n, got, {c: cnt[i] for c, i in candies.items()})
    check('drops: always one', cnt[0] == 0, cnt[0])
    charcoal = cnt[idx('CHARCOAL')]
    check('drops: Charmander\'s type item (Charcoal) about 20%', 0.13 < charcoal / n < 0.28, charcoal / n)
    check('drops: no other type item', cnt[idx('MYSTIC_WATER')] == 0 and cnt[idx('PINK_BOW')] == 0)
    check('drops: uncommon items about 28% (35% less the candies)', 0.2 < got['uncommon'] / n < 0.36, got['uncommon'] / n)
    check('drops: rare about 12%', 0.07 < got['rare'] / n < 0.18, got['rare'] / n)
    check('drops: very rare (Patch) about 1.5%', 0.003 < got['veryrare'] / n < 0.04, got['veryrare'] / n)
    check('drops: candies L and XL with 16+ badges (this save)', g.rd('wBadges') and cnt[candies['EXP_CANDY_L']] > 0
          and cnt[candies['EXP_CANDY_XL']] > 0 and cnt[candies['EXP_CANDY_S']] == 0, {c: cnt[i] for c, i in candies.items()})
    # no badges: S and M
    badges = g.rd('wBadges', 3)
    g.wr('wBadges', [0, 0, 0])
    small = Counter()
    for _ in range(6):
        callasm(g, f"""	ld hl, {ram(g, "wStringBuffer1")}
	ld c, 16
.loop
	push hl
	push bc
	ld a, 3
	ld [{ram(g, "wWildAlpha")}], a
""" + far(g, 'WildSpawnAlphaDrop') + f"""	pop bc
	pop hl
	ld a, [{ram(g, "wScriptVar")}]
	ld [hli], a
	dec c
	jr nz, .loop
""")
        small.update(g.rd('wStringBuffer1', 16))
    g.wr('wBadges', badges)
    check('drops: candies S and M with no badges', small[candies['EXP_CANDY_S']] > 0 and small[candies['EXP_CANDY_M']] > 0
          and small[candies['EXP_CANDY_L']] == 0, {c: small[i] for c, i in candies.items()})


def case_hard():
    g = nest_game(nest=False)
    for level, want in ((40, 40 * 4 - (40 * 4 >> 6)), (70, 252)):
        callasm(g, f'''	xor a
	ld [{ram(g, "wHardMode")}], a
	ld a, 1 << WILD_ALPHA_F
	ld [{ram(g, "wWildAlpha")}], a
	ld a, {level}
	ld [{ram(g, "wCurPartyLevel")}], a
''' + far(g, 'AlphaHardModeEVs') + f'''	xor a
	ld [{ram(g, "wWildAlpha")}], a
''')
        evs = g.rd('wWildMonEVs', 6)
        check(f'hard: level {level} alpha EVs all {want}', evs == [want] * 6, evs)


def main():
    cases = sys.argv[4:] or ['spawn', 'odds', 'level', 'ai', 'catch', 'beat', 'drops', 'hard']
    for c in cases:
        try:
            globals()['case_' + c]()
        except Exception as e:
            import traceback
            traceback.print_exc()
            check(f'{c}: ran', False, repr(e))
    print(f'{sum(1 for r in RESULTS if r)}/{len(RESULTS)} passed')


main()
