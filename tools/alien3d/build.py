"""python3 -I tools/alien3d/build.py            every species, both versions (19b and 19c; name one to limit)
python3 -I tools/alien3d/build.py zapfinch   one

Writes, with no upload of any kind:
  dev/models19b/<Id>.rbxmx           the species out of plain anchored Parts, one child Model per animated group (the names the
                                     rig finds), feet on y 0, facing -Z, every Part turned half a turn about Y like a cube part
  src/shared/data/Rigs19B.luau       GENERATED rig rows, eyelids and built heights for those models (read only with Flags.Round19B,
                                     in Studio, for a model carrying the attribute Model19B)
Python stdlib only.
"""
import sys, os, importlib, base64, struct

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "species"))
import core

MAX_CASTERS = 6  # parts that cast a shadow per model: the largest primary volumes only (shadow cost); glass and Neon never cast
# version -> (species modules, output folder, rig data file, folder name in ReplicatedStorage, model attribute, round label)
VERSIONS = {
    "19b": (["zapfinch19b", "moop19b", "otis19b"], os.path.join(ROOT, "dev", "models19b"), os.path.join(ROOT, "src", "shared", "data", "Rigs19B.luau"), "DevModels19B", "Model19B", "19B"),
    "19c": (["zapfinch", "moop", "otis"], os.path.join(ROOT, "dev", "models19c"), os.path.join(ROOT, "src", "shared", "data", "Rigs19C.luau"), "DevModels19C", "Model19C", "19C"),
}
SPECIES = VERSIONS["19c"][0]
OUT = VERSIONS["19c"][1]
DATA = VERSIONS["19c"][2]


def casters(spec):
    """ids of the blocks that cast a shadow: the MAX_CASTERS largest by volume among the opaque, non-glowing ones that ask for it."""
    pool = [b for b in spec.blocks if b["shadow"] and not b["alpha"] and not b["glow"]]
    pool.sort(key=lambda b: -(b["dims"][0] * b["dims"][1] * b["dims"][2]))
    return {id(b) for b in pool[:MAX_CASTERS]}


def f(v):
    r = round(float(v), 4)
    return "0" if r == 0 else repr(r)


def attributes(pairs):
    blob = struct.pack("<I", len(pairs))
    for name in pairs:
        n = name.encode()
        blob += struct.pack("<I", len(n)) + n + bytes([3, 1])
    return base64.b64encode(blob).decode()


def part_xml(ref, name, size, pos, rot, b, cast=False):
    rgb = 0xFF000000 | int(b["color"], 16)
    material = 288 if b["glow"] else (1568 if b["alpha"] else 256)  # Neon, Glass, Plastic
    return (
        '<Item class="Part" referent="R%d"><Properties>'
        '<string name="Name">%s</string><bool name="Anchored">true</bool><bool name="CanCollide">false</bool>'
        '<bool name="CanQuery">false</bool><bool name="CanTouch">false</bool><bool name="CastShadow">%s</bool>'
        '<Color3uint8 name="Color3uint8">%d</Color3uint8><token name="Material">%d</token>'
        '<token name="TopSurface">0</token><token name="BottomSurface">0</token>'
        '<float name="Transparency">%s</float><float name="Reflectance">0</float>'
        '<Vector3 name="size"><X>%s</X><Y>%s</Y><Z>%s</Z></Vector3>'
        '<CoordinateFrame name="CFrame"><X>%s</X><Y>%s</Y><Z>%s</Z>'
        '<R00>%s</R00><R01>%s</R01><R02>%s</R02><R10>%s</R10><R11>%s</R11><R12>%s</R12><R20>%s</R20><R21>%s</R21><R22>%s</R22></CoordinateFrame>'
        '</Properties></Item>'
    ) % ((ref, name, "true" if cast else "false", rgb, material, f(b["alpha"]),
          f(size[0]), f(size[1]), f(size[2]), f(pos[0]), f(pos[1]), f(pos[2])) + tuple(repr(round(rot[i][j], 6)) for i in range(3) for j in range(3)))


def model_xml(spec, attr="Model19B"):
    top = casters(spec)
    ref = [0]

    def nxt():
        ref[0] += 1
        return ref[0]

    out = ['<roblox version="4"><Item class="Model" referent="R%d"><Properties>' % nxt(),
           '<string name="Name">%s</string>' % spec.id,
           '<OptionalCoordinateFrame name="WorldPivotData"><CFrame><X>0</X><Y>0</Y><Z>0</Z><R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CFrame></OptionalCoordinateFrame>',
           '<BinaryString name="AttributesSerialize">%s</BinaryString>' % attributes(["CubeModel", attr]),
           '</Properties>']
    groups = {}
    for b in spec.blocks:
        groups.setdefault(b["group"], []).append(b)
    count = 0
    for gname, blocks in groups.items():
        out.append('<Item class="Model" referent="R%d"><Properties><string name="Name">%s</string></Properties>' % (nxt(), gname))
        for b in blocks:
            boxes = core.part_boxes(b)
            for n, dims in enumerate(boxes):
                size, pos, rot = core.to_roblox(spec, b, dims)
                # the first box keeps the block's name (an eyelid rides the Part named as its eye); the crossed ones are its trim
                out.append(part_xml(nxt(), b["name"] if n == 0 else b["name"] + "Trim", size, pos, rot, b, n == 0 and id(b) in top))
                count += 1
        out.append("</Item>")
    out.append("</Item></roblox>")
    return "".join(out), count


def rig_row(spec):
    lo, hi = spec.bounds()
    height = (hi[2] - lo[2]) * spec.scale
    parts = []
    for group, point in spec.pivots.items():
        p = core.rbx_point(spec, point)
        parts.append('\t\t\t{ name = "%s", pivot = { %s, %s, %s }, clips = %s },' % (group, f(p[0]), f(p[1]), f(p[2]), spec.clips[group]))
    row = ['\t%s = {' % spec.id, '\t\theight = %s,' % f(height), '\t\tparts = {'] + parts + ['\t\t},', '\t\troot = %s,' % spec.root]
    if spec.flourish:
        row.append('\t\tflourish = %s,' % spec.flourish)
    row.append('\t},')
    lids = ['\t%s = {' % spec.id]
    for name, skin in spec.lids:
        lids.append('\t\t{ part = "%s", spot = { 0, 0, -0.5 }, size = { 1.12, 1.08 }, color = "%s" },' % (name, skin))
    lids.append('\t},')
    return "\n".join(row), "\n".join(lids), height


HEADER = '''--!strict
-- GENERATED by tools/alien3d/build.py from tools/alien3d/species/*.py; do not hand edit.
-- Round %s alien modeling standard (Flags.Round%s, Studio only): the rig rows and eyelids of the models in ReplicatedStorage.%s (plain Parts,
-- nothing uploaded). Read by World.RigAnimator only for a model carrying the attribute %s. Pivots are studs in the model's axes from its
-- feet; a lid rides the Part named as its eye.
local Types = require(script.Parent.Parent.types.Types)

local species: { [string]: Types.RigRow } = {
%s
}

local lids: { [string]: { Types.CubeLid } } = {
%s
}

return {
	Species = species,
	Lids = lids,
	Folder = "%s",
	Attribute = "%s",
}
'''


def build_version(version, only):
    modules, out, data, folder, attr, label = VERSIONS[version]
    os.makedirs(out, exist_ok=True)
    rows, lids = {}, {}
    for name in modules:
        spec = importlib.import_module(name).build()
        rows[spec.id], lids[spec.id], height = rig_row(spec)
        if not only or name in only or name.replace("19b", "") in only:
            xml, count = model_xml(spec, attr)
            with open(os.path.join(out, spec.id + ".rbxmx"), "w") as fh:
                fh.write(xml)
            print("%s %s: %d blocks -> %d Parts (%d cast shadows), %.2f studs tall" % (label, spec.id, len(spec.blocks), count, len(casters(spec)), height))
    text = HEADER % (label, label, folder, attr, "\n".join(rows[k] for k in sorted(rows)), "\n".join(lids[k] for k in sorted(lids)), folder, attr)
    with open(data, "w") as fh:
        fh.write(text)


def main(argv):
    only = [a for a in argv if a not in VERSIONS]
    versions = [a for a in argv if a in VERSIONS] or list(VERSIONS)
    for v in versions:
        build_version(v, only)


if __name__ == "__main__":
    main(sys.argv[1:])
