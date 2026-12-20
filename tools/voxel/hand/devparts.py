"""Development-only model override: a cube-model GLB rebuilt out of plain Parts, written as an .rbxmx (no upload of any kind).

python3 -I tools/voxel/hand/devparts.py Frostfang            one species -> dev/models/Frostfang.rbxmx
python3 -I tools/voxel/hand/devparts.py --all                the seven species of DEV_SPECIES
python3 -I tools/voxel/hand/devparts.py --projects           (re)writes dev*.project.json beside each *.project.json

Why Parts: importing a GLB in Studio uploads its meshes and Rojo cannot sync mesh data. The GLB written by export.py has one
node per moving part, quads that are merged by shape, and one atlas texel per cube face. This reads those back: every quad is
split into its cube faces, each face's colour is its atlas texel, the cube behind the face is a solid voxel of that colour, and
the voxels of each moving part are greedy-merged (per colour) into boxes. The GLB is the truth (not grid.npz), so a model whose
builder has moved on (Wisplet: round 2 builder, round 1 candidate) still matches what was kept.

Result: Model <Alien> (attribute CubeModel = true, WorldPivot at the origin, feet at y 0, facing +Z like the uploaded model)
with one child Model per moving part, named as the part (Body, legFR, ...) holding anchored Parts; the animator finds parts by
the name of the part or any ancestor (World/RigAnimator partsNamed). Each Part carries the 180 degree turn about Y that an imported
cube part has (data/EffectsCube.PartYawDegrees), so SpeciesFx effect points land where they do on the uploaded model.
Python stdlib plus numpy and Pillow only. Nothing under assets/ or media/ is written."""
import sys, os, json, struct, io, glob
from collections import Counter
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
OUT = os.path.join(ROOT, "dev", "models")
# species -> folder under media/models-v3 holding the GLB (the kept candidate, or the export of a species not yet uploaded)
DEV_SPECIES = {
    "Radish": "r7_candidate", "Wisplet": "r7_candidate", "Atlas": "r7_candidate", "Frostfang": "r7_candidate",
    "Otis": "r7_candidate", "Kevin": "export", "Kenshi": "export",
}
YAW_180 = True  # the export faces -Z; the uploaded model stands facing +Z, parts turned 180 about Y (EffectsCube.PartYawDegrees)
# Extra turn about Y in degrees, per species, on top of YAW_180, for a GLB whose face is not on the export's -Z. Empty today: every GLB here
# (Kenshi's included: its eyes, muzzle and front legs sit at z -1.6 in the export, see tools/tests/test_devparts.py test_every_dev_species_faces_plus_z)
# comes out facing +Z. If a species is seen facing sideways in Studio, put its measured offset here, e.g. {"Kenshi": 90}, and rerun --all.
EXTRA_YAW = {}


# A cube with faces of different colours (an eye painted on the front only) keeps the colour of its most seen face: the front first.
FACE_WEIGHT = {(2, -1): 8, (1, 1): 4, (0, -1): 3, (0, 1): 3, (2, 1): 2, (1, -1): 1}


# ---- GLB reading -----------------------------------------------------------------------------------------------------

def read_glb(path):
    """-> (parts, atlas RGB array, cube studs). parts: {name: dict(pos (n,3), nrm (n,3), uv (n,2))} in model space (node applied)."""
    with open(path, "rb") as fh:
        b = fh.read()
    jl = struct.unpack("<I", b[12:16])[0]
    j = json.loads(b[20:20 + jl])
    off = 20 + jl + 8
    blob = b[off:]
    ctype = {5126: "<f4", 5125: "<u4", 5123: "<u2"}
    ncomp = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}

    def acc(i):
        a = j["accessors"][i]
        bv = j["bufferViews"][a["bufferView"]]
        start = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        n = ncomp[a["type"]]
        arr = np.frombuffer(blob, dtype=ctype[a["componentType"]], count=a["count"] * n, offset=start)
        return arr.reshape(a["count"], n).astype(np.float64)

    parts = {}
    for node in j["nodes"]:
        p = j["meshes"][node["mesh"]]["primitives"][0]["attributes"]
        t = np.array(node.get("translation", [0, 0, 0]), dtype=np.float64)
        parts[node["name"]] = dict(pos=acc(p["POSITION"]) + t, nrm=acc(p["NORMAL"]), uv=acc(p["TEXCOORD_0"]))
    img = j["images"][0]
    bv = j["bufferViews"][img["bufferView"]]
    atlas = np.array(Image.open(io.BytesIO(blob[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])).convert("RGB"))
    return parts, atlas


def cube_size(parts):
    """The cube edge in studs: the smallest nonzero edge of any quad (a quad is 4 vertices; every edge is a whole number of cubes)."""
    best = 1e9
    for d in parts.values():
        pos = d["pos"].reshape(-1, 4, 3)
        e = np.abs(pos.max(axis=1) - pos.min(axis=1))
        e = e[e > 1e-6]
        if e.size:
            best = min(best, float(e.min()))
    return best


def grid_origin(d, c):
    """Per axis, the offset of one part's cube grid from the origin in cubes (0 or 0.5: a part an odd number of cubes wide is centred)."""
    out = []
    for a in range(3):
        fr = np.median((d["pos"][:, a] / c) % 1.0)
        out.append(0.5 if 0.25 < fr < 0.75 else 0.0)
    return np.array(out)


def part_origins(parts, c):
    return {n: grid_origin(d, c) for n, d in parts.items()}


def faces_to_voxels(parts, atlas, c):
    """-> ({part: {(i,j,k): (r,g,b)}}, origin offset). Voxel (i,j,k) is the cube [i*c,(i+1)*c] x ... in model space (export axes)."""
    H, W = atlas.shape[:2]
    origins = part_origins(parts, c)
    parts = {n: dict(d, pos=d["pos"] - origins[n] * c) for n, d in parts.items()}
    votes = {name: {} for name in parts}
    for name, d in parts.items():
        pos, nrm, uv = d["pos"].reshape(-1, 4, 3), d["nrm"].reshape(-1, 4, 3), d["uv"].reshape(-1, 4, 2)
        for q in range(pos.shape[0]):
            n = nrm[q, 0]
            axis = int(np.argmax(np.abs(n)))
            if abs(n[axis]) < 0.99:
                raise ValueError("%s: a quad is not axis aligned" % name)
            sign = 1 if n[axis] > 0 else -1
            o = [a for a in range(3) if a != axis]
            P = pos[q][:, o] / c  # 4 x 2, in cubes
            lo, hi = P.min(axis=0), P.max(axis=0)
            na, nb = int(round(hi[0] - lo[0])), int(round(hi[1] - lo[1]))
            # affine map (cube-space a,b) -> uv from the four corners
            M = np.c_[P, np.ones(4)]
            coef, *_ = np.linalg.lstsq(M, uv[q] * np.array([W, H]), rcond=None)
            plane = int(round(pos[q][0, axis] / c))
            layer = plane - 1 if sign > 0 else plane  # the cube behind the face
            for ia in range(na):
                for ib in range(nb):
                    px = np.array([lo[0] + ia + 0.5, lo[1] + ib + 0.5, 1.0]) @ coef
                    x = min(W - 1, max(0, int(np.floor(px[0]))))
                    y = min(H - 1, max(0, int(np.floor(px[1]))))
                    cell = [0, 0, 0]
                    cell[axis] = layer
                    cell[o[0]] = int(round(lo[0])) + ia
                    cell[o[1]] = int(round(lo[1])) + ib
                    votes[name].setdefault(tuple(cell), Counter())[tuple(int(v) for v in atlas[y, x])] += FACE_WEIGHT[(axis, sign)]
    vox = {name: {cell: cnt.most_common(1)[0][0] for cell, cnt in v.items()} for name, v in votes.items()}
    return vox


# ---- greedy box merge ------------------------------------------------------------------------------------------------

def merge_boxes(voxels):
    """voxels {(i,j,k): colour} -> [(i0,j0,k0,i1,j1,k1,colour)] inclusive; same-colour runs, grown along x then y then z."""
    left = dict(voxels)
    boxes = []
    for cell in sorted(voxels):
        if cell not in left:
            continue
        col = left[cell]
        i, j, k = cell
        i1 = i
        while left.get((i1 + 1, j, k)) == col:
            i1 += 1
        j1 = j
        while all(left.get((x, j1 + 1, k)) == col for x in range(i, i1 + 1)):
            j1 += 1
        k1 = k
        while all(left.get((x, y, k1 + 1)) == col for x in range(i, i1 + 1) for y in range(j, j1 + 1)):
            k1 += 1
        for x in range(i, i1 + 1):
            for y in range(j, j1 + 1):
                for z in range(k, k1 + 1):
                    del left[(x, y, z)]
        boxes.append((i, j, k, i1, j1, k1, col))
    return boxes


def boxes_bounds(boxes, c, origin=(0, 0, 0)):
    lo = np.array([min(b[a] for b in boxes) for a in range(3)]) * c
    hi = np.array([max(b[a + 3] for b in boxes) + 1 for a in range(3)]) * c
    return lo + np.array(origin) * c, hi + np.array(origin) * c


# ---- rbxmx -----------------------------------------------------------------------------------------------------------

def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


class Ref:
    def __init__(self):
        self.n = 0

    def next(self):
        self.n += 1
        return "RBX%04X" % self.n


def f(v):
    return repr(round(float(v), 5))


def part_xml(ref, name, box, c, colour, origin=(0, 0, 0), extra_yaw=0.0):
    """One anchored Part for a box (cube units, export axes). The part is turned 180 about Y like an imported cube part."""
    i0, j0, k0, i1, j1, k1, _ = box
    # export axes: x right, y up, z (back is +). Box centre and size in studs.
    cx, cy, cz = ((i0 + i1 + 1) / 2 + origin[0]) * c, ((j0 + j1 + 1) / 2 + origin[1]) * c, ((k0 + k1 + 1) / 2 + origin[2]) * c
    sx, sy, sz = (i1 - i0 + 1) * c, (j1 - j0 + 1) * c, (k1 - k0 + 1) * c
    import math
    yaw = math.radians((180.0 if YAW_180 else 0.0) + extra_yaw)  # turn about +Y, Roblox right-handed: x' = x cos + z sin, z' = -x sin + z cos
    co, si = round(math.cos(yaw), 6), round(math.sin(yaw), 6)
    cx, cz = cx * co + cz * si, -cx * si + cz * co
    r = (co, 0, si, 0, 1, 0, -si, 0, co)
    rgb = 0xFF000000 | (colour[0] << 16) | (colour[1] << 8) | colour[2]
    return (
        '<Item class="Part" referent="%s"><Properties>'
        '<string name="Name">%s</string><bool name="Anchored">true</bool><bool name="CanCollide">false</bool>'
        '<bool name="CanQuery">false</bool><bool name="CanTouch">false</bool><bool name="CastShadow">true</bool>'
        '<Color3uint8 name="Color3uint8">%d</Color3uint8><token name="Material">256</token>'
        '<token name="TopSurface">0</token><token name="BottomSurface">0</token>'
        '<float name="Transparency">0</float><float name="Reflectance">0</float>'
        '<Vector3 name="size"><X>%s</X><Y>%s</Y><Z>%s</Z></Vector3>'
        '<CoordinateFrame name="CFrame"><X>%s</X><Y>%s</Y><Z>%s</Z>'
        '<R00>%s</R00><R01>%s</R01><R02>%s</R02><R10>%s</R10><R11>%s</R11><R12>%s</R12><R20>%s</R20><R21>%s</R21><R22>%s</R22></CoordinateFrame>'
        '</Properties></Item>'
    ) % ((ref.next(), esc(name), rgb, f(sx), f(sy), f(sz), f(cx), f(cy), f(cz)) + tuple(str(int(v)) if v == int(v) else repr(v) for v in r))


def model_xml(alien, boxes_by_part, c, origins, extra_yaw=0.0):
    ref = Ref()
    out = ['<roblox version="4"><Item class="Model" referent="%s"><Properties>' % ref.next(),
           '<string name="Name">%s</string>' % esc(alien),
           '<OptionalCoordinateFrame name="WorldPivotData"><CFrame><X>0</X><Y>0</Y><Z>0</Z><R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CFrame></OptionalCoordinateFrame>',  # Studio's real name for WorldPivot
           '<BinaryString name="AttributesSerialize"></BinaryString>',
           '</Properties>']
    for pname, boxes in boxes_by_part.items():
        out.append('<Item class="Model" referent="%s"><Properties><string name="Name">%s</string></Properties>' % (ref.next(), esc(pname)))
        for bx in boxes:
            out.append(part_xml(ref, pname, bx, c, bx[6], origins[pname], extra_yaw))
        out.append("</Item>")
    out.append("</Item></roblox>")
    return "".join(out)


def attribute_blob():
    """AttributesSerialize for {CubeModel = true}: u32 count, then (u32 len + name, u8 type 3 = bool, u8 value)."""
    name = b"CubeModel"
    return struct.pack("<I", 1) + struct.pack("<I", len(name)) + name + bytes([3, 1])


def build_species(alien, folder):
    path = os.path.join(ROOT, "media", "models-v3", alien, folder, alien + ".glb")
    parts, atlas = read_glb(path)
    c = cube_size(parts)
    vox = faces_to_voxels(parts, atlas, c)
    boxes = {name: merge_boxes(v) for name, v in vox.items()}
    return parts, c, vox, boxes, part_origins(parts, c)


def write_species(alien, folder):
    import base64
    parts, c, vox, boxes, origins = build_species(alien, folder)
    xml = model_xml(alien, boxes, c, origins, EXTRA_YAW.get(alien, 0.0))
    xml = xml.replace('<BinaryString name="AttributesSerialize"></BinaryString>',
                      '<BinaryString name="AttributesSerialize">%s</BinaryString>' % base64.b64encode(attribute_blob()).decode())
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, alien + ".rbxmx"), "w") as fh:
        fh.write(xml)
    return {k: len(v) for k, v in boxes.items()}, sum(len(v) for v in vox.values()), c


def write_projects():
    """dev<name>.project.json beside each <name>.project.json: the same project plus ReplicatedStorage.DevModels -> dev/models."""
    made = []
    for src in sorted(glob.glob(os.path.join(ROOT, "*.project.json"))):
        base = os.path.basename(src)
        if base.startswith("dev"):
            continue
        data = json.load(open(src))
        rs = data["tree"]["ReplicatedStorage"]
        rs["DevModels"] = {"$path": "dev/models"}
        rs["DevTools"] = {"$path": "tools/studio"}  # Studio test scripts as ModuleScripts: require(ReplicatedStorage.DevTools.wardrobe_all)
        out = "dev." + base
        data["name"] = data.get("name", "RobloxAlienGame") + "Dev"
        with open(os.path.join(ROOT, out), "w") as fh:
            json.dump(data, fh, indent=2)
            fh.write("\n")
        made.append(out)
    return made


def main(argv):
    if "--projects" in argv:
        print("\n".join(write_projects()))
        return 0
    names = list(DEV_SPECIES) if "--all" in argv or not argv else argv
    for alien in names:
        counts, nvox, c = write_species(alien, DEV_SPECIES[alien])
        print("%-10s cube %.5f studs, %6d voxels, %5d Parts  %s" % (alien, c, nvox, sum(counts.values()), counts))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
