"""Round 13: regroup a supplied Round 11 palette GLB for a private Roblox import trial. No vertex is edited: objects are only joined, renamed,
turned to the game's axes (facing glTF -Z, as the cube exports), scaled uniformly to height 3.0 and set on the ground at the centre.
  two  the game's two-part rig (Body plus one moving part)      art  a grouped articulated rig (origins of the supplied parts kept as pivots)
blender -b --python r13_candidate_export.py -- <Otis|Frostfang> <two|art> <in palette glb> <out glb> <stats json>"""
import bpy, sys, json, math, mathutils
species, variant, src, dst, st = sys.argv[sys.argv.index("--") + 1:][:5]
V = mathutils.Vector
GROUPS = {
    ("Otis", "art"): {"Body": ["Hull", "Seal", "Rim", "Latches", "Crack", "Glints", "Chassis", "Chest", "Badges", "Backpack", "Reactors", "Handle", "Mast"],
                      "head": ["Pilot", "Face"], "dish": ["Dish"], "lamp": ["Beacon"], **{"arm%d" % i: ["Arm_%02d" % i] for i in range(1, 9)}},
    ("Otis", "two"): {"Body": ["Hull", "Seal", "Rim", "Latches", "Crack", "Glints", "Chassis", "Chest", "Badges", "Backpack", "Reactors", "Handle", "Pilot", "Face", "Beacon"] + ["Arm_%02d" % i for i in range(1, 9)],
                      "antenna": ["Mast", "Dish"]},
    ("Frostfang", "art"): {"Body": ["Body", "Yoke", "Mantle", "Crest", "CrestMark"], "head": ["Skull", "Jaw", "Bridge", "Cheeks", "Nose", "Eye_L", "Eye_R", "Muzzle", "Sabre_L", "Sabre_R", "Ruff"],
                           "earL": ["Ear_L"], "earR": ["Ear_R"], "tail": ["Tail"], "legFL": ["Fore_L"], "legFR": ["Fore_R"], "legBL": ["Hind_L"], "legBR": ["Hind_R"]},
    ("Frostfang", "two"): {"Body": ["Body", "Yoke", "Mantle", "Crest", "CrestMark", "Tail", "Fore_L", "Fore_R", "Hind_L", "Hind_R"],
                           "head": ["Skull", "Jaw", "Bridge", "Cheeks", "Nose", "Eye_L", "Eye_R", "Muzzle", "Sabre_L", "Sabre_R", "Ruff", "Ear_L", "Ear_R"]},
}[(species, variant)]
# where a joined group turns: the origin of this supplied object (None = the bottom centre of the group's own bounds)
PIVOT_FROM = {"head": "Skull" if species == "Frostfang" else None, "antenna": None, "dish": "Dish", "lamp": None, "Body": None}
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=src)
sc = bpy.context.scene
ms = {o.name: o for o in sc.objects if o.type == "MESH"}
tri_in = 0
for o in ms.values():
    o.data.calc_loop_triangles(); tri_in += len(o.data.loop_triangles)
mw = {n: o.matrix_world.copy() for n, o in ms.items()}
for n, o in ms.items():
    o.parent = None; o.matrix_world = mw[n]
for o in list(sc.objects):
    if o.type != "MESH": bpy.data.objects.remove(o)
origin0 = {n: o.matrix_world.translation.copy() for n, o in ms.items()}
# one palette material (the exporter otherwise writes it twice)
pal = next(m for m in bpy.data.materials if m.name.startswith(species + "_palette"))
for o in ms.values():
    for sl in o.material_slots:
        if sl.material and sl.material.name.startswith(species + "_palette"): sl.material = pal
def select(objs, active):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = active
out = {}
# the glass canopy: one object per glass material, so each imports as its own MeshPart with a known name
if "Canopy" in ms:
    c = ms.pop("Canopy"); select([c], c); bpy.ops.mesh.separate(type="MATERIAL")
    for k, o in enumerate(sorted(bpy.context.selected_objects, key=lambda o: o.data.materials[0].name)):
        o.name = o.data.name = "glass%d" % (k + 1); out[o.name] = o
def bounds(objs):
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ V(c) for o in objs for c in o.bound_box]
    return V([min(p[i] for p in pts) for i in range(3)]), V([max(p[i] for p in pts) for i in range(3)])
for name, members in GROUPS.items():
    objs = [ms[m] for m in members]
    src_pivot = PIVOT_FROM.get(name, members[0] if len(members) == 1 else None)
    if len(members) == 1: src_pivot = members[0]
    lo, hi = bounds(objs)
    piv = origin0[src_pivot].copy() if src_pivot else V(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z))
    if name == "lamp": piv = (lo + hi) / 2
    if name == "Body": piv = V((0, 0, 0))
    select(objs, objs[0])
    if len(objs) > 1: bpy.ops.object.join()
    o = objs[0]; o.name = o.data.name = name
    sc.cursor.location = piv; select([o], o); bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
    out[name] = o
# the game's axes and size: turn half a turn about Z (supplied faces -Y, the cube exports face +Y), height 3.0, feet on the ground, centred
R = mathutils.Matrix.Rotation(math.pi, 4, "Z")
for o in out.values(): o.matrix_world = R @ o.matrix_world
lo, hi = bounds(out.values()); s = 3.0 / (hi.z - lo.z)
M = mathutils.Matrix.Translation(V((-(lo.x + hi.x) / 2 * s, -(lo.y + hi.y) / 2 * s, -lo.z * s))) @ mathutils.Matrix.Scale(s, 4)
for o in out.values(): o.matrix_world = M @ o.matrix_world
select(list(out.values()), out["Body"]); bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
lo, hi = bounds(out.values())
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=dst, export_format="GLB", use_selection=True, export_yup=True, export_apply=False)
stats = {"species": species, "variant": variant, "source": src, "triangles_in": tri_in, "uniform_scale": round(s, 5), "half_turn_about_up": True,
         "bounds_game_min": [round(lo.x, 4), round(lo.z, 4), round(-hi.y, 4)], "bounds_game_max": [round(hi.x, 4), round(hi.z, 4), round(-lo.y, 4)], "parts": {}}
tri_out = 0
for n, o in sorted(out.items()):
    o.data.calc_loop_triangles(); t = len(o.data.loop_triangles); tri_out += t; p = o.matrix_world.translation
    stats["parts"][n] = {"triangles": t, "pivot_game": [round(p.x, 4), round(p.z, 4), round(-p.y, 4)], "materials": [m.name for m in o.data.materials if m]}
stats["triangles_out"] = tri_out
json.dump(stats, open(st, "w"), indent=1)
