from .shared import *

PAL = {"tongue_hi": "#FE8EB4", "tongue_mid": "#FC7AA0", "tongue_base": "#F8628A", "tongue_dark": "#E84870",
       "tongue_notch": "#D93A62", "tongue_sa": "#FF7096", "tongue_sb": "#FF7096", "tongue_sc": "#D93A62",
       "tongue_sd": "#FF5C86", "tongue_se": "#F8508A", "tongue_sf": "#FF6492", "tongue_sg": "#FF6A8C",
       "tongue_sh": "#FF78A0", "tongue_si": "#FA5688", "tongue_sj": "#FF6A92"}

H, M, B, D, N = "tongue_hi", "tongue_mid", "tongue_base", "tongue_dark", "tongue_notch"
# board rows -> (first column, [front colour per column], depth of the front face in cubes from OY).
# Rows 29..33 on the front board; the right board shows the slab slanting forward toward the bottom (front at right col 3 on
# top, col 1 below). Row 29: two lobes with a darker fold between them; bottom rows step in.
SPR = {
    29: (19, [H, B, N, H, M, B], 3),
    30: (19, [D, H, M, D, B, M], 2),
    31: (19, [D, M, M, B, B, B], 1),
    32: (20, [B, B, M, B, D], 1),
    33: (21, [D, B, M, D], 1),
}
# side colours by depth from the front face (right / left view), sampled from the board's right figure
SIDE = {
    29: ["tongue_sh", "tongue_si"],
    30: ["tongue_sa", "tongue_sg", "tongue_sd"],
    31: ["tongue_sb", "tongue_sd", "tongue_se"],
    32: ["tongue_sb", "tongue_sj", "tongue_se"],
    33: ["tongue_sf", "tongue_se", "tongue_se"],
}


def build(g):
    g.begin("tongue")
    for r, (c0, cols, j0) in SPR.items():
        last = c0 + len(cols) - 1
        for n, col in enumerate(cols):
            c = c0 + n
            for j in range(OY + j0, OY + 5):
                d = j - (OY + j0)
                if d == 0:
                    cc = col
                elif c == c0 or c == last:
                    cc = SIDE[r][min(d, len(SIDE[r]) - 1)]
                else:
                    cc = col
                g.cubes([(OX + c, j, K(r))], cc)
