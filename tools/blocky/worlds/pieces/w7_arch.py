"""Eclipse Archway and Ring Ruin, after the 'Eclipse Archway' panel of 07_The_Eclipse.jpg: a near-circular broken ring of mauve-grey stone blocks,
a glowing gold lining on its inner face, the right side shattered with a gap high on the right, rubble heaped at both feet."""
import math
from shape import arc, box, turn

ST = ["A89CC8", "8C80AE", "B8B0D8", "6E6490"]   # mauve-grey stone
DKS = "40386A"
GD, GD2, GD3 = "FFD43A", "F0A828", "FFE890"
SL = "Slate"


def ring(cy, R, spans, thick=3.4, deep=4.2, n=None, seed=0):
    out = []
    for a0, a1 in spans:
        c = max(2, round((a1 - a0) / 15))
        out += arc(R, (0, cy, 0), a0, a1, c, [(a1 - a0) / c * math.pi / 180 * R * 1.22, thick, deep], ST, SL, collide=True)
    return out


def lining(cy, r, spans, deep=4.4):
    out = []
    for a0, a1 in spans:
        c = max(2, round((a1 - a0) / 14))
        out += arc(r, (0, cy, 0), a0, a1, c, [(a1 - a0) / c * math.pi / 180 * r * 0.98, 0.9, deep], [GD, GD2], "SmoothPlastic")
        out += arc(r - 0.5, (0, cy, 0), a0 + 4, a1 - 4, max(1, c // 2), [(a1 - a0 - 8) / max(1, c // 2) * math.pi / 180 * r * 0.8, 0.3, deep - 0.6], [GD3], "Neon")
    return out


def archway():
    cy, R = 11.0, 8.6
    out = ring(cy, R, [(95, 270), (278, 330), (345, 380), (38, 72)])
    # shattered second layer (stepped, thicker, lumpy)
    for a, s in ((125, 2.6), (170, 2.9), (215, 2.2), (60, 2.0)):
        t = math.radians(a)
        r = R + 1.7
        out.append(box([s, 2.0, 3.4], [r * math.cos(t), cy + r * math.sin(t), -0.3], ST[(a // 5) % 4], SL, roll=(a + 90) % 360, collide=True))
    for a in (160, 200):
        t = math.radians(a)
        out.append(box([1.8, 1.6, 4.6], [(R - 0.5) * math.cos(t), cy + (R - 0.5) * math.sin(t), 0], DKS, SL, roll=(a + 90) % 360))
    out += lining(cy, R - 2.1, [(100, 250), (290, 330), (40, 70)])
    # rubble heaps at both feet
    out += [box([8, 2.0, 6], [-9, 1.0, 0], ST[3], SL, collide=True), box([6, 2.4, 5], [-9.4, 3.2, 0], ST[1], SL, collide=True), box([4, 2.0, 4], [-8.2, 5.2, 0.4], ST[0], SL, collide=True),
            box([7, 1.8, 6], [9, 0.9, 0], ST[3], SL, collide=True), box([4.6, 2.0, 4.6], [9.8, 2.6, 0], ST[1], SL, collide=True), 
            box([4, 1.2, 5], [0, 0.6, 0], ST[3], SL, collide=True), box([2.6, 1.6, 2.6], [-3.6, 0.8, 3.4], ST[0], SL, yaw=25.0), box([2.4, 1.2, 2.4], [12.2, 0.6, 2.8], ST[1], SL, yaw=30.0)]
    out += [box([1.4, 1.0, 1.2], [-7.0, 6.0, 2.2], GD, "SmoothPlastic"), box([1.2, 2.0, 1.0], [8.4, 5.0, 2.5], GD2, "SmoothPlastic"), box([2.0, 1.0, 1.4], [-6.8, 2.6, 3.0], GD2, "SmoothPlastic")]
    return out


def ring_ruin():
    """The same ring, a smaller broken quarter set on a plinth."""
    cy, R = 9.0, 7.2
    out = [box([14, 1.0, 6], [0, 0.5, 0], ST[3], SL, collide=True), box([10, 1.2, 5], [-2, 1.6, 0], ST[1], SL, collide=True)]
    out += turn(ring(0, R, [(100, 250), (300, 340), (50, 80)], 3.0, 3.8), at=(0, cy, 0))
    out += turn(lining(0, R - 1.9, [(105, 245), (50, 80)], 4.0), at=(0, cy, 0))
    out += [box([3, 1.6, 3], [8.5, 1.8, 0.5], ST[0], SL, yaw=25.0), box([2, 1.2, 2], [-9.0, 1.6, 2.6], ST[2], SL, yaw=40.0), box([1.4, 1.0, 1.2], [-7, 3.4, 2.5], GD2)]
    return out


RECIPES = {"EclipseArchway": {"boxes": archway()}, "RingRuin": {"boxes": ring_ruin()}}
