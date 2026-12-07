"""stone_high: the upper purple stone of the stack (rows 4..6): a rounded octagonal disc (top and bottom rows inset one block
per side, middle row full width, dark rim underneath). Colours come in calm 2 to 3 cube patches, one string per view and row,
indexed along the row's extent as seen from that side."""
from .shared import *
_HEX = {"c0": "#9c84a8", "c1": "#b4a8c0", "c2": "#b49cb4", "c3": "#a890b4", "c4": "#a890a8", "c5": "#9c90a8", "c6": "#90789c", "c7": "#786084", "c8": "#90849c", "c9": "#9084a8", "c10": "#847890", "c11": "#786c84", "c12": "#605460", "c13": "#483c54", "c14": "#60546c", "c15": "#6c546c", "c16": "#544854", "c17": "#3c3048", "c18": "#a89cb4", "c19": "#b490b4", "c20": "#907890", "c21": "#846c84", "c22": "#786078", "c23": "#6c6078", "c24": "#786c90", "c25": "#6c5478", "c26": "#c0a8c0", "c27": "#846c90", "c28": "#9c849c"}
PAL = {"stone_high_" + k: v for k, v in _HEX.items()}

# row -> (front x0..x1, right y0..y1) in board columns (octagon: rows 4 and 6 inset)
EXT = {4: ((10, 17), (9, 17)), 5: ((9, 17), (9, 17)), 6: ((10, 17), (9, 17))}
# per view and row: tone per cell along the view's left-to-right extent
MAP = {"front": {4: ["c0", "c1", "c2", "c3", "c4", "c5", "c6", "c6"], 5: ["c7", "c7", "c7", "c8", "c8", "c0", "c9", "c10", "c11", "c7"], 6: ["c12", "c13", "c14", "c14", "c15", "c16", "c17", "c14"]}, "right": {4: ["c0", "c6", "c5", "c18", "c19", "c4", "c4", "c3", "c0"], 5: ["c11", "c6", "c4", "c20", "c20", "c8", "c20", "c21", "c21"], 6: ["c7", "c22", "c7", "c10", "c20", "c10", "c23", "c11", "c22"]}, "back": {4: ["c5", "c5", "c24", "c25", "c11", "c11", "c24", "c3", "c5"], 5: ["c24", "c20", "c3", "c3", "c26", "c26", "c2", "c4", "c24"], 6: ["c22", "c23", "c11", "c10", "c27", "c11", "c11", "c7", "c22"]}, "left": {4: ["c27", "c8", "c3", "c4", "c5", "c3", "c3", "c5", "c3"], 5: ["c25", "c23", "c11", "c20", "c28", "c6", "c20", "c28", "c20", "c27"], 6: ["c14", "c23", "c21", "c11", "c7", "c22", "c6", "c11", "c22", "c7"]}}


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
