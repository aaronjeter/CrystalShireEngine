"""Special phone calls show their caller's name: Elm's S.S. Ticket call, the Bike Shop's call
and Mom's call (the three that can arrive indoors, where the test save starts).

    python3 test_special_calls.py ROM SYM STATE
"""
import sys
from battle_test import Game

ROM, SYM, STATE = sys.argv[1:4]
results = []


def check(name, ok, info=''):
    results.append(ok)
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info and not ok else ''))


def caller(call):
    """Set the special call, walk until the phone rings and return the caller line."""
    g = Game(ROM, SYM, STATE)
    g.wr('wSpecialPhoneCallID', g.const(call))
    for i in range(200):
        g.press('R' if i % 2 == 0 else 'L', hold=8, after=8)
        lines = [l.strip() for l in g.screen_text().split('\n') if ':' in l]
        if lines:
            return lines[0]
    return None


def main():
    for call, want in (('SPECIALCALL_SSTICKET', 'Prof.Elm:'), ('SPECIALCALL_BIKESHOP', 'Bike Shop:'),
                       ('SPECIALCALL_WORRIED', 'Mom:')):
        got = caller(call)
        check(f'{call}: the caller is "{want}"', got == want, str(got))
    print(f'{sum(results)}/{len(results)} passed')
    sys.exit(0 if all(results) else 1)


if __name__ == '__main__':
    main()
