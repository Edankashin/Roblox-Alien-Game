from common import *
CY, CZ = 17.5, 7
sh = Part("shell")
def depth(r):
    return 5 if r <= 9.2 else (4 if r <= 11.3 else 3)
for y in range(0, 33):
    for z in range(-10, 22):
        dy, dz = y - CY, z - CZ
        r = math.hypot(dy, dz)
        if r > 13: continue
        th = math.atan2(dz, dy)  # angle
        hm = depth(r)
        # colour on the face
        if r <= 9.2:
            if r <= 1.8: c = P["lime"]
            elif r > 8.4: c = P["teal_light"]
            else:
                ph = ((r - 3.6 * th / (2 * math.pi)) / 3.6) % 1.0
                c = P["lime"] if ph < 0.36 else P["teal"]
        elif r <= 11.3:
            seg = int((th + math.pi) / (2 * math.pi) * 12)
            c = P["steel_light"] if seg % 4 in (1, 2) else P["steel"]
        else:
            seg = int((th + math.pi) / (2 * math.pi) * 20)
            c = P["steel_dark"] if seg % 2 == 0 else P["steel"]
            if seg in (4, 5): c = P["teal"] if r < 12.8 else P["teal_light"]
            if abs(r - 11.3) < 0.6 or seg % 5 == 0 or abs(r - 13) < 0.5: c = P["steel_ink"]
        for x in range(hm - 1, hm + 1):
            sh.set(x, y, z, c)
        if r >= 11.3:
            for x in range(0, hm - 1):
                sh.set(x, y, z, P["steel"] if r > 12.2 else P["steel_dark"])
        elif r >= 8.5:
            for x in range(1, hm - 1):
                sh.set(x, y, z, P["steel_dark"])
        # raised arc plates on the steel ring
        if 9.2 < r <= 11.3:
            seg = int((th + math.pi) / (2 * math.pi) * 12)
            if seg % 4 in (1, 2):
                sh.set(hm + 1, y, z, P["steel_light"] if abs(r - 10.35) > 0.5 else (P["lime"] if seg % 4 == 1 and th > 0 else P["steel_ink"]))
# rim band
for y in range(0, 34):
    for z in range(-10, 22):
        r = math.hypot(y - CY, z - CZ)
        if 13 < r <= 14:
            th = math.atan2(z - CZ, y - CY)
            seg = int((th + math.pi) / (2 * math.pi) * 24)
            for x in range(-1, 3):
                sh.set(x, y, z, P["steel_dark"] if seg % 3 == 0 else P["steel_light"])
# bolts on the face
for ang in (200, 260, 320, 150):
    a = math.radians(ang)
    y0, z0 = round(CY + 10.3 * math.cos(a)), round(CZ + 10.3 * math.sin(a))
    for dy in (-1, 0, 1):
        for dz in (-1, 0, 1):
            sh.set(6, y0 + dy, z0 + dz, P["steel_light"] if (abs(dy) + abs(dz)) < 2 else P["steel_dark"])
sh.mirror_x()
save(sh)
# beacon
bc = Part("beacon")
for y, rad, c in ((30, 3.5, P["steel_light"]), (31, 3.5, P["teal"]), (32, 2.5, P["steel"])):
    bc.cylinder((CX + 2.5, y, CZ - 3), rad, 1, c)
bc.cylinder((CX + 2.5, 33, CZ - 3), 0.4, 3, P["mint_dark"])
bc.box((-2, 36, 2), (0, 37, 4), P["lime_light"])
save(bc)
