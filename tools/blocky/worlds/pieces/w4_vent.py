"""Emberfall Cooling Vent tower after the board: rubble stepped base, a square dark stone shaft with four gold-emblem banners over glowing cyan slots,
a wide overhanging cap with gold trim and a crystal flame cluster on top."""
from shape import box

ST1, ST2, ST3, ST4 = "8A98B8", "62709A", "4C5878", "3A4560"     # blue-grey slate, light courses to dark (sunset light darkens it toward #4A5068)
GD, GD2, OR, OR2 = "F0AA3C", "D98A2E", "FF8A28", "FF6A1E"
CY, CY2, CY3, WH = "3FE0F0", "1F93AE", "9FF4FF", "F2FFFF"


def tower():
    out = [box([12.4, 1.2, 12.4], [0, 0.6, 0], ST3, "Plaster", collide=True), box([11.0, 1.2, 11.0], [0, 1.8, 0], ST1, "Plaster", collide=True),
           box([9.6, 1.2, 9.6], [0, 3.0, 0], ST2, "Plaster", collide=True)]
    for x, z, w, h in ((-5.4, -5.6, 2.2, 2.4), (5.2, -5.4, 1.8, 1.8), (-5.0, 5.4, 2.0, 2.0), (5.4, 5.6, 2.2, 2.6), (0.6, -6.3, 1.6, 1.0)):   # rubble
        out.append(box([w, h, w], [x, 0.6 + h / 2, z], ST4, "Plaster", collide=True))
    out += [box([1.4, 0.9, 0.6], [-2.2, 0.7, -6.3], OR, neon=True), box([1.0, 0.7, 0.6], [3.4, 0.6, -6.3], OR2, neon=True), box([0.6, 0.8, 1.4], [6.3, 0.7, 1.2], OR, neon=True)]   # lava-lit cracks
    for sx, sz in ((-1, -1), (1, -1), (-1, 1), (1, 1)):   # small buttresses
        out.append(box([1.2, 1.6, 1.2], [4.9 * sx, 4.4, 4.9 * sz], ST3, "Plaster", collide=True))
    out += [box([7.6, 9.0, 7.6], [0, 8.1, 0], ST2, "Plaster", collide=True), box([8.2, 0.8, 8.2], [0, 5.6, 0], ST1, "Plaster"), box([8.2, 0.8, 8.2], [0, 11.6, 0], ST1, "Plaster")]
    for sx, sz in ((-1, -1), (1, -1), (-1, 1), (1, 1)):   # big stone corner blocks
        out.append(box([2.0, 8.4, 2.0], [3.0 * sx, 8.4, 3.0 * sz], ST1, "Plaster", collide=True))
    for sign in (-1, 1):  # front and back: two tall cyan columns under two winged gold crests
        z = 3.9 * sign
        for x in (-1.5, 1.5):
            out += [box([1.5, 6.4, 0.3], [x, 8.6, z], CY, neon=True), box([3.0, 0.7, 0.3], [x, 12.0, z], GD2, neon=True),
                    box([1.2, 1.6, 0.35], [x, 11.9, z + 0.05 * sign], GD, neon=True), box([0.5, 0.5, 0.35], [x, 12.0, z + 0.1 * sign], OR, neon=True)]
    for sign in (-1, 1):
        out.append(box([0.3, 6.4, 1.5], [3.9 * sign, 8.6, 0], CY, neon=True))
    out += [box([7.4, 0.8, 7.4], [0, 12.4, 0], ST3, "Plaster"), box([9.8, 1.5, 9.8], [0, 13.5, 0], ST2, "Plaster", collide=True), box([10.2, 0.8, 10.2], [0, 14.65, 0], ST1, "Plaster"),
            box([9.9, 0.4, 0.3], [0, 13.5, -4.95], OR, neon=True), box([9.9, 0.4, 0.3], [0, 13.5, 4.95], OR, neon=True)]
    out += [box([6.6, 0.5, 6.6], [0, 15.3, 0], CY2, neon=True), box([1.8, 5.2, 1.8], [-2.4, 18.2, 1.6], CY, neon=True), box([2.0, 7.4, 2.0], [-0.6, 19.3, -1.2], CY3, neon=True),
            box([1.8, 6.2, 1.8], [1.6, 18.7, 1.6], CY, neon=True), box([1.5, 4.0, 1.5], [3.0, 17.6, -1.8], CY3, neon=True), box([1.6, 8.4, 1.6], [0.2, 19.7, 0.6], CY, neon=True),
            box([1.2, 3.2, 1.2], [-3.4, 17.0, -2.6], CY, neon=True)]
    for sx, sz in ((-1, -1), (1, -1), (-1, 1), (1, 1)):   # small crystals on the corner turrets
        out.append(box([0.9, 1.8, 0.9], [4.4 * sx, 16.2, 4.4 * sz], CY3, neon=True))
    return out


RECIPES = {"CoolingVentStation": {"boxes": tower(), "light": {"color": "7FE8F0", "range": 40, "brightness": 2.0, "at": [0, 10, 0]}}}
