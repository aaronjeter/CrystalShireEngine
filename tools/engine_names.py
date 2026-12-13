#!/usr/bin/env python3
"""Writes the lists of game-defined names that engine code uses.

constants/engine_event_flags.asm: every EVENT_* name in the engine's code.
Each game defines these in game/event_flags.asm, or gives an unused one a
scratch bit with no_engine_flag.
constants/engine_flag_names.asm: every ENGINE_* name in the engine's code.
Each game defines these in game/engine_flags.asm and game/engine_flags_table.asm.
ram/engine_saved_ram.asm: every saved RAM label (a label defined in
game/save_*.asm) that engine code uses. Labels made by macros or loops
(wPartyMon1...) aren't listed: a missing one is a link error.

Usage: tools/engine_names.py [ROOT] [--check]
--check prints the differences and exits 1 instead of writing.
"""
import glob
import os
import re
import sys

ENGINE_DIRS = ['engine', 'home', 'macros', 'audio', 'mobile', 'ram']
ENGINE_FILES = ['main.asm', 'home.asm', 'audio.asm', 'ram.asm']

LISTS = [
    # (output file, name pattern, macro, header)
    ('constants/engine_event_flags.asm', r'\bEVENT_[A-Z0-9_]*[A-Z0-9]\b', 'engine_event',
     '; Event flag names that engine code uses (written by tools/engine_names.py).\n'
     '; Each game defines them in game/event_flags.asm, or gives an unused one a\n'
     '; scratch bit with no_engine_flag.\n'),
    ('constants/engine_flag_names.asm', r'\bENGINE_[A-Z0-9_]*[A-Z0-9]\b', 'engine_flag_name',
     '; Engine flag names that engine code uses (written by tools/engine_names.py).\n'
     '; Each game defines them in game/engine_flags.asm, with a row in\n'
     '; game/engine_flags_table.asm (a spare saved bit for a feature it lacks).\n'),
    ('ram/engine_saved_ram.asm', r'\b[ws][A-Z]\w*', 'engine_ram',
     '; Saved RAM labels that engine code uses (written by tools/engine_names.py).\n'
     '; Each game defines them in game/save_wram.asm, game/save_wram_2.asm or\n'
     '; game/save_sram.asm. Included at the end of ram.asm.\n',
     'game/save_*.asm'),
]


def engine_sources(root):
    for d in ENGINE_DIRS:
        for base, _, files in os.walk(os.path.join(root, d)):
            for f in files:
                if f.endswith('.asm'):
                    yield os.path.join(base, f)
    for f in ENGINE_FILES:
        p = os.path.join(root, f)
        if os.path.exists(p):
            yield p


def strip_comment(line):
    out, q = [], False
    for c in line:
        if c == '"':
            q = not q
        elif c == ';' and not q:
            break
        out.append(c)
    return ''.join(out)


def collect(root, pattern):
    names = set()
    rx = re.compile(pattern)
    for p in engine_sources(root):
        with open(p, encoding='latin-1') as f:
            for line in f:
                names.update(rx.findall(strip_comment(line)))
    return sorted(names)


def render(header, macro, names):
    return header + '\n' + ''.join(f'\t{macro} {n}\n' for n in names)


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    root = args[0] if args else '.'
    check = '--check' in sys.argv
    bad = False
    for path, pattern, macro, header, *defined_in in LISTS:
        names = collect(root, pattern)
        if defined_in:
            labels = set()
            for g in glob.glob(os.path.join(root, defined_in[0])):
                with open(g, encoding='latin-1') as f:
                    labels.update(re.findall(r'^([A-Za-z_]\w*)::', f.read(), re.M))
            names = [n for n in names if n in labels]
        text = render(header, macro, names)
        full = os.path.join(root, path)
        old = open(full, encoding='latin-1').read() if os.path.exists(full) else ''
        if check:
            if old != text:
                bad = True
                want = set(text.split('\n')); have = set(old.split('\n'))
                for l in sorted(want - have):
                    print(f'{path}: missing {l.strip()}')
                for l in sorted(have - want):
                    print(f'{path}: extra {l.strip()}')
        elif old != text:
            with open(full, 'w', encoding='latin-1', newline='\n') as f:
                f.write(text)
            print(f'wrote {path}')
    sys.exit(1 if bad else 0)


main()
