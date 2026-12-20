"""(NOSHADOW=1 in the environment turns the sun's cast shadows off: they read as grey lines on terraced voxels.)
Render a GLB from fixed orthographic directions with a transparent background (the alpha channel is the silhouette).
Blender -b --python tools/voxel/method/render_views.py -- <file.glb> <outdir> <prefix> [px]
Views follow the Tundra board: front, right (head on the image's left), back, left, top (head at the bottom), bottom (head on the left),
q_front (3/4 from the front, head left; azimuth 40, elevation 10 degrees, fitted by threeq.py to the board's figure), q_back (azimuth 70, elevation 15, fitted), hero. The GLB is first scaled so its height is 3.0 and its
bounding-box centre is the camera target, then every view uses the same ortho frame (5.2 studs), so cameras match across models.
Prints one JSON line with the bounding box (studs) after scaling."""
import bpy, sys, os, math, json, mathutils
args = sys.argv[sys.argv.index("--") + 1:]
glb, outdir, prefix = args[0], args[1], args[2]
px = int(args[3]) if len(args) > 3 else 800
os.makedirs(outdir, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
for m in bpy.data.materials:
    if m.use_nodes:
        for n in m.node_tree.nodes:
            if n.type == "TEX_IMAGE":
                n.interpolation = "Closest"
            if n.type == "BSDF_PRINCIPLED":
                try:
                    n.inputs["Roughness"].default_value = 0.9; n.inputs["Specular IOR Level"].default_value = 0.1
                except Exception:
                    pass
objs = [o for o in bpy.data.objects if o.type == "MESH"]
bpy.context.view_layer.update()
pts = [o.matrix_world @ v.co for o in objs for v in o.data.vertices]
lo = mathutils.Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
hi = mathutils.Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
s = 3.0 / (hi.z - lo.z)
for o in bpy.data.objects:
    if o.parent is None:
        o.scale = (o.scale[0] * s, o.scale[1] * s, o.scale[2] * s); o.location = o.location * s
bpy.context.view_layer.update()
pts = [o.matrix_world @ v.co for o in objs for v in o.data.vertices]
lo = mathutils.Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
hi = mathutils.Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
ctr = (lo + hi) / 2
tris = 0
for o in objs:
    o.data.calc_loop_triangles(); tris += len(o.data.loop_triangles)
sc = bpy.context.scene
sc.render.film_transparent = True
for e in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try:
        sc.render.engine = e; break
    except TypeError:
        pass
sc.view_settings.view_transform = "Standard"
sc.render.image_settings.color_mode = "RGBA"
sc.render.resolution_x = sc.render.resolution_y = px
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.7
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun)
sun.data.energy = 2.6; sun.data.use_shadow = not os.environ.get('NOSHADOW'); sun.rotation_euler = (math.radians(50), math.radians(10), math.radians(200))
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 5.2; cam.data.clip_end = 100
V = mathutils.Vector
# name: (camera position direction from target, image-up vector)
views = {
    "front": ((0, 1, 0), (0, 0, 1)), "right": ((-1, 0, 0), (0, 0, 1)), "back": ((0, -1, 0), (0, 0, 1)), "left": ((1, 0, 0), (0, 0, 1)),
    "top": ((0, 0, 1), (0, -1, 0)), "bottom": ((0, 0, -1), (-1, 0, 0)),
    "q_front": ((-0.633, 0.754, 0.174), (0, 0, 1)), "q_back": ((-0.908, -0.330, 0.259), (0, 0, 1)), "hero": ((-0.62, 0.78, 0.30), (0, 0, 1)),
}
for name, (d, up) in views.items():
    d = V(d).normalized(); up = V(up)
    f = -d
    right = f.cross(up).normalized(); u2 = right.cross(f).normalized()
    m = mathutils.Matrix(((right.x, u2.x, -f.x), (right.y, u2.y, -f.y), (right.z, u2.z, -f.z)))
    cam.rotation_euler = m.to_euler(); cam.location = ctr + d * 20
    sc.render.filepath = os.path.join(outdir, f"{prefix}_{name}.png")
    bpy.ops.render.render(write_still=True)
print("RESULT", json.dumps({"lo": [round(x, 4) for x in lo], "hi": [round(x, 4) for x in hi], "tris": tris, "px_per_stud": px / 5.2}))
