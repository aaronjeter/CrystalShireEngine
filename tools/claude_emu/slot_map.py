"""Bring doubles records from a build with six battler slots (0-2, 4-6) into the layout of a
build with four (0-3), so the two can be compared:

    slot_map.py OLD.json OLD.sym NEW.json NEW.sym NEW.gbc OUT_DIR
    battle_test.py compare OUT_DIR/old.json OUT_DIR/new.json OLD.sym

Slot numbers and slot masks are translated, wBattlerSlots is cut to P1, P2, E1, E2, and the
wDoubleBattle region is rebuilt label by label. Bytes that can't be compared are zeroed in both
files: the turn-order keys (they share the screen's scratch bytes now), that scratch union,
wDoublesRoutines, wDoublesTemp, wTurnStartMons and the AI's scores and flags (laid out by foe
since the AI weighs three).
"""
import json, sys
from gb import Sym
from battle_test import swap_layout

SLOT = {0: 0, 1: 1, 4: 2, 5: 3}
SLOT_LABELS = {'wAreaSlots', 'wDoublesSpeedOrder'}
MASK_LABELS = {'wEmptyBattlerSlots', 'wPlayerBattlerLinks', 'wEnemyBattlerLinks', 'wPlayerFutureSightTarget',
               'wEnemyFutureSightTarget', 'wDoublesActed', 'wDoublesNewMons', 'wDoublesShown'}
IGNORE = [('wDoublesOrderKeys', 'wDoublesSpeedOrder'), ('wDoublesScratch', 'wDoublesAnimMap'),
          ('wDoublesRoutines', 'wDoublesTemp'), ('wDoublesTemp', 'wDoublesSpread'),
          ('wTurnStartMons', 'wKnockedOffMons'), ('wDoublesAIScores', 'wKnockedOffMons')]
BY_SLOT = {'wDoublesActions': [0, 1, 4, 5]}


def mask(v):
    return (v & 3) | (v >> 4 & 3) << 2


def main():
    old_json, old_sym, new_json, new_sym, new_rom, out = sys.argv[1:7]
    old, new = json.load(open(old_json)), json.load(open(new_json))
    osym, nsym = Sym(old_sym), Sym(new_sym)
    A = lambda s, n: s[n][1]
    start, end = A(osym, 'wDoubleBattle'), A(osym, 'wBattleStateEnd')
    labels = sorted((a, n) for n, (b, a) in osym.d.items()
                    if start <= a < end and '.' not in n and b in (0, 1) and not n.startswith('wSAI'))
    ignored = set()
    for a, b in IGNORE:
        ignored |= set(range(A(osym, a) - start, A(osym, b) - start))
    plan = []  # per old offset: (new offset, kind)
    for j in range(end - start):
        a, name = max((a, n) for a, n in labels if a <= start + j)
        off = start + j - a
        if j in ignored:
            plan.append(None)
            continue
        noff = BY_SLOT[name][off] if name in BY_SLOT else off
        kind = 'slot' if name in SLOT_LABELS else 'mask' if name in MASK_LABELS else 'swap' if name == 'wPartyMonSwap' else None
        plan.append((A(nsym, name) + noff - A(nsym, 'wDoubleBattle'), kind))
    by, size = swap_layout(new_rom, nsym)
    key = lambda n: max(k for k in by if k <= A(nsym, n))
    link0 = by[key('wPlayerBattlerLinks')] + A(nsym, 'wPlayerBattlerLinks') - key('wPlayerBattlerLinks')
    nlinks = A(nsym, 'wEnemyBattlerLinks') - A(nsym, 'wPlayerBattlerLinks')
    fs = by[key('wPlayerFutureSightTarget')] + A(nsym, 'wPlayerFutureSightTarget') - key('wPlayerFutureSightTarget')
    mask_offs = list(range(link0, link0 + nlinks)) + [fs]

    def conv(v, kind):
        if kind == 'slot':
            return SLOT.get(v, v)
        if kind == 'mask':
            return mask(v)
        if kind == 'swap':
            return v & 0x80 | SLOT.get(v & 7, v & 7)
        return v

    for recs in new.values():
        for x in recs:
            if 'wDoubleBattle' in x:
                d = x['wDoubleBattle']
                x['wDoubleBattle'] = [0 if p is None else conv(d[p[0]], p[1]) for p in plan]
            if 'wBattlerSlots' in x:
                s, o = x['wBattlerSlots'], []
                for blk in (0, 1, 3, 4):
                    b = s[blk * size:(blk + 1) * size]
                    for m in mask_offs:
                        b[m] = mask(b[m])
                    o += b
                x['wBattlerSlots'] = o
    for recs in old.values():
        for x in recs:
            if 'wDoubleBattle' in x:
                x['wDoubleBattle'] = [0 if p is None else v for v, p in zip(x['wDoubleBattle'], plan)]
    json.dump(old, open(f'{out}/old.json', 'w'))
    json.dump(new, open(f'{out}/new.json', 'w'))


if __name__ == '__main__':
    main()
