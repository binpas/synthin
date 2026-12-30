#!/usr/bin/env python3
"""Writes the outlines of the panel lettering into shared/kit/letters.blood, because Blood cannot embed files.

TeX Gyre Heros Condensed (GUST Font License), regular and bold, ASCII. Needs fontTools, and only when
the lettering changes.
"""
from fontTools.pens.basePen import BasePen
from fontTools.ttLib import TTFont

FACES = [f"/usr/share/fonts/tex-gyre/texgyreheroscn-{w}.otf" for w in ("regular", "bold")]
END = 32767  # ends a contour


class Flat(BasePen):
    """Straight pieces only: a curve becomes as many as a letter 60 pixels high needs."""

    def __init__(self, glyphs):
        super().__init__(glyphs)
        self.out = []

    def _moveTo(self, p):
        self.start = p
        self.out += [round(p[0]), round(p[1])]

    def _lineTo(self, p):
        self.out += [round(p[0]), round(p[1])]

    def _curveToOne(self, a, b, c):
        o = self._getCurrentPoint()
        n = 3 if max(abs(c[0] - o[0]), abs(c[1] - o[1])) < 90 else 6
        for i in range(1, n + 1):
            t = i / n
            u = 1 - t
            self.out += [round(u**3 * o[k] + 3 * u * u * t * a[k] + 3 * u * t * t * b[k] + t**3 * c[k]) for k in (0, 1)]

    def _closePath(self):
        self.out += [round(self.start[0]), round(self.start[1]), END]


points, starts, widths = [], [], []
for path in FACES:
    font = TTFont(path)
    glyphs, names = font.getGlyphSet(), font.getBestCmap()
    for code in range(32, 127):
        pen = Flat(glyphs)
        glyphs[names[code]].draw(pen)
        starts.append(len(points))
        points += pen.out
        widths.append(round(glyphs[names[code]].width))
starts.append(len(points))


def table(name, kind, values):
    rows = [", ".join(map(str, values[i : i + 24])) for i in range(0, len(values), 24)]
    return f"pub const {name}: [{kind}; {len(values)}] = [\n    " + ",\n    ".join(rows) + ",\n]\n"


with open("shared/kit/letters.blood", "w") as f:
    f.write("/// Outlines of TeX Gyre Heros Condensed (GUST Font License). Made by tools/letters.py: do not edit.\n")
    f.write("/// 95 letters from the space on, regular and then bold, in thousandths of the size, y upward.\nnamespace kit\n\n")
    f.write(table("LETTER_POINTS", "i16", points) + table("LETTER_STARTS", "u32", starts) + table("LETTER_WIDTHS", "u32", widths))
print(len(points), "numbers")
