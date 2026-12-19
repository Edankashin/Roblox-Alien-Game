"""Starhaven hangar vault, after the top-left hero of 00_Starhaven.jpg: a deep round-topped barrel tunnel in cream and grey stone (3 stepped layers),
a gold band round the rim, gold keystone and side pillars, rib arches with cyan neon, a violet-pink glowing floor, a rounded closed back, a gold
vehicle with white and blue panels, and a raised wooden deck with railing and stair. Opening faces +Z; tunnel runs back along -Z."""
import math

from shape import arc, box, turn

C1, C2, C3 = "E8E0D0", "D9D0BC", "BDB8B4"
G1, G2 = "F0B030", "D99A22"
W1, W2 = "B07840", "7A4C2A"
CY, VIO = "5FE8F8", "B060F0"
DK = 2.5            # deck top
CYC = 8.0           # arch centre height
R = 10.0            # inner radius = half the opening width
D = 30.0            # tunnel depth


def vehicle():
    """Wedge-nosed gold car, 14 long (z), 6.4 wide, 5.4 tall, nose at +z."""
    Y, B, W, BL, GL = "F0B030", "D99A22", "F4F4FA", "2F5FC0", "5FE8F8"
    v = [box([6.4, 1.6, 14], [0, 1.8, 0], Y), box([6.6, 0.5, 14.2], [0, 1.0, 0], B), box([6.2, 0.9, 2.6], [0, 2.4, 7.6], Y), box([5.8, 0.6, 2.6], [0, 2.1, 8.8], W),
         box([5.8, 1.7, 7.0], [0, 3.5, -1.2], Y), box([5.9, 1.0, 5.6], [0, 3.6, -1.2], GL, neon=True), box([5.0, 0.7, 5.0], [0, 4.6, -1.2], W), box([5.4, 1.0, 2.4], [0, 3.1, 3.8], W),
         box([4.6, 0.5, 2.6], [0, 4.2, 3.8], GL, neon=True), box([6.5, 0.8, 0.6], [0, 1.6, -7.0], BL), box([0.3, 0.8, 11], [3.25, 2.0, 0.0], BL), box([0.3, 0.8, 11], [-3.25, 2.0, 0.0], BL),
         box([1.4, 0.5, 0.4], [-2, 2.3, 9.9], "FFE9A0", neon=True), box([1.4, 0.5, 0.4], [2, 2.3, 9.9], "FFE9A0", neon=True), box([6.0, 0.7, 0.5], [0, 2.9, -7.1], "E04848", neon=True)]
    for sx in (-1, 1):
        for z in (-4.6, 5.2):
            v += [box([1.1, 2.2, 2.2], [sx * 3.4, 1.1, z], "3A4A78")]
    return v


def hangar():
    out, z0 = [], 0.0  # z0 = front face
    # barrel shell, three stepped layers (each starts further back at the front)
    for r, th, cols, cnt, front in ((R + 1.1, 2.2, ("5A5278", "4E4670", "625A82"), 9, 0.0), (R + 3.3, 2.2, ("B8B0D0", "A79EC4", "B8B0D0", "9C94BC"), 11, -1.2), (R + 5.5, 2.2, ("C2BAD8", "A79EC4", "B8B0D0", "9C94BC"), 11, -2.6)):
        deep = D + front
        out += arc(r, (0, CYC, front - deep / 2), 0, 180, cnt, [math.pi * r / cnt * 1.12, th, deep], list(cols))
    # straight walls under the arch, three layers
    for i, c in enumerate(("5A5278", "B8B0D0", "A79EC4")):
        x, f = R + 1.1 + i * 2.2, (0, 1.2, 2.6)[i]
        for s_ in (-1, 1):
            out.append(box([2.2, CYC - DK, D - f], [s_ * x, DK + (CYC - DK) / 2, -(f + D) / 2], c, collide=True))
    # gold rim band on the front face, keystone and side pillars
    out += arc(R + 1.1, (0, CYC, -0.2), 0, 180, 9, [math.pi * (R + 1.1) / 9 * 1.1, 2.2, 2.4], [C1, C2])
    out += arc(R + 3.3, (0, CYC, -0.8), 0, 180, 11, [math.pi * (R + 3.3) / 11 * 1.1, 2.2, 1.6], [C2, C1, C3])
    out += arc(R + 5.6, (0, CYC, -2.2), 0, 180, 17, [math.pi * (R + 5.6) / 17 * 1.1, 1.3, 0.9], [G1, G2])
    out += [box([3.6, 3.6, 2.4], [0, CYC + R + 5.6, -1.4], G1), box([1.6, 1.6, 0.6], [0, CYC + R + 5.6, -0.1], "FFE9A0", neon=True), box([4.6, 1.0, 2.6], [0, CYC + R + 7.6, -1.4], G2)]
    for s in (-1, 1):
        out += [box([2.0, CYC - DK + 0.4, 2.0], [s * (R + 5.5), DK + (CYC - DK) / 2, -1.6], G1, collide=True), box([2.6, 0.8, 2.6], [s * (R + 5.5), CYC + 0.4, -1.6], G2), box([1.0, 1.0, 0.5], [s * (R + 5.5), DK + 2.2, -0.6], "FFE9A0", neon=True)]
    # rib arches with cyan neon strips
    for z in (-5.0, -11.0, -17.0, -23.5):
        out += arc(R - 0.4, (0, CYC, z), 0, 180, 7, [4.7, 0.9, 1.3], ["B8B2C8", "A9A3BC"])
        for a in (50, 130):
            t = math.radians(a)
            out.append(box([2.6, 0.5, 0.6], [(R - 1.0) * math.cos(t), CYC + (R - 1.0) * math.sin(t), z + 0.1], CY, neon=True, roll=(a + 90) % 360))
    # closed rounded back: stacked slabs, darker violet-grey stone
    for i, (y, w, c) in enumerate(((DK + 2.0, 2 * R, "9A8CC0"), (CYC + 1.0, 2 * R, "8F80B8"), (CYC + 4.0, 2 * (R * R - 16) ** 0.5, "9A8CC0"), (CYC + 6.8, 2 * (R * R - 46) ** 0.5, "8F80B8"), (CYC + 8.5, 2 * (R * R - 72) ** 0.5, "A294C8"), (CYC + 9.5, 5.0, "8F80B8"))):
        out.append(box([w, 3.0 if i < 3 else 2.0, 1.5], [0, y + 0.0, -D + 0.6], c, collide=(i < 2)))
    out += [box([3.4, 3.6, 0.5], [0, CYC + 3.0, -D + 1.6], "6FD8F0", neon=True)]
    # floor and deck
    out += [box([2 * R + 8, DK, D + 12], [0, DK / 2, (12 - D) / 2], W1, "Wood", collide=True), box([2 * R, 0.2, D], [0, DK + 0.1, -D / 2], "4A4468"), box([0.8, 0.2, D - 1], [-R + 0.8, DK + 0.25, -D / 2], VIO, neon=True), box([0.8, 0.2, D - 1], [R - 0.8, DK + 0.25, -D / 2], VIO, neon=True), box([2 * R + 8.2, 0.4, 12.2], [0, DK - 0.2, 6], W2, "Wood")]
    out += [box([13, 0.6, 17], [0, DK + 0.3, -11], "6A5CA0", collide=True), box([0.5, 0.15, 17.4], [-6.8, DK + 0.6, -11], VIO, neon=True), box([0.5, 0.15, 17.4], [6.8, DK + 0.6, -11], VIO, neon=True)]
    # vehicle, turned a little, on the glow pad
    out += turn(vehicle(), yaw=72, at=(0, DK + 1.2, -11), scale=1.05)
    # tall post rail along the deck front and left side, stair gap on the right
    for x in (-13.0, -8.0, -3.0, 1.5, 4.2, 11.8):
        out.append(box([0.8, 3.0, 0.8], [x, DK + 1.5, 11.6], W2, "Wood"))
    out += [box([14.9, 0.5, 0.5], [-5.4, DK + 2.6, 11.6], W1, "Wood"), box([0.8, 3.0, 0.8], [-13.0, DK + 1.5, 6.0], W2, "Wood"), box([0.5, 0.5, 5.6], [-13.0, DK + 2.6, 8.8], W1, "Wood")]
    # stair, 7.5 wide, down the front on the right
    out += [box([7.5, 0.5 * i, 1.4], [8.0, 0.25 * i, 12.0 + 1.4 * (5 - i) + 0.7], (C1, C2)[i % 2], collide=True) for i in range(1, 6)]
    out += [box([0.5, 2.0, 0.5], [12.0, 1.0 + 0.4, 17.6], W2, "Wood"), box([0.5, 0.5, 7.4], [12.0, 3.0, 14.4], W1, "Wood")]
    return out


RECIPES = {"HavenHangar": {"boxes": hangar()}}
