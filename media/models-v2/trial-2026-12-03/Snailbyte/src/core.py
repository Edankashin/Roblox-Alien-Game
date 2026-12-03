from common import *
# foot
f = Part("foot")
f.ellipsoid((CX, 2, 3), (7.5, 3.2, 15), P["mint"])
f.ellipsoid((CX, 2, 17), (4, 2.5, 4), P["mint"])
for k in list(f.cells):
    x, y, z = k
    if y < 0: f.clear(*k); continue
    if y == 0: f.cells[k] = P["cream_shade"]
    elif y == 1: f.cells[k] = P["cream"]
    elif y == 2 and abs(x - CX) > 6: f.cells[k] = P["mint_dark"]
save(f)
# body
b = Part("body")
b.ellipsoid((CX, 6.5, -2), (7.2, 5.8, 8), P["mint"], shell=2.5)
b.paint_where(lambda x, y, z: y > 10, P["mint_light"])
for sgn in (1, -1):
    xs = 6 if sgn > 0 else -7
    for zc in (1,):
        b.box((xs, 5, zc - 1), (xs, 7, zc + 1), P["teal"])
    b.box((xs, 9 if False else 3, -2), (xs, 3, 6), P["lime"])
for k in list(b.cells):  # keep markings only on the surface layer
    pass
save(b)
# head
h = Part("head")
h.ellipsoid((CX, 14, -8.5), (7, 6.5, 6.5), P["mint"], shell=2.5)
h.paint_where(lambda x, y, z: y >= 18, P["mint_light"])
h.paint_where(lambda x, y, z: abs(x - CX) >= 6 and 14 <= y <= 15 and z > -10, P["teal"])
# face
h.paint_where(lambda x, y, z: z <= -12 and -4 <= x <= 3 and 12 <= y <= 14, P["ink"])
h.paint_where(lambda x, y, z: z <= -12 and -3 <= x <= 2 and 12 <= y <= 13, P["blush"])
h.paint_where(lambda x, y, z: z <= -10 and abs(x - CX) >= 5.5 and 13 <= y <= 14 and abs(x-CX) <= 7, P["blush"])
save(h)
# belly
v = Part("belly")
v.ellipsoid((CX, 7, -10.5), (6.3, 5.5, 5), P["cream"], shell=2.5)
v.paint_where(lambda x, y, z: (y // 2) % 3 == 0, P["cream_shade"])
v.paint_where(lambda x, y, z: y % 6 == 5 or y <= 4, P["cream_dark"])
for k in list(v.cells):
    if k[1] < 3: v.clear(*k)
save(v)
