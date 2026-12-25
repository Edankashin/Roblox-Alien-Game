"""Draws a generated world offline, from any camera, so it can be put beside its board without Studio.

blender -b --factory-startup -P tools/blocky/world_shot.py -- --world 1 --out DIR [--shots camp,overview] [--px 960] [--samples 16]
    [--pieces all|A,B]   the world's own set pieces (worlds/pieces/w<N>.py) on a lawn instead of the world
    [--yaw D]            with --pieces: turn each piece D degrees, to match the angle of its board crop
    [--worldlight]       with --pieces: keep the world's own sky and sun (default: neutral light, so colours read true)

The ground, water, solids and props come from world_gen.generate (the same code that writes data/WorldGen<N>), with the real tile
pictures and the real prop models (assets/models/props) where they exist; what the server builds beside them (ship pad, stations,
wreck, shrine) is added from the layouts. Cameras: worlds/shots/w<N>.json, "shots": {name: {"eye": [x, y, z], "at": [x, y, z], "fov": 60}} in
the game's studs, y up, plus "sky", "sun" for the light. It is a likeness for composition and colour, not Roblox's renderer."""
import bpy, sys, re, json, math, pathlib
import numpy as np
from mathutils import Matrix, Vector

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools" / "blocky"))
sys.dont_write_bytecode = True
import world_gen as wg  # noqa: E402

ARGS = sys.argv[sys.argv.index("--") + 1:]


def flag(n, d=None):
    return ARGS[ARGS.index(n) + 1] if n in ARGS else d


W = int(flag("--world", "1"))
VAR = flag("--variant")   # a wg.VARIANTS key ("1R19"): that world's second ground, with the shots in worlds/shots/w<world>r19.json
SHOTS_FILE = f"w{W}{'r19' if VAR else ''}.json"
PX = int(flag("--px", "960"))
OUT = pathlib.Path(flag("--out", "."))
TILES = ROOT / "assets/textures/blocky_tiles"
PROPS = ROOT / "assets/models/props"
CONF = json.loads((wg.WORLDS / "shots" / SHOTS_FILE).read_text())
V = np.array([[x, y, z] for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)])
# faces as corner indices (counter-clockwise from outside) and their axis
F = [((0, 1, 3, 2), 0), ((4, 6, 7, 5), 0), ((0, 4, 5, 1), 1), ((2, 3, 7, 6), 1), ((0, 2, 6, 4), 2), ((1, 5, 7, 3), 2)]


_bt = (ROOT / "src/shared/data/BlockTiles.luau").read_text()
BORROW = {k: (a, m) for k, a, m in re.findall(r'(\w+) = \{ tile = "(\w+)", mean = "(\w+)"', _bt)}


def lin(hx):
    c = np.array([int(hx[i:i + 2], 16) for i in (0, 2, 4)]) / 255
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


class Soup:
    """boxes gathered by material: key -> lists of corners (game axes), uv, colour"""
    def __init__(self):
        self.m = {}

    def box(self, centre, size, colour, rot=None, tiles=None, glow=False, alpha=1.0, colours=None):
        p = V * np.array(size)
        if rot is not None:
            p = p @ np.array(rot).T
        p = p + np.array(centre)
        for k, (f, ax) in enumerate(F):
            t = None if not tiles else tiles[0] if k == 3 else tiles[1]
            col = colour if colours is None or k == 3 else colours
            if t in BORROW:
                t, col = BORROW[t][0], col / lin(BORROW[t][1])
            elif t:
                col = np.ones(3)
            key = (t, glow, round(alpha, 2))
            q = p[list(f)]
            o = [(2, 1), (0, 2), (0, 1)][ax]
            self.m.setdefault(key, []).append((q, q[:, o] / 2.0, col))

    def build(self):
        for (tile, glow, alpha), rows in self.m.items():
            P = np.concatenate([r[0] for r in rows])
            me = bpy.data.meshes.new("soup")
            n = len(rows)
            me.from_pydata(np.stack([P[:, 0], -P[:, 2], P[:, 1]], 1).tolist(), [], np.arange(n * 4).reshape(n, 4).tolist())
            uv = me.uv_layers.new(name="uv")
            uv.data.foreach_set("uv", np.concatenate([r[1] for r in rows]).astype(np.float32).ravel())
            ca = me.color_attributes.new("col", "FLOAT_COLOR", "CORNER")
            ca.data.foreach_set("color", np.repeat(np.array([np.append(r[2], 1) for r in rows]), 4, 0).astype(np.float32).ravel())
            me.materials.append(material(tile, glow, alpha))
            bpy.context.scene.collection.objects.link(bpy.data.objects.new("soup", me))


def material(tile, glow, alpha):
    m = bpy.data.materials.new("m")
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Roughness"].default_value = 0.85
    if tile:
        im = nt.nodes.new("ShaderNodeTexImage")
        im.image = bpy.data.images.load(str(TILES / (tile + ".png")), check_existing=True)
        im.interpolation = "Closest"
        mix = nt.nodes.new("ShaderNodeVectorMath")
        mix.operation = "MULTIPLY"
        tint = nt.nodes.new("ShaderNodeVertexColor")
        tint.layer_name = "col"
        nt.links.new(im.outputs[0], mix.inputs[0])
        nt.links.new(tint.outputs[0], mix.inputs[1])
        nt.links.new(mix.outputs[0], b.inputs["Base Color"])
    else:
        at = nt.nodes.new("ShaderNodeVertexColor")
        at.layer_name = "col"
        nt.links.new(at.outputs[0], b.inputs["Base Color"])
        if glow:
            nt.links.new(at.outputs[0], b.inputs["Emission Color"])
            b.inputs["Emission Strength"].default_value = 1.6
    if alpha < 1:
        b.inputs["Alpha"].default_value = alpha
        b.inputs["Roughness"].default_value = 0.2
    return m


def euler(b):
    """a recipe box's turn: roll about its Z, then yaw about the upright axis, as Services/Meadow.buildRecipe"""
    return np.array(Matrix.Rotation(math.radians(b.get("yaw", 0)), 3, "Y") @ Matrix.Rotation(math.radians(b.get("roll", 0)), 3, "Z"))


def yaw_matrix(deg):
    return np.array(Matrix.Rotation(math.radians(deg), 3, "Y"))


LIB = {}


def model(name):
    """the prop's GLB, once, as a list of (mesh, matrix)"""
    if name not in LIB:
        f = PROPS / name / (name + ".glb")
        LIB[name] = None
        if f.exists():
            before = set(bpy.data.objects)
            bpy.ops.import_scene.gltf(filepath=str(f))
            new = [o for o in bpy.data.objects if o not in before]
            bpy.context.view_layer.update()
            LIB[name] = [(o.data, o.matrix_world.copy()) for o in new if o.type == "MESH"]
            for o in new:
                bpy.data.objects.remove(o)
            for me, _m in LIB[name]:
                for mt in me.materials:
                    for n in (mt.node_tree.nodes if mt and mt.use_nodes else ()):
                        if n.type == "TEX_IMAGE":
                            n.interpolation = "Closest"
    return LIB[name]


def place(soup, kit, name, x, y, z, yaw, scale):
    """a scatter prop: its model when there is one, else its block recipe; False when there is neither"""
    parts = model(name)
    if parts:
        M = Matrix.Translation((x, -z, y)) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Scale(scale, 4)
        for me, m in parts:
            o = bpy.data.objects.new(name, me)
            bpy.context.scene.collection.objects.link(o)
            o.matrix_world = M @ m
        return True
    r = kit["recipes"].get(name)
    if not r:
        return False
    R = yaw_matrix(yaw)
    for b in r["boxes"]:
        c = R @ (np.array(b["at"], float) * scale) + np.array([x, y, z])
        soup.box(c, np.array(b["size"], float) * scale, lin(b["color"]), R @ euler(b), glow=bool(b.get("neon") or b.get("material") == "Neon"), tiles=(b["tile"],) * 2 if b.get("tile") else None)
    L = r.get("light")
    if L:
        LIGHTS.append((R @ (np.array(L["at"], float) * scale) + np.array([x, y, z]), L, scale))
    return True


LIGHTS = []


def main():
    if flag("--pieces"):
        return pieces()
    world, caps, bodies, waters, _stats = wg.generate(VAR or W)
    kit, s = world.kit, Soup()
    have = lambda t: t if t and (t in BORROW or (TILES / (t + ".png")).exists()) else None
    c0, cell = world.origin, world.cell

    def slab(i, j, w, d, y0, y1, kind, body=False):
        k = kit["kinds"][kind]
        t = (have(k["body"]),) * 2 if body else (have(k["top"]), have(k["side"]))
        top, side = k["bodyColor" if body else "color"], k["bodyColor" if body else "sideColor"]
        if (not t[0]) or (not t[1]):
            t = None if not t[0] and not t[1] else t
        s.box((c0 + (i + w / 2) * cell, (y0 + y1) / 2, c0 + (j + d / 2) * cell), (w * cell, y1 - y0, d * cell), lin(top), tiles=t, colours=lin(side),
              glow=bool(k.get("neon") or k.get("material") == "Neon"))

    base = getattr(world, "base", -5)
    for i, j, w, d, top, kind, _m in caps:
        slab(i, j, w, d, top - 1, top, kind)
    for i, j, w, d, top, kind, _m in bodies:
        slab(i, j, w, d, base, top, kind, True)
    for i, j, w, d, y0, y1, kind in waters:
        k, look = kit["kinds"].get(kind, {}), kit["water"].get(kind, {})
        s.box((c0 + (i + w / 2) * cell, (y0 + y1) / 2, c0 + (j + d / 2) * cell), (w * cell, max(.05, y1 - y0), d * cell), lin(k.get("color", "3FB8E0")),
              tiles=(have(k.get("top")),) * 2 if have(k.get("top")) else None, alpha=1 - look.get("transparency", 0.3) * 0.6)
    for x0, y0, z0, x1, y1, z1, kind, *_r in world.solids:
        k = kit["kinds"][kind]
        t = (have(k["top"]), have(k["side"]))
        s.box(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), lin(k["color"]), tiles=t if all(t) else None, colours=lin(k["sideColor"]),
              glow=k.get("material") == "Neon")
    for x, z, w, y0, y1, yaw, kind, *_r in world.falls:
        k = kit["kinds"].get(kind, {})
        s.box((x, (y0 + y1) / 2, z), (w, y1 - y0, 1), lin(k.get("color", "CFEFFF")), yaw_matrix(yaw), tiles=(have(k.get("top")),) * 2 if have(k.get("top")) else None, alpha=.85)
    for p in world.props:
        place(s, kit, *p)
    for p in CONF.get("extra", []):  # what the server places from the layouts: [prop, x, y, z, yaw, scale]
        place(s, kit, *p)
    render(s, CONF["shots"])


def pieces():
    """--pieces all | A,B: the world's own set pieces on a lawn, biggest at the back, for judging beside the board. Lit by a neutral
    sky and a white sun (2026-12-19): under a world's own sky (Emberfall's magenta) blue-grey stone rendered plum and the colour
    checkers marked recipes down for a colour they did not have; --worldlight keeps the world's sky and sun."""
    if not flag("--worldlight", None) and "--worldlight" not in ARGS:
        CONF["sky"] = {"color": "B4BCC8", "strength": 1.0}
        CONF["sun"] = {**CONF.get("sun", {}), "color": "FFFFFF", "energy": 3.2}
        CONF["lawn"] = "8E9298"  # a neutral grey ground, so no green cast
    kit, s = wg.load_kit(), Soup()
    names = kit["groups"][wg.PIECE_GROUPS[W]] if flag("--pieces") == "all" else flag("--pieces").split(",")
    span = lambda n: max(max(abs(b["at"][0]) + b["size"][0] / 2, abs(b["at"][2]) + b["size"][2] / 2) for b in kit["recipes"][n]["boxes"])
    names.sort(key=lambda n: -span(n))
    x = z = deep = 0.0
    far = 0.0
    wide = max(60.0, 2.6 * span(names[0]))
    for n in names:
        r = span(n) + 1
        if x + 2 * r > wide:
            x, z, deep = 0.0, z + deep, 0.0
        place(s, {"recipes": {n: kit["recipes"][n]}}, n, x + r - wide / 2, 0, z + r, float(flag("--yaw") or 0), 1)  # --yaw D turns each piece to its board angle
        x, deep, far = x + 2 * r, max(deep, 2 * r), max(far, z + 2 * r)
    s.box((0, -0.5, far / 2), (wide + 60, 1, far + 60), lin(CONF.get("lawn", "5DBE45")))
    if len(names) == 1:  # one piece: it stands at the left of the row, so frame it, from about its own height
        r = span(names[0]) + 1
        cx = r - wide / 2
        # a player for scale (a Roblox avatar is about 5 studs tall), at the piece's front right: checkers judged size without one and
        # contradicted each other round to round
        s.box((cx + r * 0.75, 2.5, r + r * 0.75), (2, 5, 1), lin("E0C080"))
        s.box((cx + r * 0.75, 5.6, r + r * 0.75), (1.4, 1.2, 1.2), lin("F2D6B0"))
        top = max(b["at"][1] + b["size"][1] / 2 for b in kit["recipes"][names[0]]["boxes"])
        d = max(2 * r, top * 1.35) * 1.9  # tall pieces (a trophy, a spire) were cropped at the top
        render(s, {"pieces": {"eye": [cx, top * 0.6 + d * 0.35, r + d], "at": [cx, top * 0.45, r], "fov": 45}})
        return
    d = max(wide, far) * 0.9
    render(s, {"pieces": {"eye": [wide * 0.12, d * 0.62, far + d * 0.62], "at": [0, 3, far * 0.5], "fov": 45}})


def render(s, shots):
    s.build()
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE"
    sc.eevee.taa_render_samples = int(flag("--samples", "16"))
    sc.view_settings.view_transform = "Standard"
    sc.render.resolution_x, sc.render.resolution_y = PX, (PX if "--square" in ARGS else int(PX * 9 / 16))
    sc.render.image_settings.file_format = "JPEG"
    wd = bpy.data.worlds.new("w")
    sc.world = wd
    wd.use_nodes = True
    bg = next(n for n in wd.node_tree.nodes if n.type == "BACKGROUND")
    sky = CONF.get("sky", {})
    bg.inputs[0].default_value = (*lin(sky.get("color", "9FD4F5")), 1)
    bg.inputs[1].default_value = sky.get("strength", 0.9)
    sun = CONF.get("sun", {})
    L = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    sc.collection.objects.link(L)
    L.data.energy, L.data.color, L.data.angle = sun.get("energy", 3.0), lin(sun.get("color", "FFF1D8")), 0.03
    L.rotation_euler = [math.radians(a) for a in sun.get("turn", (48, 0, 35))]
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.clip_end = 2000
    want = flag("--shots")
    for name, sh in shots.items():
        if want and name not in want.split(","):
            continue
        eye, at = (Vector((p[0], -p[2], p[1])) for p in (sh["eye"], sh["at"]))
        cam.location = eye
        cam.rotation_euler = (at - eye).to_track_quat("-Z", "Y").to_euler()
        cam.data.angle = math.radians(sh.get("fov", 70))
        near = sorted(LIGHTS, key=lambda l: (Vector((l[0][0], -l[0][2], l[0][1])) - eye).length)[:40]
        lamps = []
        for p, l, sca in near:
            o = bpy.data.objects.new("lamp", bpy.data.lights.new("lamp", "POINT"))
            sc.collection.objects.link(o)
            o.location = (p[0], -p[2], p[1])
            o.data.energy = l["brightness"] * l["range"] ** 2 * 0.6 * CONF.get("lamps", 1.0)
            o.data.color = lin(l["color"])
            lamps.append(o)
        OUT.mkdir(parents=True, exist_ok=True)
        sc.render.filepath = str(OUT / f"w{W}{'r19' if VAR else ''}_{name}.jpg")
        bpy.ops.render.render(write_still=True)
        for o in lamps:
            bpy.data.objects.remove(o)
        print("SHOT", sc.render.filepath)


for old in list(bpy.data.objects):
    bpy.data.objects.remove(old)
main()
