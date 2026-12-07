"""pebble_top: the small peach pebble on top (rows 0..3), rests directly on stone_high.
k31 collar i15..19 j15..19 one even dark brown; k32/k33 body i15..19 j15..20 (bottom corners of k32 dropped, darker lower
edge); k34 cap 3x3 light. Colours sampled from the board: body #F2C48F, lights #F8D9A8, shade #E8A868, collar #6B5030."""
from .shared import *
PAL = {"pebble_top_J": "#F8D9A8", "pebble_top_B": "#F2C48F", "pebble_top_S": "#E8A868", "pebble_top_Q": "#A98364", "pebble_top_E": "#9A7A69", "pebble_top_D": "#664532"}


def build(g):
    g.begin("pebble_top")
    put = lambda i, j, k, c: g.cubes([(i, j, k)], c)
    for i in range(15, 20):                              # collar: dark middle, light ends
        for j in range(15, 20):
            if i in (15, 19) and j == 19:
                continue
            c = "pebble_top_D"
            if j == 15:
                c = "pebble_top_Q" if i == 15 else ("pebble_top_E" if i == 19 else "pebble_top_D")
            elif i == 19 and j == 15:
                c = "pebble_top_E"
            put(i, j, 31, c)
    for i in range(15, 20):
        for j in range(15, 21):
            put(i, j, 32, "pebble_top_S" if (j == 15 or i in (15, 19)) else "pebble_top_B")
    for i in range(15, 20):
        for j in range(15, 21):
            put(i, j, 33, "pebble_top_J" if (15 <= i <= 19 and 15 <= j <= 19) else "pebble_top_B")
    for i in range(16, 19):
        for j in range(16, 19):
            put(i, j, 34, "pebble_top_J")
