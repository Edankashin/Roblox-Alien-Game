"""Fixed-camera flat-light renders of one GLB for the Round 10 plates (VFX off, no shadows). Camera target is fixed at (0, 0, 1.5), not the bounding box,
so A and B share the exact frame.  blender -b --python r10_frostfang_render.py -- <glb> <outdir> <tag>"""
import bpy, sys, os, math, mathutils
glb, outdir, tag = sys.argv[sys.argv.index("--") + 1:][:3]
os.makedirs(outdir, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
for m in bpy.data.materials:
    if m.use_nodes:
        for n in m.node_tree.nodes:
            if n.type == "TEX_IMAGE": n.interpolation = "Closest"
            if n.type == "BSDF_PRINCIPLED":
                try: n.inputs["Roughness"].default_value = 0.9; n.inputs["Specular IOR Level"].default_value = 0.1
                except Exception: pass
sc = bpy.context.scene
sc.render.film_transparent = True
for e in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try: sc.render.engine = e; break
    except TypeError: pass
sc.view_settings.view_transform = "Standard"; sc.render.image_settings.color_mode = "RGBA"
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.7
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun)
sun.data.energy = 2.6; sun.data.use_shadow = False; sun.rotation_euler = (math.radians(50), math.radians(10), math.radians(200))
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.clip_end = 100
V = mathutils.Vector
# name: (direction, up, ortho scale, target, px)
T = V((0, 0, 1.5)); HT = V((0, 1.5, 1.75))
views = {
    "front": ((0, 1, 0), (0, 0, 1), 5.2, T, 800), "q_pos": ((-0.633, 0.754, 0.174), (0, 0, 1), 5.2, T, 800),
    "q_neg": ((0.633, 0.754, 0.174), (0, 0, 1), 5.2, T, 800), "profile": ((-1, 0, 0), (0, 0, 1), 5.2, T, 800),
    "back": ((0, -1, 0), (0, 0, 1), 5.2, T, 800), "top": ((0, 0, 1), (0, -1, 0), 5.2, T, 800),
    "face_front": ((0, 1, 0), (0, 0, 1), 2.3, HT, 900), "face_q": ((-0.633, 0.754, 0.174), (0, 0, 1), 2.3, HT, 900),
}
for name, (d, up, sc_, tgt, px) in views.items():
    d = V(d).normalized(); up = V(up); f = -d
    right = f.cross(up).normalized(); u2 = right.cross(f).normalized()
    cam.rotation_euler = mathutils.Matrix(((right.x, u2.x, -f.x), (right.y, u2.y, -f.y), (right.z, u2.z, -f.z))).to_euler()
    cam.location = tgt + d * 20; cam.data.ortho_scale = sc_
    sc.render.resolution_x = sc.render.resolution_y = px
    sc.render.filepath = os.path.join(outdir, f"{tag}_{name}.png"); bpy.ops.render.render(write_still=True)
