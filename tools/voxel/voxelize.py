#!/usr/bin/env python3
"""Turn a textured mesh (a photo-to-3D result, or any GLB) into block-cell voxel parts in the repo's palette.

    $BPY tools/voxel/voxelize.py MESH.glb WORK_DIR [--height-cells 54] [--cell 0.0625] [--palette spec.json] [--yaw DEG]
                                 [--split spec.json]

1. Imports the mesh, joins it, turns it by --yaw degrees about up (so its front faces Blender -Y, the creature's -Z), scales it so it is
   --height-cells cells tall, and puts its bottom centre on the origin.
2. Fills every cell whose centre is inside the mesh (ray parity along +X with a BVH), plus every cell the surface passes through, so thin
   feathers and plates survive.
3. Colours each surface cell from the mesh's texture at the nearest surface point (UV lookup in its base-colour image, or the material's
   colour), then snaps it to the nearest palette colour in CIE Lab (the palette of spec.json, so only approved hexes appear). Inside cells
   take the colour of the nearest surface cell.
4. Writes WORK_DIR/parts/*.json for tools/voxel/assemble.py. With --split, spec.json's "split" boxes ({part: {"box": [x0,y0,z0,x1,y1,z1],
   "mover": bool, "pivot": [x,y,z]}}, cells, first match wins) cut the cells into the named moving parts; the rest is "body".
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
from mathutils import Matrix, Vector  # noqa: E402
from mathutils.bvhtree import BVHTree  # noqa: E402

from vox import Part  # noqa: E402


def lab(hexcol):
    r, g, b = (int(hexcol[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return lab_rgb(r, g, b)


def lab_rgb(r, g, b):
    def lin(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = lin(r), lin(g), lin(b)
    x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
    y = 0.2126 * r + 0.7152 * g + 0.0722 * b
    z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
    f = [t ** (1 / 3) if t > 0.008856 else 7.787 * t + 16 / 116 for t in (x, y, z)]
    return (116 * f[1] - 16, 500 * (f[0] - f[1]), 200 * (f[1] - f[2]))


def nearest(palette_lab, rgb):
    L = lab_rgb(*rgb)
    return min(palette_lab, key=lambda kv: sum((a - b) ** 2 for a, b in zip(kv[1], L)))[0]


def base_image(mat):
    if not mat or not mat.use_nodes:
        return None, (mat.diffuse_color[:3] if mat else (0.8, 0.8, 0.8))
    bsdf = next((n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
    if bsdf:
        inp = bsdf.inputs["Base Color"]
        if inp.is_linked and inp.links[0].from_node.type == "TEX_IMAGE":
            return inp.links[0].from_node.image, None
        return None, tuple(inp.default_value[:3])
    return None, (0.8, 0.8, 0.8)


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
    ap = argparse.ArgumentParser()
    ap.add_argument("mesh")
    ap.add_argument("work")
    ap.add_argument("--height-cells", type=int, default=54)
    ap.add_argument("--palette", default=None)
    ap.add_argument("--yaw", type=float, default=0.0)
    ap.add_argument("--split", default=None)
    ap.add_argument("--eye-box", default=None, help="x0,y0,z0,x1,y1,z1 in cells: the only place eye colours may appear")
    ap.add_argument("--eye-keys", default="eye_green,pupil,eye_white,lash,blush", help="palette keys kept for the eye box")
    ap.add_argument("--lift", type=float, default=1.3, help="brightness lift for baked shading before snapping (1 = none)")
    a = ap.parse_args(argv)
    work = pathlib.Path(a.work)
    spec = json.loads(pathlib.Path(a.palette or a.split).read_text()) if (a.palette or a.split) else {}
    pal = spec.get("palette", {}) or {"white": "FFFFFF"}
    palette = list(pal.values())
    palette_lab = [(h, lab(h)) for h in palette]
    eye_keys = set(a.eye_keys.split(","))
    body_lab = [(h, lab(h)) for k, h in pal.items() if k not in eye_keys] or palette_lab
    eye_box = [int(v) for v in a.eye_box.split(",")] if a.eye_box else None
    import colorsys

    def snap(key, rgb):
        """Generated textures bake shading in: lift the brightness, then snap by family (saturated colours by hue, greys to the
        whites); eye colours only inside the eye box."""
        in_eye = eye_box is not None and all(eye_box[i] <= key[i] <= eye_box[i + 3] for i in range(3))
        if in_eye:
            return nearest(palette_lab, rgb)
        h, sat, v = colorsys.rgb_to_hsv(*[min(1.0, max(0.0, c)) for c in rgb])
        v = min(1.0, v * a.lift)
        cand = body_lab
        if sat < 0.22:
            cand = [kv for kv in body_lab if colorsys.rgb_to_hsv(*[int(kv[0][i:i + 2], 16) / 255 for i in (0, 2, 4)])[1] < 0.3] or body_lab
            sat = min(sat, 0.15)
        return nearest(cand, colorsys.hsv_to_rgb(h, sat, v))

    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(a.mesh))
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    # one evaluated, world-space mesh
    deps = bpy.context.evaluated_depsgraph_get()
    verts, polys, poly_mat, poly_uv, mats = [], [], [], [], []
    for o in meshes:
        ev = o.evaluated_get(deps)
        me = ev.to_mesh()
        mw = o.matrix_world
        base = len(verts)
        verts.extend(mw @ v.co for v in me.vertices)
        uvl = me.uv_layers.active
        for p in me.polygons:
            polys.append([base + i for i in p.vertices])
            poly_mat.append(o.material_slots[p.material_index].material if o.material_slots else None)
            poly_uv.append([tuple(uvl.data[li].uv) for li in p.loop_indices] if uvl else None)
        ev.to_mesh_clear()
    rot = Matrix.Rotation(math.radians(a.yaw), 4, "Z")
    verts = [rot @ v for v in verts]
    lo = Vector((min(v.x for v in verts), min(v.y for v in verts), min(v.z for v in verts)))
    hi = Vector((max(v.x for v in verts), max(v.y for v in verts), max(v.z for v in verts)))
    s = a.height_cells / (hi.z - lo.z)  # Blender units to cells
    centre = Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z))
    verts = [(v - centre) * s for v in verts]
    bvh = BVHTree.FromPolygons([tuple(v) for v in verts], polys)

    images = {}

    def colour_at(loc, idx):
        mat = poly_mat[idx]
        img, flat = base_image(mat)
        if img is None:
            return flat
        uvs = poly_uv[idx]
        if uvs is None:
            return (0.8, 0.8, 0.8)
        # barycentric on the polygon's first triangle fan that contains the point
        pv = [verts[i] for i in polys[idx]]
        best = None
        for k in range(1, len(pv) - 1):
            a0, b0, c0 = pv[0], pv[k], pv[k + 1]
            v0, v1, v2 = b0 - a0, c0 - a0, loc - a0
            d00, d01, d11, d20, d21 = v0.dot(v0), v0.dot(v1), v1.dot(v1), v2.dot(v0), v2.dot(v1)
            den = d00 * d11 - d01 * d01 or 1e-12
            vv = (d11 * d20 - d01 * d21) / den
            ww = (d00 * d21 - d01 * d20) / den
            uu = 1 - vv - ww
            err = max(0, -uu) + max(0, -vv) + max(0, -ww)
            if best is None or err < best[0]:
                best = (err, uu, vv, ww, k)
        _, uu, vv, ww, k = best
        u = uu * uvs[0][0] + vv * uvs[k][0] + ww * uvs[k + 1][0]
        v = uu * uvs[0][1] + vv * uvs[k][1] + ww * uvs[k + 1][1]
        if img.name not in images:
            images[img.name] = (img.size[0], img.size[1], list(img.pixels))
        w, h, px = images[img.name]
        x = int((u % 1.0) * (w - 1))
        y = int((v % 1.0) * (h - 1))
        i = (y * w + x) * 4
        lin = px[i:i + 3]
        return tuple(c ** (1 / 2.2) for c in lin)  # image pixels come linear in bpy; approximately back to sRGB

    xs = [v.x for v in verts]
    ys = [v.y for v in verts]
    x0, x1 = math.floor(min(xs)) - 1, math.ceil(max(xs)) + 1
    y0, y1 = math.floor(min(ys)) - 1, math.ceil(max(ys)) + 1
    H = a.height_cells
    cells = {}
    surface = {}
    for bx in range(x0, x1):
        for by in range(y0, y1):
            for bz in range(0, H + 1):
                p = Vector((bx + 0.5, by + 0.5, bz + 0.5))
                hit = bvh.find_nearest(p, 0.75)  # the surface passes through this cell
                inside = False
                if hit[0] is None:
                    # ray parity along +X
                    n, q = 0, p.copy()
                    while True:
                        r = bvh.ray_cast(q, Vector((1, 0, 0)))
                        if r[0] is None:
                            break
                        n += 1
                        q = r[0] + Vector((1e-4, 0, 0))
                        if n > 64:
                            break
                    inside = n % 2 == 1
                # creature space: x = -Blender x, y = Blender z, z = Blender y
                key = (-bx - 1, bz, by)
                if hit[0] is not None:
                    surface[key] = snap(key, colour_at(hit[0], hit[2]))
                elif inside:
                    cells[key] = None
    for k, c in surface.items():
        cells[k] = c
    sk = list(surface)
    for k in [k for k, c in cells.items() if c is None]:
        n = min(sk, key=lambda q: (q[0] - k[0]) ** 2 + (q[1] - k[1]) ** 2 + (q[2] - k[2]) ** 2)
        cells[k] = surface[n]

    split = spec.get("split", {}) if a.split else {}
    parts = {"body": Part("body")}
    for name, d in split.items():
        parts[name] = Part(name, mover=d.get("mover", False), pivot=tuple(d["pivot"]) if d.get("pivot") else None)
    for k, c in cells.items():
        dest = "body"
        for name, d in split.items():
            bx0, by0, bz0, bx1, by1, bz1 = d["box"]
            if bx0 <= k[0] <= bx1 and by0 <= k[1] <= by1 and bz0 <= k[2] <= bz1:
                dest = name
                break
        parts[dest].cells[k] = c
    (work / "parts").mkdir(parents=True, exist_ok=True)
    for p in parts.values():
        if p.cells:
            p.save(work / "parts" / (p.name + ".json"))
    print("voxelized: %d cells (%d surface), palette of %d" % (len(cells), len(surface), len(palette)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
