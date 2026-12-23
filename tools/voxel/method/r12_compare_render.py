"""Round 12 matched renders of one GLB: same normalisation (height 3.0, feet on z=0, centred, facing -Y), same flat light, same cameras for every candidate.
Transparent film; backgrounds are composited by r12_compare_plates.py.
blender -b --python r12_compare_render.py -- <glb> <outdir> <tag> <yaw_deg> <ortho_scale> <face_x,y,z> <face_scale>"""
import bpy, sys, os, math, json, mathutils
a = sys.argv[sys.argv.index("--") + 1:]
glb, outdir, tag, yaw, osc = a[0], a[1], a[2], float(a[3]), float(a[4])
face_t = mathutils.Vector([float(v) for v in a[5].split(",")]); face_s = float(a[6])
os.makedirs(outdir, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
V = mathutils.Vector
meshes = [o for o in bpy.data.objects if o.type == "MESH"]
def bbox():
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ V(c) for o in meshes for c in o.bound_box]
    return V([min(p[i] for p in pts) for i in range(3)]), V([max(p[i] for p in pts) for i in range(3)])
root = bpy.data.objects.new("root", None); bpy.context.scene.collection.objects.link(root)
for o in list(bpy.data.objects):
    if o.parent is None and o is not root: o.parent = root
lo, hi = bbox(); s = 3.0 / (hi.z - lo.z)
root.rotation_euler = (0, 0, math.radians(yaw)); root.scale = (s, s, s)
lo, hi = bbox(); root.location = (-(lo.x + hi.x) / 2, -(lo.y + hi.y) / 2, -lo.z)
lo, hi = bbox()
tris = 0
for o in meshes:
    o.data.calc_loop_triangles(); tris += len(o.data.loop_triangles)
mats = sorted({m.name for o in meshes for m in o.data.materials if m})
json.dump({"glb": glb, "triangles": tris, "objects": len(meshes), "materials": mats, "uniform_scale": s, "yaw_deg": yaw,
           "bounds_min": [round(v, 3) for v in lo], "bounds_max": [round(v, 3) for v in hi]}, open(os.path.join(outdir, tag + "_stats.json"), "w"), indent=1)
for m in bpy.data.materials:
    if m.use_nodes:
        for n in m.node_tree.nodes:
            if n.type == "TEX_IMAGE": n.interpolation = "Closest"
sc = bpy.context.scene
sc.render.film_transparent = True
for e in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try: sc.render.engine = e; break
    except TypeError: pass
sc.view_settings.view_transform = "Standard"; sc.render.image_settings.color_mode = "RGBA"
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.7
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun)
sun.data.energy = 2.6; sun.data.use_shadow = False; sun.rotation_euler = (math.radians(50), math.radians(-10), math.radians(-20))
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.clip_end = 100
T = V((0, 0, 1.5)); Q = 0.174
views = {
    "front": ((0, -1, 0), osc, T, 640), "q_left": ((-0.633, -0.754, Q), osc, T, 640), "q_right": ((0.633, -0.754, Q), osc, T, 640),
    "side_left": ((-1, 0, 0), osc, T, 640), "side_right": ((1, 0, 0), osc, T, 640), "back": ((0, 1, 0), osc, T, 640),
    "face_q": ((-0.5, -0.84, 0.2), face_s, face_t, 800), "face_front": ((0, -1, 0.05), face_s, face_t, 800),
    "codex384": ((-0.45, -0.85, 0.25), osc * 0.82, T, 384), "codex96": ((-0.45, -0.85, 0.25), osc * 0.82, T, 96),
    "dist": ((-0.45, -0.6, 0.66), osc * 1.05, T, 72),
}
for name, (d, sc_, tgt, px) in views.items():
    d = V(d).normalized(); f = -d; up = V((0, 0, 1))
    right = f.cross(up).normalized(); u2 = right.cross(f).normalized()
    cam.rotation_euler = mathutils.Matrix(((right.x, u2.x, -f.x), (right.y, u2.y, -f.y), (right.z, u2.z, -f.z))).to_euler()
    cam.location = tgt + d * 20; cam.data.ortho_scale = sc_
    sc.render.resolution_x = sc.render.resolution_y = px
    sc.render.filepath = os.path.join(outdir, f"{tag}_{name}.png"); bpy.ops.render.render(write_still=True)
