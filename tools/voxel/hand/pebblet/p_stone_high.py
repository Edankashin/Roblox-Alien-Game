"""stone_high: the upper purple stone of the stack (rows 4..6): a rounded octagonal disc (top and bottom rows inset one block
per side, middle row full width, dark rim underneath). Colours come in calm 2 to 3 cube patches, one string per view and row,
indexed along the row's extent as seen from that side."""
from .shared import *
_HEX = {"L": "#AE9CB6", "N": "#9E8CA3", "B": "#A290A8", "M": "#8E7D97", "D": "#7F6F87", "U": "#76667E",
        "R": "#665873", "V": "#6C5E76", "T": "#AA98B2", "W": "#968499"}
PAL = {"stone_high_" + k: v for k, v in _HEX.items()}

# row -> (front x0..x1, right y0..y1) in board columns (octagon: rows 4 and 6 inset)
EXT = {4: ((10, 17), (10, 16)), 5: ((9, 18), (8, 18)), 6: ((10, 17), (10, 16))}
# strings index along the view's own left-to-right extent
MAP = {
    "front": {4: "LLNLLNNL", 5: "MMBBBDDBBM", 6: "DRRRRRRD"},
    "right": {4: "LLNNNLL", 5: "MMMBBBBBMMM", 6: "VVVVVVV"},
    "back": {4: "NLLLNNLL", 5: "MMBBBBBBMM", 6: "VVRRRRVV"},
    "left": {4: "TTWTTTT", 5: "WWWWWTTWW", 6: "UUUUUUU"},
}
MAP["left"][4] = "TTTWWTT"
MAP["left"][5] = "WWWWWWWWWWW"


def build(g):
    g.begin("stone_high")
    for r in (4, 5, 6):
        (fx0, fx1), (fy0, fy1) = EXT[r]
        m = layer(g, r, fx0, fx1, fy0, fy1, p=3.0, slack=0.7)
        cx, cy = OX + (fx0 + fx1 + 1) / 2.0, OY + (fy0 + fy1 + 1) / 2.0
        hx, hy = (fx1 - fx0 + 1) / 2.0, (fy1 - fy0 + 1) / 2.0

        def pick(i, j, k, r=r, cx=cx, cy=cy, hx=hx, hy=hy, fx0=fx0, fx1=fx1, fy0=fy0, fy1=fy1):
            dx, dy = (i + 0.5 - cx) / hx, (j + 0.5 - cy) / hy
            if abs(dy) >= abs(dx):
                if dy < 0:
                    v, idx = "front", i - OX - fx0
                else:
                    v, idx = "back", fx1 - (i - OX)
            elif dx > 0:
                v, idx = "right", j - OY - fy0
            else:
                v, idx = "left", fy1 - (j - OY)
            s = MAP[v][r]
            return "stone_high_" + s[min(max(idx, 0), len(s) - 1)]
        put_by(g, m, pick)
