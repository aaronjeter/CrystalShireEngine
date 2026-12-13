#!/usr/bin/env python3
"""Huffman text compression model for dialogue (see macros/scripts/text.asm).

Usage (from the repo root, with rgbasm on the PATH or RGBDS=<dir>/):
  python3 tools/huffman.py            collect the corpus, train, write the model files
  python3 tools/huffman.py verify ROM check every compressed segment of a built ROM

The corpus is every segment the encoder compresses, as main-charmap bytes: the text
macros print it when assembled with -DHUFFMAN_CORPUS. Training writes:
  data/text/huffman_model.inc   symbols the encoder macros use
  data/text/huffman_tables.asm  the decoder's tables (engine/text/huffman.asm)
New or edited text doesn't need retraining: any byte can be encoded. Retraining
after large text changes keeps the model tuned.

Based on Polished Crystal's utils/huffman.py (Rangi42/polishedcrystal, PR #1697 by
vulcandth): a paired Huffman model with one code tree per previous character. This
version adds multi-letter word tokens and a frequency-ordered literal table.

Tokens (8-bit): 0..126 multi-letter tokens (letter pairs and words), 127..254
literals (LITERALS[token - 127]), 255 = escape + 8 bits of a raw character.
"""
import hashlib
import heapq
import os
import re
import subprocess
import sys
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODEL_INC = os.path.join(ROOT, 'data/text/huffman_model.inc')
TABLES_ASM = os.path.join(ROOT, 'data/text/huffman_tables.asm')

SPACE = 0x7f
ESCAPE = 0xff
FIRST_LITERAL = 0x7f
INF = 1 << 20
MARKER = 0x01  # "<CTXT>"
TERMINATORS = {0x50, 0x57, 0x58}  # "@", "<DONE>", "<PROMPT>"
VOWELS = {0x80, 0x84, 0x88, 0x8e, 0x94, 0xa0, 0xa4, 0xa8, 0xae, 0xb4}
# space and the line controls/terminators share one context
BOUNDARIES = {SPACE, 0x4e, 0x4f, 0x50, 0x51, 0x55, 0x57, 0x58}
N_FREQUENT = 60  # previous characters with a tree of their own (+3 shared trees)
# word tokens (main-charmap bytes, all >= $7f so the decoder can print them directly)
WORDS = [
    "a7a47f", "aeb47f", "7fb3a7", "a7a0b3", "a8b3a7", "b8aeb4", "aead7f", "aeb5a4",
    "b3ae7f", "b3d47f", "a7a4b1a4", "7fb3ae", "a7a8b2", "ada67f", "7faea5", "b3a7a4",
    "a0b5a4", "7fa7a0", "a4b27f", "a4b17f", "7fa8b3", "7fa1a4", "b3a77f", "7fabae",
    "a8b27f", "a47fa0", "a4a4af", "7fa8b2", "b1a0a8ada4b1", "a0aaa4", "a4a37f", "7fa8ad",
    "b3b3aba4", "a8a6a7b3", "7fadae", "7fb4af", "a0abab", "aeaeaa", "a0a2aa", "7fa07f",
    "a4ad7f", "aeada4", "7fb1a4", "b3b27f", "a0b27f", "7fb6a0", "aeb4a6a7", "aea57f",
    "7fa3ae", "aeade8", "a4a2b3", "a0b37f", "a7a8ad", "7fa5aeb1", "b4b17f", "a0adb3",
    "ada37f", "a8ad7f", "b4aba3", "aeac7f", "b3a4b1", "a4b5a4", "ae7fb3",
]


def ranked(counts):
    return sorted(counts, key=lambda token: (-counts[token], token))


def pairable(byte):
    return byte == SPACE or 0x80 <= byte <= 0x99 or 0xa0 <= byte <= 0xb9


def canonical_groups(frequencies):
    selected = [t for t in ranked(frequencies) if frequencies[t] >= 8][:160]
    weights = {token: frequencies[token] for token in selected}
    weights[ESCAPE] = 1 + sum(frequencies.values()) - sum(weights.values())
    if len(weights) == 1:
        weights[SPACE] = 1
    heap = [(weight, token, [token]) for token, weight in weights.items()]
    heapq.heapify(heap)
    lengths = Counter()
    serial = 256
    while len(heap) > 1:
        a, _, left = heapq.heappop(heap)
        b, _, right = heapq.heappop(heap)
        leaves = left + right
        lengths.update(leaves)
        heapq.heappush(heap, (a + b, serial, leaves))
        serial += 1
    if max(lengths.values()) > 17:
        raise ValueError('a Huffman code is longer than 17 bits')
    return [sorted(t for t in lengths if lengths[t] == n) for n in range(1, max(lengths.values()) + 1)]


def tree_lengths(trees):
    """Bits per token in each tree; a literal missing from a tree is escaped, a
    multi-letter token missing from it can't be used."""
    out = []
    for groups in trees:
        direct = {t: n for n, g in enumerate(groups, 1) for t in g}
        esc = direct[ESCAPE] + 8
        out.append([min(direct[t], esc) if t in direct else (esc if t >= FIRST_LITERAL else INF)
                    for t in range(256)])
    return out


def tree_codes(groups):
    code, table = 0, {}
    for n, g in enumerate(groups, 1):
        code <<= 1
        for t in g:
            table[t] = (n, code)
            code += 1
    return table


class Model:
    def __init__(self, segs, words=WORDS, n_frequent=N_FREQUENT):
        freq = Counter(b for s in segs for b in s)
        self.lit = {b: FIRST_LITERAL + i for i, b in enumerate(ranked(freq)[:ESCAPE - FIRST_LITERAL])}
        previous, adjacent = Counter(), Counter()
        for data in segs:
            previous.update(b for b in data[:-1] if b not in BOUNDARIES)
            adjacent.update((a, b) for a, b in zip(data, data[1:]) if pairable(a) and pairable(b))
        words = [bytes.fromhex(w) for w in words]
        assert all(min(w) >= SPACE for w in words)
        self.multi = {}
        for i, (a, b) in enumerate(ranked(adjacent)[:FIRST_LITERAL - len(words)]):
            self.multi[bytes((a, b))] = i
        for i, w in enumerate(words, len(self.multi)):
            self.multi[w] = i
        self.tok_len = {t: len(w) for w, t in self.multi.items()}
        self.lengths_set = sorted({len(w) for w in self.multi}, reverse=True)
        self.contexts = [0 if b in BOUNDARIES else 1 if b in VOWELS else 2 for b in range(256)]
        for i, b in enumerate(ranked(previous)[:n_frequent], 3):
            self.contexts[b] = i
        self.n_trees = 3 + min(n_frequent, len(previous))

    def parse(self, data, lengths):
        """Fewest bits for data, and the token chosen at each position (working
        backwards; a multi-letter token wins ties, the shorter of two wins)."""
        n = len(data)
        cost = [0] * (n + 1)
        choice = [0] * n
        for i in range(n - 1, -1, -1):
            bits = lengths[self.contexts[data[i - 1] if i else SPACE]]
            t = self.lit.get(data[i])
            if t is None or bits[t] >= bits[ESCAPE] + 8:
                tok, best = -1, bits[ESCAPE] + 8 + cost[i + 1]
            else:
                tok, best = t, bits[t] + cost[i + 1]
            for L in self.lengths_set:
                if i + L <= n:
                    m = self.multi.get(data[i:i + L])
                    if m is not None and bits[m] < INF and bits[m] + cost[i + L] <= best:
                        tok, best = m, bits[m] + cost[i + L]
            cost[i] = best
            choice[i] = tok
        return cost, choice

    def count(self, segs, lengths):
        counts = [Counter() for _ in range(self.n_trees)]
        total = []
        for data in segs:
            cost, choice = self.parse(data, lengths)
            total.append(cost[0])
            i = 0
            while i < len(data):
                tok = choice[i]
                c = counts[self.contexts[data[i - 1] if i else SPACE]]
                if tok < 0:
                    c[ESCAPE] += 1
                    i += 1
                else:
                    c[tok] += 1
                    i += self.tok_len[tok] if tok < FIRST_LITERAL else 1
        return counts, total

    def train(self, segs, rounds=10):
        counts, _ = self.count(segs, [[1] * 256] * self.n_trees)
        best = None
        for _ in range(rounds):
            trees = [canonical_groups(c) for c in counts]
            lengths = tree_lengths(trees)
            new_counts, bits = self.count(segs, lengths)
            size = sum(min(len(s), 1 + (b + 7) // 8) for s, b in zip(segs, bits))
            size += sum(2 + len(g) for t in trees for g in t)
            if best is None or size < best[0]:
                best = (size, trees, lengths)
            if new_counts == counts:
                break
            counts = new_counts
        self.trees, self.lengths = best[1], best[2]
        self.codes = [tree_codes(g) for g in self.trees]
        return self

    def encode(self, data):
        """The bytes the encoder macros write for one segment."""
        cost, choice = self.parse(data, self.lengths)
        if not 1 + (cost[0] + 7) // 8 < len(data):
            return bytes(data)
        acc, nbits, out, i = 0, 0, bytearray([MARKER]), 0
        while i < len(data):
            tab = self.codes[self.contexts[data[i - 1] if i else SPACE]]
            tok = choice[i]
            if tok < 0:
                n, c = tab[ESCAPE][0] + 8, tab[ESCAPE][1] << 8 | data[i]
                i += 1
            else:
                n, c = tab[tok]
                i += self.tok_len[tok] if tok < FIRST_LITERAL else 1
            acc, nbits = acc << n | c, nbits + n
            while nbits >= 8:
                nbits -= 8
                out.append(acc >> nbits & 0xff)
            acc &= (1 << nbits) - 1
        if nbits:
            out.append(acc << (8 - nbits) & 0xff)
        return bytes(out)

    def decode(self, rom, pos):
        """Decode the segment at rom[pos] as the game does; returns (bytes, end)."""
        if rom[pos] != MARKER:
            end = pos
            while rom[end] not in TERMINATORS:
                end += 1
            return bytes(rom[pos:end + 1]), end + 1
        rev = [{v: t for t, v in c.items()} for c in self.codes]
        inv_lit = {t: b for b, t in self.lit.items()}
        inv_multi = {t: w for w, t in self.multi.items()}
        p, bit = pos + 1, 0
        out = bytearray()

        def getbit():
            nonlocal p, bit
            v = rom[p] >> (7 - bit) & 1
            bit += 1
            if bit == 8:
                p, bit = p + 1, 0
            return v
        while True:
            table = rev[self.contexts[out[-1] if out else SPACE]]
            n = c = 0
            while (n, c) not in table:
                c, n = c << 1 | getbit(), n + 1
                if n > 24:
                    raise ValueError(f'bad code at {pos:#x}')
            tok = table[(n, c)]
            if tok == ESCAPE:
                v = 0
                for _ in range(8):
                    v = v << 1 | getbit()
                out.append(v)
            elif tok < FIRST_LITERAL:
                out += inv_multi[tok]
            else:
                out.append(inv_lit[tok])
            if out[-1] in TERMINATORS:
                return bytes(out), p + (1 if bit else 0)

    # --- output files ------------------------------------------------------
    def model_id(self):
        """A number naming this model: written into both files, checked by an assert."""
        return model_id(self.inc_def_lines())

    def write_inc(self, path):
        L = ['; Generated by tools/huffman.py; do not edit by hand.',
             '; Huffman text model symbols for the encoder (macros/scripts/text.asm).', '',
             f'DEF HUFFMAN_MODEL_ID EQU ${self.model_id():08X} ; checked in huffman_tables.asm', '']
        L += self.inc_def_lines()
        open(path, 'w', newline='\n').write('\n'.join(L) + '\n')

    def inc_def_lines(self):
        L = []
        for b in range(256):
            L.append(f'DEF _hfc_{b:02X} EQU {self.contexts[b]}')
        for b, t in sorted(self.lit.items()):
            L.append(f'DEF _hfl_{b:02X} EQU {t}')
        prefixes = set()
        for w, t in sorted(self.multi.items(), key=lambda x: x[1]):
            L.append(f'DEF _hfm_{w.hex().upper()} EQU {t}')
            for k in range(1, len(w)):
                prefixes.add(w[:k].hex().upper())
        for p in sorted(prefixes):
            L.append(f'DEF _hfp_{p} EQU 1')
        for ti, tab in enumerate(self.codes):
            for t, (n, c) in sorted(tab.items()):
                L.append(f'DEF _hfn_{ti}_{t:02X} EQU {n}')
                L.append(f'DEF _hfk_{ti}_{t:02X} EQU {c}')
        return L

    def write_tables(self, path):
        L = ['; Generated by tools/huffman.py; do not edit by hand.',
             '; Huffman text decoder tables (engine/text/huffman.asm).', '',
             f'\tassert HUFFMAN_MODEL_ID == ${self.model_id():08X}, \\',
             '\t\t"huffman_tables.asm and huffman_model.inc come from different runs of tools/huffman.py"', '',
             'HfContexts:', '; previous character -> 2 * tree']
        for i in range(0, 256, 16):
            L.append('\tdb ' + ', '.join(str(2 * c) for c in self.contexts[i:i + 16]))
        inv_lit = {t: b for b, t in self.lit.items()}
        L += ['', 'HfLiterals:', '; token - $7f -> character']
        lits = [inv_lit.get(t, 0) for t in range(FIRST_LITERAL, ESCAPE)]
        for i in range(0, len(lits), 16):
            L.append('\tdb ' + ', '.join(f'${b:02x}' for b in lits[i:i + 16]))
        L += ['', 'HfStrings:', '; token -> its characters (0-terminated)']
        inv_multi = {t: w for w, t in self.multi.items()}
        for t in range(len(inv_multi)):
            L.append(f'\tdw HfString{t}')
        for t in range(len(inv_multi)):
            L.append(f'HfString{t}: db ' + ', '.join(f'${b:02x}' for b in inv_multi[t]) + ', 0')
        L += ['', 'HfTrees:']
        for t in range(self.n_trees):
            L.append(f'\tdw HfTree{t}')
        for t, groups in enumerate(self.trees):
            L.append(f'HfTree{t}:')
            L.append('; per code length: number of codes, distance to the end of their symbols')
            rank = 0
            for g in groups:
                rank += len(g)
                L.append(f'\tdb {len(g)}')
                L.append(f'\tdb HfSymbols{t} + {rank} - @')
            L.append(f'HfSymbols{t}:')
            syms = [s for g in groups for s in g]
            for i in range(0, len(syms), 16):
                L.append('\tdb ' + ', '.join(f'${s:02x}' for s in syms[i:i + 16]))
            L.append(f'\tassert @ - HfTree{t} < 256')
        open(path, 'w', newline='\n').write('\n'.join(L) + '\n')


def model_id(def_lines):
    return int(hashlib.md5('\n'.join(def_lines).encode()).hexdigest()[:8], 16) & 0x7fffffff


def file_model_ids():
    """(the ID in huffman_model.inc, the ID its DEF lines give, the ID asserted in
    huffman_tables.asm)."""
    inc = open(MODEL_INC).read()
    m = re.search(r'^DEF HUFFMAN_MODEL_ID EQU \$([0-9A-F]+)', inc, re.M)
    defs = [l for l in inc.splitlines() if l.startswith('DEF _hf')]
    a = re.search(r'assert HUFFMAN_MODEL_ID == \$([0-9A-F]+)', open(TABLES_ASM).read())
    return (int(m.group(1), 16) if m else None, model_id(defs), int(a.group(1), 16) if a else None)


# --- corpus and verification -----------------------------------------------------
def rom_objects():
    text = open(os.path.join(ROOT, 'Makefile')).read()
    block = re.search(r'^rom_obj := \\\n((?:.*\\\n)*.*\n)', text, re.M).group(1)
    return re.findall(r'([\w/]+)\.o', block)


def assemble_print(flag):
    """Assemble every object with -D<flag> and return the lines it prints."""
    rgbasm = os.environ.get('RGBDS', '') + 'rgbasm'
    out = []
    for obj in rom_objects():
        r = subprocess.run([rgbasm, '-Q8', '-P', 'includes.asm', '-D' + flag, '-o',
                            os.devnull, obj + '.asm'], cwd=ROOT, capture_output=True, text=True)
        if r.returncode:
            sys.exit(f'{obj}.asm: rgbasm failed\n{r.stderr[-2000:]}')
        out += r.stdout.splitlines()
    return out


def collect_corpus():
    return [bytes.fromhex(l.split()[1]) for l in assemble_print('HUFFMAN_CORPUS') if l.startswith('HRAW ')]


def train(segs):
    m = Model(segs).train(segs)
    stored = sum(len(m.encode(s)) for s in segs)
    tables = 256 + (ESCAPE - FIRST_LITERAL) + 2 * len(m.multi) + sum(len(w) + 1 for w in m.multi) \
        + 2 * m.n_trees + sum(2 + len(g) for t in m.trees for g in t)
    raw = sum(len(s) for s in segs)
    print(f'{len(segs)} segments, {raw:,} bytes -> {stored:,} (+{tables:,} of tables); '
          f'{m.n_trees} trees, {len(m.multi)} multi-letter tokens; '
          f'longest code {max(n for c in m.codes for n, _ in c.values())} bits')
    for s in segs:
        e = m.encode(s)
        assert m.decode(e + b'\0' * 4, 0)[0] == s
    return m


def verify(rom_path):
    """Decode every segment the encoder logged (with the decoder's own tables) and
    check it against its raw text and the ROM."""
    log = [l.split() for l in assemble_print('HUFFMAN_LOG') if l.startswith('HSEG ')]
    segs = [(bytes.fromhex(r), bytes.fromhex(o)) for _, r, o in log]
    rom = open(rom_path, 'rb').read()
    m = load_tables()
    bad = 0
    inc_id, defs_id, tables_id = file_model_ids()
    if not inc_id == defs_id == tables_id == m.model_id():
        bad += 1
        print(f'model ID mismatch: huffman_model.inc says {inc_id}, its DEF lines give {defs_id}, '
              f'huffman_tables.asm asserts {tables_id}, the tables rebuild {m.model_id()}')
    for raw, out in segs:
        d, end = m.decode(out + b'\0' * 4, 0)
        if d != raw or end != len(out) or out not in rom:
            bad += 1
            if bad <= 5:
                print('mismatch:', raw.hex(), out.hex())
    comp = sum(o[0] == MARKER for _, o in segs)
    print(f'{len(segs)} segments ({comp} compressed), {sum(len(r) for r, _ in segs):,} -> '
          f'{sum(len(o) for _, o in segs):,} bytes: {bad} mismatches')
    return bad == 0


def load_tables():
    """A decoder built from huffman_tables.asm (the game's own data)."""
    text = open(TABLES_ASM).read()

    def block(label):
        body = text.split(label + ':\n', 1)[1]
        vals = []
        for line in body.splitlines():
            if not line.startswith(('\tdb', ';')):
                break
            if line.startswith('\tdb'):
                vals += [int(x.strip().lstrip('$'), 16 if '$' in x else 10) for x in line[4:].split(',')]
        return vals
    m = Model.__new__(Model)
    m.contexts = [c // 2 for c in block('HfContexts')]
    m.lit = {b: FIRST_LITERAL + i for i, b in enumerate(block('HfLiterals')) if b}  # 0 = an unused slot
    m.multi = {}
    for t, body in re.findall(r'HfString(\d+): db (.*)', text):
        m.multi[bytes(int(x.strip()[1:], 16) for x in body.split(',')[:-1])] = int(t)
    trees = []
    for t, counts, syms in re.findall(r'HfTree(\d+):\n;[^\n]*\n((?:\tdb \d+\n\tdb HfSymbols[^\n]*\n)*)HfSymbols\d+:\n((?:\tdb \$[^\n]*\n)*)', text):
        n = [int(x) for x in re.findall(r'\tdb (\d+)\n', counts)]
        sy = [int(x, 16) for x in re.findall(r'\$([0-9a-f]{2})', syms)]
        groups, i = [], 0
        for c in n:
            groups.append(sy[i:i + c])
            i += c
        trees.append(groups)
    m.trees = trees
    m.codes = [tree_codes(g) for g in trees]
    return m


def main():
    if len(sys.argv) > 2 and sys.argv[1] == 'verify':
        sys.exit(0 if verify(sys.argv[2]) else 1)
    segs = collect_corpus()
    m = train(segs)
    m.write_inc(MODEL_INC)
    m.write_tables(TABLES_ASM)
    print('wrote', os.path.relpath(MODEL_INC, ROOT), 'and', os.path.relpath(TABLES_ASM, ROOT))


if __name__ == '__main__':
    main()
