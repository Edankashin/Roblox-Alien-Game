"""Yaw some parts about a vertical axis (inverse sampling) and write parts/*.json. Edit YAW to tune."""
from common import *
import glob, shutil, os
YAW = {  # name: (degrees, pivot x, pivot z)
    "shell": (0, CX, 7), "beacon": (0, CX, 7),
    "head": (32, CX, -6), "eyes": (14, CX, -6), "stalks": (14, CX, -6), "belly": (32, CX, -6),
}
os.makedirs(W / "parts", exist_ok=True)
for f in glob.glob(str(W / "parts" / "*.json")): os.remove(f)
for path in sorted(glob.glob(str(W / "parts_raw" / "*.json"))):
    p = Part.load(path); deg, px, pz = YAW.get(p.name, (0, 0, 0))
    if deg:
        a = math.radians(deg); c, s = math.cos(a), math.sin(a)
        xs = [k[0] for k in p.cells]; zs = [k[2] for k in p.cells]; ys = [k[1] for k in p.cells]
        R = int(max(max(xs) - px, px - min(xs), max(zs) - pz, pz - min(zs)) * 1.5) + 2
        q = Part(p.name)
        for x in range(int(px) - R, int(px) + R + 1):
            for z in range(int(pz) - R, int(pz) + R + 1):
                dx, dz = x + 0.0 - px, z + 0.0 - pz  # cell centres
                sx = dx * c + dz * s + px; sz = -dx * s + dz * c + pz
                for y in range(min(ys), max(ys) + 1):
                    k = (round(sx), y, round(sz))
                    if k in p.cells: q.cells[(x, y, z)] = p.cells[k]
        p = q
    p.save(W / "parts" / (p.name + ".json"))
