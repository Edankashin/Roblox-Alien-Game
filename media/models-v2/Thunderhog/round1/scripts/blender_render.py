# blender -b --python blender_render.py -- MODEL.glb OUT_PREFIX [persp 0/1]  : renders views with a warm upper-left-front key, soft fill, Standard transform
import bpy, sys, math, mathutils
a = sys.argv[sys.argv.index("--")+1:]
glb, out = a[0], a[1]; persp = len(a) > 2 and a[2] == "1"
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
ob = [o for o in bpy.context.scene.objects if o.type == "MESH"][0]
mesh = ob.data
cname = mesh.color_attributes[0].name
mat = bpy.data.materials.new("m"); mat.use_nodes = True; nt = mat.node_tree
for n in list(nt.nodes): nt.nodes.remove(n)
att = nt.nodes.new("ShaderNodeAttribute"); att.attribute_name = cname
bsdf = nt.nodes.new("ShaderNodeBsdfDiffuse"); outn = nt.nodes.new("ShaderNodeOutputMaterial")
nt.links.new(att.outputs["Color"], bsdf.inputs["Color"]); nt.links.new(bsdf.outputs[0], outn.inputs[0])
mesh.materials.clear(); mesh.materials.append(mat)
sc = bpy.context.scene
for e in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try: sc.render.engine = e; break
    except TypeError: pass
sc.render.film_transparent = True
sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.5
def sun(name, rot, energy, col):
    l = bpy.data.lights.new(name, "SUN"); l.energy = energy; l.color = col; l.angle = math.radians(25)
    o = bpy.data.objects.new(name, l); sc.collection.objects.link(o); o.rotation_euler = [math.radians(v) for v in rot]
# camera az 0 looks along +Y from -Y side: key from upper left front
sun("key", (50, 0, -35), 1.4, (1.0, 0.94, 0.84)); sun("fill", (65, 0, 120), 0.4, (0.88, 0.93, 1.0))
co = [v.co for v in mesh.vertices]; mn = mathutils.Vector((min(c.x for c in co), min(c.y for c in co), min(c.z for c in co))); mx = mathutils.Vector((max(c.x for c in co), max(c.y for c in co), max(c.z for c in co)))
ctr = (mn+mx)/2; size = max((mx-mn).x, (mx-mn).y, (mx-mn).z)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "PERSP" if persp else "ORTHO"; cam.data.ortho_scale = size*1.15; cam.data.lens = 85
sc.render.resolution_x = sc.render.resolution_y = 1024
for name, az, el in (("front", 0, 5), ("q3", 30, 14), ("back", 180, 8), ("side", 90, 5)):
    A, E = math.radians(az), math.radians(el)
    d = mathutils.Vector((math.sin(A)*math.cos(E), math.cos(A)*math.cos(E), math.sin(E)))  # glTF Y-up -> Blender: Z up, Y fwd conversions done by importer; viewer at -Y
    d = mathutils.Vector((math.sin(A)*math.cos(E), -math.cos(A)*math.cos(E), math.sin(E)))
    cam.location = ctr + d*size*(6 if persp else 3)
    cam.rotation_euler = (ctr-cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = f"{out}_{name}.png"; bpy.ops.render.render(write_still=True)
