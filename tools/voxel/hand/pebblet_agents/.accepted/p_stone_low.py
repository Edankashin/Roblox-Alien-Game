"""stone_low: the lower flat lavender stone, rows 7..9 (front cols 11..19, right cols 8..14).
Faces coloured per view in calm patches: lit lavender on rows 7..8, a darker wall and a dark skirt on row 9."""
from .shared import *
L = {"T": "#C0B4DA", "A": "#B0A2CC", "S": "#A596C4", "R": "#B0A3CE", "W": "#8F82AC", "D": "#6A5E82", "K": "#5E5272", "M": "#74667D", "N": "#524359", "O": "#675A73", "P": "#45394C", "Q": "#5A4B59", "U": "#73627B", "V": "#82718F", "X": "#6A5772", "Y": "#584854", "Z": "#564958", "H": "#D9ADB6", "G": "#9C8FB8"}
PAL = {"stone_low_" + k: v for k, v in L.items()}

# per row, indexed from the stone's own minimum column on that face (front: x, right: y, back: x reversed, left: y)
FR = {7: "TVAAAAATT", 8: "AXAASSAAA", 9: "WWWWWWWW"}
RT = {7: "RRMNNNN", 8: "RRSSRRR", 9: "DDDDDDD"}
BK = {7: "SSAUUOMMM", 8: "AAATTAAAA", 9: "KKKKKKKKK"}
LF = {7: "AAZYAPQ", 8: "SSAAAAA", 9: "WWWWWWW"}
# footprint per row: (x0, x1, y0, y1)
BOX = {7: (12, 19, 8, 14), 8: (11, 19, 7, 14), 9: (11, 18, 8, 13)}


def _at(s, n):
    return s[min(max(n, 0), len(s) - 1)]


def build(g):
    g.begin("stone_low")
    for r in (7, 8, 9):
        x0, x1, y0, y1 = BOX[r]
        m = layer(g, r, x0, x1, y0, y1, p=2.4)
        cs = cells(g, m)
        k = K(r)
        minj, maxi, mini, maxj = {}, {}, {}, {}
        for i, j, _ in cs:
            minj[i] = min(minj.get(i, 99), j)
            maxj[i] = max(maxj.get(i, -1), j)
            maxi[j] = max(maxi.get(j, -1), i)
            mini[j] = min(mini.get(j, 99), i)
        for i, j, kk in cs:
            fc, rc = i - OX, j - OY
            if j == minj[i]:
                c = _at(FR[r], fc - x0)
            elif i == maxi[j]:
                c = _at(RT[r], rc - y0)
            elif j == maxj[i]:
                c = _at(BK[r], x1 - fc)
            elif i == mini[j]:
                c = _at(LF[r], rc - y0)
            else:
                c = _at(FR[r], fc - x0)
            g.cubes([(i, j, kk)], "stone_low_" + c)
