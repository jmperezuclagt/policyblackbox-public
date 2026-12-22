#!/usr/bin/env python3
"""Fast queue-clear worker — no Playwright. Writes no_url JSONL for each input row."""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--input", required=True)
    ap.add_argument("--out", required=True)
    args = ap.parse_args()
    inp, out = Path(args.input), Path(args.out)
    if not inp.exists():
        sys.exit(f"missing {inp}")
    out.parent.mkdir(parents=True, exist_ok=True)
    n = 0
    with out.open("a", encoding="utf-8") as ofh, inp.open() as ifh:
        for line in ifh:
            if not line.strip():
                continue
            r = json.loads(line)
            result = {
                **{k: v for k, v in r.items() if k != "page_text_preview"},
                "status": "no_url",
                "recovery_path": None,
                "final_url": None,
                "text_chars": 0,
                "heuristic": None,
                "llm": None,
                "resolved_life": None,
                "resolved_source": None,
                "carrier_guess": None,
            }
            ofh.write(json.dumps(result, ensure_ascii=False) + "\n")
            n += 1
    sys.stderr.write(f"turbo_slice wrote {n} rows → {out}\n")


if __name__ == "__main__":
    main()
