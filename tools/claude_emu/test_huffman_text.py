"""Huffman text: print text boxes on two builds and compare every screen.

    python3 test_huffman_text.py NEW.gbc NEW.sym NEW.state OLD.gbc OLD.sym OLD.state [N] [label ...]

Prints each text (`farwritetext`, then `waitbutton`) on both ROMs from their boot
states and records the screen at every change, with the frame it changed on;
A is pressed whenever the screen has been still for 40 frames. The screens must
be identical; the timing is reported (it may differ by a few frames, since
decoding takes time). Without labels: N texts (default 300) picked at random
(seed 1) from the .sym labels ending in "Text" that start with a text command.
TEXT_SPEED=instant|fast|mid|slow sets the text speed option first.
"""
import random
import re
import sys

from harness import H

TX_START, TX_FAR = 0x00, 0x16


def text_labels(sym, rom):
    out = []
    for line in open(sym):
        m = re.match(r'^([0-9a-f]{2}):([0-9a-f]{4}) ([^.\s]*Text)$', line)
        if m:
            bank, addr = int(m.group(1), 16), int(m.group(2), 16)
            off = bank * 0x4000 + addr - (0x4000 if bank else 0)
            if addr >= 0x4000 and rom[off] in (TX_START, TX_FAR):
                out.append(m.group(3))
    return out


def sym_addr(path, label):
    for line in open(path):
        m = re.match(r'^([0-9a-f]{2}):([0-9a-f]{4}) (\S+)$', line)
        if m and m.group(3) == label:
            return int(m.group(1), 16), int(m.group(2), 16)
    raise KeyError(label)


SPEED = None  # TEXT_SPEED=instant/fast/mid/slow: the text speed option to use


def screens(g, state, label, limit=8000):
    g.load(state)
    if SPEED is not None:
        g.wr('wOptions', g.rd('wOptions') & ~7 | SPEED)
    bank, addr = sym_addr(g.sym_path, label)
    g.run_script(f'\topentext\n\tdb farwritetext_command, {bank}\n\tdw {addr}\n'
                 '\twaitbutton\n\tclosetext\n\tend')
    seq, last, still, changed = [], None, 0, True
    for f in range(limit):
        g.frames(1)
        t = g.screen_text()
        if t != last:
            seq.append((f, t))
            last, still, changed = t, 0, True
        else:
            still += 1
        if still == 40:
            if not changed:
                break
            g.press('A', 4, 0)
            changed = False
            still = 0
    return seq


def main():
    global SPEED
    import os
    if os.environ.get('TEXT_SPEED'):
        SPEED = {'instant': 0, 'fast': 1, 'mid': 3, 'slow': 5}[os.environ['TEXT_SPEED']]
    new = H(sys.argv[1], None, sys.argv[2])
    new.sym_path = sys.argv[2]
    old = H(sys.argv[4], None, sys.argv[5])
    old.sym_path = sys.argv[5]
    args = sys.argv[7:]
    n = int(args.pop(0)) if args and args[0].isdigit() else 300
    if args:
        labels = args
    else:
        rom = open(sys.argv[1], 'rb').read()
        common = sorted(set(text_labels(sys.argv[2], rom)) & set(text_labels(sys.argv[5], open(sys.argv[4], 'rb').read())))
        random.seed(1)
        labels = random.sample(common, min(n, len(common)))
    bad = 0
    slower = []
    for i, label in enumerate(labels):
        a = screens(new, sys.argv[3], label)
        b = screens(old, sys.argv[6], label)
        if [t for _, t in a] != [t for _, t in b]:
            bad += 1
            print(f'DIFF {label}')
            for (fa, ta), (fb, tb) in zip(a, b):
                if ta != tb:
                    print('  new:\n' + ta[-7 * 21:] + '\n  old:\n' + tb[-7 * 21:])
                    break
            else:
                print(f'  {len(a)} vs {len(b)} screens')
        else:
            slower.append(a[-1][0] - b[-1][0])
        if (i + 1) % 50 == 0:
            print(f'{i + 1}/{len(labels)}, {bad} different', flush=True)
    print(f'{len(labels)} texts: {bad} different; frames new - old: '
          f'min {min(slower, default=0)}, max {max(slower, default=0)}, '
          f'mean {sum(slower) / max(len(slower), 1):.2f}')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
