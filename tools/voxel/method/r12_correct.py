"""Round 12: the one permitted correction per candidate, on a derived copy (the supplied files are not modified).
otis: lower the three mouth pieces of Face below the eye line and seat them into the head.  frostfang: shorter, thicker legs and paws, scaled about each hip origin.
blender -b --python r12_correct.py -- <otis|frostfang> <in.glb> <out.glb>"""
import bpy, sys, bmesh, mathutils
kind, src, dst = sys.argv[sys.argv.index("--") + 1:][:3]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=src)
if kind == "frostfang":
    for n in ("Fore_L", "Fore_R", "Hind_L", "Hind_R"):
        o = bpy.data.objects[n]; s = mathutils.Matrix.Diagonal((1.3, 1.3, 0.78))  # object axes: glTF import keeps mesh data in Blender Z-up
        for v in o.data.vertices: v.co = s @ v.co
else:
    o = bpy.data.objects["Face"]; bm = bmesh.new(); bm.from_mesh(o.data)
    inv = o.matrix_world.inverted(); mw = o.matrix_world
    for v in bm.verts:
        w = mw @ v.co
        if abs(w.x) < 0.11 and w.z < 1.83:  # the three mouth boxes; the eye pieces start at |x| 0.134
            v.co = inv @ (w + mathutils.Vector((0, 0.045, -0.15)))
    bm.to_mesh(o.data); bm.free()
bpy.ops.export_scene.gltf(filepath=dst, export_format="GLB", export_yup=True)
