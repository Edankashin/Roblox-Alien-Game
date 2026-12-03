# blender -b --python zap_render.py -- MESH.npz POSE.json OUT_PREFIX [samples] [glb]
# Builds the cube mesh (palette atlas), the camera at the fitted pose, warm key + soft fill, renders OUT_PREFIX_render.png (RGBA, 1024).
import bpy, sys, os, json, math, mathutils, numpy as np
a = sys.argv[sys.argv.index("--") + 1:]
mesh_f, pose_f, out = a[0], json.load(open(a[1])) , a[2]
samples = int(a[3]) if len(a) > 3 else 64
glb = a[4] if len(a) > 4 else None
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else ".")
PAL = ["5BE3E6", "43CFE6", "2EB2D6", "44B8C0", "2D95A8", "87D5BE", "F6DF42", "ECBF35", "F0EEED", "CDDAE1", "4CC446", "17261A"]
pal = json.load(open(a[1])).get("palette", PAL)
d = np.load(mesh_f); V, Q, qc = d["V"], d["Q"], d["qc"]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
# mesh
me = bpy.data.meshes.new("zap")
me.from_pydata(V.tolist(), [], Q.tolist()); me.update()
uvl = me.uv_layers.new(name="UV")
NP = 16
for poly in me.polygons:
    u = (qc[poly.index] + 0.5) / NP
    for li in poly.loop_indices: uvl.data[li].uv = (u, 0.5)
# atlas
img = bpy.data.images.new("pal", NP * 4, 4, alpha=False)
px = np.zeros((4, NP * 4, 4), np.float32); px[..., 3] = 1
def srgb2lin(c): return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
for i, h in enumerate(pal):
    rgb = np.array([int(h[j:j + 2], 16) for j in (0, 2, 4)]) / 255.0
    px[:, i * 4:(i + 1) * 4, :3] = rgb   # stored as sRGB bytes (image colour space sRGB)
img.pixels = px.ravel().tolist()
img.filepath_raw = out + "_palette.png"; img.file_format = "PNG"; img.save()
img = bpy.data.images.load(out + "_palette.png"); img.colorspace_settings.name = "sRGB"; img.pack()
mat = bpy.data.materials.new("m"); mat.use_nodes = True
nt = mat.node_tree; bs = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
tx = nt.nodes.new("ShaderNodeTexImage"); tx.image = img; tx.interpolation = "Closest"
nt.links.new(tx.outputs[0], bs.inputs["Base Color"])
bs.inputs["Roughness"].default_value = 0.85
for nm in ("Specular IOR Level", "Specular"):
    if nm in bs.inputs: bs.inputs[nm].default_value = 0.15
ob = bpy.data.objects.new("zap", me); sc.collection.objects.link(ob); me.materials.append(mat)
for p in me.polygons: p.use_smooth = False
if glb:
    bpy.context.view_layer.objects.active = ob; ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", use_selection=True, export_yup=True)
# camera
az, el, roll, dist = pose_f["az"], pose_f["el"], pose_f["roll"], pose_f["dist"]
cx, cy, s = pose_f["cx"], pose_f["cy"], pose_f["s"]      # reference-pixel frame (1024): px = x*s + cx, py = -y*s + cy
A, E = math.radians(az), math.radians(el)
dvec = mathutils.Vector((math.sin(A) * math.cos(E), -math.cos(A) * math.cos(E), math.sin(E)))
f = -dvec; up = mathutils.Vector((0, 0, 1)); r = f.cross(up).normalized(); u = r.cross(f).normalized()
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
big = 12.0
if dist is None:
    cam.location = dvec * big; cam.data.type = "ORTHO"; cam.data.ortho_scale = 1024.0 / s
else:
    cam.location = dvec * dist; cam.data.type = "PERSP"; cam.data.sensor_fit = "HORIZONTAL"; cam.data.sensor_width = 36
    cam.data.lens = (s * dist) * 36.0 / 1024.0
cam.data.clip_start = 0.01; cam.data.clip_end = 100
q = f.to_track_quat("-Z", "Y"); cam.rotation_euler = q.to_euler()
# apply roll about the view axis
if roll:
    cam.rotation_euler = (q @ mathutils.Quaternion((0, 0, 1), math.radians(-roll))).to_euler()
cam.data.shift_x = -(cx - 512) / 1024.0; cam.data.shift_y = (cy - 512) / 1024.0
# lights
sc.render.engine = "CYCLES"; sc.cycles.samples = samples; sc.cycles.use_denoising = True
try: sc.cycles.device = "CPU"
except Exception: pass
sc.render.resolution_x = sc.render.resolution_y = 1024; sc.render.film_transparent = True
sc.view_settings.view_transform = "Standard"
try: sc.view_settings.look = "None"
except Exception: pass
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
bg = w.node_tree.nodes["Background"]; bg.inputs[0].default_value = tuple(pose_f.get('ambient_col', (0.80, 0.90, 1.0))) + (1,); bg.inputs[1].default_value = pose_f.get("ambient", 0.55)
def sun(name, vec_to_light, energy, col, ang=6):
    l = bpy.data.lights.new(name, "SUN"); l.energy = energy; l.color = col; l.angle = math.radians(ang)
    o = bpy.data.objects.new(name, l); sc.collection.objects.link(o)
    o.rotation_euler = (-vec_to_light).to_track_quat("-Z", "Y").to_euler()
Lk = (-0.55 * r + 0.8 * u - 0.5 * f).normalized(); Lf = (0.8 * r + 0.3 * u - 0.5 * f).normalized()
sun("key", Lk, pose_f.get("key", 2.4), (1.0, 0.90, 0.72)); sun("fill", Lf, pose_f.get("fill", 0.7), (0.85, 0.92, 1.0), 30)
print("IMGPIX", list(img.pixels[:8]), img.size[:], img.colorspace_settings.name)
sc.render.filepath = out + "_render.png"; bpy.ops.render.render(write_still=True)
print("RENDERED", out)
