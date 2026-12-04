import numpy as np, math, os, json
from PIL import Image,ImageDraw,ImageFont
import trimesh
from collections import defaultdict
O=os.path.dirname(os.path.abspath(__file__));os.makedirs(O,exist_ok=True)
# Coordinates are integer voxel grid, Z up; face points toward -Y. Each cell stores material and module.
V={}; palette={'plum':(88,32,85),'plum_light':(122,46,102),'deep':(50,22,55),'red':(202,45,47),'orange':(247,95,24),'gold':(255,170,30),'yellow':(255,225,66),'eye':(255,194,44),'eye_core':(255,239,137),'mouth':(52,18,49),'foot':(64,24,68)}
def put(p,c,m): V[tuple(map(int,p))]=(c,m)
for x in range(-9,10):
 for y in range(-8,9):
  for z in range(1,17):
   q=(x/9)**2+(y/8)**2+((z-8.5)/8.2)**2
   if q<=1: put((x,y,z),'plum_light' if (x*13+y*7+z*3)%17<3 else 'plum','body')
# four tiny feet
for i,(a,b) in enumerate([(-5,-4),(5,-4),(-5,4),(5,4)]):
 for x in range(a-1,a+2):
  for y in range(b-1,b+2):
   for z in range(-1,3):put((x,y,z),'foot',f'foot_{i+1}')
# radial spines, leaving facial window clear; deterministic distribution
spines=[]
for elev,count,phase in [(0,12,.1),(30,10,.26),(58,6,.55),(83,2,0),(-26,9,.22)]:
 for j in range(count):
  a=2*math.pi*j/count+phase;e=math.radians(elev);d=np.array([math.cos(a)*math.cos(e),math.sin(a)*math.cos(e),math.sin(e)])
  if d[1]<-.67 and -.42<d[2]<.52:continue
  start=np.array([0,0,8.5])+d*np.array([7.8,7.0,7.4]); length=5+(j*3+count)%3
  name=f'spine_{len(spines)+1:02d}';spines.append(name)
  for t in np.arange(0,length+.1,.35):
   pt=np.rint(start+d*t).astype(int);c='deep' if t<.7 else 'red' if t<length*.38 else 'orange' if t<length*.65 else 'gold' if t<length*.84 else 'yellow'
   for off in [(0,0,0),(1,0,0),(0,1,0),(0,0,1)] if t<length*.58 else [(0,0,0),(0,0,1)]:put(pt+off,c,name)
# pixel face on curved front: eye clusters follow surface; no separate goggles
for xc in [-4,4]:
 for x in range(xc-1,xc+2):
  for z in range(8,12):
   ys=[y for (xx,y,zz),(c,m) in V.items() if xx==x and zz==z and m=='body'];y=min(ys)-1 if ys else -8
   put((x,y,z),'eye_core' if z in [9,10] and x==xc else 'eye','face')
for x,z in [(-1,5),(0,5),(1,5),(-2,6),(2,6)]:
 ys=[y for (xx,y,zz),(c,m) in V.items() if xx==x and zz==z and m=='body'];put((x,min(ys)-1,z),'mouth','face')
# surface quads: render and mesh share identical cell geometry
norms=[(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)]
faces=[]; component_faces=[]
for p,(c,m) in V.items():
 for n in norms:
  nb=tuple(np.array(p)+n)
  if nb in V and V[nb][1]==m:continue
  n=np.array(n);axes=[i for i in range(3) if not n[i]];vs=[]
  for a,b in [(-.5,-.5),(.5,-.5),(.5,.5),(-.5,.5)]:
   v=np.array(p,dtype=float)+.5*n;v[axes[0]]+=a;v[axes[1]]+=b;vs.append(v)
  if np.dot(np.cross(vs[1]-vs[0],vs[2]-vs[0]),n)<0:vs=vs[::-1]
  component_faces.append((np.array(vs),n,c,m))
  if nb not in V: faces.append((np.array(vs),n,c,m))
scene=trimesh.Scene(); grouped=defaultdict(list)
for f in component_faces:grouped[f[3]].append(f)
for name,fs in grouped.items():
 verts=[];tris=[];cols=[]
 for vs,n,c,m in fs:
  j=len(verts);verts.extend(vs);tris.extend([(j,j+1,j+2),(j,j+2,j+3)]);cols.extend([palette[c]+(255,)]*4)
 mesh=trimesh.Trimesh(vertices=np.array(verts)*.125,faces=tris,vertex_colors=cols,process=False);scene.add_geometry(mesh,node_name=name,geom_name=name)
scene.export(O+'/sizz_candidate.glb')
# orthographic renderer, z sorted face raster, supersampled
allpts=np.array(list(V)); center=(allpts.min(0)+allpts.max(0))/2

def render(path,cam,subset=None,size=1280,shared=True):
 cam=np.array(cam,dtype=float);cam/=np.linalg.norm(cam);up=np.array([0,0,1.]);up=np.array([0,1.,0]) if abs(cam@up)>.99 else up
 right=np.cross(up,cam);right/=np.linalg.norm(right);up=np.cross(cam,right)
 fs=faces if subset is None else [f for f in component_faces if f[3] in subset]; pts=np.concatenate([f[0] for f in fs]);c=center if shared else (pts.min(0)+pts.max(0))/2
 scale=size*.80/(max(np.ptp(allpts,axis=0))+2) if shared else size*.79/max(np.ptp((pts-c)@right),np.ptp((pts-c)@up),1)
 W=size*2;im=Image.new('RGB',(W,W),'white');dr=ImageDraw.Draw(im);light=np.array([-.4,-.65,.8]);light/=np.linalg.norm(light)
 for vs,n,col,m in sorted(fs,key=lambda f:float(f[0].mean(0)@cam)):
  if n@cam<=.00001:continue
  p=vs-c;x=p@right;y=p@up;xy=[(round(W/2+a*scale*2),round(W/2-b*scale*2)) for a,b in zip(x,y)]
  shade=.73+.27*max(0,n@light); rgb=tuple(int(v*shade) for v in palette[col]);dr.polygon(xy,fill=rgb)
 im.resize((size,size),Image.Resampling.LANCZOS).save(path)
for k,cam in {'hero':(1,-2,1.05),'front':(0,-1,0),'side':(1,0,0),'back':(0,1,0),'top':(0,0,1)}.items(): render(O+'/'+k+'.png',cam)
for k,sub in [('body',['body']),('face',['face']),('feet',[x for x in grouped if x.startswith('foot')]),('spine_example',[spines[2]])]:render(O+'/'+k+'_component.png',(1,-2,1),sub,1024,False)
# Board with hero and true render previews
im=Image.new('RGB',(2560,1800),'white');d=ImageDraw.Draw(im)
font='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf';f=lambda s:ImageFont.truetype(font,s)
d.text((50,35),'SIZZ  /  EMBERCHIN',font=f(70),fill=(50,22,55));d.text((55,120),'Uncommon | reconstructed voxel candidate | approval required',font=f(32),fill=(100,55,75))
hero=Image.open(O+'/hero.png').resize((1160,1160));im.paste(hero,(20,170));d.text((70,1350),'HERO  /  SAME 3D GEOMETRY',font=f(32),fill=(50,22,55))
for i,k in enumerate(['front','side','back','top']):
 x=1240+(i%2)*650;y=190+(i//2)*640;im.paste(Image.open(O+'/'+k+'.png').resize((610,610)),(x,y));d.text((x+15,y+570),k.upper(),font=f(30),fill=(50,22,55))
for i,k in enumerate(['body','face','feet','spine_example']):
 x=30+i*305;y=1440;im.paste(Image.open(O+'/'+k+'_component.png').resize((285,285)),(x,y));d.text((x+8,y+278),k.replace('_',' ').upper(),font=f(23),fill=(50,22,55))
d.text((1280,1490),'Palette / source-inspired',font=f(34),fill=(50,22,55))
for i,k in enumerate(['plum','deep','red','orange','gold','yellow','eye_core','foot']):
 x=1280+(i%4)*300;y=1560+(i//4)*100;d.rectangle((x,y,x+75,y+65),fill=palette[k]);d.text((x+84,y+12),k,font=f(24),fill=(50,22,55))
im.save(O+'/candidate_board.png');json.dump({'status':'provisional reconstructed geometry; not owner approved','grid_studs_proposed':.125,'axis':'Z up, front -Y','voxel_bounds':{'min':allpts.min(0).tolist(),'max':allpts.max(0).tolist()},'cells':len(V),'triangles':len(component_faces)*2,'components':list(grouped),'palette_rgb':palette,'notes':'Geometry render angles and components derived from same occupied-cell set. Core color and spine placement inferred from low-resolution original. No rig, collision or animation verified.'},open(O+'/geometry_spec.json','w'),indent=2)
print(len(V),len(faces),os.path.getsize(O+'/sizz_candidate.glb'))
