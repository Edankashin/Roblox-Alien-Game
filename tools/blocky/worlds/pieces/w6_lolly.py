"""Dreamdrift swirl lollipops after the board's candy cliffs: a round pinwheel-swirl disc (soft pink and cream, a lilac or yellow eye) on a tall thin
cream stick with a pink stripe that goes into the ground. Head about 1.5 players across, stick about 2 players tall."""
from shape import box

PINK, PINK2 = "FF8FCB", "FFB3DC"
CREAM, CREAM2 = "FFF3DC", "F2DDB8"
LILAC, VIOLET, VIO2 = "C9A8F2", "A27CF0", "7C52DC"
YEL, YEL2 = "FFD84A", "F2B43C"
STRIPE = "F4559A"

SWIRL = ["..bbb..", ".bbbaa.", "abbaaaa", "aabebaa", "aaaabba", ".aabbb.", "..bbb.."]


def runs(rows, at, cell, depth, pal):
    out, h, w = [], len(rows), max(len(r) for r in rows)
    for j, row in enumerate(rows):
        i = 0
        while i < len(row):
            c = row[i]
            if c == ".":
                i += 1
                continue
            k = i
            while k < len(row) and row[k] == c:
                k += 1
            out.append(box([(k - i) * cell, cell, depth], [at[0] + ((i + k) / 2 - w / 2) * cell, at[1] + (h / 2 - j - 0.5) * cell, at[2]], pal[c]))
            i = k
    return out


def lolly(field, arm, eye, back, cell=1.089):
    stick = 9.9
    d = 7 * cell
    cy = stick + d / 2 - 0.5
    out = [box([0.8, stick + 0.33, 0.8], [0, (stick + 0.33) / 2 - 0.33, 0], CREAM, collide=True),
           box([0.85, 0.74, 0.85], [0, 2.6, 0], STRIPE), box([0.85, 0.74, 0.85], [0, 5.6, 0], STRIPE)]
    out.append(box([d * 0.85, d * 0.85, 1.5], [0, cy, 0], back))
    out += runs(SWIRL, [0, cy, 0.75], cell, 0.58, {"a": field, "b": arm, "e": eye})
    out += runs(SWIRL, [0, cy, -0.45], cell, 0.35, {"a": field, "b": arm, "e": eye}) if False else []
    return out


RECIPES = {
    "LollipopTree": {"boxes": lolly(PINK, CREAM, LILAC, PINK)},
    "LollipopTreeB": {"boxes": lolly(YEL, CREAM, PINK, YEL2)},
    "LollipopViolet": {"boxes": lolly(VIOLET, CREAM, YEL, VIO2)},
}
