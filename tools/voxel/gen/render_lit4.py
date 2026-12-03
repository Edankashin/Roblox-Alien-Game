# blender -b --python render_lit4.py -- MODEL.glb OUT_PREFIX [az,az,...] [flat]   lit Eevee views, Standard colour, 640 px, transparent
import bpy, sys, math, mathutils, numpy as np
a = sys.argv[sys.argv.index("--") + 1:]; azs = [float(v) for v in a[2].split(",")] if len(a) > 2 else [300, 30, 120, 210]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=a[0])
obs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
co = np.concatenate([np.array([(o.matrix_world @ v.co)[:] for v in o.data.vertices]) for o in obs]); mn, mx = co.min(0), co.max(0)
ctr = mathutils.Vector(((mn + mx) / 2).tolist()); size = float((mx - mn).max()); sc = bpy.context.scene
for m in bpy.data.materials:
    if m.use_nodes:
        for n in m.node_tree.nodes:
            if n.type == "TEX_IMAGE":
                n.interpolation = "Closest"
                if len(a) > 3 and a[3] == "flat":   # the texture already carries the picture's light: show it unlit
                    out = next(x for x in m.node_tree.nodes if x.type == "OUTPUT_MATERIAL"); em = m.node_tree.nodes.new("ShaderNodeEmission")
                    m.node_tree.links.new(n.outputs["Color"], em.inputs["Color"]); m.node_tree.links.new(em.outputs[0], out.inputs["Surface"])
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 83
for e in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try: sc.render.engine = e; break
    except TypeError: pass
sc.view_settings.view_transform = "Standard"; sc.render.film_transparent = True; sc.render.resolution_x = sc.render.resolution_y = 640
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND"); bg.inputs[0].default_value = (1, 1, 1, 1); bg.inputs[1].default_value = 1.0
key = bpy.data.objects.new("key", bpy.data.lights.new("key", "SUN")); sc.collection.objects.link(key); key.data.energy = 1.2; key.data.color = (1, 0.95, 0.85)
for i, az in enumerate(azs):
    A, E = math.radians(az), math.radians(15); d = mathutils.Vector((math.sin(A) * math.cos(E), -math.cos(A) * math.cos(E), math.sin(E)))
    cam.location = ctr + d * size * 3.3; cam.rotation_euler = (ctr - cam.location).to_track_quat("-Z", "Y").to_euler()
    key.rotation_euler = (math.radians(50), 0, A - math.radians(40))
    sc.render.filepath = f"{a[1]}_{i}.png"; bpy.ops.render.render(write_still=True)
