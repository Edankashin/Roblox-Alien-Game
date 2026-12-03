"""Quick look: splat of clean.npz at several poses beside the reference. python3 -I th_look.py out.jpg az,el,roll,dist ..."""
import sys, numpy as np
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen')
from zap_splat import project, splat
from PIL import Image
from scipy import ndimage as ndi
d = np.load('clean.npz'); P = d['P'].astype(float); C = d['C']
R = np.array(Image.open('ref_mask.png').convert('L')) > 127; ref = np.array(Image.open('ref.jpg'))
ys, xs = np.where(R); rb = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
tiles = []
for a in sys.argv[2:]:
    az, el, roll, dist = [float(v) if v != 'None' else None for v in a.split(',')]
    x, y, z = project(P, az, el, dist, roll)
    s = min((rb[2]-rb[0])/(x.max()-x.min()), (rb[3]-rb[1])/(y.max()-y.min()))
    cx = (rb[0]+rb[2])/2-(x.min()+x.max())/2*s; cy = (rb[1]+rb[3])/2+(y.min()+y.max())/2*s
    img, m = splat(x, y, z, C, 1024, (cx, cy, s), pt=1)
    iou = (ndi.binary_closing(m, iterations=2) & R).sum() / (ndi.binary_closing(m, iterations=2) | R).sum()
    blend = (img * 0.5 + ref * 0.5).astype(np.uint8)
    tiles.append(np.hstack([img[:, 100:1000], blend[:, 100:1000]])[::2, ::2]); print(a, round(float(iou), 3))
Image.fromarray(np.vstack([np.hstack(tiles[i:i+1]) for i in range(len(tiles))]) if len(tiles) < 3 else np.vstack(tiles)).save(sys.argv[1])
