"""Game export of a hullpaint model: few triangles, colour in a small texture.
python3 -I tools/voxel/hand/export.py Pebblet [height_studs] [studio_payload.json]     writes media/models-v3/Pebblet/export/Pebblet.glb, Pebblet_atlas.png, stats.json
The render build merges faces per colour (thousands of quads). Here faces are merged by shape alone and every cube face becomes
one texel of an atlas, so the triangle count depends on the shape only and the colours cost nothing.
Axes follow tools/blocky/export_models.py: 1 unit = 1 stud, Y up, facing -Z, the alien's right on +X, origin at the bottom centre.
The texture is sampled nearest (in Studio: SurfaceAppearance ColorMap, ResampleMode Pixelated). No Blender needed.
Not yet: moving parts on their pivots, the face plate, the FBX; nothing is written under assets/models and nothing is uploaded."""
import sys, os, json, struct, importlib, io
import numpy as np
from PIL import Image

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
INSET = 0.02  # texels: keeps a nearest sample off the neighbouring rectangle


def shape_quads(g):
    """Exposed faces merged into rectangles per (direction, layer, part), colour ignored.
    Returns [(axis, sign, layer, a, a2, b, b2, part)] with a, b the two other axes in order."""
    solid = g.v > 0
    key = np.where(solid, g.part.astype(np.int32) + 1, 0)
    out = []
    for axis in range(3):
        for sign in (-1, 1):
            for layer in range(g.n[axis]):
                sl = [slice(None)] * 3
                sl[axis] = layer
                cur = key[tuple(sl)]
                nl = layer + sign
                if 0 <= nl < g.n[axis]:
                    sl[axis] = nl
                    cur = np.where(solid[tuple(sl)], 0, cur)
                if not cur.any():
                    continue
                done = np.zeros_like(cur, bool)
                A, B = cur.shape
                for a in range(A):
                    for b in range(B):
                        c = cur[a, b]
                        if c == 0 or done[a, b]:
                            continue
                        b2 = b
                        while b2 + 1 < B and cur[a, b2 + 1] == c and not done[a, b2 + 1]:
                            b2 += 1
                        a2 = a
                        while a2 + 1 < A and np.all(cur[a2 + 1, b:b2 + 1] == c) and not done[a2 + 1, b:b2 + 1].any():
                            a2 += 1
                        done[a:a2 + 1, b:b2 + 1] = True
                        out.append((axis, sign, layer, a, a2, b, b2, int(c) - 1))
    return out


def pack(sizes, width):
    """shelf packing with a one-texel gutter; returns positions and the height used"""
    order = sorted(range(len(sizes)), key=lambda i: -sizes[i][1])
    pos = [None] * len(sizes)
    x = y = shelf = 0
    for i in order:
        w, h = sizes[i]
        if x + w + 1 > width:
            x, y, shelf = 0, y + shelf + 1, 0
        pos[i] = (x, y)
        x += w + 1
        shelf = max(shelf, h)
    return pos, y + shelf + 1


def export(alien, height=3.0, studio=None):
    mod = importlib.import_module(alien.lower())
    g = mod.build()
    rgb = (np.array(g.rgb) * (255 if np.max(g.rgb) <= 1.0 else 1)).round().astype(np.uint8)
    qs = shape_quads(g)
    sizes = [(q[4] - q[3] + 1, q[6] - q[5] + 1) for q in qs]
    area = sum(w * h for w, h in sizes)
    width = 64
    while True:
        pos, used = pack(sizes, width)
        if used <= width:
            break
        width *= 2
    atlas = np.zeros((width, width, 3), np.uint8)
    filled = np.zeros((width, width), bool)
    solid = g.v > 0
    zs = np.nonzero(solid.any((0, 1)))[0]
    z0, tall = int(zs.min()), int(zs.max() - zs.min() + 1)
    xs, ys = np.nonzero(solid.any((1, 2)))[0], np.nonzero(solid.any((0, 2)))[0]
    cx, cy = (xs.min() + xs.max() + 1) / 2.0, (ys.min() + ys.max() + 1) / 2.0
    s = height / tall
    P, N, UV, I = [], [], [], []
    for q, (px, py) in zip(qs, pos):
        axis, sign, layer, a, a2, b, b2, part = q
        o = [k for k in range(3) if k != axis]
        d = axis * 2 + (1 if sign > 0 else 0)
        for aa in range(a, a2 + 1):
            for bb in range(b, b2 + 1):
                c = [0, 0, 0]
                c[axis], c[o[0]], c[o[1]] = layer, aa, bb
                ci = int(g.face[d][tuple(c)]) if g.face is not None else 0
                atlas[py + (bb - b), px + (aa - a)] = rgb[(ci or int(g.v[tuple(c)])) - 1]
                filled[py + (bb - b), px + (aa - a)] = True
        corners = [(a, b), (a2 + 1, b), (a2 + 1, b2 + 1), (a, b2 + 1)]
        if (sign > 0) == (axis == 1):
            corners = corners[::-1]
        base = len(P)
        nrm = [0, 0, 0]
        nrm[axis] = sign
        for (aa, bb) in corners:
            p = [0, 0, 0]
            p[axis], p[o[0]], p[o[1]] = layer + (1 if sign > 0 else 0), aa, bb
            # grid (x viewer's right, y back, z up) -> game (X alien's right, Y up, Z back): X = -x, Y = z, Z = y
            P.append((-(p[0] - cx) * s, (p[2] - z0) * s, (p[1] - cy) * s))
            N.append((-nrm[0], nrm[2], nrm[1]))
            u = px + (aa - a) + (INSET if aa == a else -INSET)
            v = py + (bb - b) + (INSET if bb == b else -INSET)
            UV.append((u / width, v / width))
        I += [base, base + 1, base + 2, base, base + 2, base + 3]
    for _ in range(2):  # gutters take their neighbours' colour, so a filtered sample at a rectangle's edge never darkens
        acc = np.zeros(atlas.shape, float); cnt = np.zeros(filled.shape, float)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            sh = np.roll(np.roll(filled, dy, 0), dx, 1)
            acc += np.roll(np.roll(atlas, dy, 0), dx, 1) * sh[..., None]; cnt += sh
        new = ~filled & (cnt > 0)
        atlas[new] = (acc[new] / cnt[new][:, None]).round().astype(np.uint8); filled |= new
    P, N, UV = np.array(P, np.float32), np.array(N, np.float32), np.array(UV, np.float32)
    I = np.array(I, np.uint32)
    buf = io.BytesIO()
    Image.fromarray(atlas).save(buf, "PNG")
    png = buf.getvalue()
    chunks, views = [], []

    def add(data, target=None):
        off = sum(len(c) for c in chunks)
        pad = (-len(data)) % 4
        chunks.append(data + b"\0" * pad)
        v = {"buffer": 0, "byteOffset": off, "byteLength": len(data)}
        if target:
            v["target"] = target
        views.append(v)
        return len(views) - 1

    vp, vn, vt, vi, vimg = add(P.tobytes(), 34962), add(N.tobytes(), 34962), add(UV.tobytes(), 34962), add(I.tobytes(), 34963), add(png)
    gltf = {
        "asset": {"version": "2.0", "generator": "tools/voxel/hand/export.py"},
        "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"name": "Body", "mesh": 0}],
        "meshes": [{"name": "Body", "primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2}, "indices": 3, "material": 0}]}],
        "materials": [{"name": "Body", "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0.0, "roughnessFactor": 0.7}}],
        "textures": [{"sampler": 0, "source": 0}], "samplers": [{"magFilter": 9728, "minFilter": 9728}],
        "images": [{"bufferView": vimg, "mimeType": "image/png", "name": alien + "_atlas"}],
        "accessors": [
            {"bufferView": vp, "componentType": 5126, "count": len(P), "type": "VEC3", "min": P.min(0).tolist(), "max": P.max(0).tolist()},
            {"bufferView": vn, "componentType": 5126, "count": len(N), "type": "VEC3"},
            {"bufferView": vt, "componentType": 5126, "count": len(UV), "type": "VEC2"},
            {"bufferView": vi, "componentType": 5125, "count": len(I), "type": "SCALAR"}],
        "bufferViews": views, "buffers": [{"byteLength": sum(len(c) for c in chunks)}],
    }
    js = json.dumps(gltf, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    binc = b"".join(chunks)
    out = os.path.join("media", "models-v3", alien, "export")
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, alien + ".glb"), "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, 12 + 8 + len(js) + 8 + len(binc)))
        f.write(struct.pack("<I4s", len(js), b"JSON") + js)
        f.write(struct.pack("<I4s", len(binc), b"BIN\0") + binc)
    Image.fromarray(atlas).save(os.path.join(out, alien + "_atlas.png"))
    if studio:  # a payload tools/studio/build_export_test.luau builds in the open place as an EditableMesh (no upload)
        rows = used + 2
        json.dump({"meta": {"z0": z0, "tall": tall, "cx": float(cx), "cy": float(cy), "used": rows, "width": width, "height": height},
                   "quads": ",".join(str(v) for q, (px, py) in zip(qs, pos) for v in (*q[:7], px, py)),
                   "hex": atlas[:rows].tobytes().hex()}, open(studio, "w"))
    stats = {"alien": alien, "triangles": len(I) // 3, "quads": len(qs), "atlas": [width, width], "texels_used": area,
             "height_studs": height, "cube_studs": round(s, 5), "size_studs": [round(float(x), 3) for x in (P.max(0) - P.min(0))]}
    json.dump(stats, open(os.path.join(out, "stats.json"), "w"), indent=1)
    return stats


if __name__ == "__main__":
    print(json.dumps(export(sys.argv[1], float(sys.argv[2]) if len(sys.argv) > 2 else 3.0, sys.argv[3] if len(sys.argv) > 3 else None)))
