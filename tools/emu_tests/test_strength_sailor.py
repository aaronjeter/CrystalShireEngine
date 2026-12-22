"""The Olivine Cafe Strength sailor checks for HM04 itself, not only his flag.

A playtester's save (Hoenn start) had EVENT_GOT_HM04_STRENGTH set without the HM;
the sailor now gives it again in that case.

usage: test_strength_sailor.py ROM SYM STATE
"""
import sys
import test_region_travel as R

check = R.check


def talk_to_sailor(has_hm, flag):
    g = R.setup(badges=4)
    R.warp(g, 'OLIVINE_CAFE', 4, 4, face='U')
    if not has_hm:
        g.script('\ttakeitem HM_STRENGTH', 20)
    R.set_flag(g, 'EVENT_GOT_HM04_STRENGTH', flag)
    texts = R.talk(g, lambda g: g.rd('wScriptRunning') == 0, limit=40)
    return g, texts


def main():
    g, t = talk_to_sailor(has_hm=False, flag=False)
    check('first visit: gives HM04', R.said(t, 'received HM04') and R.has(g, 'HM_STRENGTH')
          and R.flag(g, 'EVENT_GOT_HM04_STRENGTH'), t[-6:])
    g, t = talk_to_sailor(has_hm=False, flag=True)
    check('flag set but no HM (lost HM04 saves): gives it again', R.said(t, 'received HM04')
          and R.has(g, 'HM_STRENGTH'), t[-6:])
    g, t = talk_to_sailor(has_hm=True, flag=True)
    check('HM owned: no second HM, "buff bod" line', not R.said(t, 'received') and R.said(t, 'buff bod'), t[-4:])
    bad = [n for n, ok in R.T.RESULTS if not ok]
    print(f'{len(R.T.RESULTS) - len(bad)}/{len(R.T.RESULTS)} passed')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
