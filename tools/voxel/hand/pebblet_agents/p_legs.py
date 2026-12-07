"""legs: four short legs, rows 27..30. Lime moss band (rows 27..28), cream and peach toes (rows 29..30), grey stone between,
a dark bridge on row 27 joining the front and back leg on each side. Geometry is four boxes per row; colours are painted from
tone maps of the board (a..c lime, d cream, e peach, f..i stone to near black), each cube taking the tone of the view that sees it."""
from .shared import *
HEX = {"a": "#B0D210", "b": "#8AAE08", "c": "#54661A", "d": "#E8D0BC", "e": "#D8A898",
       "f": "#8A80A0", "g": "#5E5468", "h": "#3A3042", "i": "#181519"}
PAL = {"legs_" + k: v for k, v in HEX.items()}
# per view, rows 27..30, columns 0..26 of the board
TONES = {
    "front": ("......aaaagi....ihcaaab....", "......bacbbc....hcbbcbb....",
              "......fdgdf......gfdgdd....", "......fegee......geege....."),
    "right": ("......acgghiihhiihgcab.....", "......aabaci....hgbaab.....",
              "......dgdgh.....ggbegd.....", "......egegg......ggefe....."),
    "back": (".....gaahgi.....iggaag.....", ".....aaaagi.....hgaaab.....",
             ".....ggefgg.....gggegg.....", ".....ffegg.......ggegf....."),
    "left": (".....cbgghihhhiihgcba......", ".....baabci....hcabab......",
             ".....egagg.....ggcdfd......", ".....egegg......ggefe......"),
}
# per row 27..30: x ranges (left leg, right leg) and y ranges (front leg, back leg), inclusive grid cubes
XR = {27: ((10, 15), (20, 25)), 28: ((10, 15), (20, 25)), 29: ((10, 14), (21, 25)), 30: ((10, 14), (21, 25))}
XB = {27: ((9, 14), (20, 25)), 28: ((9, 14), (20, 25)), 29: ((9, 14), (20, 25)), 30: ((9, 13), (21, 25))}
YR = {27: ((10, 15), (20, 25)), 28: ((10, 15), (20, 25)), 29: ((10, 14), (20, 25)), 30: ((10, 14), (21, 25))}


def c(n):
    return "legs_" + n


def build(g):
    g.begin("legs")
    for r in range(27, 31):
        k = K(r)
        for yi, (ya, yb) in enumerate(YR[r]):
            xs = XR[r] if yi == 0 else XB[r]
            for xa, xb in xs:
                for i in range(xa, xb + 1):
                    for j in range(ya, yb + 1):
                        g.cubes([(i, j, k)], c("g"))
        if r == 27:
            for xa, xb in ((10, 15), (20, 25)):
                for i in range(xa, xb + 1):
                    for j in range(16, 20):
                        g.cubes([(i, j, k)], c("h"))
    v = g.v
    nx, ny, _ = v.shape
    for view in ("front", "back", "right", "left"):
        for n, row in enumerate(TONES[view]):
            r = 27 + n
            k = K(r)
            for col, t in enumerate(row):
                if t == ".":
                    continue
                if view in ("front", "back"):
                    i = OX + col if view == "front" else 30 - col
                    js = range(ny) if view == "front" else range(ny - 1, -1, -1)
                    hit = next(((i, j, k) for j in js if g.part[i, j, k] == g.cur and v[i, j, k] > 0), None)
                else:
                    j = OY + col if view == "right" else 30 - col
                    is_ = range(nx - 1, -1, -1) if view == "right" else range(nx)
                    hit = next(((i, j, k) for i in is_ if g.part[i, j, k] == g.cur and v[i, j, k] > 0), None)
                if hit:
                    g.cubes([hit], c(t))
