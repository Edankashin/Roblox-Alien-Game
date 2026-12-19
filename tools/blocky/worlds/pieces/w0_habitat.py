"""Starhaven habitat dome, after the small glass domes on the right of 00_Starhaven.jpg: a low round dome on a small grassy purple rock plinth,
a ring of cream stone blocks, deep violet-blue glass with ribs and a glowing cyan alien shape inside, a gold rim, a cream upper cap tier with a
small gold cap, and a front door in a wooden frame under a gold rim."""
import math

from shape import box

CR1, CR2, CR3 = "E6DDF5", "D8CCEA", "C4B6DC"
STONE = "EADFC8"
GL1, GL2 = "8C94EC", "7C86E4"
CY, CY2 = "5FE3F5", "9FF4FF"
GOLD, GOLD2 = "F5B83A", "D9952A"
WOOD, WOOD2 = "A56B3C", "774A2A"
ROCK1, ROCK2, GR1, GR2 = "8C7AA8", "A090BC", "8CB84A", "6FA03C"
T = math.tan(math.pi / 8)


def pos(r, a):
    t = math.radians(a)
    return r * math.cos(t), -r * math.sin(t)


def habitat():
    out = [box([21, 3.2, 21], [0, -0.6, 0], ROCK1, "Slate", collide=True), box([18, 2.0, 18], [0, 1.0, 0], ROCK2, "Slate", collide=True),
           box([21.4, 0.5, 21.4], [0, 1.9, 0], STONE, "Slate"), box([7, 0.4, 3], [-8, 2.2, 8.5], GR1)]
    # cream ring of blocks at the base (y 2.1..4.1), the front gap is the doorway
    for s in range(8):
        if s == 6:
            continue
        a = 45.0 * s
        x, z = pos(10.4, a)
        out.append(box([1.6, 2.0, 2 * 10.4 * T * 1.02], [x, 3.1, z], STONE if s % 2 else "DCCFB2", "Slate", yaw=a, collide=True))
    # gold rim at the foot of the glass
    for s in range(8):
        if s == 6:
            continue
        a = 45.0 * s
        x, z = pos(9.7, a)
        out.append(box([0.9, 0.45, 2 * 9.7 * T * 1.02], [x, 4.3, z], GOLD, "Metal", yaw=a))
    # glass wall y 4.5..11.5 (about 15% taller), translucent; the two panes beside the door are open onto crystal clusters
    for s in range(8):
        a = 45.0 * s
        x, z = pos(9.2, a)
        if s not in (5, 6, 7):
            out.append(box([0.6, 7.0, 2 * 9.2 * T * 0.92], [x, 8.0, z], GL2 if s % 2 else GL1, "Glass", yaw=a))
        xc, zc = pos(9.2 / math.cos(math.pi / 8), a + 22.5)
        out.append(box([1.1, 7.2, 1.1], [xc, 8.0, zc], CR1, "Slate", yaw=a + 22.5))
    for sa in (180, 0):
        x, z = pos(9.35, sa)
        out += [box([1.0, 2.2, 3.4], [x, 6.3, z], CY, neon=True, yaw=sa), box([1.1, 1.6, 2.2], [x, 8.2, z], CY2, neon=True, yaw=sa)]
    for x, z, h in ((-5.2, 5.0, 2.6), (5.0, 4.6, 3.2)):
        out += [box([2.6, h, 2.2], [x, 4.5 + h / 2, z], CY, neon=True), box([1.4, 1.6, 1.4], [x + 0.2, 4.5 + h + 0.6, z], CY2, neon=True)]
    # roof: three stepped rings
    for s in range(8):
        a = 45.0 * s
        x, z = pos(8.2, a)
        out.append(box([2.0, 2.0, 2 * 8.2 * T * 1.14], [x, 12.6, z], CR1 if s % 2 else CR3, "Slate", yaw=a))
    out += [box([12.0, 1.4, 12.0], [0, 14.3, 0], CR2, "Slate"), box([12.0, 1.4, 12.0], [0, 14.3, 0], CR2, "Slate", yaw=45),
            box([8.0, 1.3, 8.0], [0, 15.6, 0], CR1, "Slate"), box([8.0, 1.3, 8.0], [0, 15.6, 0], CR1, "Slate", yaw=45),
            box([5.0, 0.9, 5.0], [0, 16.7, 0], GOLD, "Metal"), box([1.6, 1.0, 1.6], [0, 17.6, 0], GOLD2, "Metal")]
    # door 7 studs tall in a posted timber porch frame, gold rim above
    out += [box([1.1, 7.6, 1.2], [-3.0, 5.9, 10.4], WOOD, "WoodPlanks"), box([1.1, 7.6, 1.2], [3.0, 5.9, 10.4], WOOD, "WoodPlanks"), box([7.4, 1.0, 1.4], [0, 9.9, 10.4], WOOD2, "WoodPlanks"),
            box([4.9, 7.0, 0.6], [0, 5.6, 10.2], WOOD2, "WoodPlanks"), box([8.0, 0.5, 1.0], [0, 10.6, 10.5], GOLD, "Metal"), box([0.5, 0.5, 0.3], [1.5, 5.6, 10.6], CY2, neon=True)]
    return out


RECIPES = {"HavenHabitat": {"boxes": habitat(), "light": {"color": "BFD8FF", "range": 18, "brightness": 1, "at": [0, 6, 0]}}}
