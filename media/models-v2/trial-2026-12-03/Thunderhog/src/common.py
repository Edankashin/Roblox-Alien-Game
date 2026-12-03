import sys, math, json
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/trial/Thunderhog"
P = json.load(open(W + "/spec.json"))["palette"]
Y, GO, ST, SK, NV, DP, GR, WH, PK, IN, IV, SN = (P[k] for k in "yellow gold storm sky navy deep gray white pink ink ivory snout".split())
def spike(p, base, d, L, cols, th=3, jag=1):
    """jagged lightning spike from base along direction d (dx,dy,dz), length L cells; cols=(base,mid,tip)."""
    n = int(L)
    dl = math.sqrt(sum(v * v for v in d)); d = [v / dl for v in d]
    for k in range(n):
        t = k / n
        x = base[0] + d[0] * k; y = base[1] + d[1] * k; z = base[2] + d[2] * k
        if (k // 4) % 2: y += jag
        t_ = th if t < 0.55 else max(1, th - 1) if t < 0.85 else 1
        c = cols[0] if t < 0.3 else cols[1] if t < 0.65 else cols[2]
        if (k // 3) % 3 == 2 and t < 0.85: c = cols[1] if c != cols[1] else cols[0]
        for a in range(t_):
            for b in range(t_):
                p.cells[(round(x) + a, round(y) + b, round(z))] = c.upper()
                if t_ > 1: p.cells[(round(x) + a, round(y) + b, round(z) + 1)] = c.upper()
