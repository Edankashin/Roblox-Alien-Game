"""Round 10 Frostfang candidate: (e) body + supplied head palette GLB. Local only; nothing is uploaded.
blender -b --python tools/voxel/method/r10_frostfang_build.py -- <out_dir> <scale> <ox> <oy> <oz> <collar 0|1> [<glb name>]
Blender import coords: +Z up, (e) faces +Y. Package head faces -Y, so it is turned 180 deg about Z, then uniformly scaled by <scale>
and its origin (package coords) placed at (ox, oy, oz). The new head is joined into one object named 'head' whose origin is (e)'s head pivot."""
import bpy, sys, os, json, math, mathutils
a = sys.argv[sys.argv.index("--") + 1:]
out, S, ox, oy, oz, collar = a[0], float(a[1]), float(a[2]), float(a[3]), float(a[4]), int(a[5])
name = a[6] if len(a) > 6 else "Frostfang.glb"
ZCUT = float(a[7]) if len(a) > 7 else 1.0   # (e) head-part faces with centroid below ZCUT and y below YCUT are chest / front paws, kept
YCUT = float(a[8]) if len(a) > 8 else 1.5
os.makedirs(out, exist_ok=True)
PKG = "/private/tmp/claude-501/s/681227793266/scratchpad/r10pkg/Catch-an-Alien-Round-10/Frostfang/Frostfang_head_palette.glb"
E = "/Users/edankashin/Roblox-Alien-Game/media/models-v3/Frostfang/r8_method/e_hull_head/Frostfang.glb"
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=E)
body = bpy.data.objects["Body"]; old = bpy.data.objects["head"]
old_tris = len(old.data.polygons)
# split (e)'s head part: chest and front paws (low, behind the jaw) are kept and merged into Body; everything else is removed
import bmesh
kept_tris = 0
bm = bmesh.new(); bm.from_mesh(old.data); bm.transform(old.matrix_world)
drop = [f for f in bm.faces if not (f.calc_center_median().z < ZCUT and f.calc_center_median().y < YCUT)]
bmesh.ops.delete(bm, geom=drop, context='FACES')
bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
keep_me = bpy.data.meshes.new("keep"); bm.to_mesh(keep_me); bm.free()
keep = bpy.data.objects.new("keep", keep_me); bpy.context.scene.collection.objects.link(keep)
for m in old.data.materials: keep_me.materials.append(m)
keep_me.calc_loop_triangles(); kept_tris = len(keep_me.loop_triangles)
# colour source for the Body's seam cap: (e)'s own head-part front faces (normal +Y), as (x, z, uv centre)
src = []
uvl = old.data.uv_layers.active
for poly in old.data.polygons:
    if (old.matrix_world.to_3x3() @ poly.normal).y > 0.5:
        c = old.matrix_world @ poly.center
        uv = sum((uvl.data[l].uv for l in poly.loop_indices), mathutils.Vector((0, 0))) / len(poly.loop_indices)
        img = bpy.data.images[[i for i in bpy.data.images.keys()][0]]
        if not hasattr(bpy, "_px"): bpy._px = (img.size[0], img.size[1], list(img.pixels))
        w_, h_, px_ = bpy._px
        k = (int(uv.y * h_) * w_ + int(uv.x * w_)) * 4; r_, g_, b_ = px_[k:k + 3]
        if min(r_, g_, b_) > 0.62 and b_ >= r_ - 0.02:   # only mane white / ice / lilac texels (no tusk cream, ear or brow darks)
            src.append((c.x, c.z, uv))
bpy.data.objects.remove(old, do_unlink=True)
bpy.ops.object.select_all(action='DESELECT'); keep.select_set(True); body.select_set(True); bpy.context.view_layer.objects.active = body
bpy.ops.object.join()
before = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=PKG)
new = [o for o in bpy.data.objects if o not in before and o.type == "MESH"]
for o in list(bpy.data.objects):
    if o not in before and o.type != "MESH": bpy.data.objects.remove(o, do_unlink=True)
removed = []
if not collar:
    for o in list(new):
        if o.name.startswith("IceCollar"): removed.append(o.name); new.remove(o); bpy.data.objects.remove(o, do_unlink=True)
for o in new:  # bake transform into the mesh
    o.parent = None
    o.matrix_world = mathutils.Matrix.Translation((ox, oy, oz)) @ mathutils.Matrix.Rotation(math.pi, 4, 'Z') @ mathutils.Matrix.Scale(S, 4) @ o.matrix_world
bpy.ops.object.select_all(action='DESELECT')
for o in new: o.select_set(True)
bpy.context.view_layer.objects.active = new[0]
bpy.ops.object.join()
# seam cap: Body faces on the plane y = seam facing +Y were hidden behind (e)'s head; recolour them from the nearest (e) front face
SEAM = 0.78125
buv = body.data.uv_layers.active; recol = 0
for poly in body.data.polygons:
    c = poly.center
    if poly.normal.y > 0.9 and abs(c.y - SEAM) < 0.01 and c.z >= 0.55:
        near = sorted(src, key=lambda t: (t[0] - c.x) ** 2 + (t[1] - c.z) ** 2)[:10]   # one correction: vary the colour among the 10 nearest (flat single-colour slab read as unfinished)
        b = near[(poly.index * 7 + 3) % len(near)]
        for l in poly.loop_indices: buv.data[l].uv = b[2]
        recol += 1
res_recol = recol
head = bpy.context.view_layer.objects.active; head.name = "head"; head.data.name = "head"
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
# origin at e's head pivot (glTF (x,y,z) = (-0.0156, 1.3125, -1.4688) -> Blender (x, -z, y))
pv = mathutils.Vector((-0.0156, 1.4688, 1.3125))
head.data.transform(mathutils.Matrix.Translation(-pv)); head.location = pv
bpy.context.view_layer.update()
def tris(o):
    o.data.calc_loop_triangles(); return len(o.data.loop_triangles)
res = {"seam_cap_faces_recoloured": res_recol, "body": tris(body), "head": tris(head)}
# duplicate-face check on the new head (identical vertex sets)
import collections
ct = collections.Counter(tuple(sorted(p.vertices)) for p in head.data.polygons)
res["dup_faces"] = sum(1 for v in ct.values() if v > 1)
bpy.ops.export_scene.gltf(filepath=os.path.join(out, name), export_format='GLB', export_apply=False, export_materials='EXPORT')
pts = [o.matrix_world @ v.co for o in (body, head) for v in o.data.vertices]
res["bounds_blender"] = [[round(min(p[i] for p in pts), 4) for i in range(3)], [round(max(p[i] for p in pts), 4) for i in range(3)]]
res["materials"] = sorted({m.name for o in (body, head) for m in o.data.materials})
res["params"] = dict(scale=S, origin=[ox, oy, oz], rot_z_deg=180, collar=bool(collar), removed_new_parts=removed, old_head_tris_removed=old_tris, moved_to_body_tris=kept_tris, zcut=ZCUT, ycut=YCUT)
print("RESULT", json.dumps(res))
