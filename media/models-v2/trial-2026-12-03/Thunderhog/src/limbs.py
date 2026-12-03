import sys; sys.path.insert(0, __import__("os").path.dirname(__import__("os").path.abspath(__file__)))
from common import *
legs = Part("legs")
for (z0, z1) in ((-10, -3), (9, 15)):
    legs.box((4, 0, z0), (10, 8, z1), NV)
    legs.box((4, 4, z0), (10, 5, z1), Y)
    legs.box((4, 7, z0), (10, 7, z1), SK)
    legs.box((4, 0, z0 - 1), (10, 2, z0 - 1), NV)
    for x in (5, 6, 8, 9):
        if x != 7: legs.box((x, 0, z0 - 1), (x, 1, z0 - 1), GR) if x in (5, 8) else None
    legs.box((4, 0, z0 - 1), (6, 1, z0 - 2), WH); legs.box((8, 0, z0 - 1), (10, 1, z0 - 2), WH)
    legs.box((5, 10, z0), (9, 8, z1), DP)
legs.mirror_x()
legs.save(W + "/parts/legs.json")
tail = Part("tail")
tail.box((0, 24, 21), (1, 26, 24), NV)
tail.box((0, 27, 21), (1, 28, 24), ST)
tail.box((0, 29, 23), (1, 30, 26), Y)
tail.mirror_x()
tail.save(W + "/parts/tail.json")
