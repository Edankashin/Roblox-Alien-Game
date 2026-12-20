import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, hullcore as hc
V = hc.Views()
print("board self-consistency", json.dumps({k: round(v, 3) for k, v in V.consistency().items()}))
occ = hc.carve(V)
print("occ", occ.shape, int(occ.sum()))
for nm, a, ax in (("front", occ.any(1), 0), ("side", occ.any(0), 0)):
    pass
rgb, seen, ex = hc.paint2(V, occ)
print("seen share per dir", [round(float(seen[d].sum() / max(1, ex[d].sum())), 3) for d in range(6)])
g = hc.to_grid_obj(occ, rgb, seen, ex)
out = sys.argv[1]
st = hc.finish(g, "b", out)
print(st["triangles"], st["size_studs"])
