import cv2, numpy as np
from PIL import Image
im=cv2.imread('ref/hero.png'); H,W=im.shape[:2]
poly=[(65,150),(100,85),(160,30),(215,40),(260,95),(300,70),(345,80),(390,110),(425,120),(440,145),(405,185),(425,215),(440,250),(445,275),(420,290),(405,300),(430,330),(455,365),(462,420),(455,470),(440,520),(430,590),(420,640),(440,660),(430,675),(335,680),(340,610),(330,580),(300,585),(290,600),(280,655),(180,660),(180,640),(190,580),(170,560),(120,570),(90,590),(75,570),(110,540),(80,520),(95,500),(70,470),(40,440),(15,415),(10,400),(40,380),(60,345),(110,325),(180,325),(230,300),(260,290),(250,250),(215,240),(200,195),(150,180),(110,215),(100,235),(120,260),(130,285),(105,265),(70,185)]
m=np.zeros((H,W),np.uint8); cv2.fillPoly(m,[np.array(poly,np.int32)],1)
rgba=cv2.cvtColor(im,cv2.COLOR_BGR2RGBA); rgba[:,:,3]=m*255
Image.fromarray(rgba).save('ref/benchmark.png')
bgc=np.full((H,W,3),40,np.uint8)
out=np.where(m[...,None]>0,rgba[:,:,:3],bgc); Image.fromarray(out).save('ref/bench_check.png')
# remove sky inside polygon by tolerance flood fill
blur=cv2.GaussianBlur(im,(3,3),0)
sky=np.zeros((H,W),np.uint8)
fm=np.zeros((H+2,W+2),np.uint8)
fm[1:-1,1:-1]=1-m   # outside polygon is barrier
seeds=[(60,250),(240,270),(200,320),(100,260),(430,100),(110,200),(300,130),(330,260),(160,240),(200,260),(290,330),(30,400),(60,420),(85,330),(250,380),(160,300),(130,320)]
for sx,sy in seeds:
    if m[sy,sx]==0: continue
    f=blur.copy(); mm=fm.copy()
    cv2.floodFill(f,mm,(sx,sy),(0,0,0),(7,7,7),(7,7,7),cv2.FLOODFILL_MASK_ONLY|(255<<8)|4)
    sky|=(mm[1:-1,1:-1]==255).astype(np.uint8)&m
    fm=np.maximum(fm,mm) if False else fm
m2=m&(1-sky)
m2=cv2.morphologyEx(m2,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
n,lab,st,_=cv2.connectedComponentsWithStats(m2)
keep=np.zeros_like(m2)
for i in range(1,n):
    if st[i,4]>150: keep[lab==i]=1
m=keep
rgba[:,:,3]=m*255
Image.fromarray(rgba).save('ref/benchmark.png')
out=np.where(m[...,None]>0,rgba[:,:,:3],bgc); Image.fromarray(out).save('ref/bench_check.png')
r_,g_,b_=[im[:,:,i].astype(int) for i in (2,1,0)]
skyc=(abs(r_-253)<=6)&(g_>=196)&(g_<=218)&(b_>=188)&(b_<=216)
dist=cv2.distanceTransform(m,cv2.DIST_L2,3)
m3=m&(1-(skyc&(dist<60)).astype(np.uint8))
m3=cv2.morphologyEx(m3,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
n,lab,st,_=cv2.connectedComponentsWithStats(m3)
keep=np.zeros_like(m3)
for i in range(1,n):
    if st[i,4]>150: keep[lab==i]=1
m=cv2.morphologyEx(keep,cv2.MORPH_CLOSE,np.ones((5,5),np.uint8))
rgba[:,:,3]=m*255
Image.fromarray(rgba).save('ref/benchmark.png')
out=np.where(m[...,None]>0,rgba[:,:,:3],bgc); Image.fromarray(out).save('ref/bench_check.png')
