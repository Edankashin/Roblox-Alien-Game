import sys,copy; sys.dont_write_bytecode=True
R='/Users/edankashin/Roblox-Alien-Game/tools/blocky'; sys.path[:0]=[R,'/private/tmp/claude-501/s/681227793266/scratchpad/bend']
import world_gen as wg, reshape as rs
MODE='now'; orig=wg.build_parts
def bp(w):
    rs.reshape(w,MODE); return orig(w)
wg.build_parts=bp
for MODE in ('knoll','open','wide'):
    w,c,b,wa,st=wg.generate('1R19C')
    def near(rows):
        k=0
        for r in rows:
            x0=w.origin+r[0]*w.cell; z0=w.origin+r[1]*w.cell
            if x0<200 and x0+r[2]*w.cell>140 and z0<-156 and z0+r[3]*w.cell>-214: k+=1
        return k
    print(MODE,{k:st[k] for k in('groundParts','textures','scatter','placeholderParts')},'near bend caps',near(c),'bodies',near(b),'water',near(wa))
    print('  problems:',wg.check_world(w,st))
