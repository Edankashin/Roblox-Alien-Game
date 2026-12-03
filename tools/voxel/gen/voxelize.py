"""blender -b --python voxelize.py -- IN.glb OUT.npz HCELLS : surface shell of a mesh on a cubic grid (Blender axes, z up)."""
import bpy, sys, numpy as np, mathutils
from mathutils.bvhtree import BVHTree
glb, out, hc = sys.argv[sys.argv.index("--")+1:][:3]; hc = int(hc)
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=glb)
objs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
V = []; Fc = []; off = 0
for o in objs:
    m = o.data; mw = o.matrix_world
    V += [mw @ v.co for v in m.vertices]
    for p in m.polygons: Fc.append([off + i for i in p.vertices])
    off += len(m.vertices)
bvh = BVHTree.FromPolygons(V, Fc)
A = np.array([tuple(v) for v in V]); mn = A.min(0); mx = A.max(0)
cell = (mx[2]-mn[2]) / hc
n = np.ceil((mx-mn)/cell).astype(int) + 2
shell = np.zeros(n, bool); r = cell*0.75
for i in range(n[0]):
    for j in range(n[1]):
        for k in range(n[2]):
            p = mathutils.Vector((mn[0]+(i-0.5)*cell, mn[1]+(j-0.5)*cell, mn[2]+(k-0.5)*cell))
            hit = bvh.find_nearest(p, r)
            if hit[0] is not None: shell[i, j, k] = True
np.savez_compressed(out, shell=shell, mn=mn, cell=cell)
print("VOX", n, int(shell.sum()), "cell", cell)
