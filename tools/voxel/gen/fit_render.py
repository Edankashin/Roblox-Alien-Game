# blender -b --python fit_render.py -- MODEL.glb BENCH_CUT.png OUT_PREFIX [zcut]
import bpy, sys, math, mathutils, os
import numpy as np
a = sys.argv[sys.argv.index("--")+1:]
glb, bench, out = a[0], a[1], a[2]
zcut = float(a[3]) if len(a) > 3 else None
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
objs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
bpy.context.view_layer.objects.active = objs[0]
for o in objs: o.select_set(True)
if len(objs) > 1: bpy.ops.object.join()
ob = bpy.context.view_layer.objects.active
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
if zcut is not None:
    import bmesh
    bm = bmesh.new(); bm.from_mesh(ob.data)
    zs = [v.co.z for v in bm.verts]; z0, z1 = min(zs), max(zs)
    cut = z0 + (z1 - z0) * zcut
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, cut), plane_no=(0, 0, 1), clear_inner=True)
    bm.to_mesh(ob.data); bm.free()
    bpy.ops.wm.save_as_mainfile(filepath=out + "_cut.blend")
co = np.array([v.co[:] for v in ob.data.vertices]); mn, mx = co.min(0), co.max(0)
ctr = mathutils.Vector(((mn + mx) / 2).tolist()); size = float((mx - mn).max())
print("BOUNDS", mn.round(3).tolist(), mx.round(3).tolist())
sc = bpy.context.scene
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = size * 1.3
sc.render.film_transparent = True
def place(az, el):
    A, E = math.radians(az), math.radians(el)
    d = mathutils.Vector((math.sin(A) * math.cos(E), -math.cos(A) * math.cos(E), math.sin(E)))
    cam.location = ctr + d * size * 3
    cam.rotation_euler = (ctr - cam.location).to_track_quat("-Z", "Y").to_euler()
def load_alpha(path, n):
    im = bpy.data.images.load(path); w, h = im.size
    px = np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1, :, 3] > 0.5
    bpy.data.images.remove(im)
    ys, xs = np.where(px); c = px[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    hh, ww = c.shape; s = max(hh, ww); canvas = np.zeros((s, s), bool)
    canvas[(s - hh) // 2:(s - hh) // 2 + hh, (s - ww) // 2:(s - ww) // 2 + ww] = c
    idx = (np.arange(n) * s / n).astype(int)
    return canvas[idx][:, idx]
N = 96
B = load_alpha(bench, N)
sc.render.engine = "BLENDER_WORKBENCH"; sc.render.resolution_x = sc.render.resolution_y = 128
best = (-1, 0, 0)
for el in (5, 12, 20, 28):
    for az in range(0, 360, 15):
        place(az, el); sc.render.filepath = out + "_tmp.png"; bpy.ops.render.render(write_still=True)
        iou_a = load_alpha(out + "_tmp.png", N)
        iou = (iou_a & B).sum() / max(1, (iou_a | B).sum())
        if iou > best[0]: best = (iou, az, el)
print("BEST iou %.3f az %d el %d" % best)
# lit render: bright three-point light, standard view transform
for e in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try: sc.render.engine = e; break
    except TypeError: pass
sc.view_settings.view_transform = "Standard"
try: sc.view_settings.look = "None"
except Exception: pass
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.9
def sun(name, rot, energy, col=(1, 1, 1)):
    l = bpy.data.lights.new(name, "SUN"); l.energy = energy; l.color = col; l.angle = math.radians(20)
    o = bpy.data.objects.new(name, l); sc.collection.objects.link(o); o.rotation_euler = [math.radians(v) for v in rot]
place(best[1], best[2])
cr = cam.rotation_euler.to_matrix()
sun("key", (50, 0, best[1] - 40), 2.6, (1.0, 0.97, 0.9)); sun("fill", (65, 0, best[1] + 70), 0.9, (0.9, 0.95, 1.0))
sc.render.resolution_x = sc.render.resolution_y = 1024
sc.render.filepath = out + "_lit.png"; bpy.ops.render.render(write_still=True)
