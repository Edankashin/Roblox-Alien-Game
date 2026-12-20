import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, hullcore as hc, threeq as tq
V = hc.Views()
occ = hc.carve(V)
cams = {}
for it in range(2):
    for nm in ('q_front', 'q_back'):
        iou, cam = tq.fit(occ, nm); cams[nm] = (iou, cam); print(it, nm, round(iou, 3), cam)
        occ = tq.carve_with(occ, nm, cam)
    print("voxels", int(occ.sum()))
json.dump({k: [float(v[0]), v[1]] for k, v in cams.items()}, open(os.path.join(sys.argv[1], "cams.json") if os.path.isdir(sys.argv[1]) else "/dev/null", "w")) if os.path.isdir(sys.argv[1]) else None
rgb, seen, ex = hc.paint2(V, occ)
g = hc.to_grid_obj(occ, rgb, seen, ex)
st = hc.finish(g, "b3", sys.argv[1])
print(st["triangles"], st["size_studs"])
