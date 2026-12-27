"""Inside Blender:  blender -b -P tools/alien3d/blender_build.py -- <species module> <out dir> [parts]

Builds one species from its spec (tools/alien3d/species/<module>.py): a chamfered mesh per block, joined by animated group,
buried faces removed, origins at the rig pivots. Writes <Id>.glb and the review renders front, side, rear, rear34, turn (each
540 x 460, orthographic, the owner's study lighting) and codex (96 x 96). With "parts", it builds the stepped Part boxes
instead of the chamfered meshes, so the render shows what the no-upload Studio model looks like. Nothing is uploaded.
"""
import bpy, bmesh, sys, os, math, importlib
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "species"))
import core

argv = sys.argv[sys.argv.index("--") + 1:]
module, out_dir = argv[0], os.path.abspath(argv[1])
as_parts = len(argv) > 2 and argv[2] == "parts"
game_only = len(argv) > 2 and argv[2] == "game"  # one 1280 x 720 perspective render from 25 studs away, slightly above
mesh_only = len(argv) > 2 and argv[2] == "mesh"  # the optimised mesh candidate only: GLB and a stats file, no renders
os.makedirs(out_dir, exist_ok=True)
spec = importlib.import_module(module).build()
ENCLOSED = core.fully_enclosed(spec.blocks)  # blocks nobody can see: not built at all

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def srgb(h):
    return tuple(((int(h[i:i + 2], 16) / 255 + .055) / 1.055) ** 2.4 for i in (0, 2, 4)) + (1,)


materials = {}


def material(b):
    key = (b["color"], b["glow"], b["alpha"])
    if key not in materials:
        mat = bpy.data.materials.new(b["color"] + ("g" if b["glow"] else "") + ("a" if b["alpha"] else ""))
        mat.use_nodes = True
        bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        col = srgb(b["color"])
        bsdf.inputs["Base Color"].default_value = col
        bsdf.inputs["Roughness"].default_value = .64
        if b["glow"]:
            bsdf.inputs["Emission Color"].default_value = col
            bsdf.inputs["Emission Strength"].default_value = .55
        if b["alpha"]:
            # clear glass: near-transparent (the Studio Transparency is in the spec; the render must not haze the face), a faint lilac tint,
            # no emission, almost no specular or diffuse veil
            bsdf.inputs["Alpha"].default_value = .14
            bsdf.inputs["Roughness"].default_value = .05
            for name in ("Specular IOR Level", "Specular"):
                if name in bsdf.inputs:
                    bsdf.inputs[name].default_value = .1
            bsdf.inputs["Base Color"].default_value = (.62, .55, .95, 1)
            mat.blend_method = "BLEND" if hasattr(mat, "blend_method") else mat.blend_method
        mat.diffuse_color = col
        materials[key] = mat
    return materials[key]


def add_box(b, dims, bevel):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 0))
    o = bpy.context.object
    o.name = b["name"]
    o.dimensions = dims
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel > 0:
        mod = o.modifiers.new("Chamfer", "BEVEL")
        mod.width = min(bevel, min(dims) * .45)
        mod.segments = 1
        bpy.ops.object.modifier_apply(modifier=mod.name)
    m = Matrix([list(r) + [0] for r in b["rot"]] + [[0, 0, 0, 1]])
    m.translation = Vector(b["pos"])
    o.matrix_world = m
    o.data.materials.append(material(b))
    STATS["raw"] += sum(len(p.vertices) - 2 for p in o.data.polygons)
    if not as_parts and not b["alpha"]:
        # drop faces buried in ANOTHER opaque block: the face centre, nudged out along its normal, lies well inside that box
        bm = bmesh.new()
        bm.from_mesh(o.data)
        rot3 = m.to_3x3()
        dead = []
        for f in bm.faces:
            # buried only when the centre and every corner, nudged out along the normal, lie inside one other box: a face that is
            # partly covered stays whole (dropping it left the feather tips as hollow frames)
            nudge = (rot3 @ f.normal).normalized() * .012
            ctr = f.calc_center_median()
            pts = [m @ ctr + nudge] + [m @ (v.co + (ctr - v.co) * core.INSET) + nudge for v in f.verts]  # corners pulled in: an equal touching face is covered
            if any(all(core.inside(k, q, .004) for q in pts) for k in OPAQUE if k is not b):
                dead.append(f)
        STATS["before"] += sum(len(f.verts) - 2 for f in bm.faces)
        bmesh.ops.delete(bm, geom=dead, context="FACES")
        bm.to_mesh(o.data)
        bm.free()
    return o


OPAQUE = [k for k in spec.blocks if not k["alpha"]]
STATS = {"before": 0, "raw": 0, "enclosed": 0}
groups = {}
for b in spec.blocks:
    if id(b) in ENCLOSED and not as_parts:
        STATS["enclosed"] += 1
        o0 = add_box(b, b["dims"], b["bevel"])
        bpy.data.objects.remove(o0)
        continue
    if as_parts:
        made = [add_box(b, d, 0) for d in core.part_boxes(b)]
    else:
        made = [add_box(b, b["dims"], b["bevel"])]
    groups.setdefault(b["group"], []).extend(made)

bpy.context.view_layer.update()
joined = {}
for name, objs in groups.items():
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    o = bpy.context.object
    o.name = name
    # origin at the rig pivot, so the exported node turns about its joint
    piv = spec.pivots.get(name)
    if piv:
        scene.cursor.location = Vector(piv)
        bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
    joined[name] = o

tris = sum(len(p.vertices) - 2 for o in joined.values() for p in o.data.polygons)
lo, hi = spec.bounds()
print("ALIEN3D %s blocks=%d groups=%d triangles=%d (before burying %d) bounds=%s..%s" % (
    spec.id, len(spec.blocks), len(joined), tris, STATS["before"], [round(v, 2) for v in lo], [round(v, 2) for v in hi]))

if mesh_only:
    import json
    json.dump(dict(id=spec.id, blocks=len(spec.blocks), enclosed_dropped=STATS["enclosed"], triangles_before=STATS["raw"], triangles_after=tris, meshes=len(joined),
                   groups={n: len(o.data.polygons) for n, o in joined.items()}), open(os.path.join(out_dir, "stats.json"), "w"), indent=1)
if not as_parts and not game_only:
    bpy.ops.object.select_all(action="SELECT")
    scene["alien3d_module"] = module  # recorded in the GLB (scene extras) so the file itself says which spec built it
    scene["alien3d_blocks"] = len(spec.blocks)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out_dir, spec.id + ".glb"), export_format="GLB", export_extras=True)

if mesh_only:
    sys.exit(0)
# the owner's study lighting and cameras, framed on this model's bounds
scene.render.engine = "CYCLES"
scene.cycles.samples = 48
try:
    scene.cycles.use_denoising = True
except Exception:
    pass
scene.render.resolution_percentage = 100
try:
    scene.view_settings.view_transform = "Standard"
except Exception:
    pass
scene.world = bpy.data.worlds.new("Sky")
scene.world.use_nodes = True
scene.world.node_tree.nodes["Background"].inputs[0].default_value = (.32, .41, .54, 1)
scene.world.node_tree.nodes["Background"].inputs[1].default_value = 1.0
cx, cy, cz = ((lo[i] + hi[i]) / 2 for i in range(3))
span = max(hi[0] - lo[0], hi[1] - lo[1], hi[2] - lo[2])
frame = max(span, (hi[2] - lo[2]) * 1.2) * 1.12
for pt, power in (((-4, -5, 7), 640), ((4, 4, 6), 780), ((-3, 6, 3), 260)):
    bpy.ops.object.light_add(type="AREA", location=pt)
    o = bpy.context.object
    o.data.energy = power * .55 * (span / 3.8) ** 2
    o.data.size = 5
    o.rotation_euler = (Vector((cx, cy, cz)) - o.location).to_track_quat("-Z", "Y").to_euler()
bpy.ops.object.camera_add()
cam = bpy.context.object
scene.camera = cam
if game_only:
    bpy.ops.mesh.primitive_plane_add(size=400, location=(0, 0, -0.01))
    ground = bpy.context.object
    gm = bpy.data.materials.new("Ground")
    gm.use_nodes = True
    next(n for n in gm.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = srgb("6FA050")
    ground.data.materials.append(gm)
    cam.data.type = "PERSP"
    cam.data.sensor_fit = "VERTICAL"
    cam.data.angle = math.radians(70)  # Roblox's default vertical field of view
    dist = 25.0 / spec.scale  # 25 studs, in spec units
    direction = Vector((.3, -1, .26)).normalized()
    cam.location = Vector((cx, cy, cz * .8)) + direction * dist
    cam.rotation_euler = (Vector((cx, cy, cz * .8)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.resolution_x, scene.render.resolution_y = 1280, 720
    scene.render.filepath = os.path.join(out_dir, "%s_game.png" % spec.id)
    bpy.ops.render.render(write_still=True)
    sys.exit(0)
cam.data.type = "ORTHO"
cam.data.ortho_scale = frame
target = Vector((cx, cy, cz))
suffix = "_parts" if as_parts else ""
views = [("front", (0, -10, 1.1)), ("turn", (7, -8, 2.1)), ("side", (10, 0, 1.1)), ("rear", (0, 10, 1.1)), ("rear34", (6, 9, 3.1)), ("top", (0, -.01, 12))]
for name, pt in views:
    cam.location = target + Vector(pt)
    cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.resolution_x, scene.render.resolution_y = 540, 460
    scene.render.filepath = os.path.join(out_dir, "%s_%s%s.png" % (spec.id, name, suffix))
    bpy.ops.render.render(write_still=True)
if not as_parts:
    cam.location = target + Vector((4, -9, 2.4))
    cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
    cam.data.ortho_scale = frame * .95
    scene.render.resolution_x, scene.render.resolution_y = 96, 96
    scene.render.filepath = os.path.join(out_dir, "%s_codex.png" % spec.id)
    bpy.ops.render.render(write_still=True)
