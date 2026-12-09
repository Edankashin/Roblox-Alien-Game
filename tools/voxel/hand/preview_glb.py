"""Render an exported GLB from three-quarters in headless Blender (what the game file itself looks like).
Blender -b --python tools/voxel/hand/preview_glb.py -- <file.glb> <out.png> [azimuth_x]   azimuth_x: -0.45 looks from the alien's right front, 0.45 from its left front"""
import bpy, sys, math, mathutils
args = sys.argv[sys.argv.index("--") + 1:]
glb, out = args[0], args[1]
az = float(args[2]) if len(args) > 2 else -0.45
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
for m in bpy.data.materials:
    if m.use_nodes:
        for n in m.node_tree.nodes:
            if n.type == "TEX_IMAGE":
                n.interpolation = "Closest"
objs = [o for o in bpy.data.objects if o.type == "MESH"]
print("tris", sum(len(o.data.loop_triangles) or (o.data.calc_loop_triangles() or len(o.data.loop_triangles)) for o in objs))
sc = bpy.context.scene
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 4.2
d = mathutils.Vector((az, 1.0, 0.25)).normalized()  # the model faces +Y in Blender after import (glTF -Z)
cam.location = mathutils.Vector((0, 0, 1.4)) + d * 10
cam.rotation_euler = (mathutils.Vector((0, 0, 1.4)) - cam.location).to_track_quat("-Z", "Y").to_euler()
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
sc.render.resolution_x = sc.render.resolution_y = 800; sc.render.filepath = out
bpy.ops.render.render(write_still=True)
