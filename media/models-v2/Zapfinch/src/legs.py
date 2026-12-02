import sys
sys.path.insert(0, "/home/user/Roblox-Alien-Game/tools/voxel")
from vox import Part
Y, G, C, CM, CD, CL = "F3D91F", "EFBB17", "18BFE0", "08ACD1", "107B93", "2BDCE9"
p = Part("legs", mover=False)
_box = p.box
def leg(cx, dz=0):
    global p
    main = p
    p = Part('t')
    # hip block (joint cube) y3..4, mostly hidden by the belly
    p.box((cx-1, 3, 3), (cx+1, 4, 5), Y)
    p.box((cx-1, 3, 5), (cx+1, 3, 5), G)
    p.box((cx+1, 3, 3), (cx+1, 4, 5), G)
    p.box((cx-1, 3, 2), (cx, 3, 2), Y)
    # cyan ankle band
    p.box((cx-1, 2, 4), (cx+1, 2, 6), C)
    p.box((cx-1, 2, 6), (cx+1, 2, 6), CM)
    # foot pad: wide yellow slab, gold underside, dark-cyan shadow under it
    p.box((cx-2, 1, 3), (cx+2, 1, 6), Y)
    p.box((cx-2, 0, 3), (cx+2, 0, 6), G)
    p.box((cx-1, 0, 4), (cx+1, 0, 5), CD)
    p.box((cx-2, 0, 3), (cx-2, 0, 3), CD)
    p.box((cx+2, 0, 3), (cx+2, 0, 3), CD)
    # front toe (toward -z): yellow tip, cyan strip behind it, gold under
    p.box((cx-1, 0, 0), (cx, 1, 2), Y)
    p.box((cx-1, 0, 0), (cx, 0, 2), G)
    p.box((cx-1, 1, 2), (cx, 1, 2), CL)
    p.box((cx, 1, 2), (cx, 1, 2), C)
    # side toes: yellow tip cube, cyan block on the pad corner behind it
    for s in (-1, 1):
        if (s > 0) == (cx > 0):
            p.box((cx+s*3, 0, 3), (cx+s*3, 1, 5), Y)
            p.box((cx+s*3, 0, 3), (cx+s*3, 0, 5), G)
        p.box((cx+s*2, 1, 3), (cx+s*2, 1, 5), C)
        p.box((cx+s*2, 1, 3), (cx+s*2, 1, 3), CL)
    # heel toe
    p.box((cx, 0, 7), (cx, 1, 7), G)
    p.box((cx-1, 0, 7), (cx+1, 0, 7), G)
    for (x, y, z), c in p.cells.items():
        main.cells[(x, y, z+dz)] = c
    p = main
import os
leg(int(os.environ.get('CX','3')), 0 if os.environ.get('CX') else -3)
if os.environ.get("CX") is None: leg(-4, 3)
else:
    pass
p.save(os.environ.get("OUT","/tmp/claude-0/work/Zapfinch/parts/legs.json"))
