"""The Eclipse's set pieces, after media/redesign-2026-12/design/concepts/preferred/07_The_Eclipse.jpg: the great broken ring round a black
eclipse disc, ivory and lavender-grey ruins with gold trim, rune pillars, rows of broken arches, violet falls, crystal clusters, void roots,
gold braziers and portal shards. No foliage. Redefines the old Eclipse props of kit.json (same names), adds the new ones."""
import json
import math
import pathlib

import math as _m
from shape import arc, box, turn

IV = ["DED5D2", "C4BAC4", "A79EAE"]      # ivory stone, three tones
LV = ["8F84A2", "746A8A", "5A5072"]      # lavender-grey rock
DK = ["4E3E80", "3E3170", "30265A"]      # shadow stone
GD, GD2, GD3 = "F8D24A", "D8A030", "A87E20"
VIO, MAG, PNK, WHT = "A878F0", "D884FF", "F8A4F4", "FFE4FF"
RUNE = "D8A8FF"
SLATE = "Slate"  # built as Plaster (world_gen CLEAN)


def pillar(h, w=3.0, seed=0, cap=True, tones=IV):
    """A stacked ivory column: base, uneven drums, gold bands, a neon rune, a stepped capital."""
    out = [box([w + 1.6, 0.9, w + 1.6], [0, 0.45, 0], tones[2], SLATE, collide=True), box([w + 0.8, 0.8, w + 0.8], [0, 1.3, 0], tones[1], SLATE, collide=True)]
    y, k = 1.7, seed
    while y < h - 1.2:
        s = min(3.6 - 0.4 * (k % 3), h - 1.2 - y)
        out.append(box([w + (0.3 if k % 2 else 0), s, w + (0.3 if k % 2 else 0)], [0.08 * (k % 3 - 1), y + s / 2, 0], tones[k % 3], SLATE, collide=True))
        y, k = y + s, k + 1
    out.append(box([w + 0.7, 0.4, w + 0.7], [0, min(h * 0.45, 5), 0], GD, "SmoothPlastic"))
    out.append(box([w * 0.34, 1.9, 0.3], [0, min(h * 0.62, 6.5), w / 2 + 0.05], RUNE, neon=True))
    out.append(box([0.3, 1.9, w * 0.34], [w / 2 + 0.05, min(h * 0.62, 6.5), 0], RUNE, neon=True))
    if cap:
        out += [box([w + 1.2, 0.6, w + 1.2], [0, h - 0.9, 0], GD2), box([w + 1.8, 0.8, w + 1.8], [0, h - 0.2, 0], tones[0], SLATE, collide=True),
                box([w + 0.6, 0.8, w + 0.6], [0.2, h + 0.6, 0], tones[1], SLATE)]
    return out


def crystal(h, w, c1, c2, tip, at=(0, 0, 0), lean=0.0):
    """One spike of three stacked, narrowing boxes: only the foot glows, the upper boxes are lit stone, the tip is pale lilac (round 14: dimmer)."""
    x, y, z = at
    tip = {WHT: "E8D0FF"}.get(tip, tip)
    return [box([w, h * 0.5, w], [x, y + h * 0.25, z], c1, neon=True), box([w * 0.72, h * 0.3, w * 0.72], [x + lean * 0.3, y + h * 0.65, z], c2),
            box([w * 0.4, h * 0.22, w * 0.4], [x + lean * 0.7, y + h * 0.91, z], tip)]


def cluster(scale=1.0, big=False):
    """A violet and magenta crystal cluster on a lavender rock bed with a gold-glinting base."""
    out = [box([7, 1.0, 6], [0, 0.5, 0], DK[0], SLATE, collide=True), box([5, 1.0, 4.6], [0.2, 1.4, 0.2], LV[2], SLATE, collide=True), box([3.4, 0.8, 3], [-0.3, 2.2, 0], LV[1], SLATE)]
    out += crystal(9.5, 1.7, VIO, "C890FF", WHT, (0, 2.6, 0))
    out += crystal(6.4, 1.3, MAG, PNK, WHT, (-1.9, 1.9, 0.5), -0.5)
    out += crystal(7.0, 1.2, "9A48E8", "C890FF", WHT, (1.9, 1.8, -0.4), 0.6)
    out += crystal(4.2, 1.0, MAG, PNK, WHT, (0.7, 1.8, 1.7), 0.3)
    out += crystal(3.6, 0.9, VIO, "C890FF", WHT, (-1.0, 1.8, -1.6), -0.3)
    out += crystal(2.6, 0.7, PNK, WHT, WHT, (2.6, 1.6, 1.4))
    out += [box([1.2, 0.4, 0.5], [-2.8, 0.8, 2.1], GD, "SmoothPlastic"), box([0.6, 0.6, 0.6], [3.0, 0.7, -1.9], DK[1], SLATE)]
    return turn(out, scale=scale)


def crystal_spire():
    """The Crystal Fields' landmark: a 20-stud spire with satellites on a stepped plinth."""
    out = [box([12, 1.2, 12], [0, 0.6, 0], DK[0], SLATE, collide=True), box([9, 1.2, 9], [0, 1.8, 0], LV[2], SLATE, collide=True), box([6, 1.2, 6], [0.2, 3.0, -0.1], LV[1], SLATE, collide=True),
           box([5.4, 0.35, 5.4], [0, 3.8, 0], GD, "SmoothPlastic")]
    out += crystal(18, 3.2, "9A48E8", VIO, WHT, (0, 3.6, 0))
    out += crystal(12, 2.2, MAG, PNK, WHT, (-3.6, 2.4, 1.0), -0.8)
    out += crystal(13, 2.2, VIO, "C890FF", WHT, (3.8, 2.4, -0.8), 0.9)
    out += crystal(8, 1.6, PNK, WHT, WHT, (1.2, 2.4, 3.6), 0.4)
    out += crystal(7, 1.5, MAG, PNK, WHT, (-1.8, 2.4, -3.6), -0.4)
    out += crystal(5, 1.2, VIO, "C890FF", WHT, (-4.2, 1.8, -2.2))
    out += crystal(4.4, 1.1, MAG, PNK, WHT, (4.4, 1.8, 2.6))
    return out


def pedestal():
    """A stepped ivory plinth with gold edge and a lit crystal hovering over it."""
    out = [box([6, 0.9, 6], [0, 0.45, 0], IV[2], SLATE, collide=True), box([4.8, 0.9, 4.8], [0, 1.35, 0], IV[1], SLATE, collide=True), box([3.6, 0.9, 3.6], [0, 2.25, 0], IV[0], SLATE, collide=True),
           box([4.0, 0.3, 4.0], [0, 2.8, 0], GD), box([5.2, 0.25, 5.2], [0, 1.85, 0], GD2), box([1.0, 0.5, 0.2], [0, 0.9, 3.05], RUNE, neon=True), box([0.2, 0.5, 1.0], [3.05, 0.9, 0], RUNE, neon=True)]
    for x, z in ((-1.5, -1.5), (1.5, -1.5), (-1.5, 1.5), (1.5, 1.5)):
        out.append(box([0.5, 1.0, 0.5], [x, 3.4, z], GD2))
    out += [box([1.6, 2.2, 1.6], [0, 4.9, 0], VIO, neon=True, roll=45.0), box([0.8, 1.2, 0.8], [0, 6.6, 0], WHT, neon=True, roll=45.0), box([1.0, 1.0, 1.0], [0, 3.6, 0], MAG, neon=True)]
    return out


def brazier():
    """Ivory bowl on a lavender stem, gold rim, a stepped flame."""
    return [box([2.4, 0.6, 2.4], [0, 0.3, 0], IV[2], SLATE, collide=True), box([1.4, 2.6, 1.4], [0, 1.9, 0], IV[1], SLATE, collide=True), box([1.9, 0.35, 1.9], [0, 2.9, 0], GD2),
            box([2.6, 0.9, 2.6], [0, 3.5, 0], IV[0], SLATE), box([2.9, 0.3, 2.9], [0, 4.1, 0], GD), box([1.8, 0.9, 1.8], [0, 4.6, 0], "FFC24A", neon=True), box([1.1, 1.0, 1.1], [0, 5.5, 0], "FFE27A", neon=True),
            box([0.5, 0.9, 0.5], [0, 6.4, 0], "FFF4B0", neon=True), box([0.3, 1.0, 0.3], [-0.9, 3.1, 0.9], RUNE, neon=True)]


def void_root():
    """A void root: dark twisted trunks leaning out of the ground, magenta light running in the cracks, a lit tip."""
    out = [box([3.4, 1.2, 3.4], [0, 0.6, 0], DK[2], SLATE, collide=True), box([2.4, 3.0, 2.4], [0, 2.4, 0], DK[1], SLATE, collide=True), box([1.8, 3.0, 1.8], [0.5, 5.2, 0], DK[0], SLATE),
           box([1.4, 2.6, 1.4], [1.1, 7.6, 0], DK[1], SLATE), box([0.9, 1.6, 0.9], [1.5, 9.4, 0], DK[0], SLATE), box([0.6, 1.0, 0.6], [1.7, 10.5, 0], PNK, neon=True)]
    out += [box([0.25, 2.8, 0.25], [0.1, 2.4, 1.25], MAG, neon=True), box([0.25, 2.2, 0.25], [0.55, 5.2, 0.95], PNK, neon=True)]
    # side roots arching down into the ground
    out += [box([4.2, 1.2, 1.4], [-2.6, 3.4, 0], DK[0], SLATE, roll=24.0), box([3.4, 1.0, 1.2], [-4.9, 1.6, 0], DK[1], SLATE, roll=40.0), box([0.6, 0.5, 0.5], [-5.9, 0.7, 0], PNK, neon=True),
            box([1.4, 4.2, 1.4], [-0.4, 3.3, -2.2], DK[1], SLATE, roll=0.0), box([1.1, 3.2, 1.1], [0.2, 5.6, -2.5], DK[0], SLATE), box([0.5, 0.8, 0.5], [0.6, 7.5, -2.5], MAG, neon=True),
            box([3.6, 1.1, 1.3], [2.4, 2.4, 1.6], DK[0], SLATE, roll=-20.0), box([0.5, 0.5, 0.5], [4.1, 1.8, 1.6], PNK, neon=True)]
    return out


def portal_shard():
    """A fragment of the ring hung in the air over a rock chip: gold-edged ivory stones round a glowing magenta core."""
    out = [box([4.6, 1.0, 4.0], [0, 0.5, 0], LV[2], SLATE, collide=True), box([3.0, 0.9, 2.6], [0, 1.4, 0], LV[1], SLATE, collide=True), box([1.4, 0.7, 1.2], [0.2, 2.0, 0], DK[0], SLATE)]
    out += arc(3.4, (0, 6.2, 0), 20, 215, 6, [1.7, 1.3, 1.5], IV, SLATE, collide=True)
    out += arc(2.5, (0, 6.2, 0), 25, 190, 5, [1.0, 0.35, 1.7], [GD, GD2])
    out += [box([1.1, 1.1, 1.1], [0, 6.2, 0], MAG, neon=True, roll=45.0), box([0.55, 0.55, 0.55], [0, 6.2, 0], WHT, neon=True, roll=45.0)]
    out += [box([0.9, 0.9, 0.9], [-2.6, 9.4, 0.4], IV[1], SLATE, roll=20.0), box([0.6, 0.6, 0.6], [2.8, 3.1, -0.6], IV[0], SLATE, roll=35.0), box([0.4, 0.4, 0.4], [-3.4, 4.2, 0.5], PNK, neon=True)]
    return out


def rune_arch(w=5.0, h=11.0, broken=False, seed=0):
    """Two ivory columns and a stepped arch of blocks with gold keystone; `broken` drops the right half to rubble."""
    out = pillar(h, 3.0, seed, False)
    out = turn(out, at=(-w, 0, 0)) + turn(pillar(h - (3.5 if broken else 0), 3.0, seed + 1, False), at=(w, 0, 0))
    a1 = 128 if broken else 180
    out += arc(w, (0, h + 0.4, 0), 0 if not broken else 40, a1, 9 if not broken else 5, [3.0, 2.2, 3.2], IV, SLATE, collide=True)
    for rr in (w - 1.05, w + 1.05):
        out += arc(rr, (0, h + 0.4, 1.65), 6 if not broken else 40, 174 if not broken else 120, 5 if not broken else 3, [2.4, 0.3, 0.3], [GD, GD2])
    if not broken:
        out += [box([2.2, 1.6, 3.6], [0, h + 0.4 + w + 0.5, 0], GD2), box([0.7, 1.0, 0.4], [0, h + 0.4 + w + 0.4, 1.85], RUNE, neon=True)]
    else:
        out += [box([2.6, 1.4, 2.4], [w + 2.4, 0.7, 2.6], IV[1], SLATE, collide=True, yaw=22.0), box([1.8, 1.0, 1.6], [w + 4.2, 0.5, 0.4], IV[2], SLATE, yaw=50.0), box([1.4, 1.4, 1.2], [w - 1.0, 0.7, 3.6], IV[0], SLATE, yaw=10.0),
                box([1.2, 1.0, 1.0], [w + 2.4, 1.9, 2.6], GD2, yaw=22.0)]
    out += [box([3.6, 0.6, 3.6], [-w, h + 0.2 - 1.0, 0], GD), box([0.4, 1.2, 0.4], [-w + 1.2, 2.4, 1.6], RUNE, neon=True)]
    return out


def archway():
    out = rune_arch(5.0, 11.0, False, 0)
    out += [box([2.4, 1.2, 2.0], [-9.2, 0.6, 1.4], IV[2], SLATE, yaw=30.0), box([1.6, 0.8, 1.6], [9.0, 0.4, 2.2], IV[1], SLATE, yaw=60.0)]
    out += crystal(3.6, 0.9, VIO, "C890FF", WHT, (-8.0, 0.6, -1.4)) + crystal(2.4, 0.7, MAG, PNK, WHT, (-7.0, 0.6, -1.0))
    return out


def arch_row():
    """Three arches in a row, each more ruined than the last, joined by a low wall with a gold coping."""
    out = rune_arch(4.0, 9.0, False, 0)
    out += turn(rune_arch(4.0, 7.0, True, 2), at=(13, 0, 0)) + turn(rune_arch(3.6, 5.0, True, 1), yaw=0, at=(-13.5, 0, 0))
    out += [box([8.4, 3.0, 2.2], [6.5, 1.5, 0], IV[2], SLATE, collide=True), box([8.4, 0.4, 2.6], [6.5, 3.2, 0], GD2), box([4.0, 2.0, 2.2], [-9.0, 1.0, 0], IV[1], SLATE, collide=True),
            box([4.0, 0.4, 2.6], [-9.0, 2.2, 0], GD2)]
    return out


def ring_ruin():
    """A quarter of a ring standing on a plinth: stepped blocks with gold bands, rubble and a lit rune at its foot."""
    out = [box([13, 1.0, 5.0], [0, 0.5, 0], LV[2], SLATE, collide=True), box([11, 0.8, 4.4], [0, 1.4, 0], LV[1], SLATE, collide=True)]
    out += arc(9, (-4.5, 1.2, 0), 0, 105, 12, [3.2, 2.6, 3.8], IV, SLATE, collide=True)
    for rr in (7.7, 10.3):
        out += arc(rr, (-4.5, 1.2, 1.95), 4, 100, 5, [4.4, 0.3, 0.3], [GD, GD2])
    out += [box([2.6, 2.6, 3.8], [5.8, 2.9, 0], IV[1], SLATE, collide=True), box([2.2, 1.6, 3.4], [6.6, 1.6, 0.4], IV[2], SLATE, collide=True),
            box([1.6, 1.2, 1.4], [-6.5, 0.6, 3.0], IV[0], SLATE, yaw=25.0), box([0.4, 1.4, 0.3], [-3.0, 3.4, 2.05], RUNE, neon=True)]
    out += crystal(3.4, 0.9, VIO, "C890FF", WHT, (-6.4, 1.0, -1.6))
    return out


def ring_arc(radius=20.0):
    """A standing arc of the great ring: tall ivory blocks bounded by gold, stepped broken ends, a few stones fallen at the feet."""
    out = [box([8, 1.2, 7], [radius - 0.5, 0.6, 0], LV[2], SLATE, collide=True), box([8, 1.2, 7], [-radius * 0.15, 0.6, 0], LV[1], SLATE, collide=True)]
    out += arc(radius, (0, 1.2, 0), 8, 152, 15, [5.2, 4.4, 6.0], IV, SLATE, collide=True)
    for rr in (radius - 2.2, radius + 2.2):
        out += arc(rr, (0, 1.2, 3.05), 12, 148, 7, [7.0, 0.35, 0.35], [GD, GD2])
    out += [box([3.6, 2.4, 3.4], [-radius * 0.2 - 4, 1.2, 5], IV[1], SLATE, yaw=25.0), box([2.4, 1.6, 2.4], [-radius * 0.2 - 7, 0.8, 3], IV[2], SLATE, yaw=60.0),
            box([4.0, 3.0, 3.6], [radius + 4, 1.5, 5.2], IV[0], SLATE, yaw=15.0)]
    for a in (30, 80, 125):
        t = math.radians(a)
        out.append(box([0.5, 1.6, 0.35], [radius * math.cos(t), 1.2 + radius * math.sin(t), 3.15], RUNE, neon=True, roll=(a + 90) % 360))
    return out


def eclipse_ring():
    """The hero: a broken celestial ring round a black eclipse disc with a magenta-white rim. 31 studs outer radius, centre 34 up."""
    cy, R = 35.0, 31.0
    out = [box([10, 2.0, 8], [-22, 1.0, 0], LV[2], SLATE, collide=True), box([8, 3.4, 6], [-22, 3.7, 0], LV[1], SLATE, collide=True), box([10, 2.0, 8], [22, 1.0, 0], LV[2], SLATE, collide=True),
           box([7, 3.0, 6], [22, 3.5, 0], LV[1], SLATE, collide=True), box([12, 1.4, 9], [0, 0.7, 2], DK[1], SLATE, collide=True)]
    # disc: stacked rows, black with a deep violet back layer
    r_in = 19.0
    y = -r_in
    while y < r_in:
        hw = math.sqrt(max(0.0, r_in * r_in - (y + 1) ** 2))
        out.append(box([hw * 2, 2.0, 1.2], [0, cy + y + 1, -1.0], "07030F"))
        y += 2.0
    # the halo: a sixteen-sided disc of light behind the rim; a second, wider one read as a hard star
    for rr, zz, c, lit in ((25.0, -3.2, "C048D8", True),):
        for k in range(4):
            out.append(box([rr * 1.85, rr * 1.85, 0.6], [0, cy, zz - 0.02 * k], c, neon=lit, roll=22.5 * k))
    # the rim of the disc: neon magenta-white, in segments of two tones
    n = 44
    for k in range(n):
        a = 2 * math.pi * (k + 0.5) / n
        out.append(box([1.9, 1.1, 1.4], [(r_in + 0.8) * math.cos(a), cy + (r_in + 0.8) * math.sin(a), 0.2], (PNK, WHT, MAG, WHT)[k % 4], neon=True, roll=(math.degrees(a) + 90) % 360))
    # the corona: a dimmer violet ring outside the rim
    for k in range(30):
        a = 2 * math.pi * (k + 0.5) / 30
        out.append(box([2.6, 0.9, 1.0], [(r_in + 2.6) * math.cos(a), cy + (r_in + 2.6) * math.sin(a), 0.0], "7A38D0", neon=True, roll=(math.degrees(a) + 90) % 360))
    # its rays (board 07): long and short spikes of light behind the ring
    for k in range(36):
        a, ln = 2 * math.pi * k / 36, (7.0, 4.0, 6.0, 3.4)[k % 4]
        out.append(box([ln, 1.5 if k % 2 else 2.2, 0.5], [(r_in + 1.5 + ln / 2) * math.cos(a), cy + (r_in + 1.5 + ln / 2) * math.sin(a), -2.0], (PNK, "9A48E8", MAG, "7A38D0")[k % 4], neon=True, roll=math.degrees(a) % 360))
    # the broken ring of ivory arch segments, gold trimmed
    for a0, a1, cnt in ((8, 74, 9), (92, 146, 7), (160, 214, 7), (228, 300, 9), (314, 352, 5)):
        out += arc(R - 3.4, (0, cy, 0), a0, a1, cnt, [6.0, 5.4, 5.4], IV, SLATE, collide=True)
        for rr in (R - 6.1, R - 0.7):
            out += arc(rr, (0, cy, 2.75), a0 + 3, a1 - 3, max(2, cnt // 2), [8.0, 0.45, 0.45], [GD, GD2])
    out += arc(R - 5.4, (0, cy, 0), 100, 140, 4, [1.0, 1.0, 4.0], [RUNE], neon=True)
    out += arc(R - 5.4, (0, cy, 0), 240, 290, 4, [1.0, 1.0, 4.0], [RUNE], neon=True)
    # stepped broken ends, floating fragments of the ring
    for x, yy, w, h, d, c in ((-30.0, 53, 5.6, 4.2, 4.6, 1), (28.0, 58, 4.4, 4.0, 4.0, 0), (-4.0, 69.0, 4.6, 3.2, 4.4, 2), (8.0, 72.0, 3.2, 2.6, 3.2, 1), (34.0, 38.0, 4.0, 3.4, 3.6, 2), (-35.0, 33.0, 3.6, 3.4, 3.4, 0), (16.0, 1.0, 5, 2.4, 5, 2)):
        out.append(box([w, h, d], [x, yy, 0.2], IV[c], SLATE, roll=float((x * 7) % 40)))
    for x, yy in ((-33.0, 57), (31.0, 64), (-12.0, 76), (36.0, 30)):
        out.append(box([1.1, 1.1, 1.1], [x, yy, 0.3], PNK, neon=True, roll=45.0))
    return out


def bridge_post():
    """A gold-capped rune post for the floating bridges."""
    return [box([1.6, 0.5, 1.6], [0, 0.25, 0], IV[2], SLATE), box([1.1, 2.6, 1.1], [0, 1.8, 0], IV[0], SLATE), box([1.5, 0.4, 1.5], [0, 3.3, 0], GD), box([0.9, 0.9, 0.9], [0, 3.95, 0], VIO, neon=True, roll=45.0),
            box([0.2, 0.9, 0.2], [0, 1.9, 0.6], RUNE, neon=True)]


def rubble():
    out = []
    for x, z, w, h, d, c, yw in ((0, 0, 4.0, 2.6, 3.4, 0, 12.0), (3.4, 1.2, 2.6, 1.6, 2.4, 1, 40.0), (-3.0, 1.6, 2.2, 1.2, 2.0, 2, 70.0), (1.2, -2.6, 3.0, 1.8, 2.4, 2, 28.0), (-2.4, -2.2, 1.6, 1.0, 1.6, 1, 5.0)):
        out.append(box([w, h, d], [x, h / 2, z], IV[c], SLATE, collide=(w > 2.5), yaw=yw))
    out += [box([2.6, 0.3, 0.4], [0.2, 2.7, 0.6], GD, yaw=12.0), box([0.4, 0.8, 0.4], [-0.4, 0.4, 1.9], RUNE, neon=True)]
    return out


def gate_arch_pair():
    return rune_arch(6.0, 12.0, False, 1)



MOSS, MOSS2 = "9A74DC", "7A56BE"  # violet void moss: no conventional foliage (START_HERE)
TRUNK = ["3E2F58", "2F2347"]
BLOS = ["9A5CF0", "B98AFF", "7440CC", "D9BEFF"]   # violet void-leaf: pink blossom belongs to Starhaven alone (START_HERE)
ROOT = ["7A62B4", "6A52A4", "5A4494"]
CYN = ["2AC8E0", "5FE6F5", "A8F6FF"]
VIOF = ["7A38D0", "9A5CF0", "C890FF"]


def fall(length, width, pal):
    """A fall pouring off a lip (origin at the lip, boxes below it): neon bands of `width` studs, pale foam streaks, a splash at the foot."""
    n = max(3, int(width / 1.5))
    out = [box([width + 0.8, 0.8, 2.0], [0, -0.1, 0.6], pal[0]), box([width - 0.6, 0.5, 1.2], [0, 0.5, 0.4], pal[2], neon=True)]
    for k in range(n):
        x = -width / 2 + (k + 0.5) * width / n
        ln = length * (0.82 + 0.18 * ((k * 5) % 3) / 2)
        out.append(box([width / n * 0.9, ln, 0.5], [x, -ln / 2 - 0.4, 0.9], pal[k % 3], neon=True))
        if k % 2 == 0:
            out.append(box([0.4, ln * 0.4, 0.55], [x + 0.2, -ln * 0.3, 1.0], "F0FAFF", neon=True))
    out += [box([width + 2, 1.0, 3], [0, -length - 0.2, 1.4], pal[2], neon=True), box([width * 0.55, 1.2, 2], [-1.0, -length - 1.2, 1.5], "E8F8FF", neon=True)]
    return out


def pool(pal):
    """A small pool at a fall's foot: ivory rim, a lit surface, two glints."""
    out = [box([9, 0.7, 2.0], [0, 0.35, 4.0], IV[1], SLATE), box([9, 0.7, 2.0], [0, 0.35, -4.0], IV[2], SLATE), box([2.0, 0.7, 6], [4.0, 0.35, 0], IV[0], SLATE), box([2.0, 0.7, 6], [-4.0, 0.35, 0], IV[1], SLATE),
           box([6.4, 0.5, 6.4], [0, 0.3, 0], pal[1], neon=True), box([1.6, 0.2, 0.8], [-1.2, 0.62, 1.2], "F0FAFF", neon=True), box([1.0, 0.2, 0.6], [1.4, 0.62, -1.4], "F0FAFF", neon=True)]
    return out


def root_chains(scale=1.0):
    """Roots under an island: thin tapering chains of mid violet blocks hanging from a ring beneath it, lit at the tip."""
    out = []
    chains = ((0, 0, 14), (4.4, 0.8, 10), (-4.2, 1.6, 12), (-1.8, -4.3, 11))
    for k, (x, z, ln) in enumerate(chains):
        y, w, sx = 0.0, 1.0, 0.0
        for s in range(4):
            seg = ln / 4
            out.append(box([w, seg + 0.15, w], [x + sx, y - seg / 2, z], ROOT[(k + s) % 3], SLATE))
            y -= seg
            sx += 0.35 * (1 if (k + s) % 2 else -1)
            w = max(0.35, w - 0.15)
        out.append(box([0.4, 0.55, 0.4], [x + sx, y - 0.3, z], PNK, neon=True))
    out.append(box([3.0, 0.8, 3.0], [0, 0.2, 0], ROOT[2], SLATE))
    return turn(out, scale=scale)


def blossom():
    """The board's tree in void violet: a dark bent trunk with forked limbs, a stepped crown, leaves fallen at the foot."""
    out = [box([2.6, 1.2, 2.6], [0, 0.6, 0], TRUNK[1], SLATE, collide=True), box([1.8, 3.4, 1.8], [0, 2.9, 0], TRUNK[0], "Wood", collide=True), box([1.5, 3.0, 1.5], [0.4, 6.0, 0], TRUNK[1], "Wood", collide=True),
           box([3.8, 1.0, 1.0], [-1.4, 7.0, 0], TRUNK[0], "Wood", roll=22.0), box([3.4, 1.0, 1.0], [2.6, 7.6, 0], TRUNK[0], "Wood", roll=-24.0)]
    for x, y, z, w, h, d, c in ((0, 10.4, 0, 8.4, 2.4, 8, 0), (-2.8, 9.2, 1, 5, 2, 5, 2), (3.4, 9.8, -1, 5.4, 2.2, 5, 2), (0.4, 12.2, 0, 6, 2, 6, 1), (-0.4, 13.8, 0.4, 3.4, 1.6, 3.4, 3), (-3.6, 11.4, -2, 3.6, 1.6, 3.4, 1),
                                (3.0, 12.2, 2.4, 3.4, 1.6, 3.4, 3), (0, 8.7, 3.4, 3.4, 1.2, 3, 0)):
        out.append(box([w, h, d], [x, y, z], BLOS[c]))
    out += [box([1.0, 0.25, 1.0], [2.4, 0.15, 2.4], BLOS[1]), box([0.8, 0.25, 0.8], [-2.2, 0.15, 1.6], BLOS[0]), box([0.7, 1.2, 0.7], [-3.2, 7.6, 2.4], BLOS[3], neon=True)]
    return out


def island_ruin():
    """A ruin for an island top: three ivory steps, a gold-trimmed half arch on two columns, a broken wall and a crystal."""
    out = [box([13, 0.9, 9], [0, 0.45, 0], IV[2], SLATE, collide=True), box([10.6, 0.9, 7], [0, 1.35, 0], IV[1], SLATE, collide=True), box([8.2, 0.9, 5.2], [0, 2.25, 0], IV[0], SLATE, collide=True)]
    out += turn(pillar(8, 2.4, 0, False), at=(-3.2, 2.7, 0)) + turn(pillar(5.4, 2.4, 1, False), at=(3.2, 2.7, 0))
    out += arc(3.2, (0, 10.9, 0), 90, 180, 4, [2.4, 2.0, 2.6], IV, SLATE, collide=True)
    out += arc(3.2, (0, 10.9, 1.3), 92, 178, 6, [1.0, 0.3, 0.3], [GD])
    out += [box([2.6, 1.6, 2.2], [-5.4, 0.8, 3.8], IV[1], SLATE, yaw=20.0), box([1.8, 1.0, 1.8], [5.6, 0.5, -3.2], IV[2], SLATE, yaw=50.0), box([0.4, 1.4, 0.3], [-3.2, 6.0, 1.3], RUNE, neon=True)]
    out += crystal(5.4, 1.2, VIO, "C890FF", WHT, (5.0, 2.7, 1.4)) + crystal(3.4, 0.9, MAG, PNK, WHT, (3.8, 2.7, 2.4), 0.3)
    return out


def ruin_steps():
    """A ruin with steps for the shelves: a stair up to a small colonnade with a fallen lintel."""
    out = [box([12, 1.0, 3], [0, 0.5, 4.4], IV[2], SLATE, collide=True), box([12, 1.0, 3], [0, 1.5, 1.4], IV[1], SLATE, collide=True), box([12, 1.0, 3.2], [0, 2.5, -1.6], IV[0], SLATE, collide=True),
           box([12.4, 0.3, 3.4], [0, 3.15, -1.6], GD2)]
    for x, h in ((-4.5, 7.5), (-1.5, 6.0), (1.5, 7.0), (4.5, 3.6)):
        out += turn(pillar(h, 1.9, int(x * 3) % 5, False), at=(x, 3.0, -2.0))
    out += [box([8.6, 1.4, 2.4], [-3.0, 11.8, -2.0], IV[1], SLATE, collide=True), box([8.6, 0.3, 0.3], [-3.0, 12.6, -0.7], GD), box([3.4, 1.4, 2.0], [5.8, 0.7, 4.6], IV[0], SLATE, yaw=30.0)]
    return out


def arch_lite():
    """A lean ruined arch for dressing shelves: two short columns, a stepped arch with a thin gold trim, rubble."""
    out = turn(pillar(7, 2.4, 0, False), at=(-4.2, 0, 0)) + turn(pillar(5, 2.4, 1, False), at=(4.2, 0, 0))
    out += arc(4.2, (0, 7.4, 0), 0, 180, 8, [2.4, 1.8, 2.6], IV, SLATE, collide=True)
    out += arc(4.2, (0, 7.4, 1.3), 4, 176, 8, [1.2, 0.3, 0.3], [GD])
    out += [box([2.0, 1.0, 1.8], [6.4, 0.5, 2.2], IV[1], SLATE, yaw=30.0), box([0.3, 1.1, 0.3], [-4.2, 3.0, 1.3], RUNE, neon=True)]
    return out


def crystal_tall():
    """One tall prism with two small ones, on a thin ivory chip."""
    out = [box([3.2, 0.7, 3.0], [0, 0.35, 0], IV[2], SLATE, collide=True)]
    out += crystal(13, 2.2, "9A48E8", VIO, WHT, (0, 0.7, 0)) + crystal(4.6, 0.9, MAG, PNK, WHT, (1.6, 0.7, 0.9), 0.3) + crystal(3.4, 0.8, VIO, "C890FF", WHT, (-1.4, 0.7, -0.8), -0.3)
    return out


def crystal_fan():
    """A low fan of many small crystals on a flat rock."""
    out = [box([6.4, 0.8, 5.0], [0, 0.4, 0], LV[2], SLATE, collide=True), box([4.4, 0.6, 3.4], [0.2, 1.0, 0.1], LV[1], SLATE)]
    for k, (x, z, h, c) in enumerate(((0, 0, 4.4, 0), (-1.8, 0.6, 3.0, 1), (1.8, -0.4, 3.4, 2), (-0.6, -1.4, 2.4, 1), (0.8, 1.4, 2.0, 0), (-2.6, -0.8, 1.6, 2), (2.8, 1.0, 1.4, 1))):
        pal = ((VIO, "C890FF"), (MAG, PNK), (PNK, WHT))[c]
        out += crystal(h, 0.8, pal[0], pal[1], WHT, (x, 1.2, z), 0.3 * (k % 3 - 1))
    return out


def crystal_small():
    out = [box([2.6, 0.6, 2.4], [0, 0.3, 0], LV[2], SLATE)]
    return out + crystal(3.6, 1.0, VIO, "C890FF", WHT, (0, 0.6, 0)) + crystal(2.2, 0.7, PNK, WHT, WHT, (0.9, 0.6, 0.6))


def bridge():
    """A long broken stone bridge (origin at the island end, runs +X, deck top at y 0): ivory slabs with gaps, thin gold edge strips, rune posts, hanging roots at the end."""
    out = []
    x = 0.0
    for k, (ln, gap) in enumerate(((6, 0), (6, 0), (6, 1.5), (6, 0), (6, 3.0), (5, 0), (4, 0), (3, 0))):
        x += gap
        c = IV[k % 3]
        out.append(box([ln, 1.2, 6.0], [x + ln / 2, -0.6, 0], c, SLATE, collide=True))
        out.append(box([ln, 0.3, 0.35], [x + ln / 2, 0.05, 2.9], GD))
        if k % 3 == 0:
            for z in (2.7, -2.7):
                out += [box([1.0, 2.4, 1.0], [x + 1.0, 1.2, z], IV[(k + 1) % 3], SLATE), box([0.6, 0.6, 0.6], [x + 1.0, 2.7, z], VIO, neon=True, roll=45.0)]
        x += ln
    out += [box([4, 1.0, 4], [x + 3.0, -4.2, 0.4], IV[2], SLATE, yaw=25.0), box([2.4, 0.8, 2.4], [x + 6.0, -9.0, -0.4], IV[1], SLATE, yaw=50.0)]
    out += turn(root_chains(0.6), at=(x - 2, -1.2, 0))
    return out


def planet():
    """A ringed violet planet, scenery for the far sky: banded stepped disc, a tilted pale ring, a small moon."""
    out, r, pal = [], 10.0, ["7A58C8", "9A78E0", "6244A8", "B090F0", "8264D0"]
    y = -r
    k = 0
    while y < r:
        hw = math.sqrt(max(0.0, r * r - (y + 1.25) ** 2))
        out.append(box([hw * 2, 2.5, 2.0], [0, y + 1.25, 0], pal[k % 5]))
        y, k = y + 2.5, k + 1
    ring = []
    for k in range(20):
        t = 2 * math.pi * (k + 0.5) / 20
        for R in (17.0,):
            ring.append(box([3.4, 0.7, 3.4], [R * math.cos(t), R * math.sin(t) * 0.28, R * math.sin(t) * 0.96 + (0 if math.sin(t) > 0 else 0)], "D8C4FA"))
    out += turn(ring, roll=-16.0)
    out += [box([3.2, 3.2, 3.2], [-19, 12, 3], "CFC6D8"), box([1.6, 1.6, 1.6], [-19.8, 12.8, 5], "A298BC")]
    return out


def starfield():
    """Small neon cubes scattered over a wide patch of sky."""
    out, seed = [], 7
    cols = ["FFE8FF", "FF8CF0", "A8F6FF", "FFF4B0", "C890FF"]
    for k in range(16):
        seed = (seed * 1103515245 + 12345) % 2147483648
        x = (seed % 1000) / 1000 * 90 - 45
        seed = (seed * 1103515245 + 12345) % 2147483648
        y = (seed % 1000) / 1000 * 40
        s = 0.9 + (k % 3) * 0.5
        out.append(box([s, s, s], [x, y, 0], cols[k % 5], neon=True, roll=45.0 * (k % 2)))
    return out


def slab_ruin(kind=0):
    """A broad ruined ivory floor slab (round 14): two thick stepped slabs, a broken wall run, fallen drums, a short column and a gold inlay."""
    out = [box([14, 0.8, 10], [0, 0.4, 0], IV[2], SLATE, collide=True), box([12, 0.8, 8.4], [0.4, 1.2, 0.2], IV[1], SLATE, collide=True), box([8, 0.3, 5], [0.6, 1.75, 0.2], IV[0], SLATE),
           box([9, 0.15, 0.4], [0.6, 1.95, 0.2], GD), box([0.4, 0.15, 4.6], [0.6, 1.95, 0.2], GD)]
    if kind == 0:
        out += [box([9, 2.6, 1.4], [-1.5, 2.9, -3.4], IV[1], SLATE), box([4, 1.4, 1.4], [-5.2, 2.2, -3.4], IV[2], SLATE), box([9.4, 0.4, 1.8], [-1.5, 4.4, -3.4], GD2),
                box([2.4, 3.6, 2.4], [4.6, 3.0, 2.2], IV[0], SLATE), box([3.0, 0.5, 3.0], [4.6, 5.0, 2.2], IV[2], SLATE), box([0.6, 1.2, 0.6], [4.6, 5.6, 2.2], VIO, neon=True, roll=45.0)]
    else:
        out += [box([1.4, 2.8, 9], [-5.0, 3.0, 0], IV[1], SLATE), box([1.8, 0.4, 9.4], [-5.0, 4.6, 0], GD2), box([5, 1.6, 1.4], [-2.2, 2.4, 3.4], IV[2], SLATE),
                box([2.2, 1.8, 2.2], [3.4, 2.5, -1.8], IV[0], SLATE, yaw=20.0), box([2.0, 1.6, 2.0], [5.6, 1.6, 2.6], IV[1], SLATE, yaw=50.0)]
    out += [box([1.8, 1.0, 1.8], [-6.8, 1.0, 2.8], DK[0], SLATE, yaw=30.0), box([1.2, 0.8, 1.2], [7.4, 0.8, -2.0], IV[2], SLATE, yaw=60.0)]
    return out


def void_islet(kind=0):
    """A rock island hanging in the sky (board 07): violet top with a gold edge, lavender rock tapering away, and a ruin on it."""
    out = [box([11, 1.0, 9], [0, -0.5, 0], "9A74DC"), box([11.4, 0.5, 9.4], [0, -1.2, 0], GD2), box([9.6, 2.4, 8], [0.2, -2.6, 0], LV[0], SLATE), box([7, 2.6, 6], [-0.4, -5.1, 0.2], LV[1], SLATE),
           box([4.4, 2.8, 4], [0.3, -7.8, -0.2], LV[2], SLATE), box([2.2, 2.6, 2], [0, -10.4, 0], DK[0], SLATE), box([2.0, 3.0, 2.0], [-3.8, -5.0, 2.0], LV[2], SLATE)]
    if kind == 0:  # an arch with a crystal under it
        for x in (-3.2, 3.2):
            out += [box([1.8, 5.2, 1.8], [x, 2.6, 0], IV[1], SLATE), box([2.2, 0.4, 2.2], [x, 5.2, 0], GD)]
        out += arc(3.3, (0, 5.4, 0), 0, 180, 7, [1.7, 1.5, 1.7], IV, SLATE) + crystal(4.4, 1.1, VIO, "C890FF", WHT, (0, 0, 0))
    elif kind == 1:  # two columns, one broken, and violet falls
        out += [box([2.0, 7.0, 2.0], [-3, 3.5, 0], IV[0], SLATE), box([2.8, 0.8, 2.8], [-3, 7.4, 0], IV[1], SLATE), box([2.4, 0.4, 2.4], [-3, 2.6, 0], GD),
                box([2.0, 3.6, 2.0], [2.8, 1.8, 1], IV[1], SLATE), box([2.4, 0.4, 2.4], [2.8, 2.4, 1], GD), box([2.4, 9.0, 0.5], [0.6, -5.0, 4.9], VIO, neon=True), box([0.6, 9.0, 0.6], [0.2, -5.0, 5.0], WHT, neon=True)]
    else:  # a crystal cluster
        out += crystal(8.0, 1.7, VIO, "C890FF", WHT, (0, 0, 0)) + crystal(5.0, 1.2, MAG, PNK, WHT, (-2.4, 0, 0.8), -0.5) + crystal(5.6, 1.2, "9A48E8", "C890FF", WHT, (2.3, 0, -0.6), 0.5)
    return out


RECIPES = {
    "VoidIslet": {"boxes": void_islet(0)}, "VoidIsletB": {"boxes": void_islet(1)}, "VoidIsletC": {"boxes": void_islet(2)},
    "EclipseRing": {"boxes": eclipse_ring(), "light": {"color": "D060FF", "range": 70, "brightness": 1.6, "at": [0, 35, 12]}},
    "RingArc": {"boxes": ring_arc(20.0)},
    "RingArcSmall": {"boxes": turn(ring_arc(14.0))},
    "EclipseArchway": {"boxes": archway()},
    "ArchRow": {"boxes": arch_row()},
    "RingRuin": {"boxes": ring_ruin()},
    "RuneColumn": {"boxes": pillar(12, 3.0, 0)},
    "RuneColumnLow": {"boxes": pillar(6, 3.0, 1, False)},
    "VoidCrystal": {"boxes": cluster(1.0)},
    "VoidSpire": {"boxes": crystal_spire(), "light": {"color": "C070FF", "range": 30, "brightness": 1.4, "at": [0, 9, 2]}},
    "CrystalPedestal": {"boxes": pedestal(), "light": {"color": "C890FF", "range": 18, "brightness": 1.4, "at": [0, 5.2, 0]}},
    "PortalShard": {"boxes": portal_shard()},
    "VoidRoot": {"boxes": void_root()},
    "GoldBrazier": {"boxes": brazier(), "light": {"color": "FFD36B", "range": 11, "brightness": 1.1, "at": [0, 5.5, 0]}},
    "FallViolet30": {"boxes": fall(30.0, 8.0, VIOF)}, "FallCyan30": {"boxes": fall(30.0, 8.0, CYN)}, "FallViolet10": {"boxes": fall(10.0, 7.0, VIOF)}, "FallCyan10": {"boxes": fall(10.0, 7.0, CYN)},
    "PoolViolet": {"boxes": pool(VIOF)}, "PoolCyan": {"boxes": pool(CYN)}, "RootChains": {"boxes": root_chains(1.0)}, "VoidBlossom": {"boxes": blossom()}, "IslandRuin": {"boxes": island_ruin()},
    "RuinSteps": {"boxes": ruin_steps()}, "ArchLite": {"boxes": arch_lite()}, "VoidCrystalTall": {"boxes": crystal_tall()}, "VoidCrystalFan": {"boxes": crystal_fan()}, "VoidCrystalS": {"boxes": crystal_small()},
    "BrokenBridge": {"boxes": bridge()},
    "BridgePost": {"boxes": bridge_post()}, "SlabRuin": {"boxes": slab_ruin(0)}, "SlabRuinB": {"boxes": slab_ruin(1)},
    "RuinRubble": {"boxes": rubble()},
}

_KIT = json.loads((pathlib.Path(__file__).resolve().parent.parent / "kit.json").read_text())["kinds"]
_NEW = {
    "voidGround": {"color": "5A4E84", "sideColor": "4A3F72", "bodyColor": "3C3260"},
    "voidRim": {"color": "8C849E", "sideColor": "766E8C", "bodyColor": "5E567A"},
    "voidStone": {"color": "A29AAE", "sideColor": "8A8298", "bodyColor": "6E6682"},
    "eclipseStone": {"color": "DCD4D4", "sideColor": "BCB2BE", "bodyColor": "9A90A6"},
    "daisIvory": {"color": "E6DEEE", "sideColor": "C4BAD4", "bodyColor": "A89EC0"},
    "arenaFloor": {"color": "6A4CB0", "sideColor": "5A40A0", "bodyColor": "4C3890"},
    "crystalBed": {"color": "8A64C8", "sideColor": "7A58BA", "bodyColor": "6A4CA8"},
    "voidDeep": {"color": "45396C", "sideColor": "3A2F5E", "bodyColor": "302650"},
    "islandStone": {"color": "9A74DC", "sideColor": "948C9E", "bodyColor": "766E86"},
    "mossRock": {"color": "9A74DC", "sideColor": "948C9E", "bodyColor": "766E86", "top": "EclipseStone", "side": "EclipseStone", "body": "EclipseStone", "material": "Slate", "spawn": True},
    "islandTrim": {"color": "D6CEE2", "sideColor": "C8AC58", "bodyColor": "9A7E38"},
    "gatePath": {"color": "E4DCCF", "sideColor": "D8B050", "bodyColor": "A89860"},
    "pathGold": {"color": "E8C860", "sideColor": "C8A040", "bodyColor": "8A6A28"},
}

KINDS = {k: {**_KIT.get(k, _KIT["voidStone"]), **v} for k, v in _NEW.items()}


# ---------------------------------------------------------------- the board's sky: rock fragments streaming round the eclipse, and a spiral of violet light
def shard_stream(n=15, seed=0):
    """A curve of tumbled ruin stones, large in the middle and small at the ends, some with a lit violet face."""
    out = []
    for k in range(n):
        f = k / (n - 1)
        x, y, z = -26 + 52 * f, 11 * _m.sin(_m.pi * f) + (2.4 if k % 2 else -1.6), 5 * _m.sin(2 * _m.pi * f + seed)
        s = 0.9 + 2.6 * _m.sin(_m.pi * f) * (1.0 if k % 3 else 0.6)
        out.append(box([s * 1.5, s, s * 1.2], [x, y, z], ("6E6A92", "8A86AC", "4E4878")[k % 3], yaw=(k * 47 + seed * 30) % 360))
        if k % 3 == 1:
            out.append(box([s * 0.8, s * 1.5, s * 0.8], [x + 0.6, y + s * 0.7, z], ("C060F0", "E884F4")[k % 2], "Neon", neon=True, yaw=(k * 31) % 360))
    return out


def cosmic_swirl():
    """A spiral galaxy standing in the sky: two arms of flat blocks, deep violet outside to pink at the heart, loose stars round it."""
    out = [box([9, 5, 1], [0, 0, 0], "F6C8FF", "Neon", neon=True)]
    for arm in (0, 180):
        for k in range(17):
            a = _m.radians(arm + k * 17)
            r = 6 + k * 3.5
            w = 8.5 - k * 0.25
            out.append(box([w, 5.2 - k * 0.2, 0.8], [r * _m.cos(a), r * 0.5 * _m.sin(a), 0.2 * k], ("D88AF0", "B45CE8", "8A3CD0", "6A2CB4", "4E2094")[min(4, k // 4)], roll=round((_m.degrees(a) + 80) % 360, 1)))
    for k in range(10):
        a = k * 2.4
        out.append(box([1.1, 1.1, 0.6], [(22 + k * 5) * _m.cos(a), (14 + k * 2.4) * _m.sin(a), 0], "FFFFFF", "Neon", neon=True, roll=45.0))
    return out


RECIPES["ShardStream"] = {"boxes": shard_stream()}
RECIPES["ShardStreamB"] = {"boxes": shard_stream(13, 2)}
RECIPES["CosmicSwirl"] = {"boxes": cosmic_swirl()}


def rune_face():
    """Breaks a terrace wall into ruin masonry: an ivory cornice with a gold lip, two pilasters, a dark niche with a lit rune."""
    return [box([7.4, 0.8, 1.3], [0, 0.1, 0.3], IV[0], SLATE), box([7.0, 0.3, 1.5], [0, -0.45, 0.3], GD), box([1.4, 4.4, 0.9], [-2.7, -2.8, 0.3], IV[1], SLATE), box([1.4, 4.4, 0.9], [2.7, -2.8, 0.3], IV[1], SLATE),
            box([3.8, 3.8, 0.3], [0, -2.7, 0.1], "2A1B52"), box([1.2, 1.2, 0.3], [0, -2.5, 0.35], RUNE, neon=True, roll=45.0)]


RECIPES["RuneFace"] = {"boxes": rune_face()}
