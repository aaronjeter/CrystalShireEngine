"""Real trainers' parties as triple battles (step 8 of triples and raids).

    python3 test_triples_trainers.py ROM.gbc ROM.sym STATE [CLASS:PARTY[:hard] ...]   (JOBS=n)

Any party with three Pokemon can be tried as a triple battle without changing the game's data:
its TRIPLES flag is set in the ROM's copy. Without names: a set that covers trainer items,
every switch tier, boss bars (boss_mon), Hard teams, SCALED and random parties. The player's
party changes from battle to battle and its moves are random. Each battle must run to its end
(won or lost) with every battler agreeing with its party struct at every menu, no Pokemon out
twice, and three enemies out whenever three can battle.
"""
import os
import random
import re
import sys
from multiprocessing import Pool

import battle_test as bt
import test_doubles as td

PARTIES = [
    [('TYRANITAR', ['ROCK_SLIDE', 'CRUNCH', 'EARTHQUAKE', 'PROTECT']), ('STARMIE', ['SURF', 'PSYCHIC_M', 'ICE_BEAM', 'RECOVER']),
     ('ZAPDOS', ['DISCHARGE', 'DRILL_PECK', 'THUNDER_WAVE', 'AGILITY']), ('SNORLAX', ['BODY_SLAM', 'CRUNCH', 'EARTHQUAKE', 'REST']),
     ('SCIZOR', ['BULLET_PUNCH', 'U_TURN', 'SWORDS_DANCE', 'STEEL_WING']), ('BLISSEY', ['HEAL_BELL', 'SEISMIC_TOSS', 'HELPING_HAND', 'SOFTBOILED'])],
    [('GYARADOS', ['WATERFALL', 'BITE', 'DRAGON_DANCE', 'THRASH']), ('GENGAR', ['SHADOW_BALL', 'SLUDGE_BOMB', 'HYPNOSIS', 'DESTINY_BOND']),
     ('CHARIZARD', ['HEAT_WAVE', 'FLAMETHROWER', 'WING_ATTACK', 'SUNNY_DAY']), ('MACHAMP', ['CROSS_CHOP', 'ROCK_SLIDE', 'KNOCK_OFF', 'FORESIGHT']),
     ('AMPHAROS', ['THUNDERBOLT', 'DISCHARGE', 'REFLECT', 'COTTON_SPORE']), ('WOBBUFFET', ['COUNTER', 'MIRROR_COAT', 'SAFEGUARD', 'DESTINY_BOND'])],
]


def groups():
    """class -> its place in TrainerGroups (constants/trainer_constants.asm)"""
    parties, cls = {}, None
    for line in open(f'{bt.CSE}/constants/trainer_constants.asm', encoding='latin-1'):
        m = re.match(r'\s*trainerclass (\w+)', line)
        if m:
            cls, i = m[1], 0
            continue
        m = re.match(r'\s*const (\w+)', line)
        if m and cls:
            i += 1
            parties.setdefault(cls, {})[m[1]] = i
    return parties


def make_triple(g, cls, index):
    """Set the TRIPLES flag of party `index` (1 up) of class `cls`; returns its flags before."""
    rom = g.rom()
    e = g.rom_addr('TrainerGroups') + 3 * (g.const(cls) - 1)
    at = rom[e] * 0x4000 + (rom[e + 1] | rom[e + 2] << 8) - 0x4000
    for _ in range(index - 1):
        at += 2 + (rom[at] | rom[at + 1] << 8)
    at += 2
    while rom[at] != 0x50:
        at += 1
    flags = rom[at + 1]
    g.poke_rom(at + 1, [flags & ~(1 << g.const('TRAINERTYPE_DOUBLE_F')) | 1 << g.const('TRAINERTYPE_TRIPLE_F')])
    return flags


def battle(job):
    rom, sym, state, name, seed = job
    cls, party, *mode = name.split(':')
    hard = 'hard' in mode
    rnd = random.Random(seed)
    try:
        g = bt.Game(rom, sym, state)
        g.rom_path = rom
        g.seed()
        g.clear_bag()
        level = rnd.choice((50, 60, 70))
        mons = PARTIES[seed % len(PARTIES)][:]
        rnd.shuffle(mons)
        g.set_party([(sp, level, None, mv) for sp, mv in mons], ())
        g.seed()
        flags = make_triple(g, cls, groups()[cls][party])
        g.wr('wBaseLevel', level - 12)
        g.wr('wHardMode', 0 if hard else 1)
        g.wr('wBadges', [0xff, 0xff if seed % 2 else 0])  # (scaled parties: the badge tiers)
        g.wr('wOptions', [0x01 | bt.SCENE_OFF])
        g.run_script(f'''TestScript:
	winlosstext .win, .loss
	loadtrainer {cls}, {party}
	startbattle
	end
.win
	text "WIN"
	done
.loss
	text "LOSS"
	done''')
        for _ in range(600):
            g.frames(2)
            if g.in_battle():
                break
        else:
            return name, ['the battle did not start'], '', {}
        actions = [('move', rnd.randrange(4)) for _ in range(400)]
        b = td.DoublesBattle(g, actions)
        error = None
        try:
            b.run()
        except Exception as e:
            error = repr(e)[:200]
    except Exception as e:
        return name, [f'{type(e).__name__}: {e}'[:300]], '', {}
    recs, v = b.records, td.View(g)
    problems = [error] if error else []
    if not recs or 'end' not in recs[-1]:
        problems.append('no end')
    problems += [str(p) for p in bt.check_slots(recs, rom, g.sym)]
    size = g.sym['wOTPartyMon2'][1] - g.sym['wOTPartyMon1'][1]
    off = g.sym['wOTPartyMon1HP'][1] - g.sym['wOTPartyMon1'][1]
    slots = (bt.SLOT_E1, bt.SLOT_E1 + 1, bt.SLOT_E1 + 2)
    log = ' | '.join(' | '.join(r.get('log') or []) for r in recs)
    stats = dict(level=level, flags=f'{flags:02x}', menus=len(recs), result=recs[-1].get('result') if recs else None,
                 withdrew=log.count('withdrew'), items=len(re.findall(r'used [A-Z][\w. ]* on ', log)), bars=log.count('still standing'))
    for i, r in enumerate(recs):
        if 'end' in r:
            continue
        out = [v.party_index(r, s) for s in slots if not v.empty(r, s)]
        if len(set(out)) != len(out):
            problems.append(f'menu {i}: a Pokemon is out twice {out}')
        if 'wOTPartyMons' in r:
            mons = r['wOTPartyMons']
            alive = sum(any(mons[k + off:k + off + 2]) for k in range(0, len(mons), size))
            if len(out) < min(3, alive) and v.areas(r)[0] == bt.SLOT_P1:
                problems.append(f'menu {i}: {len(out)} enemies out, {alive} can battle')
    return name, problems, log, stats




def default():
    """Every party with a boss_mon and every other DOUBLES one with three Pokemon or more, plus
    a share of the SCALED and random parties; every other one Hard if it has a Hard team."""
    cls = {p: c for c, ps in groups().items() for p in ps}
    text = open(f'{bt.CSE}/data/trainers/parties.asm', encoding='latin-1').read()
    out, scaled = [], []
    for m in re.finditer(r'^\tparty (\w+), "[^"]*"([^\n;]*).*?^\tend_party', text, re.M | re.S):
        body = m[0].split('\n\thard')[0]
        n = len(re.findall(r'^\tmon |^\twildcard ', body, re.M)) - len(re.findall(r'^\t+tier ', body, re.M))
        n += sum(int(x) for x in re.findall(r'random_mons (\d+)', body))
        if n < 3 or m[1] not in cls or 'TRIPLES' in m[2]:
            continue
        name = f'{cls[m[1]]}:{m[1]}'
        if 'boss_mon' in m[0] or 'DOUBLES' in m[2]:
            out.append(name + (':hard' if '\n\thard' in m[0] and len(out) % 2 else ''))
        elif 'SCALED' in m[2] or 'random_mons' in m[0]:
            scaled.append(name)
    return out + scaled[::max(1, len(scaled) // 12)]


def main():
    rom, sym, state = sys.argv[1:4]
    names = sys.argv[4:] or default()
    jobs = [(rom, sym, state, n, i + int(os.environ.get('SEED', 0))) for i, n in enumerate(names)]
    ok = 0
    with Pool(int(os.environ.get('JOBS', os.cpu_count() or 2))) as p:
        for name, problems, log, stats in p.imap_unordered(battle, jobs):
            ok += not problems
            print(('PASS ' if not problems else 'FAIL ') + name, stats, flush=True)
            for x in problems[:6]:
                print('     ', x[:400])
            if os.environ.get('SHOW'):
                print(log)
    print(f'{ok}/{len(jobs)} passed')
    sys.exit(0 if ok == len(jobs) else 1)


if __name__ == '__main__':
    main()
