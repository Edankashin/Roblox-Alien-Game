import sys
sys.path.insert(0, "/home/user/Roblox-Alien-Game/tools/voxel")
from vox import Part
Y="F3D91F"; G="EFBB17"; W="F4F7FA"; WS="D3DCE3"; C="18BFE0"; CL="2BDCE9"; CM="08ACD1"
p = Part("crest", mover=True, pivot=(0, 37, -4))
Z0, Z1 = -5, -2   # 4 deep
# base block: cyan with gold trim row
p.box((-3,37,Z0),(3,39,Z1), C)
p.box((-3,37,Z0),(3,37,Z1), G)
p.box((-3,39,Z0),(3,39,Z0), G)
# three yellow prongs: centre tall (to y54), sides shorter (to y50), cyan valleys between
def prong(xc, top, hw):
    for y in range(40, top+1):
        k = top - y
        w = 0 if k < 3 else hw          # pointed tip
        p.box((xc-w,y,Z0+(1 if k<2 else 0)),(xc+w,y,Z1-(1 if k<2 else 0)), Y)
        p.set(xc, y, Z0, G if (y%3==0) else Y)   # gold trim on front edge
prong(0, 54, 1)
prong(-3, 50, 0)
prong(3, 50, 0)
for s_ in (-1,1):
    p.box((s_*2,40,Z0),(s_*2,46,Z1), C)
    p.box((s_*2,43,Z0+1),(s_*2,46,Z1-1), CL)
    p.set(s_*2,41,Z0,G)
# small white cap at the base, back of the crest
p.box((-1,38,Z1+1),(1,40,Z1+1), W)
p.box((0,41,Z1+1),(0,41,Z1+1), W)
p.set(-1,38,Z1+2,WS); p.set(1,38,Z1+2,WS); p.box((0,39,Z1+2),(0,40,Z1+2), WS)
# antenna stalks from the crest base sweeping up and back (+z) to about y46, z10, cyan balls
path=[]; y,z=39,Z1+1
path.append((y,z))
ys=[39,40,41,42,43,44,45,46]
# 6-connected arc: rises fast at first, then runs back
steps="UZUZUZZUZZUZZZUZZ"
for c in steps:
    if c=="U": y+=1
    else: z+=1
    path.append((y,z))
for s_ in (-1,1):
    x=3*s_
    for i,(yy,zz) in enumerate(path):
        p.set(x,yy,zz, G if i<2 else Y)
    yy,zz=path[-1]
    p.box((x-1,yy-1,zz),(x+1,yy+1,zz+2), C)
    p.box((x-1,yy+1,zz),(x+1,yy+1,zz+2), CL)
print(path[-1])
p.save("/tmp/claude-0/work/Zapfinch/parts/crest.json")
print(len(p.cells))
