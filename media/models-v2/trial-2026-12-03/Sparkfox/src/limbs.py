import sys
sys.path.insert(0,"/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
P="/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/trial/Sparkfox/parts/"
O,OL,OD,CR,CS,W,I,CY,Y,G="F2791A","FF9A2E","D4560F","F9E3CB","EBC9A8","F6F4FA","2A1A24","22E4F2","FFDE1A","F5B80F"
l=Part("legs")
# front legs
l.box((2,3,-13),(4,16,-11),O)
l.box((2,10,-13),(2,16,-11),OD)
l.box((2,0,-15),(4,1,-11),W)
l.box((2,2,-13),(4,3,-11),W)

# hind legs: thigh + shin + foot
l.ellipsoid((4,15,7),(3,6,5),O)
l.paint_where(lambda x,y,z:z>6,OD)
l.line((3,9,6),(3,3,10),O,thick=3)
l.box((2,0,5),(4,1,11),W)
l.box((2,2,9),(4,3,11),W)
l.box((2,3,-10),(2,3,-10),O)
l.mirror_x()
l.save(P+"legs.json")
t=Part("tail")
t.line((-1,17,11),(-1,21,19),O,thick=3)
t.line((0,17,11),(0,21,19),OD,thick=1)
t.cylinder((0,22,20),3.7,4,G)
t.paint_where(lambda x,y,z:y in(23,24),CY)
t.paint_where(lambda x,y,z:y in(22,25),Y)
t.ellipsoid((0,31,20),(6,6.5,6),CR)
t.paint_where(lambda x,y,z:y>=34,W)
t.paint_where(lambda x,y,z:y<=28 and ((x+z)//2)%2==0,CS)
t.paint_where(lambda x,y,z:31<=y<=33 and ((x-z)//3)%2==0 and (x*x+(z-20)**2)>14,W)
pts=[(0,37,20),(0,38,20),(0,39,19),(0,39,17),(0,38,15),(1,40,18),(-1,40,20),(1,37,22)]
for q in pts: t.box(q,(q[0]+1,q[1]+1,q[2]+1),CY)
t.box((-3,36,20),(-2,37,21),CY); t.box((3,39,16),(4,40,17),CY); t.box((-2,41,14),(-1,42,15),CY)
t.mark_glow(CY)
t.cells={(x,y-2,z):c for (x,y,z),c in t.cells.items()}
t.save(P+"tail.json")
