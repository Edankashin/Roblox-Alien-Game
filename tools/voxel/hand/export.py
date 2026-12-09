"""Game export of a hullpaint model: few triangles, colour in a small texture.
python3 -I tools/voxel/hand/export.py Pebblet [height_studs] [studio_payload.json]     writes media/models-v3/Pebblet/export/Pebblet.glb, Pebblet_atlas.png, stats.json
The render build merges faces per colour (thousands of quads). Here faces are merged by shape alone and every cube face becomes
one texel of an atlas, so the triangle count depends on the shape only and the colours cost nothing.
Axes follow tools/blocky/export_models.py: 1 unit = 1 stud, Y up, facing -Z, the alien's right on +X, origin at the bottom centre.
The texture is sampled nearest (in Studio: SurfaceAppearance ColorMap, ResampleMode Pixelated). No Blender needed.
Moving parts (recipe PARTS) are their own meshes with the node on the pivot. Not yet: the face plate, the FBX; nothing is written under assets/models and nothing is uploaded."""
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
                    cur = np.where(key[tuple(sl)] == cur, 0, cur)  # hidden only by a cube of the same part, so a part that moves away leaves no hole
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


NEAR_REACH, NEAR_MAX = 3, 64  # adopt_islands: how far (cubes) and how big (cubes) a loose body piece may be to join a moving part it does not touch


def adopt_islands(g):
    # Body cubes that hang only on a moving part (the tip of a tail past the recipe's box, a drip under a wing, the underside of
    # a fist) are cut off from the body once the part is its own mesh, and stayed behind in the air when the part moved (motion
    # review 2026-12-09: slivers under Atlas's fists, Gloomoth's drips). Each such island joins the moving part it touches most.
    # Islands touching no moving part are meant to float and stay with the body; the face plate takes nothing.
    if len(g.parts) > 2:
        from scipy import ndimage as ndi
        part = g.part.copy()
        lab, n = ndi.label((part == 1) & (g.v > 0))
        movers = [pi for pi, pn in enumerate(g.parts) if pi > 1 and pn != "FacePlate"]
        plate = list(g.parts).index("FacePlate") if "FacePlate" in list(g.parts) else -1
        if n > 1:
            sizes = ndi.sum(lab > 0, lab, range(1, n + 1))
            main = 1 + int(np.argmax(sizes))
            for c, sl in enumerate(ndi.find_objects(lab), 1):
                if c == main:
                    continue
                sl = tuple(slice(max(0, k.start - 1), k.stop + 1) for k in sl)
                m = lab[sl] == c
                nb = part[sl][ndi.binary_dilation(m) & ~m]
                nb = nb[np.isin(nb, movers)]
                if len(nb):
                    part[sl][m] = np.bincount(nb).argmax()
                elif m.sum() <= NEAR_MAX:
                    # A small loose piece within NEAR_REACH cubes of a moving part, not touching it (the yellow rod beside
                    # Wisplet's left wisp, which stood still in the air while the wisp bobbed; seen on the motion sheet
                    # 2026-12-09), goes with the nearest such part. Larger loose pieces and farther ones stay with the body.
                    r = NEAR_REACH + 1
                    big = tuple(slice(max(0, k.start - r), k.stop + r) for k in sl)
                    mm = lab[big] == c
                    near = part[big][ndi.binary_dilation(mm, iterations=NEAR_REACH) & ~mm]
                    near = near[np.isin(near, movers)]
                    if len(near):
                        part[big][mm] = np.bincount(near).argmax()
        # The other way round: a crumb of a moving part that sits apart from the rest of it (under 3% of the part's main piece)
        # and against the body or another part was swept in by the recipe's box (the edge of Atlas's feet was labelled arm and
        # swung out with the fists). It joins what it touches. Bigger separate pieces (each tail, each quill) are meant.
        for pi in movers:
            m = part == pi
            lab2, n2 = ndi.label(m)
            if n2 < 2:
                continue
            sizes2 = ndi.sum(m, lab2, range(1, n2 + 1))
            for c, sl in enumerate(ndi.find_objects(lab2), 1):
                if sizes2[c - 1] >= 0.03 * sizes2.max():
                    continue
                sl = tuple(slice(max(0, k.start - 1), k.stop + 1) for k in sl)
                mm = lab2[sl] == c
                # a crumb that touches its own part by an edge or a corner is a tuft of that part and stays (review 2026-12-09)
                if (part[sl][ndi.binary_dilation(mm, structure=np.ones((3, 3, 3), bool)) & ~mm] == pi).any():
                    continue
                nb = part[sl][ndi.binary_dilation(mm) & ~mm]
                nb = nb[(nb > 0) & (nb != pi) & (nb != plate)]
                if len(nb):
                    part[sl][mm] = np.bincount(nb).argmax()
        g.part = part


def export(alien, height=3.0, studio=None):
    mod = importlib.import_module(alien.lower())
    g = mod.build()
    adopt_islands(g)
    rgb = (np.array(g.rgb) * (255 if np.max(g.rgb) <= 1.0 else 1)).round().astype(np.uint8)
    qs = shape_quads(g)
    fine, K = {}, 1  # recipe FINE: board pixels per cube face (hullpaint saved a K x K patch for every face that shows a board cell)
    gz = np.load(os.path.join(here, alien.lower(), "grid.npz"), allow_pickle=True)
    if "fine_idx" in gz.files:
        K = int(gz["fine_px"].shape[1])
        fine = {tuple(int(x) for x in ix): px for ix, px in zip(gz["fine_idx"], gz["fine_px"])}
    while True:
        sizes = [((q[4] - q[3] + 1) * K, (q[6] - q[5] + 1) * K) for q in qs]
        width = 64
        while True:
            pos, used = pack(sizes, width)
            if used <= width:
                break
            width *= 2
        if width <= 1024 or K == 1:
            break
        K //= 2  # the texture must stay within 1024: halve the detail
        fine = {ix: px[::2, ::2] for ix, px in fine.items()}
    area = sum(w * h for w, h in sizes)
    atlas = np.zeros((width, width, 3), np.uint8)
    filled = np.zeros((width, width), bool)
    solid = g.v > 0
    zs = np.nonzero(solid.any((0, 1)))[0]
    z0, tall = int(zs.min()), int(zs.max() - zs.min() + 1)
    xs, ys = np.nonzero(solid.any((1, 2)))[0], np.nonzero(solid.any((0, 2)))[0]
    cx, cy = (xs.min() + xs.max() + 1) / 2.0, (ys.min() + ys.max() + 1) / 2.0
    s = height / tall
    names = [("Body" if pn == "body" else pn) for pn in g.parts]
    pivmode = {}
    pj = os.path.join(here, alien.lower(), "pivots.json")
    if os.path.exists(pj):
        pivmode = json.load(open(pj))
    to_game = lambda p: (-(p[0] - cx) * s, (p[2] - z0) * s, (p[1] - cy) * s)  # grid (x viewer's right, y back, z up) -> game (X alien's right, Y up, Z back)
    pivot = {}
    for pi, pn in enumerate(g.parts):
        if pi < 2:
            pivot[pi] = (0.0, 0.0, 0.0); continue
        xs_, ys_, zs_ = np.nonzero(g.part == pi)
        mode = pivmode.get(pn, "top")
        zc = zs_.max() + 1 if mode == "top" else zs_.min() if mode == "bottom" else (zs_.min() + zs_.max() + 1) / 2.0
        xc = (xs_.min() + xs_.max() + 1) / 2.0
        if mode == "inner":  # a wing, arm or claw that reaches sideways: hinge at its edge nearest the body's centre line, mid height,
            # so a flare turns it about the shoulder (the bounding-box centre made the root swing off the body; motion review 2026-12-09)
            xc = xs_.max() + 1 if xc < cx else xs_.min()
        pivot[pi] = to_game((xc, (ys_.min() + ys_.max() + 1) / 2.0, zc))
    geo = {pi: ([], [], [], []) for pi in range(1, len(g.parts))}
    for q, (px, py) in zip(qs, pos):
        axis, sign, layer, a, a2, b, b2, part = q
        o = [k for k in range(3) if k != axis]
        d = axis * 2 + (1 if sign > 0 else 0)
        for aa in range(a, a2 + 1):
            for bb in range(b, b2 + 1):
                c = [0, 0, 0]
                c[axis], c[o[0]], c[o[1]] = layer, aa, bb
                ci = int(g.face[d][tuple(c)]) if g.face is not None else 0
                y0, x0 = py + (bb - b) * K, px + (aa - a) * K
                patch = fine.get((d,) + tuple(c))
                atlas[y0:y0 + K, x0:x0 + K] = patch if patch is not None else rgb[(ci or int(g.v[tuple(c)])) - 1]
                filled[y0:y0 + K, x0:x0 + K] = True
        corners = [(a, b), (a2 + 1, b), (a2 + 1, b2 + 1), (a, b2 + 1)]
        if (sign > 0) == (axis == 1):
            corners = corners[::-1]
        P, N, UV, I = geo[part]
        base = len(P)
        nrm = [0, 0, 0]
        nrm[axis] = sign
        pv = pivot[part]
        for (aa, bb) in corners:
            p = [0, 0, 0]
            p[axis], p[o[0]], p[o[1]] = layer + (1 if sign > 0 else 0), aa, bb
            w = to_game(p)
            P.append((w[0] - pv[0], w[1] - pv[1], w[2] - pv[2]))
            N.append((-nrm[0], nrm[2], nrm[1]))
            u = px + (aa - a) * K + (INSET if aa == a else -INSET)
            v = py + (bb - b) * K + (INSET if bb == b else -INSET)
            UV.append((u / width, v / width))
        I += [base, base + 1, base + 2, base, base + 2, base + 3]
    for _ in range(2):  # gutters take their neighbours' colour, so a filtered sample at a rectangle's edge never darkens
        got = np.zeros(filled.shape, bool); src = atlas.copy()  # a copy of ONE neighbour, never an average: averaging yellow and blue rectangles made green texels (Sora must have none)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            sh = np.roll(np.roll(filled, dy, 0), dx, 1) & ~filled & ~got
            atlas[sh] = np.roll(np.roll(src, dy, 0), dx, 1)[sh]; got |= sh
        filled |= got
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

    nodes, meshes, accessors, tris, lo, hi, part_stats = [], [], [], 0, [], [], {}
    for pi in range(1, len(g.parts)):
        P, N, UV, I = geo[pi]
        if not P:
            continue
        P, N, UV, I = np.array(P, np.float32), np.array(N, np.float32), np.array(UV, np.float32), np.array(I, np.uint32)
        a0 = len(accessors)
        accessors += [
            {"bufferView": add(P.tobytes(), 34962), "componentType": 5126, "count": len(P), "type": "VEC3", "min": P.min(0).tolist(), "max": P.max(0).tolist()},
            {"bufferView": add(N.tobytes(), 34962), "componentType": 5126, "count": len(N), "type": "VEC3"},
            {"bufferView": add(UV.tobytes(), 34962), "componentType": 5126, "count": len(UV), "type": "VEC2"},
            {"bufferView": add(I.tobytes(), 34963), "componentType": 5125, "count": len(I), "type": "SCALAR"}]
        meshes.append({"name": names[pi], "primitives": [{"attributes": {"POSITION": a0, "NORMAL": a0 + 1, "TEXCOORD_0": a0 + 2}, "indices": a0 + 3, "material": 0}]})
        nodes.append({"name": names[pi], "mesh": len(meshes) - 1, "translation": [float(x) for x in pivot[pi]]})
        tris += len(I) // 3
        lo.append(P.min(0) + np.array(pivot[pi])); hi.append(P.max(0) + np.array(pivot[pi]))
        part_stats[names[pi]] = {"triangles": len(I) // 3, "pivot": [round(float(x), 4) for x in pivot[pi]]}
    vimg = add(png)
    size = np.max(hi, 0) - np.min(lo, 0)
    gltf = {
        "asset": {"version": "2.0", "generator": "tools/voxel/hand/export.py"},
        "scene": 0, "scenes": [{"nodes": list(range(len(nodes)))}], "nodes": nodes, "meshes": meshes,
        "materials": [{"name": "Body", "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0.0, "roughnessFactor": 0.7}}],
        "textures": [{"sampler": 0, "source": 0}], "samplers": [{"magFilter": 9728, "minFilter": 9728}],
        "images": [{"bufferView": vimg, "mimeType": "image/png", "name": alien + "_atlas"}],
        "accessors": accessors, "bufferViews": views, "buffers": [{"byteLength": sum(len(c) for c in chunks)}],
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
    if studio:  # a payload tools/studio/build_export_test.luau builds in the open place as an EditableMesh (no upload); parts are not separated in it
        rows = used + 2
        json.dump({"meta": {"z0": z0, "tall": tall, "cx": float(cx), "cy": float(cy), "used": min(rows, width), "width": width, "height": height, "fine": K},
                   "quads": ",".join(str(v) for q, (px, py) in zip(qs, pos) for v in (*q[:7], px, py)),
                   "hex": atlas[:min(rows, width)].tobytes().hex()}, open(studio, "w"))
    stats = {"alien": alien, "triangles": tris, "quads": len(qs), "atlas": [width, width], "texels_used": area,
             "height_studs": height, "cube_studs": round(s, 5), "size_studs": [round(float(x), 3) for x in size], "parts": part_stats}
    json.dump(stats, open(os.path.join(out, "stats.json"), "w"), indent=1)
    return stats


if __name__ == "__main__":
    print(json.dumps(export(sys.argv[1], float(sys.argv[2]) if len(sys.argv) > 2 else 3.0, sys.argv[3] if len(sys.argv) > 3 else None)))
