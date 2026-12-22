"""Recruits (the recruit macro; engine/events/recruit.asm) through the test room's
five at row 9 (their flags are EVENT_TEMPORARY_UNTIL_MAP_RELOAD_4-8):
  (2, 9)  Pichu, level 10, RECRUIT_ITEM Oran Berry
  (4, 9)  Growlithe, level 0 (scaled), RECRUIT_TYPE Fire
  (6, 9)  Dratini, level 0, RECRUIT_LINE Dratini
  (8, 9)  Machop, level 0, RECRUIT_BATTLE
  (10, 9) Bulbasaur, level 5, RECRUIT_ASK, holding an Oran Berry, named "Bulby" (OT "Felix")
and two with no object, run directly with LAST_TALKED
set to Pichu's object:
  Testroom_RecruitEevee  Eevee, level 0, RECRUIT_BADGES 2 (flag 1)
  Testroom_RecruitAbra   Abra, level 0, RECRUIT_EVENT EVENT_BEAT_FALKNER, with its portrait (flag 2)
Also givepoke at level 0 (scaled), and the macro's argument check.

usage: test_recruit.py ROM SYM STATE
"""
import shutil
import subprocess
import sys
import tempfile
from battle_test import Game, Battle, CSE, RGB
from test_facility import check, RESULTS

ROM, SYM, STATE = sys.argv[1:4]
X = {'PICHU': 2, 'GROWLITHE': 4, 'DRATINI': 6, 'MACHOP': 8, 'BULBASAUR': 10}  # all at y 9
FLAG = {'PICHU': 4, 'GROWLITHE': 5, 'DRATINI': 6, 'MACHOP': 7, 'BULBASAUR': 8}


def species_index(g, mon_id):
    b = g.rd(f'wPokemonIndexTableEntries+{(mon_id - 1) * 2}', 2)
    return b[0] | b[1] << 8


def party(g):
    n = g.rd('wPartyCount')
    ids = g.rd('wPartySpecies', n) if n > 1 else [g.rd('wPartySpecies')] if n else []
    return [species_index(g, i) for i in ids]


def mon(g, k, field):
    size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    return g.rd(f'wPartyMon1{field}+{k * size}')


def nickname(g, k):
    from harness import CHARS
    b = g.rd(f'wPartyMonNicknames+{k * 11}', 11)
    return ''.join(CHARS.get(c, '?') for c in b[:b.index(0x50)] if c != 0x50) if 0x50 in b else b


def ot(g, k):
    from harness import CHARS
    b = g.rd(f'wPartyMonOTs+{k * 11}', 11)
    return ''.join(CHARS.get(c, '?') for c in b[:b.index(0x50)]) if 0x50 in b else b


def flag_set(g, n):
    e = g.const16(f'EVENT_TEMPORARY_UNTIL_MAP_RELOAD_{n}')
    return bool(g.rd(f'wEventFlags+{e // 8}') >> (e % 8) & 1)


def text(g):
    return ' '.join(' '.join(g.screen_text().split('\n')[12:18]).split())


def wait(g, words, n=60):
    for _ in range(n):
        g.frames(10)
        if words in g.screen_text():
            return True
    return False


def start(mons=(('MEW', 30, None, ['TACKLE']),)):
    g = Game(ROM, SYM, STATE)
    g.seed()
    g.set_party(list(mons), ())
    g.clear_bag()
    return g


def go(g, name):
    """Stand below the recruit, facing it."""
    g.run_script(f'\twarp TESTROOM, {X[name]}, 10\n\tend')
    g.frames(240)
    g.press('U', hold=2, after=30)


def talk(g, press=True):
    """A (unless press is False: the script is already running), then through its text: ('choices', the text seen) once the choices are up, or
    ('text', the text seen) when the script ends without them (a hint)."""
    if press:
        g.press('A', hold=2, after=60)
    seen = []
    for i in range(80):
        g.frames(10)
        s = g.screen_text()
        t = text(g)
        if t and (not seen or seen[-1] != t):
            seen.append(t)
        if 'Leave it' in s or 'Not now' in s or 'later' in s:
            g.frames(20)
            return 'choices', ' '.join(seen)
        if not g.rd('wScriptRunning'):
            return 'text', ' '.join(seen)
        if i % 5 == 4:
            g.press('A', hold=2, after=10)   # the next line or page; at the end, closes a hint
    return 'stuck', ' '.join(seen)


def item_index(g, item_id):
    b = g.rd(f'wItemIndexTableEntries+{(item_id - 1) * 2}', 2)
    return b[0] | b[1] << 8


def finish(g):
    """Through the rest (the gift card, No to the nickname) until the script ends."""
    for _ in range(60):
        g.frames(10)
        if not g.rd('wScriptRunning'):
            g.frames(30)
            return
        g.press('B', hold=2, after=10)


def give(g, item, qty=1):
    g.run_script(f'\tgiveitem {item}, {qty}\n\tend')
    g.frames(60)


def has_item(g, item):
    g.run_script(f'\tcheckitem {item}\n\tend')
    g.frames(30)
    return g.rd('wScriptVar') == 1


def main():
    case_item()
    case_type()
    case_line()
    case_ask_named()
    case_battle()
    case_badges()
    case_event()
    case_to_pc()
    case_reload()
    case_givepoke_scaled()
    case_build()
    n = sum(ok for _, ok in RESULTS)
    print(f'{n}/{len(RESULTS)} passed')
    sys.exit(0 if n == len(RESULTS) else 1)


def case_item():
    g = start()
    go(g, 'PICHU')
    kind, t = talk(g)
    check('item: without the item, its hint', kind == 'text' and 'hungry' in t, t)
    finish(g)
    check('item: the hint changes nothing', party(g) == [151] and not flag_set(g, 4))
    give(g, 'ORAN_BERRY')
    kind, t = talk(g)
    check('item: with it, the question and the choices', kind == 'choices' and 'sniffing' in t, t)
    g.press('D', hold=2, after=12)
    g.press('A', hold=2, after=60)
    left = wait(g, 'disappointed')
    finish(g)
    check('item: "Leave it": its text; the berry kept; it stays', left and has_item(g, 'ORAN_BERRY')
          and len(party(g)) == 1 and not flag_set(g, 4))
    kind, t = talk(g)
    g.press('A', hold=2, after=60)
    finish(g)
    p = party(g)
    check('item: "Give Oran Berry": Pichu joins at level 10', len(p) == 2 and p[1] == g.const16('PICHU')
          and mon(g, 1, 'Level') == 10, (p, mon(g, 1, 'Level')))
    check('item: the berry is taken', not has_item(g, 'ORAN_BERRY'))
    check('item: its flag is set (its object hides)', flag_set(g, 4))
    g.press('A', hold=2, after=60)
    g.frames(30)
    check('item: talking there again does nothing (it is gone)', not g.rd('wScriptRunning') and len(party(g)) == 2)


def case_type():
    g = start()
    go(g, 'GROWLITHE')
    kind, t = talk(g)
    check('type: no Fire type in the party: its hint', kind == 'text' and 'fiery' in t, t)
    finish(g)
    g = start([('MEW', 30, None, ['TACKLE']), ('CHARMANDER', 10, None, ['TACKLE'])])
    set_cap(g, 40)
    go(g, 'GROWLITHE')
    kind, t = talk(g)
    check('type: a Fire type in the party: the question', kind == 'choices' and 'Fire' in t, t)
    g.press('A', hold=2, after=60)
    finish(g)
    p = party(g)
    check('type: Growlithe joins, level 0 scaled to the cap - 3 (37)', len(p) == 3 and p[2] == g.const16('GROWLITHE')
          and mon(g, 2, 'Level') == 37, (p, mon(g, 2, 'Level')))


def start_hidden(g, label):
    """Start a recruit with no object (its object LAST_TALKED: Pichu's), as if talked to."""
    g.run_script('\twarp TESTROOM, 6, 12\n\tend')
    g.frames(240)
    g.wr('hLastTalked', 8)  # Pichu's map object (as when talking to it)
    bank, addr = g.sym[label]
    g.run_script(f'\tdb farscall_command\n\tdb {bank}\n\tdw {addr}\n\tend')
    g.frames(30)


def run_hidden(g, label):
    """start_hidden, then through its text (talk)."""
    start_hidden(g, label)
    return talk(g, press=False)


def case_badges():
    g = start()
    g.wr('wBadges', [1, 0, 0])  # 1 badge
    kind, t = run_hidden(g, 'Testroom_RecruitEevee')
    check('badges: 1 badge of 2: its hint', kind == 'text' and 'badge case' in t, t)
    finish(g)
    check('badges: the hint changes nothing', party(g) == [151] and not flag_set(g, 1))
    g = start()
    set_cap(g, 30)
    g.wr('wBadges', [0, 1, 0])  # 1 badge
    g.wr('wBadges+2', 1)        # and 1 from another region: 2
    kind, t = run_hidden(g, 'Testroom_RecruitEevee')
    check('badges: 2 badges, from two regions: the question', kind == 'choices' and 'impressed' in t, t)
    g.press('A', hold=2, after=60)
    finish(g)
    p = party(g)
    check('badges: Eevee joins, level 0 scaled (27)', len(p) == 2 and p[1] == g.const16('EEVEE')
          and mon(g, 1, 'Level') == 27, (p, mon(g, 1, 'Level')))
    check('badges: its flag is set', flag_set(g, 1))
    check('badges: LAST_TALKED: the object talked to (Pichu) disappears, its flag set', flag_set(g, 4))


def set_falkner(g, on):
    n = g.const16('EVENT_BEAT_FALKNER')
    b = g.rd(f'wEventFlags+{n // 8}') & ~(1 << (n % 8))
    g.wr(f'wEventFlags+{n // 8}', b | on << (n % 8))


def case_event():
    g = start()
    set_falkner(g, 0)  # the save state has beaten Falkner
    start_hidden(g, 'Testroom_RecruitAbra')
    shown = wait(g, 'victory')
    tile = g.rd(f"wTilemap+{8 * 20}")
    check('event: EVENT_BEAT_FALKNER not set: its hint, with its portrait (RECRUIT_PORTRAIT)',
          shown and tile >= 0x80, (shown, hex(tile)))
    finish(g)
    check('event: the hint changes nothing', party(g) == [151] and not flag_set(g, 2))
    g = start()
    set_falkner(g, 1)
    kind, t = run_hidden(g, 'Testroom_RecruitAbra')
    check('event: the flag set: the question', kind == 'choices' and 'Falkner' in t, t)
    g.press('D', hold=2, after=12)
    g.press('A', hold=2, after=60)
    left = wait(g, 'wait')
    finish(g)
    check('event: "Not now": its text, nothing given', left and len(party(g)) == 1 and not flag_set(g, 2))
    kind, t = run_hidden(g, 'Testroom_RecruitAbra')
    g.press('A', hold=2, after=60)
    finish(g)
    p = party(g)
    check('event: "Come along": Abra joins', len(p) == 2 and p[1] == g.const16('ABRA'), p)
    check('event: its flag is set', flag_set(g, 2))


def set_cap(g, cap):
    n = g.const16('EVENT_LEVELCAPS_ENABLED')
    g.wr(f'wEventFlags+{n // 8}', g.rd(f'wEventFlags+{n // 8}') | 1 << (n % 8))
    g.wr('wLevelCap', cap)


def case_line():
    g = start([('MEW', 30, None, ['TACKLE']), ('PIDGEY', 10, None, ['TACKLE'])])
    go(g, 'DRATINI')
    kind, t = talk(g)
    check('line: none of its line: its hint', kind == 'text' and 'own kind' in t, t)
    finish(g)
    # a later stage of the line counts (Dragonite's first stage is Dratini)
    g = start([('MEW', 30, None, ['TACKLE']), ('DRAGONITE', 60, None, ['TACKLE'])])
    go(g, 'DRATINI')
    kind, t = talk(g)
    check('line: a Dragonite in the party: the question', kind == 'choices' and 'relative' in t, t)
    g.press('A', hold=2, after=60)
    finish(g)
    check('line: Dratini joins', party(g)[-1] == g.const16('DRATINI'), party(g))
    # an egg of the line doesn't count
    g = start([('MEW', 30, None, ['TACKLE'])])
    g.run_script('\tgiveegg DRATINI, 5\n\tend')
    g.frames(120)
    go(g, 'DRATINI')
    kind, t = talk(g)
    check('line: a Dratini egg doesn\'t count', kind == 'text' and 'own kind' in t, (party(g), t))
    finish(g)


def case_ask_named():
    g = start()
    go(g, 'BULBASAUR')
    kind, t = talk(g)
    check('ask: no need: the question at once', kind == 'choices' and 'Bulby' in t, t)
    g.press('D', hold=2, after=12)
    g.press('A', hold=2, after=60)
    left = wait(g, 'Oh')
    finish(g)
    check('ask: "Maybe later": its text, nothing given', left and len(party(g)) == 1)
    talk(g)
    g.press('A', hold=2, after=60)
    finish(g)
    p = party(g)
    item = g.rd('wPartyMon2Item')
    check('ask: Bulbasaur joins at level 5', len(p) == 2 and p[1] == g.const16('BULBASAUR') and mon(g, 1, 'Level') == 5,
          (p, mon(g, 1, 'Level')))
    check('ask: named "Bulby", OT "Felix", holding an Oran Berry', nickname(g, 1) == 'Bulby' and ot(g, 1) == 'Felix'
          and item_index(g, item) == g.const16('ORAN_BERRY'), (nickname(g, 1), ot(g, 1), item))


def case_battle():
    g = start([('MEWTWO', 100, None, ['PSYCHIC_M', 'TACKLE'])])
    set_cap(g, 30)
    give(g, 'POKE_BALL', 5)
    go(g, 'MACHOP')
    kind, t = talk(g)
    check('battle: the challenge and the choices', kind == 'choices' and 'strength' in t, t)
    g.press('A', hold=2, after=60)
    b = SeenBattle(g, [('run',), ('ball',), ('move', 0), ('move', 0), ('move', 0)])
    b.seen = []
    for _ in range(200):
        g.frames(5)
        if g.in_battle():
            break
    check('battle: a wild battle, BATTLETYPE_RECRUIT, Machop at level 27 (cap 30 - 3)',
          g.in_battle() and g.rd('wBattleType') == g.const('BATTLETYPE_RECRUIT')
          and g.rd('wEnemyMonLevel') == 27, (g.rd('wBattleType'), g.rd('wEnemyMonLevel')))
    check('battle: no Nuzlocke rule for it', g.rd('wNuzlockeEncounter') == g.const('NUZLOCKE_NO_RULE'))
    b.run(end_presses=0)
    log = ' | '.join(dict.fromkeys(b.seen))   # (the screen reader shows "'t" as a space)
    check('battle: Run: "Can\'t escape!"', 'escape!' in log, log[:300])
    check('battle: a ball: "It won\'t go into a BALL!"; the ball not used',
          'go into a BALL!' in log and ball_count(g) == 5, (ball_count(g), log[:300]))
    ok = wait(g, 'come with you', 80)
    check('battle: won: its text after the battle', ok, text(g))
    finish(g)
    p = party(g)
    check('battle: Machop joins at level 27', len(p) == 2 and p[1] == g.const16('MACHOP') and mon(g, 1, 'Level') == 27,
          (p, mon(g, 1, 'Level')))
    check('battle: its flag is set', flag_set(g, 7))


class SeenBattle(Battle):
    """Battle, keeping every text box it settles on."""
    def settle(self):
        t = super().settle()
        if t:
            self.seen.append(' '.join(' '.join(t[12:18]).split()))
        return t

    def note(self, t):
        # (a standard battle message goes on by itself: keep the ones that pass between settles too)
        super().note(t)
        m = ' '.join(' '.join(t[12:18]).split())
        if m and 'Fight' not in t[14] and hasattr(self, 'seen') and (not self.seen or self.seen[-1] != m):
            self.seen.append(m)


def ball_count(g):
    """The quantity of the ball pocket's only entry (the test's bag holds Poke Balls only)."""
    return g.rd('wBalls', 2)[1] if g.rd('wNumBalls') == 1 else None


def case_to_pc():
    g = start([('MEW', 30, None, ['TACKLE'])] * 6)
    give(g, 'ORAN_BERRY')
    go(g, 'PICHU')
    talk(g)
    g.press('A', hold=2, after=60)
    sent = False
    for _ in range(60):
        g.frames(10)
        if 'Pichu was' in g.screen_text().replace('\n', ' '):
            sent = True
        if not g.rd('wScriptRunning'):
            break
        g.press('B', hold=2, after=10)
    check('full party: Pichu goes to the PC ("Pichu was sent to Bill\'s PC.")', sent and flag_set(g, 4)
          and not has_item(g, 'ORAN_BERRY'))
    dvs = g.rd('wBufferMonDVs', 2)
    check('full party: with random DVs (not 0/0)', dvs != [0, 0], dvs)


def case_reload():
    g = start()
    go(g, 'BULBASAUR')
    talk(g)
    g.press('A', hold=2, after=60)
    finish(g)
    joined = flag_set(g, 8)
    g.run_script('\twarp TESTROOM, 10, 10\n\tend')
    g.frames(240)
    check('the test flags are temporary: back after the room reloads', joined and not flag_set(g, 8))


def case_givepoke_scaled():
    g = start()
    set_cap(g, 50)
    g.run_script('\tgivepoke RATTATA, 0\n\tgivepoke PIDGEY, 12\n\tend')
    g.frames(60)
    finish(g)
    check('givepoke at level 0: the cap - 3 (47); other levels as given', mon(g, 1, 'Level') == 47 and mon(g, 2, 'Level') == 12,
          (mon(g, 1, 'Level'), mon(g, 2, 'Level')))


def builds(body):
    d = tempfile.mkdtemp()
    a, o = f'{d}/t.asm', f'{d}/t.o'
    open(a, 'w').write('SECTION "t", ROMX\n' + body + '\n')
    r = subprocess.run([f'{RGB}/rgbasm', '-Q8', '-P', 'includes.asm', '-o', o, a],
                       cwd=CSE, capture_output=True, text=True)
    shutil.rmtree(d)
    return r.returncode == 0, r.stderr


def case_build():
    ok, err = builds('X:\n\trecruit PICHU, 5, NO_ITEM, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_4, 1, RECRUIT_ITEM')
    check('build: too few arguments fail', not ok and '8 or 10 arguments' in err, err[-200:])


if __name__ == '__main__':
    main()
