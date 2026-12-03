# blender -b --python npz_to_glb.py -- MESH.npz TEX.png OUT.glb   (V: n,3,3  UV: n,3,2; one textured mesh, vertices welded)
import bpy, sys, numpy as np
a = sys.argv[sys.argv.index("--") + 1:]
d = np.load(a[0]); V, UV = d["V"], d["UV"]
bpy.ops.wm.read_factory_settings(use_empty=True)
n = len(V); me = bpy.data.meshes.new("m")
me.from_pydata(V.reshape(-1, 3).tolist(), [], [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(n)])
uvl = me.uv_layers.new(name="UVMap"); uvl.data.foreach_set("uv", UV.reshape(-1).astype(float))
ob = bpy.data.objects.new("model", me); bpy.context.scene.collection.objects.link(ob)
mat = bpy.data.materials.new("mat"); mat.use_nodes = True; nt = mat.node_tree
bsdf = next(x for x in nt.nodes if x.type == "BSDF_PRINCIPLED"); tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = bpy.data.images.load(a[1])
nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"]); bsdf.inputs["Roughness"].default_value = 1.0
me.materials.append(mat)
bpy.context.view_layer.objects.active = ob; ob.select_set(True)
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.remove_doubles(threshold=1e-6); bpy.ops.object.mode_set(mode="OBJECT")
ob.rotation_euler = (0, 0, 0)
bpy.ops.export_scene.gltf(filepath=a[2], export_format="GLB", export_yup=True)
print("WROTE", a[2], len(me.polygons))
