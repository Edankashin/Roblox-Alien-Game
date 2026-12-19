"""Emberfall camp forge hut, after the lower-left hut of 04_Emberfall.jpg: a wide low gold-yellow stone hut, a grey-blue slate roof stepping
up to the back with a gold rim and overhang, a gold arch round a deep glowing cyan doorway with three steps, two short vent pipes with blue
steam, two red skull banners and a lantern post beside the door."""
from shape import box

P2, P3, P4 = "544662", "3E324C", "2C2338"
G1, G2, G3, G4 = "F0B030", "D99A22", "B87A1E", "8F5A22"
SL1, SL2, SL3 = "A4ACC0", "7F88A6", "5E6686"
BR1, BR2 = "6E3228", "4A2A22"
CY, CY2, CY3 = "3FE0F0", "1F93AE", "9FF4FF"
YEL, RED, WH = "FFD65A", "D23228", "F4F0E8"
T1, T2, T3 = "E0A03A", "C98A2A", "B2741F"
OW = "FFA030"


def camp_hut():
    out = [box([24, 1.0, 15], [0, 0.5, 0], P3, "Slate", collide=True)]
    # walls: gold-yellow stone, darker base course, corner blocks
    out += [box([20, 4.6, 10], [0, 3.3, -0.5], G1, "Slate", collide=True), box([20.4, 1.2, 10.4], [0, 1.6, -0.5], G3, "Slate")]
    for x in (-10.2, 10.2):
        out += [box([1.6, 5.6, 1.6], [x, 3.8, 4.6], G2, "Slate", collide=True), box([1.6, 5.6, 1.6], [x, 3.8, -5.6], G2, "Slate")]
    for x, y, w, h in ((-7.4, 3.4, 2.6, 1.4), (-4.2, 4.6, 2.2, 1.2), (-6.0, 2.4, 2.0, 1.0), (-1.6, 3.2, 1.8, 1.2)):
        out.append(box([w, h, 0.5], [x, y, 4.75], G2, "Slate"))
    # roof: a low wide domed slate cave-roof, mixed grey and gold blocks, gold clusters at the eaves
    for y, w, d, z, c, m in ((5.9, 24.0, 13.4, 0.4, T3, "Wood"), (6.6, 22.6, 11.6, -0.2, T2, "Wood"), (7.3, 20.0, 9.6, -0.9, T1, "Wood"), (7.9, 16.0, 7.2, -1.7, T2, "Wood"), (8.5, 10.0, 4.8, -2.4, SL2, "SmoothPlastic")):
        out.append(box([w, 0.8, d], [0, y, z], c, m, collide=True))
    for x, y, z, w, d, c in ((-6, 6.8, 3.6, 3.2, 2.2, G2), (-1, 7.1, 2.0, 2.6, 2.0, SL3), (4, 6.8, 3.4, 3.4, 2.4, G1), (8, 6.8, 1.0, 2.4, 3.0, SL3), (-8.5, 7.0, -1.5, 2.6, 2.6, G2), (0, 9.0, -2.4, 3.0, 2.0, G2)):
        out.append(box([w, 0.6, d], [x, y, z], c, "Metal" if c in (G1, G2) else "Slate"))
    for x, w in ((-10.6, 2.4), (-6.0, 1.8), (-1.5, 2.2), (3.0, 1.6), (7.5, 2.4), (11.0, 2.0)):      # gold block clusters at the eaves
        out += [box([w, 1.2, 1.6], [x, 5.9, 6.6], G1, "Metal")]
    out += [box([24.6, 0.5, 0.8], [0, 5.5, 7.0], G2, "Metal"), box([0.9, 0.6, 13.6], [-12.2, 5.5, 0.4], G2, "Metal"), box([0.9, 0.6, 13.6], [12.2, 5.5, 0.4], G2, "Metal")]
    # front arch, deep cyan doorway, porch and three steps
    out += [box([2.2, 5.4, 1.4], [-4.4, 3.7, 5.2], G1, "Metal"), box([2.2, 5.4, 1.4], [4.4, 3.7, 5.2], G1, "Metal"), box([11.0, 1.5, 1.6], [0, 6.0, 5.3], G1, "Metal"), box([7.2, 1.0, 1.4], [0, 5.2, 5.2], G2, "Metal"), box([4.4, 0.8, 1.4], [0, 4.7, 5.3], G1, "Metal"), box([3.0, 0.6, 0.3], [0, 4.6, 5.1], CY2, neon=True),
            box([1.8, 1.8, 0.3], [-7.0, 3.6, 4.9], OW, neon=True), box([1.8, 1.8, 0.3], [7.0, 3.6, 4.9], OW, neon=True),
            box([6.6, 4.4, 0.4], [0, 3.2, 4.8], P4, "Slate"), box([5.6, 4.0, 0.3], [0, 3.1, 5.0], CY2, neon=True), box([4.4, 3.4, 0.3], [0, 3.1, 5.2], CY, neon=True), box([1.6, 1.8, 0.3], [0, 3.4, 5.4], CY3, neon=True),
            box([10.0, 0.5, 5.0], [0, 0.8, 7.5], P2, "Slate", collide=True), box([8.0, 0.4, 1.6], [0, 1.25, 7.0], "6A5A78", "Slate", collide=True),
            box([6.4, 0.4, 1.4], [0, 0.45, 10.0], P3, "Slate", collide=True), box([6.8, 0.4, 1.4], [0, 0.85, 8.9], "6A5A78", "Slate", collide=True),
            box([4.2, 0.12, 1.0], [0, 1.5, 7.0], CY, neon=True), box([4.6, 0.12, 1.0], [0, 0.9, 8.9], CY2, neon=True), box([4.2, 0.12, 1.0], [0, 0.7, 10.0], CY, neon=True)]
    # two short vent pipes with blue steam on a gold beam frame
    for x in (-3.6, 3.6):
        out += [box([2.6, 0.6, 2.2], [x, 9.4, -2.4], G2, "Metal"), box([2.0, 1.0, 2.0], [x, 10.2, -2.4], SL3, "Metal"), box([2.0, 0.4, 2.0], [x, 10.9, -2.4], G2, "Metal"),
                box([2.0, 0.9, 1.4], [x + 0.3, 11.6, -2.4], CY3, neon=True), box([1.4, 0.8, 1.2], [x - 0.3, 12.4, -2.3], CY, neon=True)]
    # red skull banners on poles either side of the door, a lantern post at the left
    for x in (-13.0, 13.0):
        out += [box([0.6, 8.0, 0.6], [x, 4.0, 8.4], BR2, "Wood"), box([3.6, 0.5, 0.5], [x, 7.8, 8.4], G1, "Metal"), box([3.0, 4.6, 0.3], [x, 5.2, 8.4], RED, "Fabric"), box([2.2, 0.8, 0.3], [x, 2.5, 8.4], RED, "Fabric"),
                box([1.4, 1.1, 0.2], [x, 6.0, 8.6], WH, neon=True), box([0.4, 0.4, 0.2], [x - 0.35, 5.9, 8.7], RED), box([0.4, 0.4, 0.2], [x + 0.35, 5.9, 8.7], RED)]
    out += [box([0.6, 6.0, 0.6], [-6.4, 3.5, 9.6], BR2, "Wood"), box([1.8, 0.5, 1.8], [-6.4, 6.6, 9.6], G2, "Metal"), box([1.3, 1.8, 1.3], [-6.4, 7.7, 9.6], YEL, neon=True), box([1.8, 0.5, 1.8], [-6.4, 8.8, 9.6], G2, "Metal"),
            box([3.4, 1.8, 2.2], [6.2, 1.9, 8.6], SL2, "Slate", collide=True), box([3.6, 0.4, 2.4], [6.2, 3.0, 8.6], SL1, "Slate"), box([0.9, 0.9, 0.3], [6.2, 1.9, 9.8], YEL, neon=True), box([2.0, 1.4, 2.0], [8.8, 1.7, 7.2], G3, "Slate", collide=True),
            box([1.6, 4.0, 1.6], [14.6, 2.4, 1.0], "B04AE0", neon=True), box([1.2, 2.8, 1.2], [13.4, 1.9, 2.4], "E3A0FF", neon=True), box([1.0, 2.2, 1.0], [15.8, 1.6, 2.6], "8A2FD0", neon=True), box([2.6, 0.8, 2.4], [14.6, 0.4, 1.8], P4, "Slate")]
    return out


RECIPES = {"CampHut": {"boxes": camp_hut(), "light": {"color": "7FE8F0", "range": 24, "brightness": 1.4, "at": [0, 4, 9]}}}
