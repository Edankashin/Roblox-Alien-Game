import json, numpy as np
S="/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad"
d=json.load(open(S+"/zapvox8/parts/body.json")); C=d["cells"]
occ={tuple(c[:3]):c[3] for c in C}
CY={"2BDCE9","18BFE0","08ACD1","107B93"}; YE={"F3D91F","EFBB17"}
def surface(p):
    x,y,z=p
    return any((x+a,y+b,z+c) not in occ for a,b,c in((1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)))
g=[p for p,c in occ.items() if c=="3DBE4C" and p[2]<-15]
ga=np.array(g); print("green cells",len(g), ga.mean(0) if len(g) else None, ga.min(0), ga.max(0))
ey,ez=int(round(ga[:,1].mean())),int(round(ga[:,2].mean()))
# outermost x per (y,z) on the head, each side
out={}
n_ring=n_scale=n_eye=0
for p,c in list(occ.items()):
    x,y,z=p
    if not surface(p): continue
    fam="c" if c in CY else "y" if c in YE else None
    # eyes: side surfaces of the head
    if -32<=z<=-16 and abs(y-ey)<=5 and abs(z-ez)<=5 and abs(x)>=6:
        if (x+(1 if x>0 else -1),y,z) not in occ:
            r=max(abs(y-ey),abs(z-ez)); rr=((y-ey)**2+(z-ez)**2)**0.5
            if r<=1: out[p]="15181F"
            elif rr<=2.6: out[p]="3DBE4C"
            elif rr<=3.7: out[p]="FFFFFF"
            elif rr<=4.8: out[p]="2A2F3F"
            if p in out:
                if (y-ey,z-ez)==(1,-1) : out[p]="FFFFFF"   # glint
                n_eye+=1; continue
    if fam is None: continue
    fan = z>=-8 and (abs(x)>14 or y>40)
    if fan:
        u,v=(x+100)%10-4.5,(y+100)%10-4.5; dd=max(abs(u),abs(v))
        opp="18BFE0" if fam=="y" else "F3D91F"; base="F3D91F" if fam=="y" else "2BDCE9"
        if dd<1: out[p]="107B93"
        elif dd<2: out[p]=opp
        elif dd<3: out[p]=base
        elif dd<4: out[p]=opp
        else: out[p]="EFBB17" if fam=="y" else "08ACD1"
        n_ring+=1
    elif fam=="c":
        row=y//4; s=(x+z+2*(row%2))%4
        if y%4==0 or (s==0 and y%4==1): out[p]="08ACD1"
        elif y%4==3: out[p]="2BDCE9"
        else: out[p]="18BFE0"
        n_scale+=1
    else:
        if (x+y+z)%5==0: out[p]="EFBB17"
print("ring",n_ring,"scale",n_scale,"eye",n_eye)
d["cells"]=[[x,y,z,out.get((x,y,z),c)] for (x,y,z),c in occ.items()]
json.dump(d,open(S+"/zapvox10/parts/body.json","w"))
