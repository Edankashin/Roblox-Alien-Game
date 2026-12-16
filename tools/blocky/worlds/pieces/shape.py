"""Helpers for a world's set pieces (w<N>.py beside this file): every function returns a list of recipe boxes (studs, feet at y = 0, +X right,
+Y up, yaw 0 facing +Z). A box: size, at (centre), color, material, optional neon, collide, roll (about its Z), yaw (about the upright), tile
(a data/BlockTiles key on all six faces; the tile hides the colour and costs six Texture objects, so only for big stone or wood)."""
import math


def box(size, at, color, material="SmoothPlastic", **kw):
    b = {"size": [round(v, 3) for v in size], "at": [round(v, 3) for v in at], "color": color, "material": material}
    b.update({k: (round(v, 2) if isinstance(v, float) else v) for k, v in kw.items() if v})
    return b


def turn(boxes, yaw=0.0, roll=0.0, at=(0, 0, 0), scale=1.0):
    """Tips a group about Z by `roll`, then turns it by `yaw`, then moves it. Rolling works only while the group's own boxes have no yaw."""
    r, y, out = math.radians(roll), math.radians(yaw), []
    for b in boxes:
        x0, y0, z0 = (v * scale for v in b["at"])
        x1, y1 = x0 * math.cos(r) - y0 * math.sin(r), x0 * math.sin(r) + y0 * math.cos(r)
        x2, z2 = x1 * math.cos(y) + z0 * math.sin(y), -x1 * math.sin(y) + z0 * math.cos(y)
        c = dict(b, size=[round(v * scale, 3) for v in b["size"]], at=[round(x2 + at[0], 3), round(y1 + at[1], 3), round(z2 + at[2], 3)])
        for k, v in (("roll", roll), ("yaw", yaw)):
            s = round((b.get(k, 0) + v) % 360, 2)
            c.pop(k, None)
            if s:
                c[k] = s
        out.append(c)
    return out


def blade(yaw, start, segs, colours, thick=0.3, rib=None, stripes=None):
    """A leaf or petal leaving `start` (x, y, z) in the direction `yaw`: segs = [(length, width, pitch degrees), ...] end to end, one colour a
    segment; `rib` a thin midrib on top; `stripes` = (colour, every n-th segment) a cross bar on top."""
    out, r, y = [], 0.0, 0.0
    for k, (ln, wd, pitch) in enumerate(segs):
        p = math.radians(pitch)
        cx, cy = r + math.cos(p) * ln / 2, y + math.sin(p) * ln / 2
        nx, ny = -math.sin(p), math.cos(p)
        out.append(box([ln * 1.06, thick, wd], [cx, cy, 0], colours[k % len(colours)], roll=pitch))
        if rib:
            out.append(box([ln * 1.06, 0.12, max(0.14, wd * 0.1)], [cx + nx * thick * 0.6, cy + ny * thick * 0.6, 0], rib, roll=pitch))
        if stripes and k % stripes[1] == 0:
            out.append(box([ln * 0.2, 0.1, wd * 0.94], [cx + nx * thick * 0.55, cy + ny * thick * 0.55, 0], stripes[0], roll=pitch))
        r += math.cos(p) * ln
        y += math.sin(p) * ln
    a = math.radians(yaw)
    for b in out:
        x, yy, _z = b["at"]
        b["at"] = [round(x * math.cos(a) + start[0], 3), round(yy + start[1], 3), round(-x * math.sin(a) + start[2], 3)]
        if yaw % 360:
            b["yaw"] = round(yaw % 360, 2)
    return out


def arc(radius, centre, a0, a1, count, size, colours, material="SmoothPlastic", **kw):
    """Blocks along an upright arc in the XY plane (a ring, an arch): angles in degrees from +X, `size` = [along, thick, deep]."""
    out = []
    for k in range(count):
        a = a0 + (a1 - a0) * (k + 0.5) / count
        t = math.radians(a)
        out.append(box(size, [centre[0] + radius * math.cos(t), centre[1] + radius * math.sin(t), centre[2]], colours[k % len(colours)], material,
                       roll=(a + 90) % 360, **kw))
    return out
