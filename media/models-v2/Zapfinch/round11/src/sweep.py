"""Coordinator step after the builders: sweep the flat fan back into a cone, as in the benchmark (side feathers trail behind the body).
Reads parts_flat/{tail,crest}.json, writes parts/{tail,crest}.json. z += SIDE * |x| + LOW * max(0, HUB_Y - y)."""
import json, sys, os, shutil
W = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SIDE, LOW, HUB_Y = float(sys.argv[1]), float(sys.argv[2]), 20
os.makedirs(W + "/parts_flat", exist_ok=True)
for name in ("tail", "crest"):
    flat = W + "/parts_flat/%s.json" % name
    if not os.path.exists(flat):
        shutil.copy(W + "/parts/%s.json" % name, flat)
    d = json.load(open(flat))
    seen = {}
    for x, y, z, c in d["cells"]:
        ax = x if x >= 0 else -1 - x
        dz = int(round(SIDE * ax + LOW * max(0, HUB_Y - y)))
        for extra in (0, 1):  # fill the stair gaps a shear opens
            seen.setdefault((x, y, z + dz + extra), c) if extra == 0 or dz != int(round(SIDE * max(0, ax - 1) + LOW * max(0, HUB_Y - y))) else None
    d["cells"] = [[x, y, z, c] for (x, y, z), c in seen.items()]
    json.dump(d, open(W + "/parts/%s.json" % name, "w"))
    print(name, len(d["cells"]))
