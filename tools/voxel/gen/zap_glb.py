# blender -b --python zap_glb.py -- MESH.npz POSE.json OUT.glb
# Exports the cube mesh as a GLB: palette atlas texture (nearest), bird turned back by the grid yaw so it faces -Y (glTF +Z), centred on the origin, feet on the ground plane (y = 0).
import bpy, sys, json, math, numpy as np
a = sys.argv[sys.argv.index("--") + 1:]
d = np.load(a[0]); V, Q, qc = d["V"], d["Q"], d["qc"]; pose = json.load(open(a[1])); pal = pose["palette"]
yaw = -pose.get("grid_yaw", 0.0)
c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
V = V @ np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]]).T
V[:, 2] -= V[:, 2].min(); V[:, 0] -= (V[:, 0].min() + V[:, 0].max()) / 2; V[:, 1] -= (V[:, 1].min() + V[:, 1].max()) / 2
bpy.ops.wm.read_factory_settings(use_empty=True)
me = bpy.data.meshes.new("Zapfinch"); me.from_pydata(V.tolist(), [], Q.tolist()); me.update()
uv = me.uv_layers.new(name="UV"); NP = 16
for p in me.polygons:
    u = (qc[p.index] + 0.5) / NP
    for li in p.loop_indices: uv.data[li].uv = (u, 0.5)
img = bpy.data.images.new("pal", NP * 4, 4, alpha=False)
px = np.zeros((4, NP * 4, 4), np.float32); px[..., 3] = 1
for i, h in enumerate(pal): px[:, i * 4:(i + 1) * 4, :3] = np.array([int(h[j:j + 2], 16) for j in (0, 2, 4)]) / 255.0
img.pixels = px.ravel().tolist(); path = a[2].replace(".glb", "_atlas.png"); img.filepath_raw = path; img.file_format = "PNG"; img.save()
img = bpy.data.images.load(path); img.colorspace_settings.name = "sRGB"; img.pack()
m = bpy.data.materials.new("Zapfinch"); m.use_nodes = True
bs = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); tx = m.node_tree.nodes.new("ShaderNodeTexImage"); tx.image = img; tx.interpolation = "Closest"
m.node_tree.links.new(tx.outputs[0], bs.inputs["Base Color"]); bs.inputs["Roughness"].default_value = 0.85
ob = bpy.data.objects.new("Zapfinch", me); bpy.context.scene.collection.objects.link(ob); me.materials.append(m)
for p in me.polygons: p.use_smooth = False
bpy.context.view_layer.objects.active = ob; ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=a[2], export_format="GLB", use_selection=True, export_yup=True)
print("GLB", a[2], "quads", len(Q), "tris", 2 * len(Q), "bounds", V.min(0).round(3).tolist(), V.max(0).round(3).tolist())
