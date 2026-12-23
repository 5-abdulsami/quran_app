"""Builds assets/names/names.json: the 99 Names with English and Urdu meanings.

    python tool/names/build_names.py

The list, in the order of Jami at-Tirmidhi 3507, and its meanings are from
https://github.com/teamsazen/asmaulhusna (MIT, assets/licenses/MIT-99-names.txt),
at a fixed commit. [CORRECTIONS] replaces the meanings that belonged to
another Name or missed the sense; the Urdu ones were checked against two
other published lists (anno143/99-Names-of-Allah-Asma-ul-Husna-JSON-Dataset
and RochTools/allah-99-name).
"""

import json
import re
import urllib.request
from pathlib import Path

COMMIT = "f3157fd0c5df86439c77aff8abdaf5fe074dffe7"
SOURCE = (
    f"https://raw.githubusercontent.com/teamsazen/asmaulhusna/{COMMIT}"
    "/native/app/src/main/java/com/muzamil/asmaulhusna/data/Names.kt"
)
OUT = Path(__file__).parents[2] / "assets/names/names.json"

# number: (English, Urdu); None keeps the source's.
CORRECTIONS = {
    2: ("The Especially Merciful", "نہایت رحم کرنے والا"),
    6: (None, "امن دینے والا"),
    9: (None, "زبردست"),
    12: (None, "بغیر نمونے کے پیدا کرنے والا"),
    15: (None, "سب پر غالب"),
    18: (None, "فیصلہ کرنے والا، کھولنے والا"),
    20: ("The Withholder", None),
    21: ("The Expander", "کشادگی دینے والا"),
    30: (None, "باریک بین، مہربان"),
    36: (None, "بلند مرتبہ"),
    37: (None, "سب سے بڑا"),
    43: (None, "نگرانی کرنے والا"),
    45: ("The All-Encompassing", None),
    50: (None, "گواہ"),
    52: ("The Trustee", None),
    55: ("The Protector", None),
    62: (None, "ہمیشہ زندہ رہنے والا"),
    63: ("The Sustainer", None),
    64: ("The Finder", None),
    68: ("The Eternal Refuge", None),
    70: (None, "پوری قدرت والا"),
    71: ("The One who brings forward", "آگے کرنے والا"),
    72: (None, "پیچھے کرنے والا"),
    73: (None, "سب سے پہلا"),
    74: (None, "سب کے بعد"),
    76: ("The Hidden", None),
    78: (None, "بلند و برتر"),
    88: ("The Self-Sufficient", None),
    89: (None, "غنی کرنے والا"),
    93: (None, "نور"),
    95: (None, "انوکھا پیدا کرنے والا"),
    96: (None, "ہمیشہ باقی رہنے والا"),
    98: (None, "راہ دکھانے والا"),
    99: ("The Patient", "صبر کرنے والا"),
}


def main():
    source = urllib.request.urlopen(SOURCE, timeout=60).read().decode("utf-8")
    text = r'"((?:[^"\\]|\\.)*)"'
    rows = re.findall(
        rf"DivineName\((\d+), {text}, {text}, {text}, {text}\)", source
    )
    assert [int(r[0]) for r in rows] == list(range(1, 100)), len(rows)
    names = []
    for number, arabic, latin, english, urdu in rows:
        better_english, better_urdu = CORRECTIONS.get(int(number), (None, None))
        names.append(
            {
                # A final yeh typed as alef maqsura (62) reads as another letter.
                "ar": arabic.replace("\u0649\u0651", "\u064a\u0651"),
                "latin": latin,
                "en": better_english or english,
                "ur": better_urdu or urdu,
            }
        )
    OUT.parent.mkdir(parents=True, exist_ok=True)
    lines = ",\n".join(json.dumps(n, ensure_ascii=False) for n in names)
    OUT.write_text(f"[\n{lines}\n]\n", encoding="utf-8", newline="\n")
    print(f"{len(names)} names, {OUT.stat().st_size} bytes")


if __name__ == "__main__":
    main()
