# blender -b --python zap_export.py -- MODEL.glb OUT.npz OUT_TEX.png
# Dumps triangles (world coords, Z up), per-corner UV and the base-colour texture for numpy processing.
import bpy, sys, numpy as np
a = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=a[0])
objs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
V, UV = [], []
tex = None
for o in objs:
    me = o.data; me.calc_loop_triangles(); mw = o.matrix_world
    co = np.array([(mw @ v.co)[:] for v in me.vertices])
    uvl = me.uv_layers.active.data
    uv = np.array([l.uv[:] for l in uvl])
    for t in me.loop_triangles:
        V.append(co[list(t.vertices)]); UV.append(uv[list(t.loops)])
    for m in o.data.materials:
        for n in m.node_tree.nodes:
            if n.type == "TEX_IMAGE" and n.image and tex is None: tex = n.image
w, h = tex.size
px = np.array(tex.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1, :, :3]  # top row first
np.savez_compressed(a[1], V=np.array(V), UV=np.array(UV), tex=(px * 255).astype(np.uint8))
print("TRIS", len(V), "TEX", w, h)
