import sys, math, json
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/trial/Pebblet"
P = json.load(open(W + "/spec.json"))["palette"]
body = Part.load(W + "/parts/body.json")
# cairn
cairn = Part("cairn")
cairn.ellipsoid((-0.5, 26, 0), (5, 2.5, 4.5), P["rock"], shell=2.5)
for k in list(cairn.cells):
    x, y, z = k
    if y >= 27: cairn.set(x, y, z, P["rock_light"])
    elif y <= 24: cairn.set(x, y, z, P["rock_dark"])
cairn.ellipsoid((-0.5, 29.8, 0), (3.3, 2.2, 3), P["beige"], shell=2)
for (x, y, z) in list(cairn.cells):
    if y >= 31 and cairn.cells[(x, y, z)] == P["beige"].upper(): cairn.set(x, y, z, P["beige_light"])
cairn.save(W + "/parts/cairn.json")
st = Part("stone2")
st.ellipsoid((6, 22.5, 4), (3.5, 2.2, 3), P["beige"], shell=2)
for (x, y, z) in list(st.cells):
    if y >= 23: st.set(x, y, z, P["beige_light"])
st.save(W + "/parts/stone2.json")
# emblem: spiral on +x flank
em = Part("emblem")
def surf(y, z):
    xs = [x for (x, yy, zz) in body.cells if yy == y and zz == z]
    return max(xs) if xs else None
sp = ["#######", "#.....#", "#.###.#", "#.#.#.#", "#.#...#", "#.#####", "......."]
sp = ["#######.", "#......#", "#.####.#", "#.#..#.#", "#.#.##.#", "#.#....#", "#.######"]
for r, row in enumerate(sp):
    for c, ch in enumerate(row):
        y = 15 - r; z = -3 + c
        xs = surf(y, z)
        if xs is None: continue
        em.set(xs + 1, y, z, P["beige"] if ch == "#" else P["rock_dark"]) if ch == "#" else em.set(xs + 1, y, z, P["rock_light"])
        if ch == "#": em.set(xs + 2, y, z, P["beige_light"])
em.save(W + "/parts/emblem.json")
# moss
moss = Part("moss")
M, ML, MD = P["moss"], P["moss_light"], P["moss_dark"]
def put(x, y, z, c):
    moss.set(x, y, z, c)
top = {}
for (x, y, z) in body.cells:
    top[(x, z)] = max(top.get((x, z), -1), y)
for (x, y, z) in body.cells:
    drip = [1, 3, 0, 6, 2, 4, 0, 7, 1, 3][(x + 3 * (z // 2) + 2 * (x // 3)) % 10]
    if y >= 23 - drip and not (z < -6 and y < 21):
        put(x, y, z, ML if y >= 23 else (M if y >= 20 else MD))
# flank patches (hero: left flank vertical moss)
for (x, y, z) in body.cells:
    if x <= -8 and 9 <= y <= 17 and z >= -3 and (y // 3 + z // 3) % 3 == 0: put(x, y, z, M)
    if x >= 9 and 8 <= y <= 12 and z >= 4 and (y // 2 + z // 2) % 3 == 0: put(x, y, z, MD)
    if z >= 8 and 9 <= y <= 16 and (x // 3 + y // 3) % 3 == 0: put(x, y, z, M)
# leg caps
for (x0, x1, z0, z1) in [(4, 9, -10, -4), (4, 9, 4, 9)]:
    for x in range(x0, x1 + 1):
        for z in range(z0, z1 + 1):
            for y in (2, 3): moss.set(x, y, z, M if y == 2 else ML)
            xm = -1 - x
            for y in (2, 3): moss.set(xm, y, z, M if y == 2 else ML)
# keep moss on body surface only: cells already in the body are overwritten by assemble order; remove overlaps
for k in list(moss.cells):
    if k in body.cells: body.cells[k] = moss.cells.pop(k)
body.save(W + "/parts/body.json")
moss.save(W + "/parts/moss.json")
