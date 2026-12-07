"""Headless: build a hand model and render its views, then the comparison sheet.
/Applications/Blender.app/Contents/MacOS/Blender -b --python tools/voxel/hand/render_cli.py -- Bob r5 [px]
Reads tools/voxel/hand/<alien lower>.py (build(), GLOW). Writes media/models-v3/<Alien>/<tag>_<view>.png, <tag>.glb and stats."""
import bpy, sys, os, math, json, importlib
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
import kit, shoot

args = sys.argv[sys.argv.index("--") + 1:]
alien, tag = args[0], args[1]
px = int(args[2]) if len(args) > 2 else 700
mod = importlib.import_module(alien.lower())
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene
try:
    sc.render.engine = "BLENDER_EEVEE"
except TypeError:
    sc.render.engine = "BLENDER_EEVEE_NEXT"
sc.view_settings.view_transform = "Standard"
w = sc.world or bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
bg.inputs[0].default_value = (1, 1, 1, 1); bg.inputs[1].default_value = 0.6
for name, energy, rot, col in (("Key", 3.0, (42, 0, -30), (1.0, 0.96, 0.88)), ("Fill", 0.7, (60, 0, -120), (0.85, 0.9, 1.0))):
    l = bpy.data.objects.new(name, bpy.data.lights.new(name, "SUN")); sc.collection.objects.link(l)
    l.data.energy = energy; l.data.color = col; l.rotation_euler = [math.radians(a) for a in rot]
g = mod.build()
root = kit.to_blender(g, alien, glow=getattr(mod, "GLOW", ()))
for m in bpy.data.materials:
    if m.use_nodes:
        b = next((nd for nd in m.node_tree.nodes if nd.type == "BSDF_PRINCIPLED"), None)
        if b and b.inputs["Emission Strength"].default_value > 0:
            b.inputs["Emission Strength"].default_value = 0.6
out = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(here))), "media", "models-v3", alien)
os.makedirs(out, exist_ok=True)
hero = getattr(mod, "HERO_DIR", (-0.62, -1, 0.42))
for nm, d in (("hero", hero), ("front", (0, -1, 0)), ("right", (1, 0, 0)), ("back", (0, 1, 0)), ("left", (-1, 0, 0)), ("top", (0, -0.001, 1)), ("q_back", (0.7, 1, 0.42))):
    shoot.shot(alien, d, os.path.join(out, f"{tag}_{nm}.png"), px=px)
json.dump(g.stats(), open(os.path.join(out, f"{tag}_stats.json"), "w"), indent=1)
try:
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, f"{tag}.glb"), use_selection=True)
except Exception as e:
    print("glb export failed:", e)
print("rendered", alien, tag)
