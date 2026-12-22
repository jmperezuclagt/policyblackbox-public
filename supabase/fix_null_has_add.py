#!/usr/bin/env python3
"""Patches the recurring agent mistake: a bare `NULL,` left on the has_add
line (column is NOT NULL). Finds `NULL,\n` immediately followed by a line
ending in `has_add ...` position heuristically by column count — simpler:
this schema's row tuples always have has_add as the line right after
tier_notes' closing quote+comma. We match ",\n   NULL,\n" that sits between
a long quoted string and a boolean-shaped next line, replacing it with
"false," (conservative default — don't claim AD&D bundling wasn't verified).
"""
import re
import sys

for path in sys.argv[1:]:
    with open(path) as f:
        src = f.read()
    # tier_notes line ends with '<text>',  then next line is bare NULL,
    fixed = re.sub(r"(',\n\s*)NULL,(\n)", r"\1false,\2", src)
    if fixed != src:
        with open(path, "w") as f:
            f.write(fixed)
        print(f"patched {path}")
    else:
        print(f"no change {path}")
