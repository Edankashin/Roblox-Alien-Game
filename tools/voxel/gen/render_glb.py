import bpy, sys, math, mathutils
glb, out = sys.argv[sys.argv.index("--")+1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
objs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
mn = mathutils.Vector((1e9,)*3); mx = mathutils.Vector((-1e9,)*3)
tris = 0
for o in objs:
    tris += len(o.data.polygons)
    for c in o.bound_box:
        w = o.matrix_world @ mathutils.Vector(c)
        mn = mathutils.Vector(map(min, mn, w)); mx = mathutils.Vector(map(max, mx, w))
ctr = (mn+mx)/2; size = max(mx-mn)
print("BOUNDS", tuple(round(v,3) for v in mn), tuple(round(v,3) for v in mx), "faces", tris)
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"; sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "TEXTURE"
sc.display.shading.show_cavity = True
sc.render.resolution_x = sc.render.resolution_y = 512; sc.render.film_transparent = True
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = size*1.25
for name, az in (("a", 35), ("b", 125), ("c", 215), ("d", 305)):
    a = math.radians(az); d = mathutils.Vector((math.sin(a), -math.cos(a), 0.28)).normalized()
    cam.location = ctr + d*size*3
    cam.rotation_euler = (ctr - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = f"{out}_{name}.png"; bpy.ops.render.render(write_still=True)
