"""Render an exported GLB at several moments of its staged idle clips (what the rig row will do in the game), to look for
parts that tear off, open holes or pass through the body before the model is imported.
Blender -b --python tools/voxel/hand/motion_preview.py -- <Alien> <out_prefix> [t1,t2,...]
Reads media/models-v3/<Alien>/export/<Alien>.glb and the alien's row in media/models-v3/rig_rows.json. Clip maths is
src/shared/RigMath.luau's (bob, sway, flap, spin, wag, pulse, squash, orbit) with u = t / period + phase. Game axes to
Blender after the glTF import: x -> x, y (up) -> z, z -> -y. Writes <out_prefix>_<i>.png, view from the right front."""
import bpy, sys, math, json, mathutils
args = sys.argv[sys.argv.index("--") + 1:]
alien, prefix = args[0], args[1]
times = [float(x) for x in args[2].split(",")] if len(args) > 2 else [0.45, 1.15, 1.9, 2.75]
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
for i, t in enumerate(times):
    for p in row["parts"]:
        o = by.get(p["name"])
        if o is not None:
            o.matrix_world = pose(p, t) @ rest[o.name]
    sc.render.filepath = f"{prefix}_{i}.png"
    bpy.ops.render.render(write_still=True)
