"""Check cards.csv, then build the print PDFs in both designs, with blank cards to write on.

    pip install typst
    python build.py
    python build.py --label "INTERNAL"    # prints a line at the foot of every card
"""
import argparse
import csv
import sys
from collections import Counter
from pathlib import Path

here = Path(__file__).resolve().parent
forbidden = [f"forbidden_{i}" for i in range(1, 6)]
columns = ["category", "difficulty", "word", *forbidden, "line_break"]


def plain(s):
    return "".join(c for c in s.lower() if c not in " -|")


def cjk(s):
    return any("\u2e80" <= c <= "\u9fff" or "\uac00" <= c <= "\ud7af" or "\u3040" <= c <= "\u30ff" for c in s)


def problems(path):
    """Return every mistake in the card list as a readable line."""
    out, seen = [], {}
    with open(path, encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)
        if reader.fieldnames != columns:
            return ["the first row must be: " + ",".join(columns)]
        for n, r in enumerate(reader, 2):
            if None in r or None in r.values():
                out.append(f"row {n}: expected {len(columns)} columns; quote any value that contains a comma")
                continue
            word, bans = r["word"], [r[k] for k in forbidden]
            if not r["category"] or not word:
                out.append(f"row {n}: category or word is empty")
            if r["difficulty"] not in ("1", "2", "3"):
                out.append(f"row {n} ({word}): difficulty must be 1, 2 or 3")
            if not all(bans):
                out.append(f"row {n} ({word}): needs five forbidden words")
            if len({b.lower() for b in bans}) < 5:
                out.append(f"row {n} ({word}): the same forbidden word twice")
            if any(b and plain(b) == plain(word) for b in bans):
                out.append(f"row {n} ({word}): the word itself is in its forbidden list")
            if r["line_break"] and plain(r["line_break"]) != plain(word):
                out.append(f"row {n} ({word}): line_break does not spell the word")
            if r["line_break"].count("|") > 1:
                out.append(f"row {n} ({word}): line_break may use | only once")
            if cjk("".join(r.values())):
                out.append(f"row {n} ({word}): the fonts have no Chinese, Japanese or Korean characters")
            if plain(word) in seen:
                out.append(f"row {n} ({word}): same word as row {seen[plain(word)]}")
            seen.setdefault(plain(word), n)
    return out


parser = argparse.ArgumentParser()
parser.add_argument("--label", default="", help="short text for the foot of every card")
label = parser.parse_args().label

# Remove old PDFs first, so a failed build never leaves a stale deck behind.
designs = {"original": "deck.typ", "blot": "deck_blot.typ"}
sides = {"single_sided": "no", "double_sided": "yes"}
kinds = {"": "no", "blank_": "yes"}  # the deck, and blank cards to write on
pdfs = {here / "print" / f"{design}_{kind}{side}.pdf": (source, backs, blank)
        for design, source in designs.items() for kind, blank in kinds.items() for side, backs in sides.items()}
for pdf in pdfs:
    pdf.unlink(missing_ok=True)

found = problems(here / "cards.csv")
if found:
    sys.exit("cards.csv needs fixing:\n  " + "\n  ".join(found))

with open(here / "cards.csv", encoding="utf-8-sig", newline="") as f:
    counts = Counter(r["category"] for r in csv.DictReader(f))
print(sum(counts.values()), "cards:", ", ".join(f"{c} {n}" for c, n in counts.items()))

import typst  # noqa: E402  (after the check, which needs no install)

(here / "print").mkdir(exist_ok=True)
for pdf, (source, backs, blank) in pdfs.items():
    try:
        typst.compile(here / source, output=pdf, font_paths=[here / "fonts"],
                      sys_inputs={"backs": backs, "blank": blank, "label": label})
    except typst.TypstError as e:
        sys.exit(f"Not built. {e}")
    print("wrote", pdf.relative_to(here))
