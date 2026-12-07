"""pebble_back: peach pebble on the back-left shoulder, rows 7..9, j 19..24 (right cols 15..20).
Layers by x: i=12 is the right-view face at j 19..20 (stands proud), i=11 the right-view face at j 21..24, i=10 the left-view
face (left cols 6..9 = j 24..21). i=11 at j 19..20 is painted stone grey so the left view shows stone there (board).
The back view then shows only the two peach blocks at (i 11, row 7, j 24) and (i 10, row 8, j 24)."""
from .shared import *
PAL = {"pebble_back_B": "#F2C28F", "pebble_back_H": "#F8D4A8", "pebble_back_S": "#E2A878",
       "pebble_back_g7": "#7A6C8C", "pebble_back_g8": "#A996B1", "pebble_back_g9": "#8E7D97", "pebble_back_d1": "#504256", "pebble_back_d2": "#44394B", "pebble_back_br": "#AD7C5B"}

# (row, i) -> {j: colour key}
def span(j0, j1, c):
    return {j: c for j in range(j0, j1 + 1)}


LAYERS = {
    (7, 10): {21: "br", 22: "H", 23: "H"},
    (7, 11): {19: "d2", 20: "d1", 21: "B", 22: "H", 23: "H"},
    (7, 12): {19: "B", 20: "B"},
    (8, 10): span(21, 24, "B"),
    (8, 11): {19: "g8", 20: "g8", 21: "B", 22: "B", 23: "B"},
    (8, 12): {19: "B", 20: "B"},
    (9, 10): {21: "S", 22: "S", 23: "B", 24: "B"},
    (9, 11): {19: "g9", 20: "g9", 21: "S", 22: "B", 23: "B"},
    (9, 12): {19: "S", 20: "S"},
}


def build(g):
    g.begin("pebble_back")
    for (r, i), cols in LAYERS.items():
        for j, c in cols.items():
            g.cubes([(i, j, K(r))], "pebble_back_" + c)
