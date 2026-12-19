"""Eclipse void crystals and rune columns, after the 07 board: a faceted violet crystal fan on grey stone, and a dark-grey rune pillar with gold bands and a lit diamond rune."""
from shape import box, turn

ST = ["A7A3B6", "8A86A0", "6E6A88"]   # board stone greys (light, mid, dark)
SL = "Slate"
GD, GD2 = "F8D24A", "D8A030"
MOSS = "8CC83C"
V1, V2, V3, TIP = "B85CF0", "CE78FF", "E8B4FF", "F4D4FF"
RUNE = "D8A8FF"


def spike(h, w, at, roll=0.0, yaw=0.0):
    """One faceted crystal: wide lit body, a narrower shoulder, a pale point; a neon core shows through."""
    g = [box([w, h * 0.5, w * 0.85], [0, h * 0.25, 0], V1), box([w * 0.78, h * 0.3, w * 0.68], [0, h * 0.62, 0], V2),
         box([w * 0.46, h * 0.2, w * 0.4], [0, h * 0.87, 0], V3), box([w * 0.2, h * 0.12, w * 0.2], [0, h * 1.0, 0], TIP),
         box([w * 0.4, h * 0.62, w * 0.4], [0, h * 0.34, 0], "D060FF", neon=True)]
    return turn(g, yaw=yaw, roll=roll, at=at)


def cluster():
    out = [box([8, 1.2, 6.6], [0, 0.6, 0], ST[2], SL, collide=True), box([6.4, 1.0, 5.4], [0.2, 1.7, 0.1], ST[1], SL, collide=True),
           box([2.4, 0.9, 2.4], [3.4, 1.55, 1.9], ST[0], SL), box([2.0, 0.8, 2.2], [-3.3, 1.5, -1.8], ST[1], SL),
           box([1.0, 0.5, 1.0], [-2.6, 2.4, 2.1], MOSS), box([1.6, 0.35, 0.7], [0.5, 2.3, 2.9], GD)]
    out += spike(10, 3.4, (0, 2.2, 0), yaw=12)
    out += spike(7, 2.4, (-2.4, 2.0, 0.8), roll=24, yaw=-10)
    out += spike(8, 2.4, (2.5, 2.0, -0.5), roll=-20, yaw=20)
    out += spike(4.6, 1.8, (0.9, 2.0, 2.0), roll=-30)
    return out


def pillar(h, w, base_h, cap=True):
    """Dark-grey pillar block with gold bands, a lit diamond rune over a gold V, a stepped grey capital."""
    out = [box([w + 1.8, 0.9, w + 1.8], [0, 0.45, 0], ST[1], SL, collide=True), box([w + 0.9, 0.7, w + 0.9], [0, 1.25, 0], GD2),
           box([w, h - 3.2, w], [0, 1.6 + (h - 3.2) / 2, 0], ST[2], SL, collide=True),
           box([0.7, h - 3.4, 0.7], [-w / 2, 1.7 + (h - 3.4) / 2, w / 2], ST[1], SL), box([0.7, h - 3.4, 0.7], [w / 2, 1.7 + (h - 3.4) / 2, w / 2], ST[1], SL),
           box([w * 0.5, w * 0.5, 0.25], [0, h * 0.62, w / 2 + 0.05], RUNE, neon=True, roll=45.0), box([w * 0.1, h * 0.14, 0.3], [-w * 0.14, h * 0.4, w / 2 + 0.05], GD, neon=True), box([w * 0.1, h * 0.14, 0.3], [w * 0.14, h * 0.4, w / 2 + 0.05], GD, neon=True),
           box([w * 0.4, 0.3, 0.3], [0, h * 0.3, w / 2 + 0.05], GD, neon=True),
           box([w + 0.5, 0.45, w + 0.5], [0, h * 0.82, 0], GD)]
    if cap:
        out += [box([w + 1.2, 0.9, w + 1.2], [0, h - 1.0, 0], ST[0], SL, collide=True), box([w + 0.6, 0.5, w + 0.6], [0, h - 0.3, 0], GD),
                box([w * 0.45, 0.6, w * 0.45], [-0.7, h + 0.25, 0.5], ST[1], SL)]
    return out


RECIPES = {"VoidCrystal": {"boxes": cluster()}, "RuneColumn": {"boxes": pillar(12, 3.0, 0)}}
