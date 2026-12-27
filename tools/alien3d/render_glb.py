"""Inside Blender:  blender -b -P tools/alien3d/render_glb.py -- <species module> <file.glb> <out prefix>
Imports an exported GLB (the mesh candidate itself, not the spec) and renders front, turn and side with exactly the cameras and lights of
blender_build.py, framed from the same spec's bounds, so it can sit beside the Parts model rendered by `blender_build.py ... parts`.
A render for review, not gameplay."""
import bpy, sys, os, math, importlib
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "species"))
argv = sys.argv[sys.argv.index("--") + 1:]
module, glb, prefix = argv
spec = importlib.import_module(module).build()
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.samples = 48
scene.render.resolution_percentage = 100
try:
    scene.view_settings.view_transform = "Standard"
except Exception:
    pass
scene.world = bpy.data.worlds.new("Sky")
scene.world.use_nodes = True
scene.world.node_tree.nodes["Background"].inputs[0].default_value = (.32, .41, .54, 1)
scene.world.node_tree.nodes["Background"].inputs[1].default_value = 1.0
lo, hi = spec.bounds()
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
cam.data.type = "ORTHO"
cam.data.ortho_scale = frame
target = Vector((cx, cy, cz))
for name, pt in (("front", (0, -10, 1.1)), ("turn", (7, -8, 2.1)), ("side", (10, 0, 1.1))):
    cam.location = target + Vector(pt)
    cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.resolution_x, scene.render.resolution_y = 540, 460
    scene.render.filepath = "%s_%s.png" % (prefix, name)
    bpy.ops.render.render(write_still=True)
