"""The Test Room's random party NPC (special TestroomPickMon).

    python3 test_testroom_party.py ROM SYM STATE

- npc: with one Pokemon in the party, the NPC's script (yes) fills the party:
  a starter, then one each from Kanto, Johto, Hoenn and the single-stage list,
  all level 5, each from its list.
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
import os
REPO = os.environ.get('CSE', os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))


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


def party_indexes(g):
    n = g.rd('wPartyCount')
    return [species_index(g, i) for i in g.rd('wPartySpecies', n)]


# npc: the real map script through farscall
g = Game(ROM, SYM, STATE)
g.seed()
g.set_party([('MEW', 30, None, ['TACKLE'])], ())
bank, addr = g.sym['TestroomGenerateTeamScript']
g.run_script(f'\tdb farscall_command\n\tdb {bank}\n\tdw {addr}\n\tend')
g.frames(60)
g.press('A', after=30)   # past the question
g.frames(30)
g.press('A', after=30)   # Yes
for _ in range(80):      # B: past each text, No to each nickname
    g.frames(20)
    g.press('B', after=10)
g.frames(200)
idx = party_indexes(g)
names = {g.const16(s): s for lab in ORDER for s in LISTS[lab]}
got = [names.get(i, i) for i in idx]
want_lists = ['Starters', 'Kanto', 'Johto', 'Hoenn', 'SingleStage']
ok = len(idx) == 6 and all(got[k + 1] in LISTS[lab] for k, lab in enumerate(want_lists))
check('npc: party filled from starter, Kanto, Johto, Hoenn, single-stage lists', ok, got)
mon1 = g.sym['wPartyMon1'][1]
size = g.sym['wPartyMon2'][1] - mon1
levels = [g.rd(f'wPartyMon1Level+{k * size}') for k in range(1, 6)]
check('npc: new Pokemon are level 5', levels == [5] * 5, levels)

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
