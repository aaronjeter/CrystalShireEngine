"""World levels and trainer tiers from the player's progress (GetLevelScalingProgress).

For every badge count from 0 to 24 (spread over the three regions' badge bytes), runs
UpdateWorldLevelsScript and checks wWildLevel, wBaseLevel, wLevelCap and the easy/medium
trainer flags, and calls GetTrainerBadgeTier, against the expected values below. Extra
cases set the story bonuses and League wins, and turn level caps off.

usage: test_level_scaling.py ROM SYM STATE
"""
import sys
from battle_test import Game, assemble_block, SCRIPT_ORG
from test_difficulty_options import flag, set_flag

ROM, SYM, STATE = sys.argv[1:4]
RESULTS = []

OFFSETS = [0, 5, 10, 15, 20, 25, 30, 35, 40, 42, 44, 46, 48, 50, 52, 54, 56,
           57, 58, 59, 60, 61, 62, 63, 64]
STORY = ['EVENT_DECIDED_TO_HELP_LANCE', 'EVENT_STARTED_RADIO_ROCKETS',
         'EVENT_BEAT_MAUVILLE_ROCKETS', 'EVENT_BEAT_MOON_MIGUEL']
LEAGUES = ['EVENT_BEAT_INDIGO_LEAGUE', 'EVENT_BEAT_HOENN_LEAGUE', 'EVENT_BEAT_JOHTO_LEAGUE']


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def badge_bytes(n):
    """n badges dealt round-robin to Johto, Kanto and Hoenn."""
    b = [0, 0, 0]
    for i in range(n):
        b[i % 3] |= 1 << (i // 3)
    return b


def expected(n, story=0, leagues=0, caps=True, cap_before=None):
    mod = OFFSETS[n] + 2 * story
    cap = mod + 16 + 2 * leagues if caps else cap_before
    tier = 1 if n < 4 else 2 if n < 14 else 3
    return dict(wild=mod + 1, base=mod + 5, cap=cap, easy_hidden=n > 3, tier=tier)


def wait_script(g):
    for _ in range(60):
        g.frames(4)
        if not g.rd('wScriptRunning') and not g.rd('wMapReentryScriptQueueFlag'):
            return
    g.frames(10)


def measure(g, n, story=0, leagues=0, caps=True):
    g.wr('wBadges', badge_bytes(n))
    for i, e in enumerate(STORY):
        set_flag(g, e, i < story)
    for i, e in enumerate(LEAGUES):
        set_flag(g, e, i < leagues)
    set_flag(g, 'EVENT_LEVELCAPS_ENABLED', caps)
    g.wr('wLevelCap', 77)
    bank, addr = g.sym['UpdateWorldLevelsScript']
    g.run_script(f'\tdb farsjump_command\n\tdb ${bank:02x}\n\tdw ${addr:04x}\n')
    wait_script(g)
    got = dict(wild=g.rd('wWildLevel'), base=g.rd('wBaseLevel'), cap=g.rd('wLevelCap'),
               easy_hidden=flag(g, 'EVENT_HIDE_EASY_TRAINERS'))
    medium_hidden = flag(g, 'EVENT_HIDE_MEDIUM_TRAINERS')
    bank, addr = g.sym['GetTrainerBadgeTier']
    script_var = g.sym['wScriptVar'][1]
    g.run_script(f'''
	db callasm_command
	db 0
	dw TierStub
	end
TierStub:
	rst $08
	db ${bank:02x}
	dw ${addr:04x}
	ld [${script_var:04x}], a
	ret
''')
    wait_script(g)
    got['tier'] = g.rd('wScriptVar')
    return got, medium_hidden


def run_case(g, name, n, **kw):
    got, medium_hidden = measure(g, n, **kw)
    want = expected(n, cap_before=77, **kw)
    check(name, got == want and medium_hidden != got['easy_hidden'], f'got {got}, want {want}')


def main():
    g = Game(ROM, SYM, STATE)
    for n in range(25):
        run_case(g, f'{n} badges', n)
    run_case(g, '9 badges, all story bonuses, 2 Leagues', 9, story=4, leagues=2)
    run_case(g, '16 badges, 2 story bonuses, 3 Leagues', 16, story=2, leagues=3)
    run_case(g, '24 badges, level caps off', 24, story=1, caps=False)
    run_case(g, '3 badges, level caps off', 3, caps=False)
    fails = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(fails)}/{len(RESULTS)} passed')
    sys.exit(1 if fails else 0)


main()
