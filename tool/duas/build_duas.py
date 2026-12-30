"""Builds assets/duas/duas.json from the curated list in duas_list.py.

    python tool/duas/build_duas.py

Every Arabic text is cut letter for letter out of its numbered hadith (or
verse), never typed here, and the build stops when a hadith is missing, is not
graded Sahih, or does not hold the text. The Urdu is cut the same way out of
the published translation where a spec starting with "@" says so; otherwise it
is the wording written in duas_list.py.

Sources (all git-ignored):
  HadithTable.sql               the sunnah.com dump, with its gradings
  build/hadith_packs/*.json.gz  Bukhari and Muslim aligned with their Urdu
  tool/cache/hadith-api/…       the Urdu of the Sunan
  tool/cache/quran-*.json       the Uthmani text and the app's translations
and, tracked, assets/db/quran.db for the Indo-Pak text the app shows.
"""

import gzip
import json
import re
import sqlite3
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/duas/duas.json"
CACHE = ROOT / "tool/cache"
URDU_SUNAN = (
    CACHE / "hadith-api/df57907be35291c91ad6a6691180e22ca9920784"
)
SAHIHAYN = ("bukhari", "muslim")
SUNAN = ("abudawud", "tirmidhi", "ibnmajah")

FOLD = str.maketrans("أإآٱىةؤئ", "اااايهوي")


# Slips of spacing in the published Urdu.
URDU_SLIPS = [
    ("ا ے", "اے"),
    ("کرتاہوں", "کرتا ہوں"),
    ("کر تا", "کرتا"),
    ("آ پ", "آپ"),
    ("اوراس", "اور اس"),
    ("کےسوا", "کے سوا"),
    ("شاءاللہ", "شاء اللہ"),
    ("محمدﷺ", "محمد ﷺ"),
]


def tidy_urdu(text):
    for slip, right in URDU_SLIPS:
        text = text.replace(slip, right)
    text = re.sub(r"!(?=[^\s۔])", "! ", text)
    if text.startswith("اللہ!"):
        text = f"اے {text}"
    return text if text[-1] in "۔!؟" else f"{text}۔"


def is_mark(c):
    return "\u064b" <= c <= "\u065f" or c in "\u0670\u0640\u200e\u200f"


def fold(text):
    """[text] without vowels and punctuation, and where each letter was."""
    out, at = [], []
    for i, c in enumerate(text):
        if is_mark(c):
            continue
        c = c.translate(FOLD)
        if not "\u0621" <= c <= "\u064a":
            c = " "
        if c == " " and (not out or out[-1] == " "):
            continue
        out.append(c)
        at.append(i)
    return "".join(out), at


def cut(text, start, end):
    """The part of [text] from [start] to [end], both given unvowelled."""
    folded, at = fold(text)
    start, end = fold(start)[0].strip(), fold(end)[0].strip()
    i = folded.find(start)
    j = folded.find(end, i) if i >= 0 else -1
    if j < 0:
        raise LookupError(f"not in the text: {start} … {end}")
    stop = at[j + len(end) - 1] + 1
    while stop < len(text) and is_mark(text[stop]):
        stop += 1
    part = re.sub('[\u200e\u200f"\u0640]', "", text[at[i] : stop])
    part = re.sub(r"\s+", " ", part)
    return re.sub(r"\s+([،.])", r"\1", part).strip()


# The Indo-Pak font has no full stop.
def without_full_stops(text):
    return text.rstrip(".").replace(".", "،")


def without_joining_shadda(word):
    """A shadda on a part's first letter only joins it to the word before."""
    return re.sub("^(.)([\u064b-\u0650]?)\u0651", r"\1\2", word)


def cut_words(text, indopak, start, end):
    """The words of a verse from [start] to the last [end], whatever order
    their marks are stored in, and the same words of its Indo-Pak text."""
    words = text.split(" ")
    same = [unicodedata.normalize("NFD", w) for w in words]
    start, end = (unicodedata.normalize("NFD", w) for w in (start, end))
    head = start.split(" ")
    i = next(
        (i for i in range(len(same)) if same[i : i + len(head)] == head), None
    )
    if i is None or end not in same[i:]:
        raise LookupError(f"not in the verse: {start} … {end}")
    last = len(same) - 1 - same[::-1].index(end)

    # Pause signs stand as words of their own, in other places in each text.
    def spoken(tokens):
        return [
            n for n, t in enumerate(tokens)
            if any("\u0621" <= c <= "\u064a" or "\u0671" <= c <= "\u06d3" for c in t)
        ]

    other = indopak.split(" ")
    here, there = spoken(words), spoken(other)
    if len(here) != len(there):
        raise ValueError(f"the two texts' words differ: {start} … {end}")
    a, b = there[here.index(i)], there[here.index(last)]

    def part(tokens, a, b):
        return " ".join([without_joining_shadda(tokens[a]), *tokens[a + 1 : b + 1]])

    return part(words, i, last), part(other, a, b)


def load_hadith():
    token = re.compile(r"'((?:[^'\\]|\\.|'')*)'|(NULL|-?[0-9.]+)")
    wanted = {*SAHIHAYN, *SUNAN, "hisn"}
    hadith = {}
    with open(ROOT / "HadithTable.sql", encoding="utf8") as dump:
        for line in dump:
            if not line.startswith("('"):
                continue
            row = [m[1] if m[1] is not None else m[2] for m in token.finditer(line)]
            if row[0] not in wanted:
                continue
            arabic = row[9].replace("\\n", " ").replace("\\", "")
            arabic = re.sub(r"\[[^\]]*\]|<[^>]*>", " ", arabic)
            hadith[row[0], row[5]] = (arabic, row[14] or "")
    return hadith


def load_urdu():
    urdu = {}
    for book in SAHIHAYN:
        pack = ROOT / f"build/hadith_packs/{book}.json.gz"
        with gzip.open(pack, "rt", encoding="utf8") as f:
            for h in json.load(f)["hadiths"]:
                if h.get("ur"):
                    urdu[book, h["n"].replace(" ", "")] = h["ur"]
                    urdu.setdefault((book, re.match(r"\d+", h["n"])[0]), h["ur"])
    for book in SUNAN:
        text = (URDU_SUNAN / f"urd-{book}.json").read_text(encoding="utf8")
        for h in json.loads(text)["hadiths"]:
            urdu.setdefault((book, str(h["hadithnumber"])), h["text"])
    return urdu


def load_quran(name):
    data = json.loads((CACHE / f"quran-{name}.json").read_text(encoding="utf8"))
    return {
        (s["number"], a["numberInSurah"]): a["text"].replace("\ufeff", "")
        for s in data["data"]["surahs"]
        for a in s["ayahs"]
    }


def load_indopak():
    db = sqlite3.connect((ROOT / "assets/db/quran.db").as_uri() + "?mode=ro", uri=True)
    rows = db.execute("SELECT verse_key, text_indopak FROM ayah").fetchall()
    db.close()
    return {tuple(map(int, key.split(":"))): text for key, text in rows}


class Sources:
    def __init__(self):
        self.hadith = load_hadith()
        self.urdu = load_urdu()
        self.quran = load_quran("quran-uthmani")
        self.indopak = load_indopak()
        self.english = load_quran("en.sahih")
        self.maududi = load_quran("ur.maududi")

    def arabic(self, ref):
        book, number = ref.split(":", 1)
        if (book, number) not in self.hadith:
            raise LookupError(f"no such hadith: {ref}")
        return self.hadith[book, number][0]

    def check(self, ref):
        """Stops on a reference that is not authentic."""
        book, number = ref.split(":", 1)
        # Quran, and the two whose text and grading are noted in the list.
        if book in ("quran", "nasaikubra", "ibnhibban"):
            return
        self.arabic(ref)
        grade = self.hadith[book, number][1]
        if book in SUNAN and not grade.startswith("Sahih"):
            raise ValueError(f"{ref} is graded {grade!r}")

    def urdu_text(self, spec):
        """The wording itself, or "@book:number|start|end" parts of the
        published translation, joined with "+"."""
        if not spec.startswith("@"):
            return spec
        parts = []
        for part in spec[1:].split("+@"):
            ref, start, end = part.split("|")
            book, number = ref.split(":", 1)
            text = self.urdu.get((book, number.replace(" ", "")))
            if text is None:
                raise LookupError(f"no Urdu for {ref}")
            text = re.sub("[\u200e\u200f\u200c]", "", text)
            i = text.find(start)
            j = text.find(end, i) if i >= 0 else -1
            if j < 0:
                raise LookupError(f"not in the Urdu of {ref}: {start} … {end}")
            parts.append(text[i : j + len(end)])
        text = " ".join(parts)
        text = re.sub("[۰-۹]+؎", "", text)
        text = re.sub(r"\(\s+", "(", re.sub(r"\s+\)", ")", text))
        text = re.sub(r"[«»”“]", "", text)
        text = re.sub(r"\s+", " ", text)
        return re.sub(r"\s+([،۔!])", r"\1", text).strip(" ،")

    def verses(self, ref):
        """A whole passage: "2:285-286"."""
        surah, span = ref.split(":")
        first, _, last = span.partition("-")
        keys = [(int(surah), n) for n in range(int(first), int(last or first) + 1)]
        digits = str.maketrans("0123456789", "٠١٢٣٤٥٦٧٨٩")
        lines, indopak = [], []
        for key in keys:
            text = self.quran[key]
            if key[1] == 1 and key[0] != 1:
                # The basmalah on a line of its own, as a surah is written.
                words = text.split(" ")
                lines.append(" ".join(words[:4]) + "\n")
                text = " ".join(words[4:])
                indopak.append(self.indopak[1, 1].rpartition(" ")[0] + "\n")
            lines.append(f"{text} \u06dd{str(key[1]).translate(digits)} ")
            indopak.append(f"{self.indopak[key]} ")
        return (
            "".join(lines).strip(),
            "".join(indopak).strip(),
            " ".join(self.english[k] for k in keys),
            "۔ ".join(self.maududi[k].rstrip("۔") for k in keys),
        )


def build(src, dua):
    refs = dua["refs"]
    for ref in refs:
        src.check(ref)
    out = {"id": dua["id"], "title": dict(zip(("en", "ur", "ar"), dua["title"]))}
    if "verses" in dua:
        texts = [src.verses(v) for v in dua["verses"]]
        out["ar"] = "\n\n".join(t[0] for t in texts)
        out["indopak"] = "\n\n".join(t[1] for t in texts)
        out["en"] = "\n\n".join(t[2] for t in texts)
        out["ur"] = "\n\n".join(t[3] for t in texts)
    elif "verse" in dua:
        # The dua inside a verse.
        key, start, end = dua["verse"]
        text = src.quran[key]
        out["ar"], out["indopak"] = cut_words(text, src.indopak[key], start, end)
        for lang, texts in (("en", src.english), ("ur", src.maududi)):
            whole, (a, b) = texts[key], dua[lang]
            i = whole.index(a)
            out[lang] = whole[i : whole.index(b, i) + len(b)].strip()
    else:
        ar = ""
        for part in dua["ar"]:
            ref, start, end, *after = part
            ar += cut(src.arabic(ref), start, end) + (after[0] if after else " ")
        out["ar"] = without_full_stops(ar.strip())
        out["en"] = dua["en"]
        out["ur"] = src.urdu_text(dua["ur"])
    out["ur"] = "\n".join(tidy_urdu(u) if u else u for u in out["ur"].split("\n"))
    if dua.get("times"):
        out["times"] = dua["times"]
    if dua.get("note"):
        out["note"] = dict(zip(("en", "ur", "ar"), dua["note"]))
    # "2708 b, 2709 a" is one entry of the dump; the dua is in its last part.
    out["refs"] = [re.sub(r":.*, ", ":", ref) for ref in refs]
    return out


def main():
    sys.path.insert(0, str(Path(__file__).parent))
    from duas_list import CATEGORIES

    src = Sources()
    problems, categories, ids = [], [], set()
    for cat in CATEGORIES:
        duas = []
        for dua in cat["duas"]:
            try:
                if dua["id"] in ids:
                    raise ValueError("id used twice")
                ids.add(dua["id"])
                duas.append(build(src, dua))
            except (LookupError, ValueError) as e:
                problems.append(f"{dua['id']}: {e}")
        categories.append(
            {
                "id": cat["id"],
                "title": dict(zip(("en", "ur", "ar"), cat["title"])),
                "duas": duas,
            }
        )
    if problems:
        sys.exit("\n".join(problems))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    text = json.dumps(categories, ensure_ascii=False, indent=1)
    OUT.write_text(text + "\n", encoding="utf-8", newline="\n")
    own = sum(
        1 for c in CATEGORIES for d in c["duas"]
        if "ur" in d and isinstance(d["ur"], str) and not d["ur"].startswith("@")
    )
    print(f"{len(ids)} duas, {OUT.stat().st_size} bytes, {own} with our own Urdu")


if __name__ == "__main__":
    main()
