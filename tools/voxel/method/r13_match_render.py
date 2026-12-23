"""Round 13 matched Blender render: the camera of the Studio close-up (same offset from the model, same vertical field of view and aspect).
blender -b --python r13_match_render.py -- <glb> <out.png> <height> <cam_x,y,z> <look_x,y,z> <vfov_deg>
The candidate GLBs face Blender +Y; coordinates are Blender ones (x = minus the Studio x offset, y = the Studio z offset, z = up)."""
import bpy, sys, math, mathutils
a = sys.argv[sys.argv.index("--") + 1:]
glb, out, height = a[0], a[1], float(a[2])
cam_p = mathutils.Vector([float(v) for v in a[3].split(",")]); look = mathutils.Vector([float(v) for v in a[4].split(",")]); vfov = float(a[5])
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
lo, hi = bbox(); s = height / (hi.z - lo.z); root.scale = (s, s, s)
lo, hi = bbox(); root.location = (-(lo.x + hi.x) / 2, -(lo.y + hi.y) / 2, -lo.z)
sc = bpy.context.scene
cd = bpy.data.cameras.new("c"); cam = bpy.data.objects.new("c", cd); sc.collection.objects.link(cam); sc.camera = cam
cd.sensor_fit = "VERTICAL"; cd.angle_y = math.radians(vfov)
cam.location = cam_p; cam.rotation_euler = (look - cam_p).to_track_quat("-Z", "Y").to_euler()
sun = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN")); sc.collection.objects.link(sun); sun.data.energy = 3.0
sun.rotation_euler = (math.radians(50), 0, math.radians(150))
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.75, 0.85, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 1.0
engines = [i.identifier for i in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in engines else "BLENDER_EEVEE"
sc.render.resolution_x, sc.render.resolution_y = 1920, 971
sc.render.filepath = out; sc.view_settings.view_transform = "Standard"
bpy.ops.render.render(write_still=True)
