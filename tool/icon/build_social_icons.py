"""Builds assets/fonts/SocialIcons.ttf from Simple Icons' SVGs (CC0).

Usage: python tool/icon/build_social_icons.py <folder with youtube.svg,
instagram.svg and tiktok.svg>. Needs fonttools. The code points are used by
lib/ui/widgets/social_accounts.dart.
"""

import re
import sys
from pathlib import Path

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path

EM = 2400  # The SVGs are 24 x 24.
ICONS = {"youtube": 0xE900, "instagram": 0xE901, "tiktok": 0xE902}

source = Path(sys.argv[1])
glyphs = {".notdef": TTGlyphPen(None).glyph()}
for name in ICONS:
    svg = (source / f"{name}.svg").read_text(encoding="utf8")
    pen = TTGlyphPen(None)
    scale = EM / 24
    # SVG's y runs down, a font's runs up.
    flipped = TransformPen(Cu2QuPen(pen, 1), (scale, 0, 0, -scale, 0, EM))
    parse_path(re.search(r' d="([^"]+)"', svg).group(1), flipped)
    glyphs[name] = pen.glyph()

font = FontBuilder(EM, isTTF=True)
font.setupGlyphOrder(list(glyphs))
font.setupCharacterMap({code: name for name, code in ICONS.items()})
font.setupGlyf(glyphs)
table = font.font["glyf"]
font.setupHorizontalMetrics({g: (EM, getattr(table[g], "xMin", 0)) for g in glyphs})
font.setupHorizontalHeader(ascent=EM, descent=0)
font.setupNameTable({"familyName": "SocialIcons", "styleName": "Regular"})
font.setupOS2(sTypoAscender=EM, sTypoDescender=0, usWinAscent=EM, usWinDescent=0)
font.setupPost()
font.save(Path(__file__).parents[2] / "assets/fonts/SocialIcons.ttf")
