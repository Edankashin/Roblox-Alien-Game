"""Builds the Round 12 ship proposals in Blender from tools/ships/specs.py and renders the review tiles.

    blender -b -P tools/ships/build_ships.py -- --out media/ships-r12 [--only Verdant] [--no-render]

Writes media/ships-r12/<Ship>.blend (one object per named primitive, parented to one empty per module, bevels kept as live
modifiers so the geometry stays editable), media/ships-r12/tiles/*.png (transparent Cycles renders) and counts.json.
tools/ships/compose.py (plain python3 with Pillow) lays the tiles out as the review plates. Nothing here touches src/ or Studio.
"""
import json
import math
import os
import sys

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import specs  # noqa: E402

# Roblox (x, y up, z) to Blender (x, -z, y up): a quarter turn about X, so handedness and every angle survive.
TO_BLENDER = Matrix.Rotation(math.radians(90), 4, "X")
CELLS_PER_STUD = 4  # the world cell of the style bible (0.25 studs)
_mats = {}


def srgb(hex_):
    def lin(c):
        c /= 255
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return tuple(lin(int(hex_[i:i + 2], 16)) for i in (0, 2, 4)) + (1.0,)


def lerp_hex(a, b, t):
    return "".join(f"{round(int(a[i:i+2], 16) + (int(b[i:i+2], 16) - int(a[i:i+2], 16)) * t):02X}" for i in (0, 2, 4))


def material(hex_, kind):
    key = (hex_, kind)
    if key in _mats:
        return _mats[key]
    m = bpy.data.materials.new(f"{kind}_{hex_}")
    m.use_nodes = True
    nt = m.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    col = srgb(hex_)
    bsdf.inputs["Roughness"].default_value = 0.12 if kind == "glass" else 0.62
    emit = {"glow": 2.6, "holo": 1.5, "glass": 0.3, "soft": 0.35}.get(kind, 0.0)
    if emit:
        bsdf.inputs["Emission Color"].default_value = col
        bsdf.inputs["Emission Strength"].default_value = emit
    if kind in ("flat", "soft"):
        # block cells (style bible C2): a few cells a shade lighter or darker in value only, 1 : 6 : 1, on the 0.25-stud world cell
        tc = nt.nodes.new("ShaderNodeTexCoord")
        push = nt.nodes.new("ShaderNodeVectorMath"); push.operation = "SCALE"; push.inputs["Scale"].default_value = 0.03
        sub = nt.nodes.new("ShaderNodeVectorMath"); sub.operation = "SUBTRACT"
        scale = nt.nodes.new("ShaderNodeVectorMath"); scale.operation = "SCALE"; scale.inputs["Scale"].default_value = CELLS_PER_STUD
        floor = nt.nodes.new("ShaderNodeVectorMath"); floor.operation = "FLOOR"
        noise = nt.nodes.new("ShaderNodeTexWhiteNoise"); noise.noise_dimensions = "3D"
        lo = nt.nodes.new("ShaderNodeMath"); lo.operation = "LESS_THAN"; lo.inputs[1].default_value = 0.12
        hi = nt.nodes.new("ShaderNodeMath"); hi.operation = "GREATER_THAN"; hi.inputs[1].default_value = 0.88
        diff = nt.nodes.new("ShaderNodeMath"); diff.operation = "SUBTRACT"
        mul = nt.nodes.new("ShaderNodeMath"); mul.operation = "MULTIPLY_ADD"; mul.inputs[1].default_value = 0.11; mul.inputs[2].default_value = 1.0
        hsv = nt.nodes.new("ShaderNodeHueSaturation"); hsv.inputs["Color"].default_value = col
        L = nt.links.new
        L(tc.outputs["Normal"], push.inputs[0]); L(tc.outputs["Object"], sub.inputs[0]); L(push.outputs["Vector"], sub.inputs[1])
        L(sub.outputs["Vector"], scale.inputs[0]); L(scale.outputs["Vector"], floor.inputs[0]); L(floor.outputs["Vector"], noise.inputs["Vector"])
        L(noise.outputs["Value"], lo.inputs[0]); L(noise.outputs["Value"], hi.inputs[0])
        L(hi.outputs[0], diff.inputs[0]); L(lo.outputs[0], diff.inputs[1]); L(diff.outputs[0], mul.inputs[0])
        L(mul.outputs[0], hsv.inputs["Value"]); L(hsv.outputs["Color"], bsdf.inputs["Base Color"])
    else:
        bsdf.inputs["Base Color"].default_value = col
    _mats[key] = m
    return m


def mesh_for(p):
    bm = bmesh.new()
    if p["kind"] == "box":
        bmesh.ops.create_cube(bm, size=1.0)
        sx, sy, sz = p["size"]
        for v in bm.verts:
            v.co = Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz))
        if p["taper"]:
            end, a, b = p["taper"]
            axis = "xyz".index(end[1])
            sign = 1 if end[0] == "+" else -1
            others = [i for i in range(3) if i != axis]
            for v in bm.verts:
                if v.co[axis] * sign > 0:
                    v.co[others[0]] *= a
                    v.co[others[1]] *= b
    elif p["kind"] == "prism":
        n = p["n"]
        k = 1 / math.cos(math.pi / n)  # the spec's radius is to the flats
        bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=n, radius1=max(p["r"], 0.02) * k, radius2=max(p["r2"], 0.02) * k, depth=p["h"])
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(math.pi / n, 3, "Z"))
        if p["axis"] == "y":
            for v in bm.verts:
                v.co = Vector((v.co.x, v.co.z, -v.co.y))
        elif p["axis"] == "x":
            for v in bm.verts:
                v.co = Vector((v.co.z, v.co.y, -v.co.x))
    else:
        bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=12, radius=p["d"] / 2)
        for v in bm.verts:
            v.co = Vector((v.co.x, v.co.z, -v.co.y))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(p["name"])
    bm.to_mesh(me)
    bm.free()
    return me


def build(prims, ids, collection, upto=5, paint=None):
    """Adds the primitives of modules 0..upto to `collection`. Returns the objects."""
    empties = {}
    out = []
    for p in prims:
        if p["mod"] > upto:
            continue
        mod = p["mod"]
        if mod not in empties:
            e = bpy.data.objects.new(f"M{mod}_{ids[mod - 1] if mod else 'ShipBase'}", None)
            e.empty_display_size = 0.5
            collection.objects.link(e)
            empties[mod] = e
        ob = bpy.data.objects.new(f"M{mod}.{p['slot']}.{p['name']}", mesh_for(p))
        rx, ry, rz = (math.radians(a) for a in p["rot"])
        rot = Matrix.Rotation(ry, 4, "Y") @ Matrix.Rotation(rx, 4, "X") @ Matrix.Rotation(rz, 4, "Z")
        collection.objects.link(ob)
        ob.parent = empties[mod]
        ob.matrix_world = TO_BLENDER @ Matrix.Translation(p["at"]) @ rot
        hex_ = p["color"]
        if paint and p["paint"]:
            hex_ = lerp_hex(hex_, paint, specs.PAINT_STRENGTH)  # WardrobeFx.applyPaint: base:Lerp(paint, PaintStrength)
        ob.data.materials.append(material(hex_, p["mat"]))
        ob["module"], ob["slot"], ob["paint"] = mod, p["slot"], bool(p["paint"])
        if p["bevel"] > 0:
            for poly in ob.data.polygons:
                poly.use_smooth = True
            b = ob.modifiers.new("Bevel", "BEVEL")
            b.width, b.segments, b.limit_method, b.angle_limit = p["bevel"], 1, "ANGLE", math.radians(30)
            b.harden_normals = True
        elif p["kind"] == "ball":
            for poly in ob.data.polygons:
                poly.use_smooth = True
        out.append(ob)
    return out


def triangles(objects):
    dg = bpy.context.evaluated_depsgraph_get()
    per = {}
    for ob in objects:
        me = ob.evaluated_get(dg).to_mesh()
        me.calc_loop_triangles()
        per[ob["module"]] = per.get(ob["module"], 0) + len(me.loop_triangles)
        ob.evaluated_get(dg).to_mesh_clear()
    return per


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _mats.clear()
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"  # the Metal kernel compile crashes in background mode on this Mac; CPU takes a few seconds a tile
    scene.cycles.samples = 40
    scene.cycles.use_denoising = True
    scene.render.film_transparent = True
    scene.view_settings.view_transform = "Standard"
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    world = bpy.data.worlds.new("W")
    world.use_nodes = True
    bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs["Color"].default_value = (0.82, 0.9, 1.0, 1)
    bg.inputs["Strength"].default_value = 0.6
    scene.world = world
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
    sun.data.energy, sun.data.angle = 2.5, math.radians(8)
    scene.collection.objects.link(sun)
    return scene


CAM_DIST, CAM_LENS, TARGET = 64.0, 85.0, Vector((0, 5.6, 0))
VIEWS = {"f34": (-38, 17), "side": (-90, 4), "rear": (142, 17), "top": (-90, 88), "front": (0, 6)}


AIM_Z = {"Frostbyte": -2.2}  # the drill overhangs the nose: the camera aims this far forward (same distance, same scale)


def aim(scene, view, name=""):
    target = TARGET + Vector((0, 0, AIM_Z.get(name, 0.0)))
    az, el = (math.radians(a) for a in VIEWS[view])
    cam = scene.camera
    if cam is None:
        cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
        scene.collection.objects.link(cam)
        scene.camera = cam
        cam.data.lens = CAM_LENS
        cam.data.clip_end = 500
    pos_r = target + CAM_DIST * Vector((math.cos(el) * math.sin(az), math.sin(el), -math.cos(el) * math.cos(az)))
    pos = TO_BLENDER @ pos_r
    look = (TO_BLENDER @ target) - pos
    cam.matrix_world = Matrix.Translation(pos) @ look.to_track_quat("-Z", "Y").to_matrix().to_4x4()
    # the key light comes from the camera's upper left, the same for every tile of a view
    s = bpy.data.objects["Sun"]
    saz = az - math.radians(40)
    sdir_r = Vector((math.cos(math.radians(50)) * math.sin(saz), math.sin(math.radians(50)), -math.cos(math.radians(50)) * math.cos(saz)))
    s.matrix_world = (TO_BLENDER.to_3x3() @ sdir_r).to_track_quat("Z", "Y").to_matrix().to_4x4()


def render(scene, path, size, samples=40):
    scene.render.resolution_x, scene.render.resolution_y = size
    scene.cycles.samples = samples
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def ground(scene):
    bpy.ops.mesh.primitive_plane_add(size=400, location=(0, 0, -0.52))
    g = bpy.context.active_object
    g.name = "ShadowCatcher"
    g.is_shadow_catcher = True
    return g


def tiles_for(name, prims, ids, out, counts, stages=True, paints=(), views=("f34", "side", "rear", "top"), save=None):
    tiles = os.path.join(out, "tiles")
    variants = [("full", 5, None)]
    if stages:
        variants += [(f"stage{k}", k, None) for k in range(1, 5)]
    variants += [(f"paint_{pid}", 5, specs.PAINTS[pid]) for pid in paints]
    for tag, upto, paint in variants:
        scene = reset()
        col = bpy.data.collections.new(name)
        scene.collection.children.link(col)
        objs = build(prims, ids, col, upto=upto, paint=paint)
        if tag == "full":
            per = triangles(objs)
            counts[name] = dict(primitives=len(objs), triangles=sum(per.values()), triangles_by_module=per,
                                primitives_by_module={m: sum(1 for o in objs if o["module"] == m) for m in per})
            if save:
                bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(save), compress=True)
            if ARGS["no_render"]:
                return
            for view in ("side", "f34", "front", "top"):  # silhouettes: no ground, alpha only
                aim(scene, view, name)
                render(scene, os.path.join(tiles, f"{name}_sil_{view}.png"), (800, 620), samples=6)
        ground(scene)
        for view in (views if tag == "full" else ("f34",)):
            aim(scene, view, name)
            big = tag == "full"
            render(scene, os.path.join(tiles, f"{name}_{tag}_{view}.png"), (800, 620) if big else (640, 496))


def parse():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    a = dict(out="media/ships-r12", only=None, no_render=False)
    i = 0
    while i < len(argv):
        if argv[i] == "--out":
            a["out"] = argv[i + 1]; i += 1
        elif argv[i] == "--only":
            a["only"] = argv[i + 1]; i += 1
        elif argv[i] == "--no-render":
            a["no_render"] = True
        i += 1
    return a


ARGS = parse()


def main():
    out = ARGS["out"]
    os.makedirs(os.path.join(out, "tiles"), exist_ok=True)
    counts_path = os.path.join(out, "counts.json")
    counts = json.load(open(counts_path)) if os.path.exists(counts_path) else {}
    for name, ship in specs.SHIPS.items():
        if ARGS["only"] and ARGS["only"] not in (name, "all"):
            continue
        prims = ship["build"]()
        tiles_for(name, prims, ship["ids"], out, counts, paints=("PaintSky", "PaintSunset", "PaintBerry"), save=os.path.join(out, f"{name}.blend"))
        counts[name]["contract"] = specs.contract(prims)
    if not ARGS["only"] or ARGS["only"] in ("Current", "all"):
        for name, ship in specs.SHIPS.items():
            w = ship["world"]
            tiles_for(f"Current{w}", specs.current(w), ("slot1", "slot2", "slot3", "slot4", "slot5"), out, counts, stages=(w == 1),
                      views=("f34", "side", "rear", "top") if w == 1 else ("f34",))
    json.dump(counts, open(counts_path, "w"), indent=1, sort_keys=True)
    print("counts", json.dumps(counts)[:600])


main()
