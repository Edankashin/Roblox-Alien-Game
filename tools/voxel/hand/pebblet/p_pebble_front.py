"""pebble_front: peach pebble on the front-left shoulder, board rows 7..9 (front cols 6..12, left cols 13..20).
Explicit rows: a rounded lozenge, light on top and upper-left, darker on the lowest row. Interior cubes take the face tone."""
from .shared import *
PAL = {"pebble_front_top": "#F6CFA4", "pebble_front_hi": "#F8D8B4", "pebble_front_hi2": "#F0C298",
       "pebble_front_mid": "#EFBF93", "pebble_front_low": "#E8B688"}

# row -> (x range, y range, dropped corner cells) in board columns (x = front col, y = depth from the front)
SHAPE = {7: (range(7, 13), range(7, 12), {(7, 7), (12, 7)}),
         8: (range(6, 13), range(6, 13), set()),
         9: (range(5, 12), range(5, 13), {(5, 5)})}
FRONT_HI = {7: {7: "hi", 8: "hi", 9: "hi", 10: "hi2"}, 8: {7: "hi2", 8: "hi2"}, 9: {}}
BASE = {7: "top", 8: "mid", 9: "low"}


def build(g):
    g.begin("pebble_front")
    for r, (xs, ys, drop) in SHAPE.items():
        k = K(r)
        for x in xs:
            for y in ys:
                if (x, y) in drop:
                    continue
                c = BASE[r]
                front = (y == ys[0]) or ((x, y - 1) in drop)
                if front:
                    c = FRONT_HI[r].get(x, c)
                if x == xs[0] and r == 8:
                    c = "hi2" if y in (8, 9, 10) else "mid"
                if x == xs[0] and r == 7:
                    c = "top"
                g.cubes([(OX + x, OY + y, k)], "pebble_front_" + c)
