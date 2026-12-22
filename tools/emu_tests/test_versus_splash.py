"""The versus card before big trainer battles (VersusSplash).

Each case starts a trainer battle by script (after setting the map, the player's colour,
a facility level or a title defense challenger where it needs one), watches every frame
for the card, reads its text and the band colours from the hardware palettes, then
presses B until the battle menu shows.

usage: test_versus_splash.py ROM SYM STATE [case ...]
"""
import sys, ctypes
from harness import H
import gb

ROM, SYM, STATE = sys.argv[1:4]
ONLY = sys.argv[4:]
RESULTS = []

gb.LIB.GB_get_direct_access.restype = ctypes.c_void_p


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def rgb(r, g, b):
    w = r | g << 5 | b << 10
    return w & 0xff, w >> 8


REGION = {'johto': rgb(22, 16, 28), 'kanto': rgb(12, 17, 24), 'hoenn': rgb(31, 18, 6),
          'world': rgb(8, 22, 10)}
OUTFIT = {0: rgb(27, 5, 3), 1: rgb(7, 5, 31), 7: rgb(0, 18, 15)}  # red, blue, teal


def hw_bg_pals(g):
    size = ctypes.c_size_t(); bank = ctypes.c_uint16()
    p = gb.LIB.GB_get_direct_access(g.gb, 8, ctypes.byref(size), ctypes.byref(bank))
    return ctypes.string_at(p, 64)


def map_id(g, name):
    from battle_test import assemble_block, SCRIPT_ORG
    b = assemble_block(f'\tmap_id {name}', 0, SCRIPT_ORG)
    return b[0], b[1]


def card_on(g):
    return g.rd('hWY') == 144 and g.rd('wAttrmap+12') == 0x08 and g.rd('wAttrmap+207') == 0x0a


def run(cls, tid, map_name=None, color=None, facility=0, defense=0, shot=None):
    g = H(ROM, None, SYM)
    g.load(STATE)
    gb.LIB.GB_set_rendering_disabled(g.gb, False)
    if map_name:
        grp, num = map_id(g, map_name)
        g.wr('wMapGroup', grp); g.wr('wMapNumber', num)
    if color is not None:
        g.wr('wPlayerColor', color)
    g.wr('wFacilityLevel', facility)
    g.wr('wTitleDefenseChallenger', defense)
    g.run_script(f'\tloadtrainer {cls}, {tid}\n\tstartbattle\n\tend\n')
    res = dict(card=False, frames=0)
    for i in range(700):
        g.frames(1)
        if card_on(g):
            if not res['card']:
                res['card'] = True
                g.frames(15)
                t = g.screen_text().split('\n')
                res['title'] = t[2].strip(); res['name'] = t[4].strip(); res['player'] = t[14].strip()
                pals = hw_bg_pals(g)
                res['opp_band'] = (pals[0], pals[1]); res['player_band'] = (pals[16], pals[17])
                if shot:
                    g.shot(shot, 2)
            res['frames'] += 1
        elif res['card']:
            break
        if 'Fight' in g.screen_text():
            break
    for _ in range(60):
        if 'Fight' in g.screen_text():
            break
        g.press('B', after=20)
    res['menu'] = 'Fight' in g.screen_text() and any(hw_bg_pals(g))
    return res


def case(name, fn):
    if ONLY and name not in ONLY:
        return
    fn(name)


def leader(name):
    r = run('FALKNER', 'FALKNER1', map_name='VIOLET_GYM', color=0)
    check(name + ': card shown', r['card'])
    check(name + ': text', (r.get('title'), r.get('name')) == ('Leader', 'Falkner'), r)
    check(name + ': Johto band, red outfit band', (r.get('opp_band'), r.get('player_band')) == (REGION['johto'], OUTFIT[0]), r)
    check(name + ': about 1.5 s', 80 <= r['frames'] <= 100, r['frames'])
    check(name + ': battle menu after', r['menu'])


def kanto(name):
    r = run('BROCK', 'BROCK1', map_name='PEWTER_GYM', color=1)
    check(name + ': Kanto band, blue outfit band', r['card'] and (r['opp_band'], r['player_band']) == (REGION['kanto'], OUTFIT[1]), r)
    check(name + ': battle menu after', r['menu'])


def hoenn(name):
    r = run('LEADERROXANNE', 'ROXANNE1', map_name='RUSTBORO_GYM', color=7)
    check(name + ': Hoenn band, teal outfit band', r['card'] and (r['opp_band'], r['player_band']) == (REGION['hoenn'], OUTFIT[7]), r)


def world(name):
    r = run('LEADERROXANNE', 'ROXANNE1', map_name='BATTLE_RESORT')
    check(name + ': World band at the Battle Resort', r['card'] and r['opp_band'] == REGION['world'], r)


def eusine(name):
    r = run('MYSTICALMAN', 'EUSINE', map_name='VIOLET_GYM')
    check(name + ': card for Eusine (Mysticalman)', r['card'] and (r['title'], r['name']) == ('Mysticalman', 'Eusine'), r)


def rival(name):
    r = run('RIVAL1', 'RIVAL1_1')
    check(name + ': rival: no class line, the rival name', r['card'] and r['title'] == '' and r['name'] != '', r)
    check(name + ': battle menu after', r['menu'])


def ordinary(name):
    r = run('YOUNGSTER', 'JOEY')
    check(name + ': no card for a Youngster', not r['card'])
    check(name + ': battle menu', r['menu'])


def boss(name):
    r = run('TEACHER', 'KLUTCH3')
    check(name + ': card for a boss party of an unlisted class', r['card'], r)


def facility(name):
    r = run('FALKNER', 'FALKNER1', facility=50)
    check(name + ': no card for a listed class in a facility', not r['card'])


def defense(name):
    r = run('YOUNGSTER', 'JOEY', defense=1)
    check(name + ': card in a title defense match', r['card'])


if __name__ == '__main__':
    for n, f in [('leader', leader), ('kanto', kanto), ('hoenn', hoenn), ('world', world), ('eusine', eusine), ('rival', rival),
                 ('ordinary', ordinary), ('boss', boss), ('facility', facility), ('defense', defense)]:
        case(n, f)
    fails = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(fails)}/{len(RESULTS)} passed')
    sys.exit(1 if fails else 0)
