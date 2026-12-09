"""Render an exported GLB at several moments of its staged idle clips (what the rig row will do in the game), to look for
parts that tear off, open holes or pass through the body before the model is imported.
Blender -b --python tools/voxel/hand/motion_preview.py -- <Alien> <out_prefix> [t1,t2,...|flourish]
With `flourish` it renders the celebration flourish staged in media/models-v3/Rigs.staged.luau at the peak of each part's
move (hop, turn, flare, swish, pop, squash; RigMath.AccumulateMove), on top of the idle clips; nothing is written when the
alien has no flourish.
Reads media/models-v3/<Alien>/export/<Alien>.glb and the alien's row in media/models-v3/rig_rows.json. Clip maths is
src/shared/RigMath.luau's (bob, sway, flap, spin, wag, pulse, squash, orbit) with u = t / period + phase. Game axes to
Blender after the glTF import: x -> x, y (up) -> z, z -> -y. Writes <out_prefix>_<i>.png, view from the right front."""
import bpy, sys, math, json, mathutils
args = sys.argv[sys.argv.index("--") + 1:]
alien, prefix = args[0], args[1]
FLOURISH = len(args) > 2 and args[2] == "flourish"
times = [0.45, 1.15, 1.9, 2.75] if len(args) < 3 or FLOURISH else [float(x) for x in args[2].split(",")]
moves = []
if FLOURISH:
    import re
    block = re.search(r'^\t%s = \{\n(.*?)^\t\},\n' % alien, open("media/models-v3/Rigs.staged.luau").read(), flags=re.M | re.S)
    fl = re.search(r'flourish = \{(.*?)^\t\t\},', block.group(1), flags=re.M | re.S) if block else None
    if fl:
        for m in re.finditer(r'\{ part = "(\w+)", kind = "(\w+)", amp = (-?[\d.]+), axis = "(\w)", at = ([\d.]+), length = ([\d.]+) \}', fl.group(1)):
            moves.append({"part": m.group(1), "kind": m.group(2), "amp": float(m.group(3)), "axis": m.group(4), "at": float(m.group(5)), "length": float(m.group(6))})
    if not moves:
        print("no flourish"); sys.exit(0)
    PEAK = {"hop": 0.5, "turn": 1.0, "flare": 0.5, "swish": 0.11, "pop": 0.5, "squash": 0.25}
    part_moves = [m for m in moves if m["part"] != "root"] or moves
    times = sorted({round(m["at"] + m["length"] * PEAK.get(m["kind"], 0.5), 3) for m in part_moves})[:4]
    print("flourish moves", [(m["part"], m["kind"], m["amp"]) for m in moves], "times", times)
row = json.load(open("media/models-v3/rig_rows.json"))[alien]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=f"media/models-v3/{alien}/export/{alien}.glb")
for m in bpy.data.materials:
    if m.use_nodes:
        for n in m.node_tree.nodes:
            if n.type == "TEX_IMAGE":
                n.interpolation = "Closest"
objs = [o for o in bpy.data.objects if o.type == "MESH"]
by = {o.name.split(".")[0]: o for o in objs}
rest = {o.name: o.matrix_world.copy() for o in objs}
AX = {"x": mathutils.Vector((1, 0, 0)), "y": mathutils.Vector((0, 0, 1)), "z": mathutils.Vector((0, -1, 0))}
TAU = math.tau


def pose(part, t):
    """The part's extra transform at time t, as a matrix about its pivot (Blender space)."""
    px, py, pz = part["pivot"]
    piv = mathutils.Vector((px, -pz, py))
    off = mathutils.Vector((0, 0, 0)); rot = mathutils.Matrix.Identity(4); scl = mathutils.Vector((1, 1, 1))
    for c in part["clips"]:
        u = t / c["period"] + c.get("phase", 0); amp = c["amp"]; ax = AX[c.get("axis", "y")]; k = c["kind"]
        if k == "bob":
            off += ax * amp * math.sin(TAU * u)
        elif k in ("sway", "flap", "spin", "wag"):
            a = {"sway": math.sin(TAU * u), "flap": (1 - math.cos(TAU * u)) / 2, "spin": u % 1,
                 "wag": math.sin(2 * TAU * u) * max(0, math.sin(TAU * u))}[k]
            rot = mathutils.Matrix.Rotation(math.radians(amp) * a, 4, ax) @ rot
        elif k == "pulse":
            scl *= 1 + amp * (0.5 + 0.5 * math.sin(TAU * u))
        elif k == "squash":
            s = amp * math.sin(TAU * u); along = mathutils.Vector((abs(ax.x), abs(ax.y), abs(ax.z)))
            scl = mathutils.Vector(tuple(scl[i] * ((1 + s) if along[i] else (1 - s / 2)) for i in range(3)))
        elif k == "orbit":
            others = [v for n, v in AX.items() if v != ax]
            off += others[0] * amp * math.cos(TAU * u) + others[1] * amp * math.sin(TAU * u)
    for m in moves:  # the flourish's moves on this part at t seconds into the flourish
        if m["part"] != part["name"] or m["length"] <= 0 or t < m["at"] or t > m["at"] + m["length"]:
            continue
        s_ = (t - m["at"]) / m["length"]; amp = m["amp"]; ax = AX[m["axis"]]; k = m["kind"]
        if k == "hop":
            off += ax * amp * math.sin(math.pi * s_)
        elif k in ("turn", "flare", "swish"):
            a = {"turn": s_ * s_ * (3 - 2 * s_), "flare": math.sin(math.pi * s_), "swish": math.sin(2 * TAU * s_) * (1 - s_)}[k]
            rot = mathutils.Matrix.Rotation(math.radians(amp) * a, 4, ax) @ rot
        elif k == "pop":
            scl *= 1 + amp * math.sin(math.pi * s_)
        elif k == "squash":
            q = amp * math.sin(TAU * s_); along = mathutils.Vector((abs(ax.x), abs(ax.y), abs(ax.z)))
            scl = mathutils.Vector(tuple(scl[i] * ((1 + q) if along[i] else (1 - q / 2)) for i in range(3)))
    T = mathutils.Matrix.Translation
    S = mathutils.Matrix.Diagonal((scl.x, scl.y, scl.z, 1))
    return T(off) @ T(piv) @ rot @ S @ T(-piv)


sc = bpy.context.scene
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"
d = mathutils.Vector((-0.6, 1.0, 0.25)).normalized()
cam.location = mathutils.Vector((0, 0, 1.4)) + d * 10
cam.rotation_euler = (mathutils.Vector((0, 0, 1.4)) - cam.location).to_track_quat("-Z", "Y").to_euler()
bpy.context.view_layer.update()
inv = cam.matrix_world.inverted()
reach = max((max(abs(p.x), abs(p.y)) for o in objs for p in (inv @ (o.matrix_world @ v.co) for v in o.data.vertices)), default=0)
cam.data.ortho_scale = max(4.2, 2 * reach / 0.85)
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun)
sun.data.energy = 3.0; sun.rotation_euler = (math.radians(50), 0, math.radians(200))
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.6
for e in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try:
        sc.render.engine = e; break
    except TypeError:
        pass
sc.view_settings.view_transform = "Standard"
sc.render.resolution_x = sc.render.resolution_y = 480
missing = [p["name"] for p in row["parts"] if p["name"] not in by]
print("parts", [p["name"] for p in row["parts"]], "missing in glb", missing)
ROOT = {"name": "root", "pivot": [0, 0, 0], "clips": []}
for i, t in enumerate(times):
    whole = pose(ROOT, t) if moves else mathutils.Matrix.Identity(4)
    named = {p["name"]: p for p in row["parts"]}
    for o in objs:
        p = named.get(o.name.split(".")[0])
        o.matrix_world = whole @ (pose(p, t) if p else mathutils.Matrix.Identity(4)) @ rest[o.name]
    sc.render.filepath = f"{prefix}_{i}.png"
    bpy.ops.render.render(write_still=True)
