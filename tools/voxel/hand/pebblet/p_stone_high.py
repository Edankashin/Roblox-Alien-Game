from .shared import *

# Two-tier lilac disc under the top pebble (board rows 5..9): 1-block dark brown neck (row 5), three lit face rows
# (6, 7, 8) and a curved dark skirt one block narrower per side (row 9). Tones are the board's own cells (median per block,
# snapped to nine purple tones; skirt to three darks), read per view from the face each cube looks out of.
TONES = ["#6d5c79", "#776482", "#7e6b89", "#877391", "#8b7795", "#917c9b", "#9985a2", "#a690af", "#b5a1bd"]
PAL = {f"stone_high_t{i}": c for i, c in enumerate(TONES)}
PAL.update({"stone_high_s0": "#44385e", "stone_high_s1": "#4a3e66", "stone_high_s2": "#5a4c78",
            "stone_high_n0": "#6a4c34", "stone_high_n1": "#7a5a3c", "stone_high_n2": "#5c4230"})
X = {5: (17, 22), 6: (14, 25), 7: (13, 26), 8: (13, 26), 9: (14, 25)}
Y = {5: (17, 22), 6: (14, 25), 7: (13, 25), 8: (13, 25), 9: (14, 24)}
# per view and row: (first board column, tone string); skirt row 9 uses digits 0..2 (9 = other part, treated as 1)
FACE = {
    "front": {6: (14, "578877776536"), 7: (13, "11116566654221"), 8: (13, "00015566654110"), 9: (11, "999901222200002")},
    "right": {6: (14, "346688776737"), 7: (13, "3167844566422"), 8: (13, "2143343351221"), 9: (14, "111122220099")},
    "back": {6: (13, "726103222675"), 7: (12, "22368788887742"), 8: (12, "21177788887212"), 9: (13, "1122222222229")},
    "left": {6: (12, "6134777776757"), 7: (12, "0023566457643"), 8: (12, "00122223453212"), 9: (12, "1122222222221")},
}


def lookup(view, r, c):
    c0, s = FACE[view][r]
    ch = s[min(max(c - c0, 0), len(s) - 1)]
    return ch


def build(g):
    g.begin("stone_high")
    for r in range(5, 10):
        x0, x1 = X[r]
        y0, y1 = Y[r]
        cx, cy = OX + (x0 + x1) / 2.0, OY + (y0 + y1) / 2.0
        hx, hy = (x1 - x0 + 1) / 2.0, (y1 - y0 + 1) / 2.0

        def col(i, j, k, rr):
            if rr == 5:
                return "stone_high_n" + "012"[int(noise(i, j, k, 7) * 3)]
            u, v = (i + 0.5 - cx) / hx, (j + 0.5 - cy) / hy
            if abs(v) >= abs(u):
                view, c = ("front", i - OX) if v < 0 else ("back", 38 - (i - OX))
            else:
                view, c = ("right", j - OY) if u > 0 else ("left", 37 - (j - OY))
            ch = lookup(view, rr, c)
            if rr == 9:
                return "stone_high_s" + ("1" if ch == "9" else ch)
            return "stone_high_t" + ch
        row_fill(g, r, x0, x1, y0, y1, col, p={5: 2.4, 6: 3.4, 7: 2.8, 8: 2.8, 9: 2.0}[r])
