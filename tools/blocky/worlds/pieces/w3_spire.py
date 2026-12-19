"""Neon Nexus' Data Spire, round 2, after the board's DATA SPIRE panel: a broad jagged dark blue-violet castle (wide base, wide middle tier, uneven side
towers), a wide glowing cyan core with a big cyan alien-face emblem (on both the -Z and +Z faces), a cyan beam to the top, pink pillars crossing a wide
magenta ring at about 60% of the height and a pink block under the tip. Collide only on a 12.4-wide hidden core (the hover track passes close by)."""
import math
from shape import box

BODY, BODY2, BODY3, TRIM, INK = "2A2D5A", "343873", "3B3F80", "3A4263", "1C1E3E"
GOLD, CY, CY2, CYP = "3A4263", "5FE3F5", "1BA9D8", "A8F6FF"
MAG2, PINK, WHITE, ORG = "FF4FD8", "FF7ACB", "F2EEF8", "FF8A2A"
RING_Y, RING_R = 41, 12.5


def ring(rx, rz, y, count, size, colour, tilt=12):
    """A large ellipse of blocks, tipped by `tilt` degrees about the Z axis (higher on the +X side)."""
    out, t = [], math.radians(tilt)
    for k in range(count):
        a = 2 * math.pi * k / count
        x, z = rx * math.cos(a), rz * math.sin(a)
        yaw = math.degrees(math.atan2(-rz * math.cos(a), -rx * math.sin(a)))
        out.append(box(size, [x * math.cos(t), y + x * math.sin(t), z], colour, "Neon", neon=True, yaw=round(yaw % 360, 2)))
    return out


def emblem(z, s):
    """A large cyan diamond emblem (a turned square, lit, with a pale core and a dark alien mark) on the drum face at z; s is +1 or -1."""
    zz = z + s * 0.2
    return [box([8.5, 8.5, 0.3], [0, 19, z], CY2, "Neon", neon=True, roll=45), box([6.6, 6.6, 0.3], [0, 19, zz], CY, "Neon", neon=True, roll=45), box([3.4, 3.4, 0.3], [0, 19, zz + s * 0.1], CYP, "Neon", neon=True, roll=45),
            box([0.9, 0.7, 0.3], [-0.8, 19.4, zz + s * 0.25], INK), box([0.9, 0.7, 0.3], [0.8, 19.4, zz + s * 0.25], INK), box([2.6, 1.2, 0.3], [0, 14.4, zz], MAG2, "Neon", neon=True)]


def spire():
    o = []
    # broad stepped castle: base, middle tier, drum
    o += [box([52, 4, 52], [0, 2, 0], INK, "Concrete"), box([52.6, 0.5, 52.6], [0, 4.2, 0], TRIM, "SmoothPlastic"), box([52.2, 0.3, 52.2], [0, 1.2, 0], MAG2, "Neon", neon=True),
          box([42, 5, 42], [0, 6.5, 0], BODY, "Concrete"), box([42.6, 0.5, 42.6], [0, 9.2, 0], TRIM, "SmoothPlastic"), box([42.2, 0.3, 42.2], [0, 5.5, 0], CY, "Neon", neon=True),
          box([32, 6, 32], [0, 12, 0], BODY2, "Concrete"), box([32.6, 0.5, 32.6], [0, 15.2, 0], TRIM, "SmoothPlastic"), box([32.2, 0.3, 32.2], [0, 10.5, 0], MAG2, "Neon", neon=True),
          box([20, 8, 20], [0, 19, 0], BODY3, "Concrete"), box([20.6, 0.5, 20.6], [0, 23.2, 0], TRIM, "SmoothPlastic"), box([20.2, 0.3, 20.2], [0, 15.8, 0], CY, "Neon", neon=True)]
    # uneven side towers: (x, z, height, width, tone)
    for i, (x, z, h, w) in enumerate(((-14, -4, 30, 5), (14, 5, 25, 5), (-21, 9, 17, 4.4), (21, -9, 12, 4), (-11, 18, 21, 4.2), (10, -19, 10, 4.2), (-22, -16, 9, 3.6), (23, 15, 8, 3.6))):
        t = (BODY, BODY3, BODY2)[i % 3]
        o += [box([w, h, w], [x, 4 + h / 2, z], t, "Concrete"), box([w + 0.6, 0.4, w + 0.6], [x, 4 + h, z], TRIM, "SmoothPlastic"), box([w * 0.5, 2.0, w * 0.5], [x, 5 + h, z], t, "Concrete"),
              box([0.4, h * 0.65, 0.4], [x + w / 2, 4 + h * 0.4, z + w / 2], CY, "Neon", neon=True), box([0.4, h * 0.5, 0.4], [x - w / 2, 4 + h * 0.35, z + w / 2], MAG2, "Neon", neon=True), box([0.5, 0.5, 0.2], [x - w * 0.25, 4 + h * 0.7, z + w / 2], ORG, "Neon", neon=True),
              box([0.5, 0.5, 0.2], [x + w * 0.2, 4 + h * 0.45, z + w / 2], ORG, "Neon", neon=True)]
    o += [box([1.2, 2.0, 1.2], [-14, 4 + 30 + 3.2, -4], ORG, "Neon", neon=True), box([1.2, 1.6, 1.2], [-11, 4 + 21 + 3, 18], CY, "Neon", neon=True)]
    # wide glowing cyan core with jagged dark ribs, rising from the drum
    o += [box([13, 20, 13], [0, 33.5, 0], CY2, "Neon", neon=True), box([4, 20, 13.4], [0, 33.5, 0], CY, "Neon", neon=True), box([13.4, 20, 4], [0, 33.5, 0], CY, "Neon", neon=True)]
    for x, z, h in ((-7.4, -5, 18), (7.4, 5, 15), (-7.4, 5, 12), (7.4, -5, 20)):
        o += [box([2.2, h, 2.2], [x, 23.5 + h / 2, z], BODY3, "Concrete"), box([0.35, h * 0.8, 0.35], [x + math.copysign(1.1, x), 23.5 + h * 0.45, z], CY, "Neon", neon=True)]
    # upper tower, narrower, stepped
    o += [box([10, 3, 10], [0, 45.5, 0], BODY, "Concrete"), box([10.6, 0.4, 10.6], [0, 47.2, 0], TRIM, "SmoothPlastic"), box([7.4, 9, 7.4], [0, 52, 0], BODY2, "Concrete"),
          box([7.9, 0.4, 7.9], [0, 56.7, 0], TRIM, "SmoothPlastic"), box([5, 5, 5], [0, 59.4, 0], BODY3, "Concrete"), box([3.4, 4, 3.4], [0, 63.8, 0], BODY2, "Concrete")]
    # the tall central cyan beam to the top, and the pink block under the tip
    for s in (-1, 1):
        o += [box([3.0, 36, 0.4], [0, 40, s * 6.7], MAG2, "Neon", neon=True), box([2.4, 18, 0.4], [0, 54, s * 3.9], MAG2, "Neon", neon=True), box([1.2, 34, 0.5], [0, 40, s * 6.75], PINK, "Neon", neon=True)]
    o += [box([2.6, 6, 2.6], [0, 63, 0], MAG2, "Neon", neon=True), box([1.6, 4, 1.6], [0, 63, 0], PINK, "Neon", neon=True), box([2.0, 11, 2.0], [0, 70.5, 0], MAG2, "Neon", neon=True), box([1.0, 5, 1.0], [0, 77.5, 0], PINK, "Neon", neon=True)]
    # emblems on both faces
    o += emblem(-10.2, -1) + emblem(10.2, 1)
    for s in (-1, 1):
        for x in (-6, 6):
            o += [box([0.6, 0.6, 0.2], [x * 1.4, 14, s * 10.3], ORG, "Neon", neon=True), box([0.6, 0.6, 0.2], [x * 1.5, 22, s * 10.3], CY, "Neon", neon=True)]
    # ring about 1.6x the core width at about 60% height, two pink pillars crossing it
    o += ring(20, 15, RING_Y, 28, [4.6, 1.0, 1.5], MAG2)
    for sx in (-1, 1):
        o += [box([1.1, 22, 1.1], [sx * 8.4, RING_Y + 2, 0], MAG2, "Neon", neon=True), box([1.5, 1.0, 1.5], [sx * 8.4, RING_Y + 13.5, 0], PINK, "Neon", neon=True)]
    for k in range(4):
        a = k * 1.6 + 0.3
        o.append(box([0.35, 0.35, 0.35], [23 * math.cos(a), RING_Y + (k % 3) * 1.6 - 1.6, 17 * math.sin(a)], PINK if k % 2 else CYP, "Neon", neon=True))
    # hidden collide core of the old footprint
    o.append(box([12.4, 34, 12.4], [0, 17, 0], BODY2, "Metal", collide=True))
    return {"light": {"color": "9FF4FF", "range": 40, "brightness": 1.2, "at": [0, 36, 0]}, "boxes": o}


RECIPES = {"DataSpire": spire()}
