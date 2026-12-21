"""Blender headless: python args after --: <A.glb> <B.glb> <outdir>. Renders RGBA PNGs of A and B, fixed camera/scale/light, flat light, no shadow, VFX off."""
import bpy, sys, math, mathutils, os
A, B, OUT = sys.argv[sys.argv.index('--')+1:][:3]
H = 3.0
def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)
def load(p, flip=False):
    clear()
    bpy.ops.import_scene.gltf(filepath=p)
    sc = bpy.context.scene
    objs = [o for o in sc.objects if o.type == 'MESH']
    roots = [o for o in sc.objects if o.parent is None]
    root = bpy.data.objects.new('root', None); sc.collection.objects.link(root)
    for o in roots: o.parent = root
    if flip: root.rotation_euler = (0, 0, math.pi)
    bpy.context.view_layer.update()
    def bb():
        return [o.matrix_world @ mathutils.Vector(c) for o in objs for c in o.bound_box]
    pts = bb(); s = H / (max(p.z for p in pts) - min(p.z for p in pts))
    root.scale = (s, s, s); bpy.context.view_layer.update()
    pts = bb()
    cx = (min(p.x for p in pts)+max(p.x for p in pts))/2; cy = (min(p.y for p in pts)+max(p.y for p in pts))/2
    root.location = (-cx, -cy, -min(p.z for p in pts)); bpy.context.view_layer.update()
    return objs
def setup(res, world_col, world_str, sun_str, sun_col=(1,1,1)):
    sc = bpy.context.scene
    for e in ('BLENDER_EEVEE', 'BLENDER_EEVEE_NEXT'):
        try: sc.render.engine = e; break
        except TypeError: pass
    sc.render.resolution_x = sc.render.resolution_y = res
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGBA'
    sc.view_settings.view_transform = 'Standard'
    w = bpy.data.worlds.new('w'); w.use_nodes = True; sc.world = w
    bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND')
    bg.inputs[0].default_value = (*world_col, 1); bg.inputs[1].default_value = world_str
    for ang in ((50, 0, 30), (60, 0, 210)):
        ld = bpy.data.lights.new('sun', 'SUN'); ld.energy = sun_str; ld.color = sun_col; ld.use_shadow = False
        ob = bpy.data.objects.new('sun', ld); sc.collection.objects.link(ob); ob.rotation_euler = [math.radians(a) for a in ang]
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
    return co
def shot(co, az, el, path, scale=4.4, target=(0, 0, 1.5), dist=20):
    a, e = math.radians(az), math.radians(el)
    co.data.ortho_scale = scale; co.data.clip_end = 100
    t = mathutils.Vector(target)
    co.location = t + mathutils.Vector((math.sin(a)*math.cos(e), -math.cos(a)*math.cos(e), math.sin(e)))*dist
    d = t - co.location; co.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
    bpy.context.scene.render.filepath = path; bpy.ops.render.render(write_still=True)
VIEWS = {'front': (0, 8), 'p45': (45, 8), 'm45': (-45, 8), 'profile': (90, 8), 'back': (180, 8), 'top': (0, 89)}
for tag, path in (('A', A), ('B', B)):
    load(path, flip=(tag == 'A'))
    # flat variant
    co = setup(640, (0.9, 0.9, 0.9), 1.0, 2.2)
    for k, (az, el) in VIEWS.items(): shot(co, az, el, f"{OUT}/{tag}_flat_{k}.png")
    bpy.context.scene.render.resolution_x = bpy.context.scene.render.resolution_y = 768
    shot(co, 30, 18, f"{OUT}/{tag}_hero.png", scale=4.0)
    bpy.context.scene.render.resolution_x = bpy.context.scene.render.resolution_y = 640
    for k, (az, el) in {'below_front': (20, -35), 'below_back': (160, -35), 'back_hi': (160, 30), 'back_low': (200, 6)}.items(): shot(co, az, el, f"{OUT}/{tag}_{k}.png", scale=4.6, target=(0, 0, 1.6))
    # face crop: tight on pilot/dome
    bpy.context.scene.render.resolution_x = bpy.context.scene.render.resolution_y = 1000
    fz = 2.0 if tag == 'A' else 1.85
    shot(co, 0, 4, f"{OUT}/{tag}_face.png", scale=2.4, target=(0, 0, fz))
    shot(co, 25, 8, f"{OUT}/{tag}_face45.png", scale=2.4, target=(0, 0, fz))
    # dark and bright variants: same views, different world light
    bpy.context.scene.render.resolution_x = bpy.context.scene.render.resolution_y = 640
    for var, (wc, ws, ss, sc_) in {'dark': ((0.05, 0.07, 0.16), 0.5, 0.9, (0.75, 0.82, 1.0)), 'bright': ((0.55, 0.75, 1.0), 1.4, 3.0, (1, 0.98, 0.92))}.items():
        for n in list(bpy.context.scene.objects):
            if n.type == 'LIGHT': bpy.data.objects.remove(n)
        w = bpy.context.scene.world; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (*wc, 1); bg.inputs[1].default_value = ws
        for ang in ((50, 0, 30), (60, 0, 210)):
            ld = bpy.data.lights.new('sun', 'SUN'); ld.energy = ss; ld.color = sc_; ld.use_shadow = False
            ob = bpy.data.objects.new('sun', ld); bpy.context.scene.collection.objects.link(ob); ob.rotation_euler = [math.radians(a) for a in ang]
        for k in ('front', 'p45', 'back'):
            az, el = VIEWS[k]; shot(co, az, el, f"{OUT}/{tag}_{var}_{k}.png")
        shot(co, 20, -30, f"{OUT}/{tag}_{var}_below.png")
