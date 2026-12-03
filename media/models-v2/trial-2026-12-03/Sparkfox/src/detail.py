import sys
sys.path.insert(0,"/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
P="/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/trial/Sparkfox/parts/"
O,OL,OD,CR,CS,W,I,CY,Y,G="F2791A","FF9A2E","D4560F","F9E3CB","EBC9A8","F6F4FA","2A1A24","22E4F2","FFDE1A","F5B80F"
def diamond(p,c,r,col,plane,depth,ccol=None):
    pts=[(u,v) for u in range(-r,r+1) for v in range(-r,r+1) if abs(u)+abs(v)<=r]
    p.plate([(c[0]+u,c[1]+v) for u,v in pts],depth,col,plane)

def S(p,path,dy=-4):
    p.cells={(x,y+dy,z):c for (x,y,z),c in p.cells.items()}
    p.save(path)
# ears
ear=Part("ears")
for y in range(38,54):
    k=y-38
    lo=1+k*0.75; wd=max(1,round(10*(1-k/15.5)))
    xs=list(range(round(lo),round(lo)+wd))
    for x in xs:
        ear.set(x,y,-14,O); ear.set(x,y,-13,O); ear.set(x,y,-12,OD)
        rim = x==xs[0] or x==xs[-1] or y>=52 or y==38
        if rim:
            rc=G if (y//2)%2==0 else Y; ear.set(x,y,-15,rc); ear.set(x,y,-16,rc)
        elif k<6 and x>=xs[-1]-3: ear.set(x,y,-15,CR); ear.set(x,y,-16,CR)
        else: ear.set(x,y,-15,CY); ear.set(x,y,-16,CY)
ear.mirror_x(); ear.mark_glow(CY)
ear.save(P+"ears.json")
d=Part("trim")
# cheek tufts and eye spikes
for (a,b,c) in [((7,31,-14),(13,29,-10),CR),((7,33,-14),(14,33,-11),CR),((7,35,-15),(13,38,-12),CR),((7,29,-13),(11,25,-9),CS)]:
    d.line(a,b,c,thick=1)
for a,b in [((7,38,-17),(14,41,-15)),((7,36,-17),(14,35,-16))]:
    d.line(a,b,Y,thick=1)
d.mirror_x()
# forehead gem
diamond(d,(-1,41,0),3,Y,"xy",(-19,-18))
d.box((-1,41,-20),(0,41,-19),CY)
# chest ruff and collar
d.ellipsoid((-0.5,27,-16),(7.5,5,5),CR)
d.paint_where(lambda x,y,z:y<=26 and (x//2)%2==0,CS)
d.paint_where(lambda x,y,z:y>=30,CR)
for k in range(0,6): d.box((-1-k,30-k,-19),(k,30-k,-19),Y) if False else None
for k in range(0,6):
    d.set(k,29-k//1,-19,Y); d.set(-1-k,29-k,-19,Y)
d.box((-3,24,-20),(2,28,-19),W)
diamond(d,(-1,26,0),3,Y,"xy",(-20,-19))
d.box((-1,26,-21),(0,26,-20),CY)
d.set(-1,25,-21,CY);d.set(0,27,-21,CY)
S(d,P+"trim.json")
s=Part("plates")
# shoulder plate on the creature's +x side
for z in range(-8,5):
    lo=26+int((z+8)*0.35); 
    for y in range(lo,lo+6):
        edge = y in(lo,lo+5) or z in(-8,4)
        c = (G if (z//2)%2==0 else Y) if edge else CY
        s.set(6,y,z,c); s.set(7,y,z,c if edge else CY); s.set(5,y,z,Y)
# fin points
for z in range(-8,5,3): s.set(7,lo-1,z,Y)
s.mirror_x(); s.mark_glow(CY)
# hip gem
hg=Part("hipgem")
diamond(hg,(6,20,0),0,W,"zy",(7,7)) if False else None
pts=[(z,y) for z in range(3,10) for y in range(17,24) if abs(z-6)+abs(y-20)<=3]
for z,y in pts: hg.set(7,y,z,W if abs(z-6)+abs(y-20)>=2 else CS)
for z,y in [(6,20),(6,21),(6,19),(5,20),(7,20)]: hg.set(8,y,z,CY)
hg.mirror_x(); hg.mark_glow(CY)
# cuffs
cf=Part("cuffs")
for zc in (-12,8):
    x0,x1=(1,5)
    cf.box((x0,5,zc-2),(x1,7,zc+2),Y)
    cf.box((x0+1,5,zc-1),(x1-1,7,zc+1),O)  # inner left as leg colour
    cf.box((x1,6,zc),(x1,6,zc),CY)
    cf.box((x0,8,zc-2),(x1,9,zc+2),W)
cf.mirror_x(); cf.mark_glow(CY)
S(s,P+"plates.json"); S(hg,P+"hipgem.json"); S(cf,P+"cuffs.json",1)
