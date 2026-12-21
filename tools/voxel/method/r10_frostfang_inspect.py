"""Print objects, bounds, tri counts of the (e) GLB and the package head palette GLB (read only)."""
import bpy, sys, mathutils
PKG = "/private/tmp/claude-501/s/681227793266/scratchpad/r10pkg/Catch-an-Alien-Round-10/Frostfang/Frostfang_head_palette.glb"
E = "/Users/edankashin/Roblox-Alien-Game/media/models-v3/Frostfang/r8_method/e_hull_head/Frostfang.glb"
for p in (E, PKG):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=p)
    print("==", p)
    for o in bpy.data.objects:
        if o.type == "MESH":
            o.data.calc_loop_triangles()
            pts = [o.matrix_world @ v.co for v in o.data.vertices]
            lo = [round(min(q[i] for q in pts), 3) for i in range(3)]; hi = [round(max(q[i] for q in pts), 3) for i in range(3)]
            print(o.name, o.parent.name if o.parent else None, len(o.data.loop_triangles), lo, hi, [m.name for m in o.data.materials])
        else:
            print(o.name, o.type, tuple(round(x, 4) for x in o.location), tuple(o.scale))
