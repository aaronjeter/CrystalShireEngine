#!/usr/bin/env python3
"""Hints and tables for FillPic (engine/battle/fill_pic.asm), which scales a Pokemon pic to
fill a 4x4-tile cell: data/pokemon/small_pic_hints.asm and data/battle/fill_tables.asm.

    python3 tools/small_pic_hints.py [REPO] [--check]
    python3 tools/small_pic_hints.py [REPO] --sheet OUT.png [NAME ...]

A pic is cropped to its content and shrunk only as far as it must to fit 30x32 pixels: each
row and column of the small pic is one row or column of the pic, or two merged. The hints
say which: the pairs are chosen where the two differ least, at most 3 pairs away from an
even spread. They are 12 bytes a pic: the content's left and top, the small pic's width and
height, then 4 bytes of bits for the columns and 4 for the rows (bit 7 first; 1 = a pair).

scale() is what the game does with them, step for step:
  - outside: the white pixels in a straight run of white from one of the pic's four sides;
  - outline: the black pixels beside the outside or the pic's edge, diagonals included;
  - a pixel of the small pic with an outline pixel in it is black. Otherwise one pixel is
    copied; of two, two blacks are black, one black is the other colour and a line, else
    the darker; of four, three blacks are black, else the most common other colour (the
    darker on a tie), and a line when two are black;
  - a line turns black unless two different colours lie on its two sides (left and right,
    above and below, or diagonally) and no such pair is one colour. Black, other lines and
    the cell outside the pic are not colours.

--check exits with 1 if a file is out of date. --sheet draws full and small pics side by
side for the named gfx/pokemon folders (all of them without names).
"""
import os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import shrink_table as st

HINTS = 'data/pokemon/small_pic_hints.asm'
TABLES = 'data/battle/fill_tables.asm'
MAXW, MAXH, CELL = 30, 32, 32
SPREAD = 3  # how far the pairs may stray from an even spread
NO_PIC = (0, 0, [1], [1])


def exterior(px):
    n = len(px)
    e = [[False] * n for _ in range(n)]
    for y in range(n):
        for xs in (range(n), range(n - 1, -1, -1)):
            for x in xs:
                if px[y][x]:
                    break
                e[y][x] = True
    for x in range(n):
        for ys in (range(n), range(n - 1, -1, -1)):
            for y in ys:
                if px[y][x]:
                    break
                e[y][x] = True
    return e


def outline(px, e):
    n = len(px)
    out = lambda y, x: not (0 <= y < n and 0 <= x < n) or e[y][x]
    return [[px[y][x] == 3 and any(out(y + dy, x + dx) for dy in (-1, 0, 1) for dx in (-1, 0, 1))
             for x in range(n)] for y in range(n)]


def rule4(c):
    n3 = c.count(3)
    if n3 >= 3:
        return 3, False
    n = [c.count(i) for i in range(3)]
    return max(i for i in range(3) if n[i] == max(n)), n3 == 2


def rule2(a, b):
    if a == 3 and b == 3:
        return 3, False
    if a == 3:
        return b, True
    if b == 3:
        return a, True
    return max(a, b), False


def groups(n, m, cost):
    """n rows as m groups of 1 or 2: the cheapest pairs, cost[i] for rows i and i + 1."""
    k = n - m
    if k <= 0:
        return [1] * n
    INF = float('inf')
    f = [[INF] * (k + 2) for _ in range(n + 3)]
    back = {}
    f[0][0] = 0
    for x in range(n):
        for j in range(k + 1):
            if f[x][j] == INF or abs(j - x * k / n) > SPREAD:
                continue
            if f[x][j] < f[x + 1][j]:
                f[x + 1][j] = f[x][j]
                back[(x + 1, j)] = 1
            if x + 1 < n and j < k and f[x][j] + cost[x] < f[x + 2][j + 1]:
                f[x + 2][j + 1] = f[x][j] + cost[x]
                back[(x + 2, j + 1)] = 2
    out, x, j = [], n, k
    while x > 0:
        g = back[(x, j)]
        out.append(g)
        x -= g
        j -= g - 1
    return out[::-1]


def hints(px):
    """(left, top, column groups, row groups) for a pic as rows of colours."""
    e = exterior(px)
    n = len(px)
    ys = [y for y in range(n) if not all(e[y])]
    xs = [x for x in range(n) if not all(e[y][x] for y in range(n))]
    if not ys:
        return NO_PIC
    y0, x0 = ys[0], xs[0]
    c = [row[x0:xs[-1] + 1] for row in px[y0:ys[-1] + 1]]
    h, w = len(c), len(c[0])
    sc = min(1.0, MAXW / w, MAXH / h)
    ow = min(max((w + 1) // 2, int(round(w * sc))), MAXW, w)
    oh = min(max((h + 1) // 2, int(round(h * sc))), MAXH, h)
    differ = lambda a, b: sum((p != q) * (1 + (p == 3 or q == 3)) for p, q in zip(a, b))
    cols = list(zip(*c))
    return (x0, y0, groups(w, ow, [differ(cols[i], cols[i + 1]) for i in range(w - 1)]),
            groups(h, oh, [differ(c[i], c[i + 1]) for i in range(h - 1)]))


def scale(px, hint):
    """The small pic bottom-centre in a 32x32 cell, as rows of colours."""
    x0, y0, gx, gy = hint
    o = outline(px, exterior(px))
    ow, oh = len(gx), len(gy)
    v = [[None] * (ow + 2) for _ in range(oh + 2)]
    line = set()
    sy = y0
    for y, hy in enumerate(gy):
        sx = x0
        for x, wx in enumerate(gx):
            c = [px[sy + j][sx + i] for j in range(hy) for i in range(wx)]
            if any(o[sy + j][sx + i] for j in range(hy) for i in range(wx)):
                r, ln = 3, False
            elif len(c) == 1:
                r, ln = c[0], False
            elif len(c) == 2:
                r, ln = rule2(*c)
            else:
                r, ln = rule4(c)
            v[y + 1][x + 1] = r
            if ln:
                line.add((y + 1, x + 1))
            sx += wx
        sy += hy
    colour = lambda y, x: None if v[y][x] in (None, 3) or (y, x) in line else v[y][x]
    black = []
    for y, x in line:
        same = diff = 0
        for dy, dx in ((0, 1), (1, 0), (1, 1), (1, -1)):
            a, b = colour(y - dy, x - dx), colour(y + dy, x + dx)
            if a is not None and b is not None:
                same += a == b
                diff += a != b
        if same or not diff:
            black.append((y, x))
    for y, x in black:
        v[y][x] = 3
    cell = [[0] * CELL for _ in range(CELL)]
    left = (CELL - ow) // 2
    for y in range(oh):
        cell[CELL - oh + y][left:left + ow] = v[y + 1][1:-1]
    return cell


def small_tiles(repo, name, side):
    """The 16 tiles FillPic makes for a pic."""
    px = st.load_pic(repo, name, side)
    return st.pixels_to_tiles(scale(px, hints(px)))


def hint_bytes(hint):
    x0, y0, gx, gy = hint
    bits = lambda g: list(int(''.join('1' if v == 2 else '0' for v in g).ljust(32, '0'), 2).to_bytes(4, 'big'))
    return [x0, y0, len(gx), len(gy)] + bits(gx) + bits(gy)


def species_pics(repo):
    """Folders by PokemonPicPointers and UnownPicPointers entry (None: no pic), front then back."""
    folder = {}
    for l in open(f'{repo}/gfx/pics.asm', encoding='latin-1'):
        m = re.match(r'(\w+):\s*INCBIN "gfx/pokemon/(\w+)/(front|back)', l)
        if m:
            folder[m.group(1)] = m.group(2)

    def entries(path, label):
        out, on = [], False
        for l in open(path, encoding='latin-1'):
            l = l.split(';')[0].strip()
            if l.startswith(label):
                on = True
            elif on and l.startswith('dba '):
                out.append(folder[l[4:].strip()])
            elif on and l.startswith('dbw '):
                out.append(None)
        return out
    return (entries(f'{repo}/data/pokemon/pic_pointers.asm', 'PokemonPicPointers::'),
            entries(f'{repo}/data/pokemon/unown_pic_pointers.asm', 'UnownPicPointers::'))


def hints_text(repo):
    mons, unown = species_pics(repo)
    lines = ['; Generated by tools/small_pic_hints.py: do not edit.',
             '; How FillPic (engine/battle/fill_pic.asm) scales each pic: the left and top of its content,',
             "; the small pic's width and height, then which of its columns and of its rows are two of",
             "; the pic's merged (bit 7 first). In the order of PokemonPicPointers and UnownPicPointers.",
             '']
    for label, names in (('SmallPicHints::', mons), ('UnownSmallPicHints::', unown)):
        lines.append(label)
        for i, name in enumerate(names):
            side = 'back' if i % 2 else 'front'
            b = hint_bytes(hints(st.load_pic(repo, name, side)) if name else NO_PIC)
            lines.append('\tdb ' + ', '.join(f'{v:2}' for v in b[:4]) + ', ' + ', '.join(f'${v:02x}' for v in b[4:])
                         + (f' ; {name} {side}' if name else ' ; no pic'))
        lines.append(f'\tassert @ - {label[:-2]} == {len(names)} * FILL_HINT_SIZE')
        lines.append('')
    return '\n'.join(lines)


def tables_text():
    pairs = [(a, b) for a in range(4) for b in range(a, 4)]
    code = lambda x, y: 10 if (x | y) & 4 else pairs.index((min(x, y), max(x, y)))
    flag = lambda r: r[0] | (0x80 if r[1] else 0)
    page = [0] * 256
    for i in range(64):
        page[i] = code(i & 7, i >> 3)
        page[128 + i] = page[i] << 4
    for c, (a, b) in enumerate(pairs):
        page[64 + c] = flag(rule2(a, b))
    page[64 + 10] = 3
    quad = [0] * 256
    for ca in range(11):
        for cb in range(11):
            quad[ca | cb << 4] = 3 if 10 in (ca, cb) else flag(rule4(list(pairs[ca]) + list(pairs[cb])))
    rows = lambda t: ['\tdb ' + ', '.join(f'${v:02x}' for v in t[r:r + 16]) for r in range(0, 256, 16)]
    return '\n'.join(['; Generated by tools/small_pic_hints.py: do not edit.',
                      "; A pixel is its colour, plus 4 if it is outline. Two pixels' code: 0-9 for their two colours",
                      '; in either order, 10 if either is outline.',
                      '; FillPairTable: +$00 the code of two pixels (the first, plus 8 times the second);',
                      '; +$40 by code, the pixel the two become (bit 7: a line and a colour); +$80 the code times 16.',
                      'FillPairTable:'] + rows(page) +
                     ['; by two codes (the second times 16), the pixel the four become',
                      'FillQuadTable:'] + rows(quad) + ['\tassert @ - FillPairTable == $200', ''])


def sheet(repo, out, names):
    from PIL import Image
    names = names or st.pic_folders(repo)
    per_row = min(10, len(names))
    cw, ch = 56 + 64 + 48 + 64 + 12, 64 + 4
    im = Image.new('L', (per_row * cw, -(-len(names) // per_row) * ch), 255)
    for i, name in enumerate(names):
        ox, oy = (i % per_row) * cw, (i // per_row) * ch
        for side, x in (('front', 0), ('back', 56 + 64 + 4)):
            px = st.load_pic(repo, name, side)
            full = Image.new('L', (len(px), len(px)))
            full.putdata([st.GREYS[c] for row in px for c in row])
            im.paste(full, (ox + x + (56 if side == 'front' else 48) - len(px), oy + 64 - len(px)))
            small = Image.new('L', (CELL, CELL))
            small.putdata([st.GREYS[c] for row in scale(px, hints(px)) for c in row])
            im.paste(small.resize((64, 64), Image.NEAREST), (ox + x + (56 if side == 'front' else 48), oy))
    im.save(out)


def main():
    argv = sys.argv[1:]
    flags = [a for a in argv if a.startswith('--')]
    args = [a for a in argv if not a.startswith('--')]
    repo = '.'
    if args and os.path.isdir(args[0]) and os.path.exists(f'{args[0]}/main.asm'):
        repo = args.pop(0)
    if '--sheet' in flags:
        sheet(repo, args[0], args[1:])
        return
    stale = False
    for rel, text in ((TABLES, tables_text()), (HINTS, hints_text(repo))):
        path = f'{repo}/{rel}'
        old = open(path, encoding='latin-1', newline='').read().replace('\r\n', '\n') if os.path.exists(path) else None
        if '--check' in flags:
            print(f'{rel}: ' + ('up to date' if old == text else 'out of date: run tools/small_pic_hints.py'))
            stale |= old != text
        elif old != text:
            open(path, 'w', encoding='latin-1', newline='\n').write(text)
            print(f'wrote {rel}')
        else:
            print(f'{rel}: unchanged')
    sys.exit(1 if stale else 0)


if __name__ == '__main__':
    main()
