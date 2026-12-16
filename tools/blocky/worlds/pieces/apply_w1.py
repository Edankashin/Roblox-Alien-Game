"""Once-run edit of world1.json: the board pass (2026-12-16). Kept so the change can be read and run again on the old description:
    git show a3b5eb78:tools/blocky/worlds/world1.json > OLD; python3 -I tools/blocky/worlds/pieces/apply_w1.py OLD tools/blocky/worlds/world1.json"""
import json
import sys

src, dst = sys.argv[1:3]
text = open(src).read()
d = json.loads(text)
F = d["features"]


def find(**kw):
    return [f for f in F if all(f.get(k) == v for k, v in kw.items())]


edge = find(type="edge")[0]
edge.update(width=36, height=27, kind="verdantCliff", kindFrom=0.2, terrace=6, lump=26)
rect = lambda x0, z0, x1, z1, **k: {"type": "rect", "x0": x0, "z0": z0, "x1": x1, "z1": z1, **k}
disc = lambda x, z, r, **k: {"type": "circle", "x": x, "z": z, "r": r, **k}
C = "verdantCliff"
ground = [
    # the falls ahead of the spawn: a two-step cliff with the sky ring on top
    {"type": "plateau", "shape": rect(-12, -124, 58, -86, wobble=2), "h": 20, "kind": C, "ledges": [[4, 12], [4, 6]], "ledgeKind": C},
    {"type": "plateau", "shape": rect(-4, -126, 40, -102, wobble=3), "h": 30, "kind": C},
    {"type": "plateau", "shape": rect(44, -98, 56, -88), "h": 26, "kind": C},
    {"type": "plateau", "shape": rect(-12, -100, -2, -90), "h": 25, "kind": C},
    # layered shelves across the meadow, so no view from a path is a flat lawn
    {"type": "plateau", "shape": {"type": "ellipse", "x": 112, "z": -36, "rx": 26, "rz": 14, "rot": 20, "wobble": 4}, "h": 14, "kind": C, "ledges": [[5, 9], [5, 4]], "ledgeKind": C},
    {"type": "plateau", "shape": disc(-128, 24, 18, wobble=5), "h": 15, "kind": C, "ledges": [[5, 10], [5, 5]], "ledgeKind": C},
    {"type": "plateau", "shape": {"type": "ellipse", "x": 44, "z": 112, "rx": 20, "rz": 12, "wobble": 4}, "h": 10, "kind": C, "ledges": [[5, 5]], "ledgeKind": C},
    {"type": "plateau", "shape": rect(-34, 182, 34, 200, wobble=3), "h": 26, "kind": C},
    # the pool under the falls
    {"type": "basin", "shape": disc(22, -72, 11, wobble=2), "bed": -1, "water": -0.25, "kind": "bed", "shore": 3, "shoreKind": "sand", "shoreH": 0},
    {"type": "river", "pts": [[22, -116], [22, -100], [22, -84], [22, -76]], "levels": [29.75, 19.75, -0.25], "width": 8, "depth": 1, "bank": 2, "kind": "bed", "bankKind": C},
]
at = F.index(find(type="stones")[0])
F[at:at] = ground

# fewer small scatters where set pieces stand, more of the board's plants
for f in F:
    if f["type"] == "scatter":
        if f["names"] == ["SpiralFern"] and f["count"] == 80:
            f["count"] = 30
        if f["names"] == ["FlowerPatch"] and f["count"] == 120:
            f["count"] = 70
        if f["names"] == ["MeadowRock", "MeadowRockB"]:
            f["count"] = 30
        if f["names"] == ["Boulder"]:
            f["count"] = 8
d.setdefault("keepClear", [])
d["keepClear"] += [[-28, -64, 24], [22, -72, 14], [-64, -20, 9], [58, -16, 9], [0, 176, 16], [-84, 40, 6], [36, 74, 7], [96, -66, 7]]
on = ["grass", "meadowB", "lush", "cliff", C]
late = [
    {"type": "prop", "items": [["CrashShip", -28, -64, 8], ["CanopyTree", -64, -20, 20], ["CanopyTree", 58, -16, 200, 0.9], ["CampAwning", -17, 5, 0], ["CampAwning", 17, 5, 0],
                               ["CampBanner", -13.6, -9, 0], ["CampBanner", 13.6, -9, 0], ["CampBanner", -5.5, 17, 180, 0.9], ["CampBanner", 5.5, 25, 180, 0.9],
                               ["CampBanner", -13, 162, 180], ["CampBanner", 13, 162, 180]]},
    {"type": "prop", "items": [["ShrineTemple", 0, 176, 180], ["SkyRing", 8, -119, 0, 1.0], ["RuinArch", -84, 40, 60], ["RuinArch", 96, -66, 50], ["RuinWall", -78, 52, 30], ["RuinColumn", -92, 30, 10],
                               ["RuinColumnLow", -70, 46, 40], ["RuinColumn", 36, 74, 20], ["RuinColumnLow", 41, 80, 60], ["RuinWall", 30, 80, 320], ["RuinColumn", 52, -93, 0], ["RuinColumn", 47, -95, 30, 0.8],
                               ["RuinColumnLow", 104, -60, 0], ["RuinWall", 112, -36, 15], ["RuinColumn", -128, 24, 0]]},
    {"type": "prop", "items": [["SpiralFernBig", -6, -54, 20], ["SpiralFernBig", 38, -64, 200, 0.9], ["SpiralFernBig", -46, 16, 40, 0.8], ["SpiralFernBig", 48, 22, 150, 0.9], ["SpiralFernBig", -20, 110, 60], ["SpiralFernBig", 18, 140, 220],
                               ["BroadLeaf", -22, -30, 10, 1.25], ["BroadLeaf", 20, -34, 50, 1.3], ["BroadLeaf", 36, -78, 0, 1.2], ["BroadLeaf", 8, -78, 90, 1.1], ["BroadLeaf", -27, 18, 30, 1.2], ["BroadLeaf", 29, 14, 70, 1.1],
                               ["BroadLeaf", -12, 150, 20], ["BroadLeaf", 14, 148, 60], ["GlowFlower", -8, -38, 0, 1.2], ["GlowFlowerViolet", -5, -41, 40], ["GlowFlower", 12, -58, 80], ["GlowFlowerViolet", 14, -61, 0, 1.2],
                               ["GlowFlower", 36, -70, 0, 1.1], ["GlowFlower", -44, -50, 0], ["GiantClover", -10, -80, 20, 1.1], ["GiantClover", 42, -52, 60], ["GiantClover", -40, 60, 10]]},
    {"type": "prop", "items": [["ArchBridge", 0, 71.5, 90], ["ArchBridge", 58.5, 51.5, 46]]},
    {"type": "hang", "name": "CliffVine", "shape": rect(-16, -130, 62, -80), "drop": 6, "count": 12, "spacing": 5, "seed": 81},
    {"type": "hang", "name": "CliffVine", "shape": rect(-36, 176, 36, 198), "drop": 5, "count": 8, "spacing": 6, "seed": 82},
    {"type": "hang", "name": "CliffVine", "shape": rect(-196, -196, 196, 196), "drop": 5, "count": 16, "spacing": 24, "seed": 83},
    {"type": "scatter", "names": ["BroadLeaf"], "count": 20, "spacing": 16, "on": on, "slope": 1, "seed": 84, "avoid": [[-130, -120, 64], [130, 120, 74]], "scale": [0.8, 1.3], "minFromAll": 4},
    {"type": "scatter", "names": ["GiantClover"], "count": 18, "spacing": 18, "on": on, "slope": 1, "seed": 85, "avoid": [[-130, -120, 64], [130, 120, 74]], "scale": [0.8, 1.3], "minFromAll": 4},
    {"type": "scatter", "names": ["GlowFlowerViolet"], "count": 16, "spacing": 16, "on": on, "slope": 1, "seed": 86, "avoid": [[-130, -120, 64], [130, 120, 74]], "minFromAll": 3},
    {"type": "fx", "kind": "FallMist", "x": 22, "z": -80, "lift": 0.5, "size": 8},
    {"type": "fx", "kind": "WaterSparkle", "x": 22, "z": -72, "lift": 0.1, "size": 18},
]
F += late
json_rows = ",\n    ".join(json.dumps(f) for f in F)
head = {k: v for k, v in d.items() if k != "features"}
out = json.dumps(head, indent=2)[:-2] + ',\n  "features": [\n    ' + json_rows + "\n  ]\n}\n"
json.loads(out)
open(dst, "w").write(out)
