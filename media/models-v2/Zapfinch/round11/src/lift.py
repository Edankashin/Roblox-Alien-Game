"""Coordinator step: stand the bird up. Everything but the legs rises LIFT cells; the leg pillars stretch by LIFT (cells above y=2 rise, the y=2 slice is repeated)."""
import json, glob, os, sys, shutil
W = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIFT = int(sys.argv[1])
os.makedirs(W + "/parts_low", exist_ok=True)
for path in glob.glob(W + "/parts/*.json"):
    low = W + "/parts_low/" + os.path.basename(path)
    shutil.copy(path, low)
    d = json.load(open(low))
    if d["name"] == "legs":
        cells = []
        for x, y, z, c in d["cells"]:
            if y > 2: cells.append([x, y + LIFT, z, c])
            else: cells.append([x, y, z, c])
            if y == 2: cells += [[x, y + k, z, "18BFE0"] for k in range(1, LIFT + 1)]
        d["cells"] = cells
    else:
        d["cells"] = [[x, y + LIFT, z, c] for x, y, z, c in d["cells"]]
    json.dump(d, open(path, "w"))
