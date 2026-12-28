"""Study only (R-ASK-037 priority 5): reshapes the cliffs beside the Stream Bend fall after generation, in memory. Nothing in the repo reads it."""
import math
X0,X1,Z0,Z1=136,200,-214,-142
def left_cap(d,z):      # d studs left of the water's edge
    if z<=-194: return 30 if d<=4 else 34 if d<=8 else 40        # the river above is held by its rim (28)
    for lim,cap in ((2,6),(6,12),(10,18),(16,24),(22,30)):
        if d<=lim: return cap
    return 99
def right_cap(z): return 30 if z<=-192 else 20 if z<=-190 else 14 if z<=-186 else 8
def reshape(w,mode):
    if mode=='now': return
    edge=168
    old={}
    def cells():
        for z in range(Z0,Z1,2):
            for x in range(X0,X1,2):
                yield x,z,w.index_at(x+.5,z+.5)
    for x,z,i in cells(): old[i]=w.h[i]
    if mode=='wide':
        edge=162
        for x,z,i in cells():
            if 164<=x<170 and -208<=z<-194+0 : src=w.index_at(172.5,z+.5)
            elif 164<=x<170 and -194<=z<=-184: src=w.index_at(172.5,max(z,-192)+.5)
            else: continue
            for a in ('h','K','water','water_bottom','water_kind'): getattr(w,a)[i]=getattr(w,a)[src]
        w.falls=[(173,-192,18.0)+tuple(f[3:]) if f[0]==176 and f[1]==-192 else f for f in w.falls]
    for x,z,i in cells():
        if w.water[i] is not None or w.h[i]<=4: continue
        if 172<=x<=190 and -160<=z<=-146:
            c=5 if w.K[i].startswith('path') else 4
            if x>=192 or (z==-160 and x>=188): continue
        elif mode=='knoll': continue
        elif x<edge+ (2 if mode=='wide' else 0) and x>=140 and z>=-206 and z<=-176:
            c=left_cap(edge-x-2+ (2 if mode=='wide' else 0),z)
        elif 182<=x<=186 and -192<=z<=-178 and not w.K[i].startswith('path'): c=right_cap(z)
        else: continue
        if w.h[i]>c: w.h[i]=c
    def fix(p):
        n,x,y,z,yaw,s=p
        i=w.index_at(x,z)
        if i in old and w.h[i]!=old[i] and y>=5 and (not n.startswith('R19CFall') or 'Pillar' in n):
            if mode=='wide' and w.water[i] is not None: return None
            if abs(y-old[i])<2.5: return (n,x,y-old[i]+w.h[i],z,yaw,s)
            return None if y>w.h[i]+3 and y<=old[i]+.1 else p     # a rib or vine hung on a face that is gone
        return p
    if mode=='wide':
        w.props=[(n,(x-6 if n.endswith('BendL') or n.endswith('MarkerL') else x),y,z,yaw,s) for n,x,y,z,yaw,s in w.props]
    w.props=[q for q in map(fix,w.props) if q]
