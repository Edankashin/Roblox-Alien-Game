"""Carve: drop cloud points (from clean and warped alike, same order) whose warped screen position lies outside the reference mask grown by MARGIN px.
python3 -I th_carve.py clean_full.npz warped_full.npz pose_full.json ref_mask.png MARGIN OUT_clean.npz OUT_warped.npz"""
import sys, json, numpy as np
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen')
from zap_splat import project
from PIL import Image
from scipy import ndimage as ndi
c = np.load(sys.argv[1]); w = np.load(sys.argv[2]); pose = json.load(open(sys.argv[3])); R = np.array(Image.open(sys.argv[4]).convert('L')) > 127
mg = int(sys.argv[5]); Rg = ndi.binary_dilation(R, iterations=mg) if mg else R
x, y, z = project(w['P'].astype(float), pose['az'], pose['el'], pose['dist'], pose['roll'])
px = np.round(x * pose['s'] + pose['cx']).astype(int); py = np.round(-y * pose['s'] + pose['cy']).astype(int)
ok = (px >= 0) & (px < 1024) & (py >= 0) & (py < 1024); keep = np.zeros(len(px), bool); keep[ok] = Rg[py[ok], px[ok]]
print('keep', keep.sum(), 'of', len(keep))
np.savez_compressed(sys.argv[6], P=c['P'][keep], C=c['C'][keep], Nn=c['Nn'][keep]); np.savez_compressed(sys.argv[7], P=w['P'][keep], C=w['C'][keep], Nn=w['Nn'][keep])
