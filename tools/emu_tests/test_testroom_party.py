"""The Test Room's random party NPC (specials TestroomOfferMons and TestroomPickMon).

    python3 test_testroom_party.py ROM SYM STATE

- npc: with one Pokemon in the party, the NPC's script (yes) opens the pick-one
  screen once per list, offering three different species from it at the scaled level; the
  party fills with the options chosen: a starter, then one each from Kanto, Johto,
  Hoenn and the single-stage list (the alt form goes to the PC).
- offer: with five starters in the party, no starter offer includes one of them.
- reach: 400 draws (or 20 per entry) from each list reach every entry (the old script could never
  give the last entry of most lists).
- repeat: with five starters in the party, 60 draws from the starter list never
  give one of them.
"""
import re
import sys
from battle_test import Game

ROM, SYM, STATE = sys.argv[1:4]
results = []
REPO = '/root/cse_pc' if len(sys.argv) < 5 else sys.argv[4]


def check(name, ok, info=''):
    results.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def read_lists():
    """{list label: [species names]} from engine/events/testroom_party.asm."""
    lists, cur = {}, None
    for line in open(f'{REPO}/engine/events/testroom_party.asm', encoding='utf-8'):
        m = re.match(r'^\.(\w+):', line)
        if m:
            cur = m.group(1)
            lists[cur] = []
            continue
        m = re.match(r'\s+dw\s+([A-Z0-9_, ]+)$', line.rstrip())
        if cur and m:
            lists[cur] += [x.strip() for x in m.group(1).split(',')]
    return lists


LISTS = read_lists()
ORDER = ['Starters', 'Babies', 'Kanto', 'Johto', 'Hoenn', 'SingleStage', 'AltForms']


def species_index(g, mon_id):
    b = g.rd(f'wPokemonIndexTableEntries+{(mon_id - 1) * 2}', 2)
    return b[0] | b[1] << 8


def special_cmd(g, name):
    _, a = g.sym[name + 'Special']
    _, base = g.sym['SpecialsPointers']
    return f'\tdb special_command\n\tdw {(a - base) // 3}'


def wait(g, n=60):
    g.frames(n)


def gift_level(g):
    """GetGiftLevel with the level cap at 40 (set below)"""
    return 40 - g.const('GIFT_CAP_GAP')


def party_indexes(g):
    n = g.rd('wPartyCount')
    return [species_index(g, i) for i in g.rd('wPartySpecies', n)]


# npc: the real map script through farscall; each list opens the pick-one screen
# with three different species from it; the player takes a different option each time
g = Game(ROM, SYM, STATE)
g.seed()
g.set_party([('MEW', 30, None, ['TACKLE'])], ())
bank, addr = g.sym['TestroomGenerateTeamScript']
g.wr('wLevelCap', 40)
g.run_script(f'\tsetevent EVENT_LEVELCAPS_ENABLED\n\tsetevent EVENT_GOT_A_POKEMON\n\tdb farscall_command\n\tdb {bank}\n\tdw {addr}\n\tend')
g.frames(60)
g.press('A', after=30)   # past the question
g.frames(30)
g.press('A', after=30)   # Yes
offers, chosen = [], []
for _ in range(120):
    g.frames(20)
    if 'A: Choose' in g.screen_text():
        g.frames(40)   # the screen finishes drawing before it reads the buttons
        n = g.rd('wPickCount')
        offer = [species_index(g, i) for i in g.rd('wPickIDs', n)]
        levels = list(g.rd('wPickParams', n))
        pick = len(offers) % n
        for _ in range(pick):
            g.press('R', after=20)
        offers.append((offer, levels, g.rd('wPickFlags')))
        chosen.append(offer[pick])
        g.press('A', after=40)   # choose
        g.press('A', after=60)   # Yes
        continue
    g.press('B', after=10)   # past each text, No to each nickname
g.frames(200)
idx = party_indexes(g)
names = {g.const16(s): s for lab in ORDER for s in LISTS[lab]}
got = [names.get(i, i) for i in idx]
want_lists = ['Starters', 'Kanto', 'Johto', 'Hoenn', 'SingleStage', 'AltForms']
check('npc: six pick screens, one per list', len(offers) == 6, len(offers))
check('npc: each offers three different species from its list',
      all(len(o) == 3 and len(set(o)) == 3 and all(names.get(i) in LISTS[lab] for i in o)
          for (o, _, _), lab in zip(offers, want_lists)),
      [[names.get(i, i) for i in o] for o, _, _ in offers])
check('npc: offered at the scaled level, no cancel', all(l == [gift_level(g)] * 3 and f & 1 for _, l, f in offers),
      [(l, f) for _, l, f in offers])
ok = len(idx) == 6 and all(got[k + 1] in LISTS[lab] for k, lab in enumerate(want_lists[:5]))
check('npc: party filled from starter, Kanto, Johto, Hoenn, single-stage lists', ok, got)
check('npc: each is the option chosen (first, second, third...)', idx[1:] == chosen[:5],
      (got, [names.get(i, i) for i in chosen]))
mon1 = g.sym['wPartyMon1'][1]
size = g.sym['wPartyMon2'][1] - mon1
levels = [g.rd(f'wPartyMon1Level+{k * size}') for k in range(1, 6)]
check('npc: new Pokemon are at the scaled level', levels == [gift_level(g)] * 5, (levels, gift_level(g)))

# npc before the player has a starter (EVENT_GOT_A_POKEMON clear): offered and given at level 5
g = Game(ROM, SYM, STATE)
g.seed()
g.set_party([('MEW', 30, None, ['TACKLE'])], ())
g.wr('wLevelCap', 40)
g.run_script(f'\tsetevent EVENT_LEVELCAPS_ENABLED\n\tclearevent EVENT_GOT_A_POKEMON\n\tdb farscall_command\n\tdb {bank}\n\tdw {addr}\n\tend')
g.frames(60)
g.press('A', after=30)
g.frames(30)
g.press('A', after=30)
low_offers = []
for _ in range(120):
    g.frames(20)
    if 'A: Choose' in g.screen_text():
        g.frames(40)
        low_offers.append(list(g.rd('wPickParams', g.rd('wPickCount'))))
        g.press('A', after=40)
        g.press('A', after=60)
        continue
    g.press('B', after=10)
g.frames(200)
low = g.const('TESTROOM_NO_STARTER_LEVEL')
levels = [g.rd(f'wPartyMon1Level+{k * size}') for k in range(1, g.rd('wPartyCount'))]
check('npc, no starter yet: six pick screens, all offered at level 5',
      low == 5 and len(low_offers) == 6 and all(l == [low] * 3 for l in low_offers), low_offers)
check('npc, no starter yet: the new Pokemon are at level 5', len(levels) == 5 and levels == [low] * 5, levels)
check('npc, no starter yet: the starter flag stays clear', not g.rd('wScriptRunning') and
      not (g.rd(f"wEventFlags+{g.const16('EVENT_GOT_A_POKEMON') // 8}") >> (g.const16('EVENT_GOT_A_POKEMON') % 8) & 1))

# offer: nothing already in the party is offered (five starters in the party,
# 12 starter offers through TestroomOfferMons, each read from the pick screen)
g = Game(ROM, SYM, STATE)
g.seed(0x5151)
have = ['CHARMANDER', 'SQUIRTLE', 'BULBASAUR', 'PIKACHU', 'EEVEE']
g.set_party([(s, 5, None, ['TACKLE']) for s in have], ())
have_idx = {g.const16(s) for s in have}
bad, dup = set(), 0
for _ in range(12):
    g.run_script(f'\tsetval 0\n{special_cmd(g, "TestroomOfferMons")}\n\tend')
    for _ in range(30):
        g.frames(10)
        if 'A: Choose' in g.screen_text():
            g.frames(40)
            break
    o = [species_index(g, i) for i in g.rd('wPickIDs', g.rd('wPickCount'))]
    bad |= {names.get(i, i) for i in o if i in have_idx}
    dup += len(o) != 3 or len(set(o)) != 3
    g.press('A', after=40)
    g.press('A', after=120)
    g.frames(60)
check('offer: no starter already in the party is offered, three different each time',
      not bad and not dup, (sorted(bad), dup))

# reach: every entry of every list can come up (12 draws per script, kept in
# the string buffers by writemem)
g = Game(ROM, SYM, STATE)
g.seed(0x1234)
g.set_party([('MEW', 30, None, ['TACKLE'])], ())
DRAWS = 12
buf = g.sym['wStringBuffer1'][1]
for li, lab in enumerate(ORDER):
    want = {g.const16(s) for s in LISTS[lab]}
    seen = set()
    for _ in range(max(400, 20 * len(want)) // DRAWS):
        body = []
        for k in range(DRAWS):
            body += [f'\tsetval {li}', special_cmd(g, 'TestroomPickMon'), f'\twritemem ${buf + k:04X}']
        g.run_script('\n'.join(body + ['\tend']))
        g.frames(40)
        # an ID drawn early in a batch can be recycled by the index table before
        # the batch is read (its entry reads 0): such draws are skipped
        seen |= {species_index(g, i) for i in g.rd("wStringBuffer1", DRAWS)} - {0}
    check(f'reach: {lab} draws all {len(want)} entries, nothing else', seen == want,
          f'missing {sorted(names.get(i, i) for i in want - seen)} extra {sorted(seen - want)}')

# repeat: species already in the party are skipped
g = Game(ROM, SYM, STATE)
g.seed(0x4321)
have = ['CHARMANDER', 'SQUIRTLE', 'BULBASAUR', 'PIKACHU', 'EEVEE']
g.set_party([(s, 5, None, ['TACKLE']) for s in have], ())
bad = set()
have_idx = {g.const16(s) for s in have}
for _ in range(60):
    g.run_script(f'\tsetval 0\n{special_cmd(g, "TestroomPickMon")}\n\tend')
    g.frames(12)
    i = species_index(g, g.rd('wScriptVar'))
    if i in have_idx:
        bad.add(names.get(i, i))
check('repeat: no starter already in the party is drawn', not bad, sorted(bad))

print(f'{sum(results)}/{len(results)} passed')
