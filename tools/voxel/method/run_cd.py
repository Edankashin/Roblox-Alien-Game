import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, hullcore as hc, comp
V = hc.Views()
mode, out = sys.argv[1], sys.argv[2]
ds = comp.components(V)
hull = hc.carve(V)
if mode == "c":
    parts = comp.parts_for(ds)
    occ = comp.union(ds, ds.keys())
elif mode == "d":
    rh = comp.rounded_hull(V, hull)
    ys = np.arange(hc.L)[None, :, None]
    body = rh & (ys >= 14) & (comp.Z > 7.5)       # hull torso and mane between the head and the tail, above the leg zone
    ds2 = dict(ds); ds2["torso"] = body & (comp.Z < 24.5) & ~(ys >= 56)   # hull torso (rounded); mane, head, legs, tail stay components
    if os.environ.get("HULLMANE"):   # d8: the mane is the rounded hull's dense wedge plus the measured shards on top
        ds2["mane"] = ds2["mane"] | (body & (comp.Z >= 24.5) & ~(ys >= 56))
    ds = ds2
    parts = comp.parts_for(ds)
    occ = comp.union(ds, ds.keys())
from scipy import ndimage as ndi
if os.environ.get("SMOOTH"):   # majority filter on mane and torso only (fewer stair steps, same style)
    k = float(os.environ["SMOOTH"])
    for nm in ("mane", "torso"):
        ds[nm] = ndi.uniform_filter(ds[nm].astype(float), 3) > k
    parts = comp.parts_for(ds); occ = comp.union(ds, ds.keys())
rgb, seen, ex = hc.paint2(V, occ)
print("seen share", [round(float(seen[d].sum() / max(1, ex[d].sum())), 3) for d in range(6)], "voxels", int(occ.sum()))
g = hc.to_grid_obj(occ, rgb, seen, ex, parts=parts)
piv = {n: "top" for n in ("legFR", "legFL", "legBR", "legBL")}; piv["tailR"] = "centre"; piv["head"] = "centre"
st = hc.finish(g, mode, out, piv)
print(st["triangles"], st["size_studs"], {k: v["triangles"] for k, v in st["parts"].items()})
