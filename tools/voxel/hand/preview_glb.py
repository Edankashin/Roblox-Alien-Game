"""Render an exported GLB from three-quarters in headless Blender (what the game file itself looks like).
Blender -b --python tools/voxel/hand/preview_glb.py -- <file.glb> <out.png> [azimuth_x] [pose]   azimuth_x: -0.45 looks from the alien's right front, 0.45 from its left front
pose: every moving part turned about its pivot (limbs 30 degrees fore and aft, tails 25 sideways, the rest 20 outward), to show seams and holes."""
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
if len(args) > 3 and args[3] == "pose":
    import re
    for i, o in enumerate(objs):
        nm = o.name.split(".")[0]
        if nm in ("Body", "body", "FacePlate"):
            continue
        o.rotation_mode = "XYZ"; side = -1 if nm.endswith("L") else 1
        if re.match("leg|arm|foot|claw|pick", nm):
            o.rotation_euler = (math.radians(30 * (1 if i % 2 else -1)), 0, 0)
        elif re.match("tail", nm):
            o.rotation_euler = (0, 0, math.radians(25))
        else:
            o.rotation_euler = (0, math.radians(20 * side), 0)
print("tris", sum(len(o.data.loop_triangles) or (o.data.calc_loop_triangles() or len(o.data.loop_triangles)) for o in objs))
sc = bpy.context.scene
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 4.2
d = mathutils.Vector((az, 1.0, 0.25)).normalized()  # the model faces +Y in Blender after import (glTF -Z)
cam.location = mathutils.Vector((0, 0, 1.4)) + d * 10
cam.rotation_euler = (mathutils.Vector((0, 0, 1.4)) - cam.location).to_track_quat("-Z", "Y").to_euler()
# a wide model used to be cut off at the frame edge (13 of 46 on 2026-12-09): zoom out just enough to hold every corner; models that fit keep the 4.2 framing
bpy.context.view_layer.update()
inv = cam.matrix_world.inverted()
reach = max((max(abs(p.x), abs(p.y)) for o in objs for p in (inv @ (o.matrix_world @ v.co) for v in o.data.vertices)), default=0)
cam.data.ortho_scale = 4.2 if reach <= 2.1 else 2 * reach / 0.94
print("reach", round(reach, 3), "scale", round(cam.data.ortho_scale, 3))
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
