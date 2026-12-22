"""Dialogue choices (special DialogChoice, the dialogchoice/choices macros) and
standing values (special StandingCommand), through the test room's chat script
Testroom_Chat (its NPC at (14, 16) is hidden; the script runs directly):
  "(Standing: N)", then "How do you like the test room?"
  choices 0, "Love it!" (+10), "It's fine." (+1), "Not great.", "Never mind."
  "Not great." -> "Really?" choices CHOICE_NO_CANCEL, "Yes." (-10), "No, it's OK." (+1)
  then "We're friends now, right?" when the standing is at least 30.

Then, with scripts placed in a spare ROM bank (not the test room's or the engine's):
a 3-answer box with a "#mon" answer ("#" is 4 tiles), a 16-letter answer (the widest
box), setstanding/getstanding/checkstanding on other slots; a real save and Continue;
and the choices macro's build errors.

usage: test_dialog_choice.py ROM SYM STATE   (the .map next to the .sym)
"""
import os
import re
import shutil
import subprocess
import sys
import tempfile
from battle_test import free_space, assemble_block, CSE, RGB
from harness import H
from test_facility import check, RESULTS

ROM, SYM, STATE = sys.argv[1:4]
MAP = SYM[:-4] + '.map'


def charcode(ch):
    for l in open(os.environ.get('CSE', '/root/cse') + '/constants/charmap.asm', encoding='utf-8'):
        m = re.match(r'\s*charmap "(.+?)",\s*\$(\w\w)', l)
        if m and m.group(1) == ch:
            return int(m.group(2), 16)


ARROW = charcode('▶')
# the screen reader shows only one-letter tiles: "It's" reads "It  " ("'s" is one tile)
FINE, OK = 'It  fine.', 'No, it  OK.'


def cursor_rows(g):
    """Rows with the menu cursor at column x."""
    return lambda x: [y for y in range(18) if g.rd(g.sym['wTilemap'][1] + y * 20 + x) == ARROW]


def lines(g):
    return [l.strip() for l in g.screen_text().split('\n')]


def standing(g):
    return g.rd('wStandings')


def set_standing(g, v):
    g.wr('wStandings', [v])


def wait_for(g, words, n=40):
    for _ in range(n):
        g.frames(10)
        if words in g.screen_text():
            return True
    return False


def start():
    g = H(ROM, None, SYM)
    g.load(STATE)
    g.run_script('\twarp TESTROOM, 14, 17\n\tend')
    g.frames(240)
    g.press('U', hold=2, after=20)
    return g


def chat(g):
    """Run the chat NPC's script (the NPC is hidden in the room; no one to face)."""
    g.wr('hLastTalked', [0])
    bank, addr = g.sym['Testroom_Chat']
    g.run_script(f'\tdb farscall_command\n\tdb {bank}\n\tdw {addr}\n\tend')
    g.frames(30)


def talk(g):
    """Start the chat and wait for the answers box."""
    chat(g)
    for _ in range(40):
        g.frames(10)
        if 'Never mind.' in g.screen_text():
            g.frames(20)
            return True
        if 'Standing:' in g.screen_text():
            g.press('A', hold=2, after=20)   # past the first page
    return False


def pick(g, n):
    """Move the cursor down n - 1 times and press A."""
    for _ in range(n - 1):
        g.press('D', hold=2, after=12)
    g.press('A', hold=2, after=40)


def finish(g):
    """Press through the rest of the conversation until the text box closes."""
    for _ in range(30):
        g.frames(10)
        if not any(l for l in lines(g)[12:]):
            return
        g.press('B', hold=2, after=10)


def main():
    g = start()
    ok = talk(g)
    check('the answers box opens', ok)
    t = lines(g)
    box = [g.rd(n) for n in ('wMenuBorderTopCoord', 'wMenuBorderLeftCoord',
                             'wMenuBorderBottomCoord', 'wMenuBorderRightCoord')]
    # "Never mind." is 11 tiles: the box runs from x 6 (borders and cursor) to 19,
    # and from y 3 (two rows per answer) down to 11, just above the text box
    check('box: right-aligned, sized to the longest answer, above the text box',
          box == [3, 6, 11, 19], box)
    check('box: the four answers, one every other row',
          all(a in t[r] for r, a in zip((4, 6, 8, 10), ('Love it!', FINE, 'Not great.', 'Never mind.'))),
          t[3:12])
    check('box: the question stays visible in the text box', 'the test room?' in ' '.join(t[12:]), t[12:])
    check('box: the cursor on the first answer', cursor_rows(g)(7) == [4], cursor_rows(g)(7))
    pick(g, 1)
    check('"Love it!": "Me too!"', wait_for(g, 'Me too!'))
    check('"Love it!": standing +10', standing(g) == 10, standing(g))
    finish(g)
    check('the box is gone afterwards, map tiles back', 'Love it!' not in g.screen_text())

    chat(g)
    check('the standing shows before the question', wait_for(g, 'Standing: 10)'), lines(g)[12:])
    talk(g)
    g.press('B', hold=2, after=40)
    check('B picks the last answer ("Never mind.")', wait_for(g, 'Take your time.'))
    check('B: standing unchanged', standing(g) == 10, standing(g))
    finish(g)

    talk(g)
    pick(g, 2)
    check('"It\'s fine.": standing +1', wait_for(g, 'Fine is good.') and standing(g) == 11, standing(g))
    finish(g)

    talk(g)
    pick(g, 3)
    ok = wait_for(g, OK)
    g.frames(20)
    box = [g.rd(n) for n in ('wMenuBorderTopCoord', 'wMenuBorderLeftCoord')]
    check('"Not great.": a second, two-answer box', ok and box == [7, 6], box)
    g.press('B', hold=2, after=40)
    g.frames(20)
    check('CHOICE_NO_CANCEL: B does nothing', OK in g.screen_text() and standing(g) == 11)
    g.press('D', hold=2, after=12)
    g.press('B', hold=2, after=40)
    g.frames(20)
    check('CHOICE_NO_CANCEL: the cursor stays where it was after B', cursor_rows(g)(7) == [10], cursor_rows(g)(7))
    g.press('U', hold=2, after=12)
    g.press('A', hold=2, after=40)
    check('"Yes.": "Oh... OK." and standing -10', wait_for(g, 'Oh') and standing(g) == 1, standing(g))
    finish(g)

    talk(g)
    pick(g, 3)
    wait_for(g, OK)
    g.frames(20)
    g.press('A', hold=2, after=40)
    check('"Yes." at 1: the standing stops at 0', wait_for(g, 'Oh') and standing(g) == 0, standing(g))
    finish(g)

    talk(g)
    pick(g, 3)
    wait_for(g, OK)
    g.frames(20)
    pick(g, 2)
    check('"No, it\'s OK.": as "It\'s fine." (+1)', wait_for(g, 'Fine is good.') and standing(g) == 1, standing(g))
    finish(g)

    set_standing(g, 19)
    talk(g)
    pick(g, 1)
    wait_for(g, 'Me too!')
    g.press('A', hold=2, after=40)
    check('at 29: not friends yet', not wait_for(g, 'friends', 8) and standing(g) == 29, standing(g))
    finish(g)
    talk(g)
    pick(g, 2)
    wait_for(g, 'Fine is good.')
    g.press('A', hold=2, after=40)
    check('at 30: checkstanding passes ("friends")', wait_for(g, 'friends') and standing(g) == 30, standing(g))
    finish(g)

    set_standing(g, 250)
    talk(g)
    pick(g, 1)
    check('at 250, +10: the standing stops at 255', wait_for(g, 'Me too!') and standing(g) == 255, standing(g))
    finish(g)

    lo, hi = g.sym['wSaveExtension'][1], g.sym['wSaveExtensionUsed'][1]
    check('wStandings is in the save extension', lo <= g.sym['wStandings'][1] < hi)

    case_other_bank()
    case_save_continue()
    case_build_errors()

    n = sum(ok for _, ok in RESULTS)
    print(f'{n}/{len(RESULTS)} passed')
    sys.exit(0 if n == len(RESULTS) else 1)


# ---------------------------------------------------------------- other banks
def spare_bank(g):
    """The highest ROMX bank with 128 free bytes."""
    for bank in range(0x7f, 0, -1):
        try:
            return bank, free_space(MAP, bank, 0x80)
        except RuntimeError:
            pass


def special_num(g, name):
    """A special's number (a test script is linked alone: `special` can't look it up)."""
    return (g.sym[name + 'Special'][1] - g.sym['SpecialsPointers'][1]) // 3


def expand(g, body):
    """The dialogchoice and standing macros, with the specials' numbers written out."""
    sp = f"\tdb special_command\n\tdw {special_num(g, 'DialogChoice')}\n\tdw "
    body = re.sub(r'\tdialogchoice (\S+)', lambda m: sp + m.group(1), body)
    st = f"\tdb special_command\n\tdw {special_num(g, 'StandingCommand')}\n\tdb "
    for op, name in (('STANDINGOP_ADD', 'addstanding'), ('STANDINGOP_SET', 'setstanding'),
                     ('STANDINGOP_CHECK', 'checkstanding')):
        body = re.sub(rf'\t{name} (\d+), (-?\d+)',
                      lambda m, op=op: f'{st}{op}, {m.group(1)}, LOW({m.group(2)})', body)
    return re.sub(r'\tgetstanding (\d+)', lambda m: f'{st}STANDINGOP_GET, {m.group(1)}, 0', body)


def run_far(g, body, frames=60):
    """Place script `body` in the spare bank and run it with farscall."""
    bank, org = spare_bank(g)
    body = expand(g, body)
    code = assemble_block('TestScript:\n' + body + '\n', bank, org)
    assert len(code) <= 0x80, len(code)
    g.poke_rom(bank * 0x4000 + org - 0x4000, code)
    g.run_script(f'\tdb farscall_command\n\tdb ${bank:02x}\n\tdw ${org:04x}\n\tend')
    g.frames(frames)


def box(g):
    return [g.rd(n) for n in ('wMenuBorderTopCoord', 'wMenuBorderLeftCoord',
                              'wMenuBorderBottomCoord', 'wMenuBorderRightCoord')]


def wait_box(g, words):
    for _ in range(20):
        g.frames(10)
        if words in g.screen_text():
            break
    g.frames(20)
    return g.screen_text().split('\n')


THREE = '\topentext\n\tdialogchoice .A\n\tclosetext\n\tend\n.A:\n\tchoices 0, "Red", "#mon", "Blue"'
WIDE = ('\topentext\n\tdialogchoice .B\n\tclosetext\n\tend\n.B:\n'
        '\tchoices CHOICE_NO_CANCEL, "ABCDEFGHIJKLMNOP", "Short"')
SLOTS = ('\tsetstanding 5, 200\n\taddstanding 5, 70\n\tsetstanding 7, 42\n'
         '\taddstanding 3, -5\n\tcheckstanding 5, 255\n\tend')


def case_other_bank():
    g = start()
    bank, _ = spare_bank(g)
    check("other bank: the scripts' bank is neither the test room's nor the engine's",
          bank not in (g.sym['Testroom_Chat'][0], g.sym['DialogChoice'][0], 0, 1), bank)

    # 3 answers; "#mon" is 7 tiles ("#" prints 4), so the box starts at x 10
    run_far(g, THREE)
    t = wait_box(g, 'Blue')
    check('3 answers: box from (10, 5) to (19, 11): "#" counted as 4 tiles', box(g) == [5, 10, 11, 19], box(g))
    check('3 answers: read from the other bank', 'Red' in t[6] and 'mon' in t[8] and 'Blue' in t[10], t[5:12])
    g.press('D', hold=2, after=12)
    g.press('A', hold=2, after=60)
    check('3 answers: the second picked: 2', g.rd('wScriptVar') == 2, g.rd('wScriptVar'))
    g.frames(60)

    # the widest box: a 16-letter answer starts the box at x 1; B ignored (no cancel)
    run_far(g, WIDE)
    t = wait_box(g, 'Short')
    check('16 letters: box from (1, 7) to (19, 11)', box(g) == [7, 1, 11, 19], box(g))
    check('16 letters: the whole answer fits inside the box', t[8][3:19] == 'ABCDEFGHIJKLMNOP', t[8])
    g.press('B', hold=2, after=40)
    g.frames(20)
    check('16 letters: B does nothing (CHOICE_NO_CANCEL)', 'Short' in g.screen_text())
    g.press('A', hold=2, after=60)
    check('16 letters: the first picked: 1', g.rd('wScriptVar') == 1, g.rd('wScriptVar'))
    g.frames(60)

    # the standing commands on other slots, from the other bank
    g.wr('wStandings', [0] * 8)
    run_far(g, SLOTS)
    v = g.rd('wStandings', 8)
    check('slots: 5 set to 200 then +70 stops at 255; 7 set to 42; 3 -5 stays 0; the rest untouched',
          v == [0, 0, 0, 0, 0, 255, 0, 42], v)
    check('slots: checkstanding 5, 255: TRUE', g.rd('wScriptVar') == 1, g.rd('wScriptVar'))
    run_far(g, '\tgetstanding 7\n\tend')
    check('slots: getstanding 7: 42', g.rd('wScriptVar') == 42, g.rd('wScriptVar'))
    run_far(g, '\tcheckstanding 7, 43\n\tend')
    check('slots: checkstanding 7, 43: FALSE', g.rd('wScriptVar') == 0, g.rd('wScriptVar'))
    run_far(g, '\tsetstanding 5, 0\n\tend')
    check('slots: setstanding 5, 0', g.rd('wStandings', 8)[5] == 0, g.rd('wStandings', 8))


# ---------------------------------------------------------------- save and Continue
def save_and_continue(g):
    """Save in the game, boot a new emulator from that save and Continue."""
    g.press('START', after=40)
    for _ in range(9):
        if 'Save your' in g.screen_text():
            break
        g.press('D', after=12)
    g.press('A', after=60)
    for _ in range(12):
        g.press('A', after=60)
    g.frames(200)
    path = os.path.join(tempfile.mkdtemp(), 't.sav')
    open(path, 'wb').write(bytes(g.cart_ram()))
    g2 = H(ROM, path, SYM)
    g2.frames(400)
    for _ in range(14):
        g2.press('A', after=50)
    g2.frames(200)
    return g2


def case_save_continue():
    g = start()
    vals = [30, 1, 2, 3, 4, 255, 6, 128]
    g.wr('wStandings', vals)
    g2 = save_and_continue(g)
    v = g2.rd('wStandings', 8)
    check('save and Continue keep all 8 standing values', v == vals, v)


# ---------------------------------------------------------------- build errors
def builds(body):
    """Whether `body` assembles (with includes.asm), and the error text."""
    d = tempfile.mkdtemp()
    a, o = f'{d}/t.asm', f'{d}/t.o'
    open(a, 'w').write('SECTION "t", ROMX\n' + body + '\n')
    r = subprocess.run([f'{RGB}/rgbasm', '-Q8', '-P', 'includes.asm', '-o', o, a],
                       cwd=CSE, capture_output=True, text=True)
    shutil.rmtree(d)
    return r.returncode == 0, r.stderr


def case_build_errors():
    ok, err = builds('\tchoices 0, "Yes", "No"')
    check('build: two answers assemble', ok, err[-200:])
    ok, err = builds('\tchoices 0, "ABCDEFGHIJKLMNOP", "No"')
    check('build: a 16-letter answer assembles', ok, err[-200:])
    ok, err = builds('\tchoices 0, "ABCDEFGHIJKLMNOPQ", "No"')
    check('build: a 17-letter answer fails ("too long")', not ok and 'too long' in err, err[-200:])
    ok, err = builds('\tchoices 0, "A", "B", "C", "D", "E"')
    check('build: five answers fail', not ok and 'answers' in err, err[-200:])
    ok, err = builds('\tchoices 0, "A"')
    check('build: one answer fails', not ok and 'answers' in err, err[-200:])


if __name__ == '__main__':
    main()
