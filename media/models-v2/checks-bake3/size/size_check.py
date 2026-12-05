import numpy as np, json
from PIL import Image, ImageDraw
from scipy import ndimage as ndi
R='/Users/edankashin/Roblox-Alien-Game/media/models-v2/'
O=R+'checks-bake3/size/'
names=['Otis','Sparkfox','Wisplet','Shimmerlynx','Gloomoth','Radish']
cols=['front','right','back','left','hero']
def mask(cell):
    a=np.asarray(cell.convert('RGB')).astype(int)
    near=(a.min(2)>=238)
    lab,n=ndi.label(near)
    border=set(np.unique(np.concatenate([lab[0],lab[-1],lab[:,0],lab[:,-1]])))-{0}
    bg=np.isin(lab,list(border))
    m=~bg
    m=ndi.binary_opening(m,iterations=1)
    lab,n=ndi.label(m)
    if n>1:
        sz=ndi.sum(m,lab,range(1,n+1)); keep=[i+1 for i,s in enumerate(sz) if s>0.003*m.size]
        m=np.isin(lab,keep)
    return m
def crop(m):
    ys,xs=np.where(m); return m[ys.min():ys.max()+1,xs.min():xs.max()+1]
def wprof(c,k=20):
    h=c.shape[0]; out=[]
    for i in range(k):
        y=min(h-1,int((i+.5)*h/k)); out.append(c[y].sum()/h)
    return np.array(out)
def hprof(c,k=20):
    h,w=c.shape; out=[]
    for i in range(k):
        x=min(w-1,int((i+.5)*w/k)); out.append(c[:,x].sum()/h)
    return np.array(out)
res={}
for n in names:
    im=Image.open(f'{R}{n}/bake3/{n}_bake_views.jpg')
    res[n]={}
    H=300; canvas=Image.new('RGB',(5*(260+20)+10,2*H+20+ 260),'white'); d=ImageDraw.Draw(canvas)
    for j,c in enumerate(cols):
        t=crop(mask(im.crop((j*520,0,j*520+520,520)))); m=crop(mask(im.crop((j*520,520,j*520+520,1040))))
        r=dict(t_ar=t.shape[1]/t.shape[0],m_ar=m.shape[1]/m.shape[0])
        r['ar_diff_pct']=100*(r['m_ar']/r['t_ar']-1)
        wt,wm=wprof(t),wprof(m); ht,hm=hprof(t),hprof(m)
        r['w_bad']=[(round((i+.5)/20,2),round(100*(wm[i]-wt[i]),1)) for i in range(20) if abs(wm[i]-wt[i])>.08]
        r['h_bad']=[(round((i+.5)/20,2),round(100*(hm[i]-ht[i]),1)) for i in range(20) if abs(hm[i]-ht[i])>.08]
        res[n][c]=r
        x0=10+j*280
        for row,mm in enumerate((t,m)):
            s=H/mm.shape[0]; w=max(1,int(mm.shape[1]*s)); w=min(w,260)
            s2=min(s,260/mm.shape[1]); img=Image.fromarray((~mm*255).astype('uint8')).resize((max(1,int(mm.shape[1]*s2)),max(1,int(mm.shape[0]*s2))))
            # equal height: scale both to H if width allows
            canvas.paste(img.convert('RGB'),(x0,row*(H+10)))
        # plot
        py=2*H+30; d.rectangle((x0,py,x0+260,py+200),outline='gray')
        for arr,colr in ((wt,'blue'),(wm,'red')):
            pts=[(x0+ (i/19)*260, py+200-min(1.5,arr[i])/1.5*200) for i in range(20)]
            d.line(pts,fill=colr,width=2)
        d.text((x0+2,py+202),f'{c} blue=board red=model',fill='black')
    canvas.save(O+f'{n}_size.jpg',quality=88)
    # consistency
    fr,rt=res[n]['front'],res[n]['right']
    res[n]['cons']=dict(board=fr['t_ar']/rt['t_ar'],model=fr['m_ar']/rt['m_ar'])
json.dump(res,open(O+'metrics.json','w'),indent=1)
for n in names:
    print(n,'consistency front/side width ratio board %.2f model %.2f'%(res[n]['cons']['board'],res[n]['cons']['model']))
    for c in cols:
        r=res[n][c]; print(' ',c,'AR t %.2f m %.2f diff %+.0f%%'%(r['t_ar'],r['m_ar'],r['ar_diff_pct']),'W',r['w_bad'],'H',r['h_bad'])
