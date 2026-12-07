"""pebble_front: peach pebble on the front-left shoulder, board rows 7..9 (front cols 6..12, left cols 14..19).
A compact loaf: rows 8 and 9 six columns wide and six deep, row 7 a two-deep cap. Faces take the board's colours:
the front face from the front view, the x-min end from the left view, the rest a creamy mid tone."""
from .shared import *
_FRONT = {7: ["F1B487", "FCCE9A", "FDE0B6", "FDCEA1", "FBCB9A", "F6BE8A", "B78E69"],
          8: ["EDB182", "F8C795", "FCCC9E", "FDC997", "FAC18D", "F5BA84", "BE835F"],
          9: ["D29C6E", "D79F6D", "E9B480", "E5A66C", "A47F41"]}
_LEFT = {7: {9: "EFC291", 8: "FDEAC6"},
         8: {12: "FAC895", 11: "FDD19B", 10: "FDDEB0", 9: "FDCB99", 8: "FDCA9B", 7: "FAC28A"},
         9: {12: "E9B07D", 11: "F0B582", 10: "F2BC8A", 9: "E8AB79", 8: "E0A46D", 7: "E0A467"}}
_BACK = {(7, 11): "5E516A", (7, 10): "665973", (7, 9): "9A859A", (7, 8): "C8A8BE", (7, 7): "ECB399",
         (8, 10): "B29FB9", (8, 9): "AC98B5", (8, 8): "AC9BB7", (8, 7): "BBA1AE", (8, 6): "E6AB7C"}
_MID = {7: "F6CFA0", 8: "F2C08E", 9: "E8B27C"}
_NAMES = {}


def _c(hexv):
    return "pebble_front_" + hexv.lower()


PAL = {}
for _h in [h for v in _FRONT.values() for h in v] + [h for d in _LEFT.values() for h in d.values()] + list(_MID.values()) + list(_BACK.values()):
    PAL[_c(_h)] = "#" + _h
# row -> (x range, y range)
SHAPE = {7: (range(6, 13), range(8, 10)), 8: (range(6, 13), range(7, 13)), 9: (range(5, 11), range(7, 13))}


def build(g):
    g.begin("pebble_front")
    for r, (xs, ys) in SHAPE.items():
        k = K(r)
        for x in xs:
            for y in ys:
                h = _MID[r]
                if x == xs[0] and y in _LEFT[r]:
                    h = _LEFT[r][y]
                if y == ys[-1]:
                    h = _BACK.get((r, x), h)
                if y == ys[0]:
                    h = _FRONT[r][x - 6] if x >= 6 else _FRONT[r][0]
                g.cubes([(OX + x, OY + y, k)], _c(h))
