"""The Pokemon card for gifts, hatched eggs and trades (engine/pokemon/catch_card.asm:
GiftCard, GiftCardShow, HatchCard, TradeCard). Catches are in test_catch_card.py.

usage: test_mon_cards.py ROM SYM STATE [case ...]
"""
import sys

import battle_test as bt
from battle_test import Game

ROM, SYM, STATE = sys.argv[1:4]
SHOTS = sys.argv[sys.argv.index('--shots') + 1] if '--shots' in sys.argv else None
ONLY = [a for a in sys.argv[4:] if a.startswith('case_')]
RESULTS = []


def check(name, ok, info=''):
    RESULTS.append((name, ok))
    print(('PASS ' if ok else 'FAIL ') + name + (f'  [{info}]' if info else ''), flush=True)


def shot(g, name):
    if SHOTS:
        g.shot(f'{SHOTS}/{name}.png', 2)


def rows(g):
    return g.screen_text().split('\n')


def naming_screen(g):
    t = g.screen_text()
    return 'DEL' in t and 'END' in t


def new(party, nuzlocke=False):
    g = Game(ROM, SYM, STATE)
    g.seed()
    bt.LIB.GB_set_rendering_disabled(g.gb, False)
    g.set_party(party)
    nz = 1 << g.const('NUZLOCKE_ON')
    g.wr('wOptions2', (g.rd('wOptions2') | nz) if nuzlocke else (g.rd('wOptions2') & ~nz))
    g.wr('wStatusFlags', g.rd('wStatusFlags') | 1 << g.const('STATUSFLAGS_NO_WILD_ENCOUNTERS_F'))
    return g


def wait_card(g, title, presses='A', n=200):
    """Press `presses` (cycled) until row 0 shows `title`; the card's rows, or None."""
    for i in range(n):
        g.frames(10)
        r = rows(g)
        if r[0].strip() == title:
            g.frames(20)
            return rows(g)
        if presses:
            g.press(presses[i % len(presses)], after=4)
    return None


def script_done(g, n=150):
    for _ in range(n):
        g.frames(10)
        if g.rd('wScriptRunning') == 0 and g.rd('wScriptMode') == 0:
            return True
        if naming_screen(g):
            return False
    return False


def nickname(g, slot):
    raw = g.rd(g.sym['wPartyMonNicknames'][1] + slot * 11, 11)
    return raw


def case_gift_no():
    g = new([('SNORLAX', 50, None, ['TACKLE'])])
    g.run_script('\tgivepoke MAREEP, 10\n\tend\n')
    r = wait_card(g, 'Received!', presses='')
    check('gift: the card shows "Received!"', r is not None)
    if not r:
        return
    shot(g, 'gift_card')
    check('gift: the place is on the title bar', r[1].strip() != '', r[1])
    check('gift: the species and level', 'Mareep' in r[3] and '10' in r[4], r[3:5])
    check('gift: the nickname question on the card', 'Give a nickname?' in r[15], r[15])
    g.press('B', after=10)
    done = script_done(g)
    g.frames(60)
    shot(g, 'gift_after')
    check('gift, No: no naming screen, back on the map', done and g.rd('wPartyCount') == 2
          and rows(g)[0].strip() != 'Received!')


def case_gift_color():
    """setnextability's GIFT_COLOR: the gift has the color before its card shows; the next gift doesn't."""
    g = new([('SNORLAX', 50, None, ['TACKLE'])])
    color = g.const('MONCOLOR_WATER')
    g.wr('wWildMonColor', color)
    g.run_script('\tsetnextability ABILITY_SLOT_1, GIFT_COLOR\n\tgivepoke MAREEP, 10\n\tgivepoke MAREEP, 10\n\tend\n')
    r = wait_card(g, 'Received!', presses='')
    check('gift with a color: on the card and in the party', r is not None and g.rd('wTempMonColor') == color
          and g.rd('wPartyMon2Color') == color, (g.rd('wTempMonColor'), g.rd('wPartyMon2Color')))
    g.press('B', after=60)
    r = wait_card(g, 'Received!', presses='')
    check('the gift after it has its species\' colors', r is not None and g.rd('wPartyCount') == 3
          and g.rd('wTempMonColor') == 0, (g.rd('wPartyCount'), g.rd('wTempMonColor')))


def case_gift_yes():
    g = new([('SNORLAX', 50, None, ['TACKLE'])])
    g.run_script('\tgivepoke MAREEP, 10\n\tend\n')
    r = wait_card(g, 'Received!', presses='')
    if not r:
        check('gift, Yes: card', False)
        return
    g.press('A', after=10)
    ok = False
    for _ in range(60):
        g.frames(10)
        if naming_screen(g):
            ok = True
            break
    check('gift, Yes: the naming screen opens', ok)
    for k in ['A', 'START']:  # a letter, then END
        g.press(k, after=30)
    g.press('A', after=30)
    check('gift, Yes: back on the map afterwards', script_done(g) and g.rd('wPartyCount') == 2)


def case_gift_box():
    g = new([('SNORLAX', 50, None, ['TACKLE'])] * 6)
    g.run_script('\tgivepoke MAREEP, 10\n\tend\n')
    r = wait_card(g, 'Received!', presses='')
    box_icon = r is not None and g.rd(g.sym['wTilemap'][1] + 13 * 20) == 0x45 + 2 * 3
    check('gift with a full party: the card names the Box', box_icon and r[13][3:].strip() != '', r and r[13])
    if r:
        g.press('B', after=10)
        for _ in range(40):
            g.frames(10)
            if g.rd('wScriptRunning') == 0:
                break
            g.press('A', after=4)
        check('gift with a full party: the script ends', g.rd('wScriptRunning') == 0)


def gift_to_box(g, species, level):
    """givepoke with a full party; the boxed Pokemon's wBufferMon DVs and moves."""
    g.run_script(f'\tgivepoke {species}, {level}\n\tend\n')
    g.frames(60)
    for _ in range(10):
        g.press('B', after=20)
    script_done(g)
    return g.rd('wBufferMonDVs', 2), g.rd('wBufferMonMoves', 4)


def case_gift_box_dvs():
    # Crystal gave a gift sent to the PC the empty enemy party's DVs (0, 0) every time
    g = new([('SNORLAX', 50, None, ['TACKLE'])] * 6)
    dvs = []
    for k in range(5):
        g.frames(5 + 7 * k)
        dvs.append(tuple(gift_to_box(g, 'PIDGEY', 10)[0]))
    check('gifts sent to the PC get random DVs, not 0/0', (0, 0) not in dvs and len(set(dvs)) >= 4, dvs)
    # and no egg or TM moves from the map's wild build quality (an alpha's tier forced):
    # the same level-up moves a gift to the party gets
    g = new([('SNORLAX', 50, None, ['TACKLE'])])
    g.run_script('\tgivepoke ABRA, 40\n\tend\n')
    g.frames(60)
    for _ in range(10):
        g.press('B', after=20)
    script_done(g)
    party_moves = g.rd('wPartyMon2Moves', 4)
    g = new([('SNORLAX', 50, None, ['TACKLE'])] * 6)
    g.wr('wWildAlpha', g.rd('wWildAlpha') | 1 << g.const('WILD_ALPHA_F'))
    box_moves = gift_to_box(g, 'ABRA', 40)[1]
    check('a gift sent to the PC gets the level-up moves, no build quality moves',
          box_moves == party_moves, (box_moves, party_moves))


def case_gift_ot():
    g = new([('SNORLAX', 50, None, ['TACKLE'])])
    g.run_script('\tgivepoke SPEAROW, 10, NO_ITEM, GiftNick, GiftOT\n\tend\n'
                 'GiftNick:\n\tdb "Kenya@"\nGiftOT:\n\tdb "Randy@"\n')
    r = wait_card(g, 'Received!', presses='')
    check('gift with a name and OT: card without the question', r is not None and 'nickname' not in ''.join(r[14:]), r and r[14:])
    if r:
        g.press('A', after=10)
        check('gift with a name and OT: A closes it, back on the map', script_done(g) and g.rd('wPartyCount') == 2)


def case_long_ability():
    g = new([('SNORLAX', 50, None, ['TACKLE'])])
    g.run_script('\tgivepoke PARASECT, 20, LEFTOVERS\n\tend\n')
    r = wait_card(g, 'Received!', presses='')
    check('a 15-letter ability fits on its row', r is not None and r[11][3:].rstrip() == 'Elemental Blade'
          and r[12][3:].startswith('Leftovers'), r and r[11:13])


def case_gift_nuzlocke():
    g = new([('SNORLAX', 50, None, ['TACKLE'])], nuzlocke=True)
    g.run_script('\tgivepoke MAREEP, 10\n\tend\n')
    r = wait_card(g, 'Received!', presses='')
    check('gift in Nuzlocke mode: still the question (no forced name)', r is not None and 'Give a nickname?' in r[15], r and r[15])


def case_hatch():
    g = new([('SNORLAX', 50, None, ['TACKLE'])])
    g.run_script('\tgiveegg MAREEP, 5\n\tend\n')
    script_done(g)
    size = g.sym['wPartyMon2'][1] - g.sym['wPartyMon1'][1]
    happ = g.const('MON_HAPPINESS')
    g.wr(g.sym['wPartyMon1'][1] + size + happ, 0)
    b, a = g.sym['OverworldHatchEgg']
    g.run_script(f'\tdb callasm_command\n\tdb {b}\n\tdw {a}\n\tend\n')
    r = wait_card(g, 'Hatched!', presses='A', n=300)
    check('hatch: the card shows "Hatched!"', r is not None)
    if not r:
        return
    shot(g, 'hatch_card')
    check('hatch: the species and the question', 'Mareep' in r[3] and 'Give a nickname?' in r[15], r[3:16])
    g.press('B', after=10)
    done = script_done(g)
    sp = g.rd('wPartySpecies', 2)[1]
    g.frames(60)
    shot(g, 'hatch_after')
    check('hatch, No: back on the map, the egg is a Mareep', done and sp != g.const('EGG'), sp)
    raw = nickname(g, 1)
    name = ''.join(chr(c - 0x80 + 65) if c < 0xa0 else chr(c - 0xa0 + 97) for c in raw[:raw.index(0x50)])
    check('hatch, No: its name is the species name', name == 'Mareep', name)


def case_wonder_trade():
    g = new([('SNORLAX', 50, None, ['TACKLE']), ('RATTATA', 5, None, ['TACKLE'])])
    b, a = g.sym['WonderTradeScript']
    g.run_script(f'\tdb farsjump_command\n\tdb {b}\n\tdw {a}\n')
    card = None
    for i in range(300):
        g.frames(20)
        r = rows(g)
        if r[0].strip() == 'Traded!':
            g.frames(20)
            card = rows(g)
            break
        g.press('A', after=5)
    check('Wonder Trade: the card shows "Traded!"', card is not None)
    if card:
        shot(g, 'trade_card')
        check('Wonder Trade: "From" and the OT in the box', card[15].strip().startswith('From') and len(card[15].strip()) > 5, card[15])
        g.press('A', after=10)
        for _ in range(60):
            g.frames(10)
            if g.rd('wScriptRunning') == 0:
                break
            g.press('A', after=4)
        g.frames(60)
        shot(g, 'trade_after')
        check('Wonder Trade: the script ends', g.rd('wScriptRunning') == 0)


CASES = [case_gift_no, case_gift_color, case_gift_yes, case_gift_box, case_gift_box_dvs, case_gift_ot, case_long_ability, case_gift_nuzlocke, case_hatch, case_wonder_trade]
if __name__ == '__main__':
    for c in CASES:
        if not ONLY or c.__name__ in ONLY:
            c()
    fails = [n for n, ok in RESULTS if not ok]
    print(f'{len(RESULTS) - len(fails)}/{len(RESULTS)} passed')
    sys.exit(1 if fails else 0)
