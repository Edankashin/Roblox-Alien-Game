"""pebble_top: the small peach pebble on top (rows 0..3), rests directly on stone_high.
k31 collar i15..19 j15..19 one even dark brown; k32/k33 body i15..19 j15..20 (bottom corners of k32 dropped, darker lower
edge); k34 cap 3x3 light. Colours sampled from the board: body #F2C48F, lights #F8D9A8, shade #E8A868, collar #6B5030."""
from .shared import *
PAL = {"pebble_top_J": "#F8D9A8", "pebble_top_B": "#F2C48F", "pebble_top_S": "#E8A868", "pebble_top_Q": "#6B5030"}


def build(g):
    g.begin("pebble_top")
    put = lambda i, j, k, c: g.cubes([(i, j, k)], c)
    for i in range(15, 20):                              # collar, 5 x 5, one tone
        for j in range(15, 20):
            if i in (15, 19) and j in (15, 19):
                continue
            put(i, j, 31, "pebble_top_Q")
    for i in range(14, 21):                              # lower body row: dome, corners dropped, dark lower edge
        for j in range(14, 21):
            if i in (14, 20) and j in (14, 20):
                continue
            put(i, j, 32, "pebble_top_S" if (j == 14 or i in (14, 20)) else "pebble_top_B")
    for i in range(14, 21):                              # upper body row: cream in the middle, orange at the ends
        for j in range(14, 21):
            if i in (14, 20) and j in (14, 20):
                continue
            put(i, j, 33, "pebble_top_J" if (15 <= i <= 19 and 15 <= j <= 19) else "pebble_top_B")
    for i in range(15, 20):                              # cap, 5 wide in front
        for j in range(16, 19):
            put(i, j, 34, "pebble_top_J")
