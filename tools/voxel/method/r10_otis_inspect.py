import bpy,sys,mathutils
bpy.ops.wm.read_factory_settings(use_empty=True)
for p in sys.argv[sys.argv.index('--')+1:]:
    bpy.ops.import_scene.gltf(filepath=p)
    print("FILE",p)
    for o in bpy.context.scene.objects:
        if o.type=='MESH':
            bb=[o.matrix_world@mathutils.Vector(c) for c in o.bound_box]
            mn=[min(v[i] for v in bb) for i in range(3)];mx=[max(v[i] for v in bb) for i in range(3)]
            print(o.name,o.parent.name if o.parent else None,len(o.data.polygons),[round(x,3) for x in mn],[round(x,3) for x in mx],[m.name for m in o.data.materials])
        else: print(o.type,o.name,o.parent.name if o.parent else None)
    for m in bpy.data.materials:
        n=m.node_tree.nodes if m.node_tree else []
        pb=next((x for x in n if x.type=='BSDF_PRINCIPLED'),None)
        print("MAT",m.name,m.blend_method if hasattr(m,'blend_method') else '',pb and [round(pb.inputs['Alpha'].default_value,2),[round(c,2) for c in pb.inputs['Emission Strength'].default_value] if False else pb.inputs['Emission Strength'].default_value, pb.inputs['Alpha'].is_linked, pb.inputs['Emission Color'].is_linked, pb.inputs['Base Color'].is_linked])
    bpy.ops.wm.read_factory_settings(use_empty=True)
