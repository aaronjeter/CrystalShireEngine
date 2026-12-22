"""The support move tutor in the Mauville Challenge Hall (10, 12): Helping Hand, Trick Room,
Tailwind and Coaching for 8000 each.

    python3 test_support_tutor.py ROM SYM STATE

Talks to the tutor in the hall and goes through the menus with buttons: each move on a species
that has it by tutor only, one that learns it by level (early), a legendary and a species left
out on purpose, too little money, Cancel and No. SHOTS=DIR saves pictures of the first lesson.
"""
import os, sys
from battle_test import Game
from gb import LIB
from harness import warp_script

ROM, SYM, STATE = sys.argv[1:4]
PRICE = 8000
ROW = {'HELPING_HAND': 0, 'TRICK_ROOM': 1, 'TAILWIND': 2, 'COACHING': 3, None: 4}
results = []


def check(name, ok, info=''):
    results.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def moves(g):
    out = []
    for i in g.rd('wPartyMon1Moves', 4):
        v = g.rd16(f'wMoveIndexTableEntries+{(i - 1) * 2}') if i else 0
        out.append((v & 0xff) << 8 | v >> 8)
    return [m for m in out if m]


def money(g):
    return int.from_bytes(bytes(g.rd('wMoney', 3)), 'big')


def talk(species, level, move, cash=10000, yes=True, shots=None):
    """Returns (moves known, money, the player can walk again)."""
    g = Game(ROM, SYM, STATE)
    g.seed()
    g.set_party([(species, level, None, ['TACKLE'])], ())
    for i, b in enumerate(cash.to_bytes(3, 'big')):
        g.wr(f'wMoney+{i}', [b])
    g.run_script(warp_script('MAUVILLE_CHALLENGE_HALL', 9, 12))
    g.frames(150)
    n = [0]
    if shots:
        LIB.GB_set_rendering_disabled(g.gb, False)

    def shot():
        if shots:
            n[0] += 1
            g.shot(f'{shots}/tutor_{n[0]:02d}.png')

    g.press('R', after=30)
    shot()
    g.press('A', after=90)
    shot()
    for _ in range(3):  # to the question
        g.press('A', after=90)
    shot()
    g.press('A' if yes else 'B', after=90)
    shot()
    if yes and cash >= PRICE:
        for _ in range(ROW[move]):
            g.press('D', after=12)
        shot()
        g.press('A', after=150)
        shot()
        if move:
            g.press('A', after=150)  # the party's first Pokemon
            shot()
            for _ in range(5):  # texts; B also leaves the party menu after a refusal
                g.press('B', after=90)
                shot()
    for _ in range(4):
        g.press('B', after=60)
    x = g.rd('wXCoord')
    for _ in range(8):  # (a press under 6 frames may only turn the player)
        g.press('L', hold=8, after=30)
        if g.rd('wXCoord') != x:
            break
    return moves(g), money(g), g.rd('wXCoord') != x


def lesson(species, level, move, learns):
    g = Game(ROM, SYM, STATE)
    want = [g.const16('TACKLE')] + ([g.const16(move)] if learns else [])
    mv, cash, walks = talk(species, level, move, shots=os.environ.get('SHOTS') if not results else None)
    check(f'{species} {"learns" if learns else "cannot learn"} {move}',
          mv == want and cash == (10000 - PRICE if learns else 10000) and walks, f'{mv} {cash} {walks}')


CASES = [
    ('SNORLAX', 30, 'HELPING_HAND', True), ('EEVEE', 10, 'HELPING_HAND', True),
    ('RAIKOU', 50, 'HELPING_HAND', False), ('PIDGEY', 10, 'HELPING_HAND', False),
    ('ALAKAZAM', 30, 'TRICK_ROOM', True), ('SLOWPOKE', 10, 'TRICK_ROOM', True),
    ('MEWTWO', 70, 'TRICK_ROOM', False), ('GOLDUCK', 40, 'TRICK_ROOM', False),
    ('VENOMOTH', 40, 'TAILWIND', True), ('TAILLOW', 10, 'TAILWIND', True),
    ('DRAGONITE', 60, 'TAILWIND', False), ('SCIZOR', 40, 'TAILWIND', False),
    ('BRELOOM', 30, 'COACHING', True), ('MACHOP', 10, 'COACHING', True),
    ('SNORLAX', 30, 'COACHING', False),
    ('MEW', 30, 'HELPING_HAND', True), ('MEW', 30, 'TRICK_ROOM', True),  # (Mew learns every move)
    ('MEW', 30, 'TAILWIND', True), ('MEW', 30, 'COACHING', True),
]
for c in CASES:
    lesson(*c)
tackle = [Game(ROM, SYM, STATE).const16('TACKLE')]
check('too little money: refused', talk('SNORLAX', 30, 'HELPING_HAND', cash=7999) == (tackle, 7999, True))
check('Cancel: nothing happens', talk('SNORLAX', 30, None) == (tackle, 10000, True))
check('No: nothing happens', talk('SNORLAX', 30, None, yes=False) == (tackle, 10000, True))
print(f'{sum(results)}/{len(results)} passed')
sys.exit(0 if all(results) else 1)
