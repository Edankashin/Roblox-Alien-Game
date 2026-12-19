"""Neon Nexus plaza hologram fountain, after 03_Neon_Nexus.jpg (centre bottom of the hero): a low dark-slate octagon basin with chamfered corners,
small gold trim and cyan glow strips round a thin cyan pool; an 8-sided clear glass column (front pane left out) with cyan neon edges, a faint
white-cyan alien skull standing inside, and a stepped glowing cyan tip."""
import math
from shape import box

NAVY, INK, VIO, VIO2, VIO3 = "3E4258", "2A2D40", "6A6490", "575280", "3F3A5C"
SKULL = "40C8F0"
GOLD = "E8B030"
CY, CY2, CY3, GLASS = "5FE3F5", "1BA9D8", "A8F4FF", "6AD8FF"
WHITE, PALE = "F2EEF8", "DDF8FF"


def ring(apothem, size, y, colour, material, skip=(), every=45, off=0, **kw):
    out = []
    for k in range(8):
        if k in skip:
            continue
        a = math.radians(k * every + off)
        out.append(box(size, [apothem * math.sin(a), y, apothem * math.cos(a)], colour, material, yaw=float(k * every + off), **kw))
    return out


def holo_fountain():
    out = [box([6.4, 0.3, 6.4], [0, 0.15, 0], VIO3, "Concrete", collide=True)]
    # low purple-slate octagon rim (chamfered corners), tones alternate, gold trim on four, glowing cyan strips on the other four
    for k, t in enumerate(ring(3.0, [2.9, 0.6, 1.1], 0.6, VIO, "Concrete", collide=True)):
        t["color"] = VIO if k % 2 == 0 else VIO2
        out.append(t)
    out += ring(3.58, [1.8, 0.25, 0.1], 0.55, CY, "Neon", skip=(0, 2, 4, 6), neon=True, off=0, every=45)
    out += ring(3.58, [1.2, 0.14, 0.1], 0.55, GOLD, "SmoothPlastic", skip=(1, 3, 5, 7))
    out += [box([4.8, 0.1, 4.8], [0, 0.82, 0], CY2, "Neon", neon=True), box([4.8, 0.1, 4.8], [0, 0.82, 0], CY, "Neon", neon=True, yaw=45.0)]
    # glass column: apothem 1.25 (width 2.5), 5.25 tall; seven cyan-blue panes, front left out; deeper cyan rim top and bottom
    y0, h = 0.9, 5.25
    out += ring(1.25, [1.05, h, 0.14], y0 + h / 2, GLASS, "Glass", skip=(0,))
    for k in range(8):
        a = math.radians(22.5 + 45 * k)
        out.append(box([0.14, h + 0.1, 0.14], [1.35 * math.sin(a), y0 + h / 2, 1.35 * math.cos(a)], CY2, "Neon", neon=True))
    out += [box([2.2, 0.15, 2.2], [0, y0 + 0.05, 0], CY2, "Neon", neon=True), box([2.2, 0.15, 2.2], [0, y0 + 0.05, 0], CY2, "Neon", neon=True, yaw=45.0)]
    # clear alien skull of mid-cyan blocks inside: wide cranium, narrower jaw, chin, dark slanted eyes, nose slit
    sy = y0 + 3.3
    out += [box([2.0, 1.2, 0.3], [0, sy + 0.5, 0], SKULL, "Neon", neon=True), box([1.4, 0.8, 0.3], [0, sy - 0.5, 0], SKULL, "Neon", neon=True), box([0.7, 0.5, 0.3], [0, sy - 1.15, 0], SKULL, "Neon", neon=True),
            box([0.6, 0.45, 0.2], [-0.5, sy + 0.4, 0.2], INK), box([0.6, 0.45, 0.2], [0.5, sy + 0.4, 0.2], INK), box([0.25, 0.3, 0.2], [0, sy - 0.2, 0.2], INK),
            box([1.0, 0.12, 0.2], [0, sy - 0.75, 0.2], INK)]
    # stepped glowing cyan tip
    top = y0 + h
    out += [box([2.7, 0.2, 2.7], [0, top + 0.1, 0], CY2, "Neon", neon=True), box([1.9, 0.35, 1.9], [0, top + 0.37, 0], CY, "Neon", neon=True),
            box([1.2, 0.35, 1.2], [0, top + 0.72, 0], CY3, "Neon", neon=True), box([0.6, 0.35, 0.6], [0, top + 1.07, 0], CY, "Neon", neon=True)]
    return {"light": {"color": CY, "range": 26, "brightness": 1.4, "at": [0, 4, 0]}, "boxes": out}


RECIPES = {"HoloFountain": holo_fountain()}
