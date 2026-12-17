"""Triple battles (step 5 of triples and raids): a TRIPLES party against the player's three.

    python3 test_triples.py ROM.gbc ROM.sym STATE [case ...]      (SHOW=1 prints every menu's log)

A move's target is a slot (bt.SLOT_*, P3 and E3 below); without one the target menu's default
is taken. Slice A's cases cover the flow: leads, the three menus and B, targets, faints,
replacements, switches, items, too few Pokemon, winning and losing. Slice B's: spread moves
on every target and their damage table, and the moves and abilities that reach both allies.
Slice C's (triples_ai_*): the enemy AI with three foes and two allies.
"""
import os
import sys

import battle_test as bt
import test_doubles as td
import test_triples_screen as ts

P1, P2, P3 = bt.SLOT_P1, bt.SLOT_P1 + 1, bt.SLOT_P1 + 2
E1, E2, E3 = bt.SLOT_E1, bt.SLOT_E1 + 1, bt.SLOT_E1 + 2

STRONG = [('TYRANITAR', 55, None, ['CRUNCH']), ('PIKACHU', 50, None, ['THUNDERBOLT']),
          ('FERALIGATR', 52, None, ['BITE']), ('SNORLAX', 50, None, ['BODY_SLAM'])]
WEAK = [(20, 'MUK', None, ['TACKLE']), (20, 'GYARADOS', None, ['BITE']), (22, 'ARCANINE', None, ['BITE']),
        (20, 'RATTATA', None, ['TACKLE'])]
EVEN = [(50, 'MUK', None, ['TACKLE']), (50, 'SNORLAX', None, ['TACKLE']), (50, 'MILTANK', None, ['TACKLE']),
        (50, 'RATTATA', None, ['TACKLE'])]
SPLASH = [('SNORLAX', 50, None, ['SPLASH', 'TACKLE']), ('MILTANK', 50, None, ['SPLASH', 'TACKLE']),
          ('BLISSEY', 50, None, ['SPLASH', 'TACKLE']), ('RATTATA', 50, None, ['SPLASH', 'TACKLE'])]


class Run:
    def __init__(self, rom, sym, state, party, trainer, actions, bag=(), replace=(), first=None, max_menus=None,
                 abilities=None, cls='LASS', hp=None, fixed=False):
        g = self.g = bt.Game(rom, sym, state)
        g.rom_path = rom
        g.seed()
        if abilities:
            bt.set_abilities(g, abilities)
        if fixed:  # no damage rolls, no crits
            for f in ('BattleCommand_DamageVariation', 'BattleCommand_Critical'):
                g.poke_rom(g.rom_addr(f), [0xC9])
        g.clear_bag()
        g.set_party(party, bag)
        size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
        for i, n in (hp or {}).items():
            g.wr16(f'wPartyMon1HP+{i * size}', n)
        g.seed()
        g.set_trainer(cls, 'Triples', trainer, doubles='TRIPLES')
        g.seed()
        g.start_battle(cls, 0x01 | bt.SCENE_OFF)
        self.b = td.DoublesBattle(g, actions, (lambda: first(g)) if first else None, replace=replace)
        self.error = None
        if max_menus:
            at_menu = self.b.at_menu

            def stop():
                if len(self.b.records) >= max_menus:
                    raise StopIteration
                at_menu()
            self.b.at_menu = stop
        try:
            self.b.run()
        except StopIteration:
            pass
        except Exception as e:  # a stuck battle is a failed case, with what was seen
            self.error = repr(e)[:200]
        self.recs = self.b.records
        self.view = td.View(g)
        if os.environ.get('SHOW'):
            for i, r in enumerate(self.recs):
                print('  ', i, r.get('action'), self.chooser(i) if 'end' not in r else '', ' | '.join(r.get('log') or [])[:600])
            print('   error:', self.error)

    def chooser(self, i):
        return self.view.areas(self.recs[i])[0]

    def choosers(self):
        return [self.chooser(i) for i, r in enumerate(self.recs) if 'end' not in r]

    def log(self, i=None):
        rs = self.recs if i is None else [self.recs[i]]
        return ' | '.join(' | '.join(r.get('log') or []) for r in rs)

    def hp(self, i, slot):
        return self.view.hp(self.recs[i], slot)

    def empty(self, i, slot):
        return self.view.empty(self.recs[i], slot)

    def ai(self, i, slot):
        """(move slot, target slot) the enemy in `slot` chose for the turn of menu i."""
        return td.ai_choice(self.view, self.recs[i], slot)

    def result(self):
        return self.recs[-1].get('result') if self.recs and 'end' in self.recs[-1] else None


CASES = {}


def case(f):
    CASES[f.__name__] = f
    return f


@case
def triples_win(R):
    r = R(STRONG, WEAK, [])
    log0 = r.log(0)
    yield 'three enemy leads, then three of the player\'s', all(x in log0 for x in ('Muk', 'Gyarados', 'Arcanine', 'Go! Tyranitar', 'Go! Pikachu', 'Go! Feraligatr'))
    yield 'the menus go P1, P2, P3', r.choosers()[:3] == [P1, P2, P3]
    yield 'the default target is the centre foe', 'Crunch on Gyarados' in r.log(1) and 'Thunderbolt on Gyarados' in r.log(2)
    yield 'Intimidate reaches all three foes', log0.count('Attack fell') >= 3
    yield 'the fourth enemy comes in', 'Rattata' in r.log()
    yield 'won', r.result() == 0 and r.error is None, f'{r.result()} {r.error}'


@case
def triples_targets(R):
    r = R(SPLASH, EVEN, [('move', 1, E1), ('move', 1, E3), ('move', 0)], max_menus=4)
    yield 'P1 hit the foe it chose (E1)', r.hp(3, E1) < r.hp(0, E1), f'{r.hp(0, E1)} -> {r.hp(3, E1)}'
    yield 'P2 hit the foe it chose (E3)', r.hp(3, E3) < r.hp(0, E3)
    yield 'the centre foe wasn\'t hit', r.hp(3, E2) == r.hp(0, E2)
    yield 'each enemy used its move', r.log(3).count('used Tackle') >= 5, r.log(3)


@case
def triples_ally_target(R):
    r = R(SPLASH, EVEN, [('move', 1, P3), ('move', 0), ('move', 0)], max_menus=4)
    yield 'P1 aimed at the ally that isn\'t beside it (P3): its Tackle hit no foe', \
        'Snorlax used Tackle' in r.log(3) and all(r.hp(3, s) == r.hp(0, s) for s in (E1, E2, E3)), r.log(3)


@case
def triples_back(R):
    # P1 move, P2 move, P3 back -> P2 again; P2 back -> P1 again
    r = R(SPLASH, EVEN, [('move', 0), ('move', 0), ('back',), ('back',), ('move', 0), ('move', 0), ('move', 0)], max_menus=8)
    yield 'B on P3 goes to P2, B on P2 to P1', r.choosers()[:7] == [P1, P2, P3, P2, P1, P2, P3], str(r.choosers())
    yield 'then the turn runs', 'used Splash' in r.log(7)


@case
def triples_back_item(R):
    # P1 move, P2 an item: P3 can't go back past it
    r = R(SPLASH, EVEN, [('move', 0), ('item', 'X_ATTACK', None), ('back',), ('move', 0)], bag=[('X_ATTACK', 2)], max_menus=5)
    yield 'B on P3 after P2\'s item stays on P3', r.choosers()[:4] == [P1, P2, P3, P3], f'{r.choosers()} {r.log()[-300:]}'


@case
def triples_switch(R):
    r = R(SPLASH, EVEN, [('move', 0), ('move', 0), ('switch', 3), ('move', 0), ('move', 0), ('move', 0)], max_menus=6)
    yield 'P3 switched to the bench mon', not r.empty(5, P3) and r.view.party_index(r.recs[5], P3) == 3, r.log()[-300:]
    yield 'the same three slots choose next turn', r.choosers()[3:6] == [P1, P2, P3], str(r.choosers())


@case
def triples_item_on_third(R):
    r = R(SPLASH, EVEN, [('move', 0), ('move', 0), ('move', 0), ('item', 'POTION', 2), ('move', 0), ('move', 0), ('move', 0)],
          bag=[('POTION', 2)], hp={2: 150}, max_menus=7)
    before, after = r.hp(3, P3), r.hp(4, P3)
    size = r.g.sym['wPartyMon2'][1] - r.g.sym['wPartyMon1'][1]
    party = r.recs[4]['wPartyMons'][2 * size + (r.g.sym['wPartyMon1HP'][1] - r.g.sym['wPartyMon1'][1]):][:2]
    yield 'P3 started hurt', before <= 150 and r.hp(0, P3) == 150, f'{r.hp(0, P3)} -> {before}'
    yield 'a Potion from P1\'s menu heals P3\'s battler', after > before, f'{before} -> {after}'
    yield 'its party HP agrees', party[0] << 8 | party[1] == after, f'{party} {after}'


@case
def triples_two_mons(R):
    r = R(SPLASH[:2], EVEN, [('move', 1, E1), ('move', 1, E1)], max_menus=3)
    yield 'P3 is empty with two Pokemon', r.empty(0, P3) and not r.empty(0, P2)
    yield 'two menus a turn', r.choosers()[:3] == [P1, P2, P1], str(r.choosers())


@case
def triples_replace(R):
    frail = [('RATTATA', 5, None, ['SPLASH']), ('SNORLAX', 50, None, ['SPLASH']), ('MILTANK', 50, None, ['SPLASH']),
             ('BLISSEY', 50, None, ['SPLASH'])]
    r = R(frail, EVEN, [('move', 0)] * 3, replace=[3], max_menus=5)
    yield 'P1 fainted and the bench mon took its slot', 'Rattata fainted' in r.log() and r.view.party_index(r.recs[3], P1) == 3, r.log()[:300]
    yield 'the turn after has three menus again', r.choosers()[3:5] == [P1, P2], str(r.choosers())


@case
def triples_lose(R):
    weak = [('RATTATA', 3, None, ['SPLASH']), ('RATTATA', 3, None, ['SPLASH']), ('RATTATA', 3, None, ['SPLASH'])]
    r = R(weak, EVEN, [])
    yield 'lost', r.result() == 1 and r.error is None, f'{r.result()} {r.error} {r.log()[-200:]}'


# ---------------------------------------------------------------- slice B

IDLE = [(50, 'SNORLAX', None, ['SPLASH']), (50, 'BLISSEY', None, ['SPLASH']), (50, 'MILTANK', None, ['SPLASH'])]
QUAKER = [('GOLEM', 50, None, ['ROCK_SLIDE', 'EARTHQUAKE']), ('SNORLAX', 50, None, ['SPLASH', 'TACKLE']),
          ('MILTANK', 50, None, ['SPLASH', 'TACKLE'])]


@case
def triples_spread_percent(R):
    got = {}

    def first(g):
        s = ts.hook(g)

        def percent(move, empty=()):
            mask = g.rd('wEmptyBattlerSlots')
            g.wr('wEmptyBattlerSlots', mask | sum(1 << x for x in empty))
            g.wr('wCurPlayerMove', g.rd(f'wBattleMonMoves+{move}'))
            s.call('DoublesSpreadSetup', b=0, c=P1)
            active = g.rd('wDoublesSpread') & 1
            pct = s.call('SpreadDamagePercent') if active else 100
            g.wr('wEmptyBattlerSlots', mask)
            g.wr('wDoublesSpread', 0)
            return pct
        got['rock3'] = percent(0)
        got['rock2'] = percent(0, [E3])
        got['rock1'] = percent(0, [E2, E3])
        got['quake5'] = percent(1)
        got['quake4'] = percent(1, [E3])
        got['quake3'] = percent(1, [E2, E3])
        got['quake2'] = percent(1, [E2, E3, P3])
        got['quake1'] = percent(1, [E2, E3, P2, P3])
        raise StopIteration
    R(QUAKER, IDLE, [], first=first)
    want = dict(rock3=65, rock2=75, rock1=100, quake5=50, quake4=55, quake3=65, quake2=75, quake1=100)
    yield 'damage by targets out: 100 / 75 / 65 / 55 / 50%', got == want, str(got)


@case
def triples_spread_hits(R):
    r = R(QUAKER, IDLE, [('move', 0), ('move', 0), ('move', 0), ('move', 1), ('move', 0), ('move', 0)], max_menus=7)
    yield 'Rock Slide hit all three foes', all(r.hp(3, s) < r.hp(0, s) for s in (E1, E2, E3)), \
        str([(r.hp(0, s), r.hp(3, s)) for s in (E1, E2, E3)])
    yield 'and neither ally', all(r.hp(3, s) == r.hp(0, s) for s in (P2, P3))
    yield 'one "used" line', r.log(3).count('used Rock Slide') == 1, r.log(3)
    yield 'Earthquake hit the three foes and both allies', all(r.hp(6, s) < r.hp(3, s) for s in (E1, E2, E3, P2, P3)), \
        str([(r.hp(3, s), r.hp(6, s)) for s in (E1, E2, E3, P2, P3)])


@case
def triples_helping_hand(R):
    party = [('JOLTEON', 50, None, ['HELPING_HAND', 'SPLASH']), ('MILTANK', 50, None, ['TACKLE']),
             ('SNORLAX', 50, None, ['TACKLE'])]
    dmg = []
    for move in (0, 1):
        r = R(party, IDLE, [('move', move, P3), ('move', 0, E1), ('move', 0, E2)], max_menus=4)
        dmg.append((r.hp(0, E1) - r.hp(3, E1), r.hp(0, E2) - r.hp(3, E2), r.log(3)))
    (p2_help, p3_help, log), (p2_plain, p3_plain, _) = dmg
    yield 'the ally picked (P3) hits half again as hard', p3_plain and p3_help / p3_plain > 1.25, f'{p3_plain} -> {p3_help} {log}'
    yield 'the other ally (P2) doesn\'t', p2_plain and p2_help / p2_plain < 1.2, f'{p2_plain} -> {p2_help}'


@case
def triples_heal_bell(R):
    party = [('BLISSEY', 50, None, ['HEAL_BELL']), ('MILTANK', 50, None, ['SPLASH']), ('SNORLAX', 50, None, ['SPLASH'])]

    def first(g):
        s = ts.hook(g)
        size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
        for slot, i in ((P2, 1), (P3, 2)):
            s.set_hp(slot, s.max_hp(slot), ts.PAR)
            g.wr(f'wPartyMon1Status+{i * size}', ts.PAR)
    r = R(party, IDLE, [('move', 0), ('move', 0), ('move', 0)], first=first, max_menus=5)
    status = lambda i, slot: r.view.get(r.recs[i], slot, 'wBattleMonStatus')[0]
    yield 'both allies were paralyzed', status(1, P2) == ts.PAR and status(2, P3) == ts.PAR, f'{status(1, P2)} {status(2, P3)}'
    yield 'Heal Bell cured both allies\' battlers', status(3, P2) == 0 and status(3, P3) == 0, f'{status(3, P2)} {status(3, P3)} {r.log(3)}'


@case
def triples_howl(R):
    party = [('ARCANINE', 50, None, ['HOWL']), ('MILTANK', 50, None, ['SPLASH']), ('SNORLAX', 50, None, ['SPLASH'])]
    r = R(party, IDLE, [('move', 0)] * 3, max_menus=4)
    atk = [r.view.stat_levels(r.recs[3], s)[0] for s in (P1, P2, P3)]
    yield 'Howl raised the user\'s Attack and both allies\'', atk == [8, 8, 8], f'{atk} {r.log(3)}'


@case
def triples_follow_me(R):
    party = [('MILTANK', 50, None, ['SPLASH']), ('BLISSEY', 50, None, ['SPLASH']), ('SNORLAX', 50, None, ['FOLLOW_ME'])]
    r = R(party, EVEN, [('move', 0)] * 3, max_menus=4)
    yield 'all three foes\' moves went to the centre of attention (P3)', \
        r.hp(3, P1) == r.hp(0, P1) and r.hp(3, P2) == r.hp(0, P2) and r.hp(3, P3) < r.hp(0, P3) and r.log(3).count('used Tackle') == 3, \
        f'{[(r.hp(0, s), r.hp(3, s)) for s in (P1, P2, P3)]} {r.log(3)}'


@case
def triples_lightning_rod(R):
    party = [('PIKACHU', 60, None, ['THUNDERBOLT']), ('MILTANK', 50, None, ['SPLASH']), ('SNORLAX', 50, None, ['SPLASH'])]
    trainer = [(30, 'SNORLAX', None, ['SPLASH']), (30, 'BLISSEY', None, ['SPLASH']), (30, 'RAICHU', None, ['SPLASH'])]
    ab = {'PIKACHU': 'NO_ABILITY', 'SNORLAX': 'NO_ABILITY', 'MILTANK': 'NO_ABILITY', 'BLISSEY': 'NO_ABILITY',
          'RAICHU': 'ABILITY_LIGHTNING_ROD'}
    r = R(party, trainer, [('move', 0, E1), ('move', 0), ('move', 0)], abilities=ab, max_menus=4)
    yield 'a Thunderbolt at E1 is drawn to the Lightning Rod two slots away (E3)', \
        r.hp(3, E1) == r.hp(0, E1) and 'Spcl.Atk rose' in r.log(3), f'{r.hp(0, E1)} -> {r.hp(3, E1)} {r.log(3)}'


@case
def triples_friend_guard(R):
    party = [('SNORLAX', 50, None, ['TACKLE']), ('MILTANK', 50, None, ['SPLASH']), ('BLISSEY', 50, None, ['SPLASH'])]
    trainer = [(50, 'SNORLAX', None, ['SPLASH']), (50, 'BLISSEY', None, ['SPLASH']), (50, 'RAICHU', None, ['SPLASH'])]
    dmg = []
    for guard in ('ABILITY_FRIEND_GUARD', 'NO_ABILITY'):  # the same seed: the same damage roll
        ab = {'SNORLAX': 'NO_ABILITY', 'MILTANK': 'NO_ABILITY', 'BLISSEY': 'NO_ABILITY', 'RAICHU': guard}
        r = R(party, trainer, [('move', 0, E1), ('move', 0), ('move', 0)], abilities=ab, max_menus=4)
        dmg.append(r.hp(0, E1) - r.hp(3, E1))
    yield 'Friend Guard two slots away (E3) cuts the damage E1 takes by a quarter', \
        dmg[1] and 0.70 <= dmg[0] / dmg[1] <= 0.80, str(dmg)


# ---------------------------------------------------------------- the AI (slice C)

NO = 'NO_ABILITY'
AB = lambda *names, **more: {**{n: NO for n in names}, **more}
AI = dict(cls='COOLTRAINERM', fixed=True)
WAIT = [('move', 0)] * 30


@case
def triples_ai_third_foe(R):
    # only P3, the foe farthest from E1, can be knocked out; the others then leave it be
    r = R([('SNORLAX', 100, None, ['SPLASH'])] * 3, [(30, 'RATICATE', None, ['TACKLE'])] * 3, WAIT, hp={2: 1},
          abilities=AB('SNORLAX', 'RATICATE'), max_menus=1, **AI)
    got = [r.ai(0, s) for s in (E1, E2, E3)]
    yield 'E1 aims at P3, which it can knock out', got[0] == (0, P3), str(got)
    yield 'E2 and E3 leave P3 be', got[1][1] in (P1, P2) and got[2][1] in (P1, P2), str(got)


@case
def triples_ai_immune(R):
    bird = ('PIDGEOT', 100, None, ['SPLASH'])
    for spot in range(3):
        party = [bird] * 3
        party[spot] = ('SNORLAX', 100, None, ['SPLASH'])
        r = R(party, [(30, 'MAROWAK', None, ['BONE_CLUB'])] * 3, WAIT, abilities=AB('PIDGEOT', 'SNORLAX', 'MAROWAK'),
              max_menus=1, **AI)
        got = [r.ai(0, s) for s in (E1, E2, E3)]
        yield f'every Ground move goes to the one foe on the ground (P{spot + 1})', got == [(0, P1 + spot)] * 3, str(got)


@case
def triples_ai_focus(R):
    # E1 and E2 can only hurt P2 (Bone Club, beside two Flying foes); E3's Tackle can hit anyone
    bird = ('PIDGEOT', 60, None, ['SPLASH'])
    party = [bird, ('SNORLAX', 60, None, ['SPLASH']), bird]
    ab = AB('PIDGEOT', 'SNORLAX', 'MAROWAK', 'RATICATE')
    foes = lambda lv: [(30, 'MAROWAK', None, ['BONE_CLUB']), (30, 'MAROWAK', None, ['BONE_CLUB']), (lv, 'RATICATE', None, ['TACKLE'])]
    r = R(party, foes(30)[:2] + [(30, 'RATICATE', None, ['SPLASH'])], WAIT, abilities=ab, max_menus=4, **AI)
    bone = (r.hp(0, P2) - r.hp(3, P2)) // 2
    yield 'Bone Club measured (two hits)', 'missed' not in r.log(3) and bone > 8, f'{bone} {r.log(3)}'
    for lv in (30, 31, 32, 33):
        r = R(party, foes(lv), WAIT, hp={1: 2 * bone + 6}, abilities=ab, max_menus=1, **AI)
        got = [r.ai(0, s) for s in (E1, E2, E3)]
        yield f'two attacks leave P2 standing: E3 (level {lv}) joins in', \
            got == [(0, P2)] * 3 and r.g.rd('wDoublesAIDoomed') == 1 << P2, f'{got} {r.g.rd("wDoublesAIPlan", 3)}'
    for lv in (30, 31, 32, 33):
        r = R(party, foes(lv), WAIT, hp={1: 2 * bone - 6}, abilities=ab, max_menus=1, **AI)
        got = [r.ai(0, s) for s in (E1, E2, E3)]
        yield f'two attacks knock P2 out: E3 (level {lv}) picks another foe', got[:2] == [(0, P2)] * 2 and got[2][1] in (P1, P3), str(got)


@case
def triples_ai_ally_hits(R):
    party = [('SNORLAX', 60, None, ['SPLASH'])] * 3
    golem = (40, 'GOLEM', None, ['EARTHQUAKE', 'ROCK_SLIDE'])
    bird, egg = (40, 'PIDGEOT', None, ['SPLASH']), (40, 'CHANSEY', None, ['SPLASH'])
    guard = (40, 'CHANSEY', None, ['PROTECT'])
    ab = AB('GOLEM', 'SNORLAX', 'PIDGEOT', 'CHANSEY')
    for what, trainer, slot, want in (
            ('the far ally (E3) would be hurt: Rock Slide', [golem, bird, egg], E1, 1),
            ('the near ally (E2) would be hurt: Rock Slide', [golem, egg, bird], E1, 1),
            ('E3\'s first ally (E1) would be hurt: Rock Slide', [egg, bird, golem], E3, 1),
            ('no ally would be hurt: Earthquake', [golem, bird, bird], E1, 0),
            ('both allies have chosen Protect: Earthquake', [guard, guard, golem], E3, 0)):
        r = R(party, trainer, WAIT, abilities=ab, max_menus=1, **AI)
        yield what, r.ai(0, slot)[0] == want, str(r.ai(0, slot))
    # Earthquake knocks Pikachu out: fine if both allies survive it
    party = [('SNORLAX', 60, None, ['SPLASH']), ('SNORLAX', 60, None, ['SPLASH']), ('PIKACHU', 10, None, ['SPLASH'])]
    quake = (30, 'GOLEM', None, ['EARTHQUAKE', 'SPLASH'])
    tank = (60, 'SNORLAX', None, ['SPLASH'])
    r = R(party, [quake, tank, tank], WAIT, abilities=AB('GOLEM', 'SNORLAX', 'PIKACHU'), max_menus=1, **AI)
    yield 'a knockout two slots away, both allies survive: Earthquake', r.ai(0, E1)[0] == 0, str(r.ai(0, E1))


@case
def triples_ai_spread_estimate(R):
    # the AI's knockout estimate for a spread move: 65% of its damage with three targets
    party = [('SNORLAX', 60, None, ['SPLASH'])] * 3
    trainer = [(40, 'MAGIKARP', None, ['SPLASH']), (40, 'MAGIKARP', None, ['SPLASH']), (40, 'GOLEM', None, ['ROCK_SLIDE'])]
    ab = AB('SNORLAX', 'MAGIKARP', 'GOLEM')
    r = R(party, trainer, WAIT, abilities=ab, max_menus=4, **AI)
    dmg = r.hp(0, P3) - r.hp(3, P3)
    yield 'Rock Slide measured', dmg > 8, f'{dmg} {r.log(3)}'
    for hp, want in ((dmg, True), (dmg * 13 // 10, False)):
        r = R(party, trainer, WAIT, hp={2: hp}, abilities=ab, max_menus=1, **AI)
        kos = r.g.rd('wDoublesAIKOs')  # E3 chose last; foe A is the one facing it, P3
        yield f'damage {dmg}, {hp} HP: {"a" if want else "no"} knockout', bool(kos & 1) == want, f'{kos:08b}'


@case
def triples_ai_heal_pulse(R):
    party = [('SNORLAX', 60, None, ['SPLASH'])] * 3
    trainer = [(50, 'CHANSEY', None, ['HEAL_PULSE', 'SPLASH']), (50, 'SNORLAX', None, ['SPLASH']), (50, 'MUK', None, ['SPLASH'])]
    ab = AB('SNORLAX', 'CHANSEY', 'MUK')
    for e2, e3, want in ((45, 10, E3), (10, 45, E2), (100, 30, E3)):
        def first(g):
            s = ts.hook(g)
            for slot, pc in ((E2, e2), (E3, e3)):
                s.set_hp(slot, s.max_hp(slot) * pc // 100)
        r = R(party, trainer, WAIT, abilities=ab, first=first, max_menus=7, **AI)
        low = r.hp(3, want)
        yield f'allies at {e2}% and {e3}%: Heal Pulse for E{want - E1 + 1}', r.ai(3, E1) == (0, want), str(r.ai(3, E1))
        yield 'and it was healed', r.hp(6, want) > low, f'{low} -> {r.hp(6, want)} {r.log(6)}'


@case
def triples_ai_helping_hand(R):
    party = [('SNORLAX', 90, None, ['SPLASH'])] * 3
    helper, fish = (50, 'TOGEKISS', None, ['HELPING_HAND', 'SPLASH']), (50, 'MAGIKARP', None, ['SPLASH'])
    champ = (50, 'MACHAMP', None, ['CROSS_CHOP'])
    ab = AB('SNORLAX', 'TOGEKISS', 'MAGIKARP', 'MACHAMP')
    for trainer, slot, want in (([helper, fish, champ], E1, E3), ([helper, champ, fish], E1, E2), ([champ, fish, helper], E3, E1)):
        r = R(party, trainer, WAIT, abilities=ab, max_menus=4, **AI)
        yield f'E{slot - E1 + 1} helps the ally that attacks (E{want - E1 + 1})', r.ai(0, slot) == (0, want), str(r.ai(0, slot))
        yield 'and the move works', 'is ready to help' in r.log(3), r.log(3)


@case
def triples_ai_guarded(R):
    # P3 protects on turn 1; from turn 3 (it didn't on turn 2) nobody aims at it
    party = [('SNORLAX', 100, None, ['SPLASH'])] * 2 + [('SNORLAX', 100, None, ['SPLASH', 'PROTECT'])]
    r = R(party, [(30, 'RATICATE', None, ['TACKLE'])] * 3, [('move', 0), ('move', 0), ('move', 1)] + WAIT,
          abilities=AB('SNORLAX', 'RATICATE'), max_menus=16, **AI)
    got = [r.ai(i, s)[1] for i in (6, 9, 12, 15) for s in (E1, E2, E3)]
    yield 'no attack at the foe that may Protect', all(t in (P1, P2) for t in got), str(got)
    yield 'both others are attacked', set(got) == {P1, P2}, str(got)


@case
def triples_ai_two_left(R):
    # one foe, then one ally: the AI with slots empty, to the end of the battle
    r = R([('TYRANITAR', 60, None, ['CRUNCH'])], EVEN[:3], [], cls='COOLTRAINERM')
    yield 'every enemy aims at the only foe', all(r.ai(0, s)[1] == P1 for s in (E1, E2, E3)), str([r.ai(0, s) for s in (E1, E2, E3)])
    yield 'the battle ends', r.result() is not None and r.error is None, f'{r.result()} {r.error}'


def main():
    rom, sym, state = sys.argv[1:4]
    names = sys.argv[4:] or list(CASES)
    R = lambda *a, **k: Run(rom, sym, state, *a, **k)
    passed = total = 0
    for name in names:
        try:
            for what, ok, *info in CASES[name](R):
                total += 1
                passed += bool(ok)
                print(('PASS ' if ok else 'FAIL ') + f'{name}: {what}' + (f'  [{info[0]}]' if info and not ok else ''), flush=True)
        except Exception as e:
            total += 1
            print(f'FAIL {name}: {e!r}'[:300], flush=True)
    print(f'{passed}/{total} passed')
    sys.exit(0 if passed == total else 1)


if __name__ == '__main__':
    main()
