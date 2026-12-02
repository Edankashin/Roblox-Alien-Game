#!/usr/bin/env python3
"""Assemble one species' voxel parts (tools/voxel/vox.py) into a game-ready GLB, then render the views the three checkers measure.

    $BPY tools/voxel/assemble.py --work <dir>          # <dir>/parts/*.json in, <dir>/out/ written

What it writes under <dir>/out/:
  <Id>.glb            Body (every static part merged), Glow (static glow cells, Neon), one object per mover with its origin on its pivot;
                      Y up, facing -Z, origin at the bottom centre of the bounds (the contract of assets/models/README.md)
  <Id>_atlas.png      the palette atlas (8 x 8 px a colour, nearest filtering: Pixelated in Studio)
  flat_<view>.png     Workbench, flat shading, Standard view transform, transparent background: the exact cell colours, for the colour and
                      silhouette checks. Views: front, back, right, left, top, tq (three-quarter front-right, orthographic)
  lit_tq.png          Cycles, a lit three-quarter view for people
  report.json         height and bounds (studs), per part: cells, bounds, triangles, pivot after the origin move; colour use counts;
                      total triangles. The size checker reads the part bounds; the colour checker the counts.

<dir>/spec.json (optional): {"id": "Zapfinch", "views": {...}}. --id overrides. Nothing is written outside <dir>.
Faces are greedy-merged per part and colour (one quad per same-colour rectangle), so a model of thousands of cells stays in the
low thousands of triangles. Faces between cells of the same part are culled; for the static Body, cells of every static part occlude.
"""
from __future__ import annotations

import argparse
import json
import math
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import vox  # noqa: E402
from vox import Part  # noqa: E402

CELL = vox.CELL  # replaced by spec.json "cell" in main()

DIRS = [(0, 1), (0, -1), (1, 1), (1, -1), (2, 1), (2, -1)]  # (axis, sign) in creature cell space
BLOCK = 8  # atlas pixels a colour


def to_bl(v):
    """Creature space (x right, y up, z back; faces -Z) to Blender (faces -Y, Z up): a proper rotation (as blocky_build.to_bl)."""
    return Vector((-v[0], v[2], v[1]))


def srgb_to_lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def hex_rgb(h):
    return tuple(int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))


def greedy_quads(cells: dict, occluders: set):
    """Exposed faces of `cells` (keys (x, y, z) -> hex) as merged rectangles: yields (axis, sign, slice, u0, v0, u1, v1, colour) in cells."""
    for axis, sign in DIRS:
        ua, va = [a for a in range(3) if a != axis]
        slices: dict[int, dict] = {}
        for key, colour in cells.items():
            n = list(key)
            n[axis] += sign
            if tuple(n) in occluders:
                continue
            s = key[axis] + (1 if sign > 0 else 0)
            slices.setdefault(s, {})[(key[ua], key[va])] = colour
        for s, grid in slices.items():
            done = set()
            for (u, v) in sorted(grid):
                if (u, v) in done:
                    continue
                c = grid[(u, v)]
                u1 = u
                while (u1 + 1, v) in grid and grid[(u1 + 1, v)] == c and (u1 + 1, v) not in done:
                    u1 += 1
                v1 = v
                while all((uu, v1 + 1) in grid and grid[(uu, v1 + 1)] == c and (uu, v1 + 1) not in done for uu in range(u, u1 + 1)):
                    v1 += 1
                for uu in range(u, u1 + 1):
                    for vv in range(v, v1 + 1):
                        done.add((uu, vv))
                yield axis, sign, s, u, v, u1 + 1, v1 + 1, c


def build_mesh(name, cells, occluders, palette_index, n_colours, origin_cells, pivot_studs):
    """A Blender object from cells; vertices relative to the pivot (studs), the object placed at the pivot."""
    verts, faces, uvs = [], [], []
    piv = to_bl(pivot_studs)
    tris = 0
    for axis, sign, s, u0, v0, u1, v1, colour in greedy_quads(cells, occluders):
        ua, va = [a for a in range(3) if a != axis]
        corners = []
        for (u, v) in ((u0, v0), (u1, v0), (u1, v1), (u0, v1)):
            p = [0.0, 0.0, 0.0]
            p[axis], p[ua], p[va] = s, u, v
            p = [(p[i] - origin_cells[i]) * CELL for i in range(3)]
            corners.append(to_bl(p) - piv)
        normal_c = [0.0, 0.0, 0.0]
        normal_c[axis] = sign
        want = to_bl(normal_c)
        got = (corners[1] - corners[0]).cross(corners[2] - corners[0])
        if got.dot(want) < 0:
            corners.reverse()
        base = len(verts)
        verts.extend(corners)
        faces.append((base, base + 1, base + 2, base + 3))
        k = palette_index[colour]
        cu = ((k % 16) * BLOCK + BLOCK / 2) / (16 * BLOCK)
        rows = (n_colours + 15) // 16
        cv = 1.0 - ((k // 16) * BLOCK + BLOCK / 2) / (rows * BLOCK)
        uvs.extend([(cu, cv)] * 4)
        tris += 2
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata([tuple(v) for v in verts], [], faces)
    uv = mesh.uv_layers.new(name="UVMap")
    for i, loop in enumerate(mesh.loops):
        uv.data[i].uv = uvs[loop.vertex_index]
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    obj.location = piv
    bpy.context.scene.collection.objects.link(obj)
    return obj, tris


def atlas_image(palette, path):
    rows = (len(palette) + 15) // 16
    w, h = 16 * BLOCK, rows * BLOCK
    img = bpy.data.images.new("atlas", w, h, alpha=True)
    px = [0.0] * (w * h * 4)
    for k, colour in enumerate(palette):
        r, g, b = hex_rgb(colour)
        cx, cy = (k % 16) * BLOCK, (rows - 1 - k // 16) * BLOCK
        for y in range(cy, cy + BLOCK):
            for x in range(cx, cx + BLOCK):
                i = (y * w + x) * 4
                px[i:i + 4] = [r, g, b, 1.0]
    img.pixels = px
    img.filepath_raw = str(path)
    img.file_format = "PNG"
    img.save()
    img.colorspace_settings.name = "sRGB"
    return img


def material(name, img, emission=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = img
    tex.interpolation = "Closest"
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.55
    if emission > 0:
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = emission
    nt.nodes.active = tex
    return m


def flat_material(img):
    """Unlit: the atlas colour straight out as emission (Cycles, Standard view transform), so a pixel is the cell's exact hex."""
    m = bpy.data.materials.new("Flat")
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = img
    tex.interpolation = "Closest"
    em = nt.nodes.new("ShaderNodeEmission")
    outn = nt.nodes.new("ShaderNodeOutputMaterial")
    nt.links.new(tex.outputs["Color"], em.inputs["Color"])
    nt.links.new(em.outputs["Emission"], outn.inputs["Surface"])
    return m


def frame_camera(name, direction, up, bounds_bl, ortho=True, pad=1.12):
    lo, hi = bounds_bl
    centre = (lo + hi) / 2
    size = (hi - lo).length
    cam_data = bpy.data.cameras.new(name)
    cam = bpy.data.objects.new(name, cam_data)
    bpy.context.scene.collection.objects.link(cam)
    d = Vector(direction).normalized()
    cam.location = centre + d * size * 3
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    cam_data.type = "ORTHO" if ortho else "PERSP"
    # fit: the bounding box corners projected on the camera plane
    right = Vector(up).cross(-d).normalized() if abs(Vector(up).dot(d)) < 0.99 else Vector((1, 0, 0))
    upv = (-d).cross(right).normalized() * -1
    xs, ys = [], []
    for cx in (lo.x, hi.x):
        for cy in (lo.y, hi.y):
            for cz in (lo.z, hi.z):
                p = Vector((cx, cy, cz)) - centre
                xs.append(p.dot(right))
                ys.append(p.dot(upv))
    cam_data.ortho_scale = max(max(xs) - min(xs), max(ys) - min(ys)) * pad
    cam_data.clip_end = size * 10
    return cam


def render(path, cam, engine, size, samples=32, transform="Standard"):
    sc = bpy.context.scene
    sc.camera = cam
    sc.render.engine = engine
    sc.render.resolution_x = sc.render.resolution_y = size
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.view_settings.view_transform = transform
    sc.view_settings.look = "None"
    if engine == "CYCLES":
        sc.cycles.samples = samples
        sc.cycles.device = "CPU"
    sc.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
    ap = argparse.ArgumentParser()
    ap.add_argument("--work", required=True)
    ap.add_argument("--id", default=None)
    ap.add_argument("--size", type=int, default=768)
    ap.add_argument("--samples", type=int, default=32)
    ap.add_argument("--skip-lit", action="store_true")
    args = ap.parse_args(argv)
    work = pathlib.Path(args.work)
    spec = json.loads((work / "spec.json").read_text()) if (work / "spec.json").exists() else {}
    sid = args.id or spec.get("id") or work.name
    global CELL
    CELL = float(spec.get("cell", vox.CELL))
    out = work / "out"
    out.mkdir(parents=True, exist_ok=True)
    parts = [Part.load(p) for p in sorted((work / "parts").glob("*.json"))]
    place = spec.get("place", {})
    for p in parts:
        d = place.get(p.name)
        if d:
            dx, dy, dz = (int(round(v)) for v in d)
            p.cells = {(x + dx, y + dy, z + dz): c for (x, y, z), c in p.cells.items()}
            if p.pivot:
                p.pivot = (p.pivot[0] + dx, p.pivot[1] + dy, p.pivot[2] + dz)
    if not parts:
        print("no parts in %s" % (work / "parts"))
        return 1

    bpy.ops.wm.read_factory_settings(use_empty=True)
    # overall bounds in cells, then the origin: bottom centre
    allk = [k for p in parts for k in p.cells]
    xs, ys, zs = zip(*allk)
    origin = ((min(xs) + max(xs) + 1) / 2, min(ys), (min(zs) + max(zs) + 1) / 2)
    palette = sorted({c for p in parts for c in p.cells.values()})
    index = {c: i for i, c in enumerate(palette)}
    img = atlas_image(palette, out / ("%s_atlas.png" % sid))
    mat = material("Cells", img)
    mat_glow = material("Glow", img, emission=1.5)

    static_cells, glow_cells = {}, {}
    for p in parts:
        if p.mover:
            continue
        for k, c in p.cells.items():
            (glow_cells if c in p.glow else static_cells)[k] = c
    occ_static = set(static_cells) | set(glow_cells)
    report = {"id": sid, "cell": CELL, "parts": {}, "colours": {}}
    objs = []

    def add(name, cells, occ, pivot_cells=None):
        if not cells:
            return None
        if pivot_cells is None:
            pk = list(zip(*cells))
            pivot_cells = ((min(pk[0]) + max(pk[0]) + 1) / 2, min(pk[1]), (min(pk[2]) + max(pk[2]) + 1) / 2)
        pivot_studs = [(pivot_cells[i] - origin[i]) * CELL for i in range(3)]
        obj, tris = build_mesh(name, cells, occ, index, len(palette), origin, pivot_studs)
        obj.data.materials.append(mat_glow if name == "Glow" else mat)
        objs.append(obj)
        ks = list(zip(*cells))
        report["parts"][name] = {"cells": len(cells), "triangles": tris, "pivot": [round(v, 4) for v in pivot_studs],
                                 "bounds": [[round((min(ks[i]) - origin[i]) * CELL, 4) for i in range(3)],
                                            [round((max(ks[i]) + 1 - origin[i]) * CELL, 4) for i in range(3)]]}
        return obj

    add("Body", static_cells, occ_static, pivot_cells=origin)
    add("Glow", glow_cells, occ_static, pivot_cells=origin)
    for p in parts:
        if p.mover:
            pc = tuple(p.pivot) if p.pivot else None
            add(p.name, p.cells, set(p.cells), pivot_cells=pc)
    # per static part bounds too (the size checker measures every part, merged or not)
    for p in parts:
        if not p.mover and p.cells:
            ks = list(zip(*p.cells))
            report["parts"].setdefault("static:" + p.name, {"cells": len(p.cells),
                                       "bounds": [[round((min(ks[i]) - origin[i]) * CELL, 4) for i in range(3)],
                                                  [round((max(ks[i]) + 1 - origin[i]) * CELL, 4) for i in range(3)]]})
    for p in parts:
        for c in p.cells.values():
            report["colours"][c] = report["colours"].get(c, 0) + 1
    report["height"] = round((max(ys) + 1 - min(ys)) * CELL, 4)
    report["size"] = [round((max(xs) + 1 - min(xs)) * CELL, 4), report["height"], round((max(zs) + 1 - min(zs)) * CELL, 4)]
    report["triangles"] = sum(v.get("triangles", 0) for v in report["parts"].values())
    report["cells"] = len(set(allk))

    bpy.ops.object.select_all(action="DESELECT")
    kwargs = dict(filepath=str(out / ("%s.glb" % sid)), export_format="GLB", use_selection=False, export_yup=True, export_apply=True)
    bpy.ops.export_scene.gltf(**kwargs)

    # renders
    pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    views = {"front": (0, -1, 0), "back": (0, 1, 0), "right": (-1, 0, 0), "left": (1, 0, 0), "top": (0, 0, 1),
             "tq": (-math.sin(math.radians(35)), -math.cos(math.radians(35)), math.tan(math.radians(20)))}
    # spec.json "views" adds or overrides views (Blender directions from the model to the camera: -Y is the creature's front, +X its
    # left); "lit" lists the views also rendered lit (default ["tq"]), so a reference's own camera angle can be matched
    views.update({k: tuple(v) for k, v in spec.get("views", {}).items()})
    report["views"] = views
    flat = flat_material(img)
    keep = {o.name: o.data.materials[0] for o in objs}
    for o in objs:
        o.data.materials[0] = flat
    sc = bpy.context.scene
    for name, d in views.items():
        cam = frame_camera("cam_" + name, d, (0, 1, 0) if name == "top" else (0, 0, 1), (lo, hi))
        sc.cycles.use_denoising = False
        sc.cycles.max_bounces = 0
        render(out / ("flat_%s.png" % name), cam, "CYCLES", args.size, samples=4)
    sc.cycles.max_bounces = 8
    for o in objs:
        o.data.materials[0] = keep[o.name]
    if not args.skip_lit:
        world = bpy.data.worlds.new("W")
        world.use_nodes = True
        world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.85, 0.9, 1.0, 1.0)
        world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.9
        bpy.context.scene.world = world
        sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
        sun.data.energy = 3.2
        sun.rotation_euler = (math.radians(50), 0, math.radians(150))
        bpy.context.scene.collection.objects.link(sun)
        for lv in spec.get("lit", ["tq"]):
            cam = frame_camera("cam_lit_" + lv, views[lv], (0, 0, 1), (lo, hi), ortho=False)
            cam.data.lens = 50
            cam.location = (lo + hi) / 2 + Vector(views[lv]).normalized() * (hi - lo).length * 1.5
            render(out / ("lit_%s.png" % lv), cam, "CYCLES", 1024, args.samples, transform="Standard")
    from bpy_extras.object_utils import world_to_camera_view
    sc = bpy.context.scene
    report["projected"] = {}
    for vname in views:
        cam = bpy.data.objects.get("cam_" + vname)
        if cam is None:
            continue
        sc.camera = cam
        boxes = {}
        for p in parts:
            ks = list(zip(*p.cells))
            pts = []
            for cx in (min(ks[0]), max(ks[0]) + 1):
                for cy in (min(ks[1]), max(ks[1]) + 1):
                    for cz in (min(ks[2]), max(ks[2]) + 1):
                        v = to_bl([(cx - origin[0]) * CELL, (cy - origin[1]) * CELL, (cz - origin[2]) * CELL])
                        q = world_to_camera_view(sc, cam, v)
                        pts.append((q.x, 1 - q.y))
            xs2, ys2 = zip(*pts)
            boxes[p.name] = [min(xs2), min(ys2), max(xs2), max(ys2)]
        allb = list(boxes.values())
        X0, Y0 = min(b[0] for b in allb), min(b[1] for b in allb)
        X1, Y1 = max(b[2] for b in allb), max(b[3] for b in allb)
        report["projected"][vname] = {n: [round((b[0] - X0) / (Y1 - Y0), 3), round((b[1] - Y0) / (Y1 - Y0), 3),
                                          round((b[2] - X0) / (Y1 - Y0), 3), round((b[3] - Y0) / (Y1 - Y0), 3)]
                                      for n, b in boxes.items()}
        report["projected"][vname]["_whole"] = [0, 0, round((X1 - X0) / (Y1 - Y0), 3), 1.0]
    (out / "report.json").write_text(json.dumps(report, indent=1))
    print("%s: %d cells, %d triangles, height %.3f studs, %d colours -> %s" % (sid, report["cells"], report["triangles"], report["height"],
                                                                              len(palette), out))
    return 0


if __name__ == "__main__":
    sys.exit(main())
