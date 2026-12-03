from common import *
s = Part("stalks")
e = Part("eyes")
for xc in (-5, 4):
    s.box((xc, 19, -9), (xc + 1, 28, -8), P["mint_light"])
    s.paint_where(lambda x, y, z: y % 4 == 3, P["mint"])
    e.ellipsoid((xc + 0.5, 31.5, -8.5), (4.5, 4.5, 4.5), P["cream"], shell=2.5)
    ex = xc + 0.5
    e.paint_where(lambda x, y, z, ex=ex: z <= -10 and abs(x - ex) <= 2.6 and 28 <= y <= 34, P["ink"])
    e.paint_where(lambda x, y, z, ex=ex: z <= -10 and abs(x - ex) <= 1.6 and 28 <= y <= 30, P["lime"])
    e.paint_where(lambda x, y, z, ex=ex: z <= -10 and ex - 1.0 <= x <= ex + 1.5 and 32 <= y <= 33, P["white"])
    e.paint_where(lambda x, y, z, ex=ex: y >= 34 and z > -13, P["cream_shade"])
save(s); save(e)
