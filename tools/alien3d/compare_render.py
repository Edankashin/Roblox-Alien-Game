"""Matched renders of one GLB for the Zapfinch version comparison. Headless Blender only:

  /opt/homebrew/bin/blender -b -P tools/alien3d/compare_render.py -- --glb <file.glb> --name <version> --out <dir> [--yaw 0] [--samples 64] [--save-blend <file.blend>]

Imports the GLB as it is, optionally saves that import as a .blend (textures packed), then normalises the model: scaled to a
height of 2 units, centred on its bounding box in X and Y, feet on Z = 0. --yaw turns the model about Z (degrees) so that its
face points to -Y; the "front" camera sees the face. Cameras are orthographic (scale 3.4), 10 degrees above the horizon,
same two sun lamps and the same mid-grey world for every version, Cycles, Standard colour management, 768 x 768.
Views (camera position as seen from above, the creature facing -Y): front (-Y), rear (+Y), side (-X, so the creature
faces right in the picture), front34 (-X,-Y), rear34 (-X,+Y). Writes <out>/<name>_<view>.png. Changes no existing file.
"""
import bpy, sys, os, math
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
opt = {"--yaw": "0", "--samples": "64", "--res": "768"}
i = 0
while i < len(argv):
    opt[argv[i]] = argv[i + 1]
    i += 2
glb, name, out = opt["--glb"], opt["--name"], opt["--out"]
yaw, samples, res = float(opt["--yaw"]), int(opt["--samples"]), int(opt["--res"])
os.makedirs(out, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
if opt.get("--save-blend"):
    bpy.ops.file.pack_all()
    bpy.ops.wm.save_as_mainfile(filepath=opt["--save-blend"])

# Normalise: a parent empty carries yaw, scale and offset so the imported objects stay as they were.
bpy.context.view_layer.update()
def bounds():
    lo = Vector((1e9,) * 3); hi = Vector((-1e9,) * 3)
    for o in meshes:  # real vertex positions: bound_box of some GLB nodes is looser than their geometry
        mw = o.matrix_world
        for v in o.data.vertices:
            w = mw @ v.co
            lo = Vector((min(lo.x, w.x), min(lo.y, w.y), min(lo.z, w.z))); hi = Vector((max(hi.x, w.x), max(hi.y, w.y), max(hi.z, w.z)))
    return lo, hi
root = bpy.data.objects.new("root", None)
bpy.context.scene.collection.objects.link(root)
tops = [o for o in bpy.context.scene.objects if o.parent is None and o is not root]
for o in tops:
    mw = o.matrix_world.copy()
    o.parent = root
    o.matrix_parent_inverse = root.matrix_world.inverted()
    o.matrix_world = mw
root.rotation_euler = (0, 0, math.radians(yaw))
bpy.context.view_layer.update()
lo, hi = bounds()
s = 2.0 / (hi.z - lo.z)
root.scale = (s, s, s)
bpy.context.view_layer.update()
lo, hi = bounds()
root.location = Vector((-(lo.x + hi.x) / 2, -(lo.y + hi.y) / 2, -lo.z))
bpy.context.view_layer.update()
lo, hi = bounds()
print("COMPARE bounds", name, tuple(round(v, 3) for v in lo), tuple(round(v, 3) for v in hi))

sc = bpy.context.scene
sc.render.engine = "CYCLES"
sc.cycles.samples = samples
sc.cycles.use_denoising = True
sc.cycles.device = "CPU"
sc.render.resolution_x = sc.render.resolution_y = res
sc.view_settings.view_transform = "Standard"
sc.view_settings.look = "None"
sc.display_settings.display_device = "sRGB"
w = bpy.data.worlds.new("w"); w.use_nodes = True; sc.world = w
bg = w.node_tree.nodes["Background"]
bg.inputs["Color"].default_value = (0.215, 0.215, 0.215, 1)  # sRGB 128
bg.inputs["Strength"].default_value = 1.0
sc.render.film_transparent = False
# ground disc, matte, same for every version
bpy.ops.mesh.primitive_circle_add(vertices=64, radius=1.7, fill_type="NGON", location=(0, 0, -0.002))
gd = bpy.context.object
gm = bpy.data.materials.new("ground"); gm.use_nodes = True
b = next(n for n in gm.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
b.inputs["Base Color"].default_value = (0.19, 0.19, 0.19, 1); b.inputs["Roughness"].default_value = 1.0
gd.data.materials.append(gm)
def sun(rot, energy):
    d = bpy.data.lights.new("s", "SUN"); d.energy = energy; d.angle = math.radians(20)
    o = bpy.data.objects.new("sun", d); sc.collection.objects.link(o); o.rotation_euler = tuple(math.radians(v) for v in rot)
sun((50, 0, -35), 3.0)   # key from the camera's upper left
sun((65, 0, 150), 1.4)   # fill from the other side and behind
cam_d = bpy.data.cameras.new("cam"); cam_d.type = "ORTHO"; cam_d.ortho_scale = 3.4
cam = bpy.data.objects.new("cam", cam_d); sc.collection.objects.link(cam); sc.camera = cam
views = {"front": 0, "front34": 45, "side": 90, "rear34": 135, "rear": 180}
# azimuth: 0 camera at -Y; 90 at -X; 180 at +Y
for v, az in views.items():
    a = math.radians(az); el = math.radians(10); dist = 10
    pos = Vector((-math.sin(a) * math.cos(el), -math.cos(a) * math.cos(el), math.sin(el))) * dist + Vector((0, 0, 1.0))
    cam.location = pos
    cam.rotation_euler = (Vector((0, 0, 1.0)) - pos).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(out, f"{name}_{v}.png")
    bpy.ops.render.render(write_still=True)
