import numpy as np, sys
from PIL import Image
f=np.array(Image.open('th_front.jpg').convert('RGB')).astype(int);R=np.array(Image.open('ref_mask.png'))>127
mk=(f[:,1024:].min(2)<250)
out=np.full((1024,1024,3),255,np.uint8);out[mk&R]=(190,190,190);out[mk&~R]=(255,0,0);out[~mk&R]=(0,0,255)
Image.fromarray(out).save('diff.png');print('model-only',(mk&~R).sum(),'ref-only',(~mk&R).sum(),'both',(mk&R).sum())
