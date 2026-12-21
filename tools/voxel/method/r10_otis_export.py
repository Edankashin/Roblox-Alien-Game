"""blender -b --python r10_otis_export.py -- <in palette glb> <out glb> <stats json>. Rename/parent only: Mast -> antenna (Dish parented to it), every other mesh joined into Body at the origin. No vertex edits."""
import bpy, sys, json, mathutils
src, dst, st = sys.argv[sys.argv.index('--')+1:][:3]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
sc = bpy.context.scene
ms = {o.name: o for o in sc.objects if o.type == 'MESH'}
tri0 = sum(len(o.data.polygons) for o in ms.values())
for o in sc.objects:
    if o.type != 'MESH' and not o.children: pass
ant, dish = ms['Mast'], ms['Dish']
rest = [o for n, o in ms.items() if n not in ('Mast', 'Dish')]
for o in ms.values(): o.parent = None
bpy.context.view_layer.update()
mw = {o.name: o.matrix_world.copy() for o in ms.values()}
body_me = bpy.data.meshes.new('Body'); body = bpy.data.objects.new('Body', body_me); sc.collection.objects.link(body)
bpy.ops.object.select_all(action='DESELECT')
for o in rest: o.select_set(True)
body.select_set(True); bpy.context.view_layer.objects.active = body
bpy.ops.object.join()
base = ant.data.materials[0]
for sl in body.material_slots:
    if sl.material is None or (sl.material.name.startswith('Otis_palette') and sl.material != base): sl.material = base
ant.name = 'antenna'; ant.data.name = 'antenna'; dish.parent = ant; dish.matrix_parent_inverse = ant.matrix_world.inverted()
for o in list(sc.objects):
    if o.type == 'EMPTY' and not o.children: bpy.data.objects.remove(o)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=dst, export_format='GLB', use_selection=True, export_apply=False)
out = {'source': src.split('/')[-1], 'triangles_in': tri0, 'objects': {}}
for o in sc.objects:
    if o.type == 'MESH':
        pts = [o.matrix_world @ mathutils.Vector(c) for c in o.bound_box]
        out['objects'][o.name] = {'tris': len(o.data.polygons), 'parent': o.parent.name if o.parent else None, 'origin_world_blender_zup': [round(x, 4) for x in o.matrix_world.translation], 'bbox_min': [round(min(p[i] for p in pts), 3) for i in range(3)], 'bbox_max': [round(max(p[i] for p in pts), 3) for i in range(3)], 'materials': [m.name for m in o.data.materials if m]}
out['triangles_out'] = sum(v['tris'] for v in out['objects'].values())
json.dump(out, open(st, 'w'), indent=1)
