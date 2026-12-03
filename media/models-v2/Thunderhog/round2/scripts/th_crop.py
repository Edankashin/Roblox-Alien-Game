"""Crop side by side (ref | cloud) at pose_full. python3 -I th_crop.py cloud.npz out.jpg x0 y0 x1 y1 [pt]"""
import sys, json, numpy as np
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen')
from zap_splat import project, splat
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen/../../../media/models-v2/Thunderhog/round2/scripts')
from th_splat import zsplat
from PIL import Image, ImageDraw
d = np.load(sys.argv[1]); P = d['P'].astype(float); C = d['C']; pose = json.load(open('pose_full.json'))
x0, y0, x1, y1 = map(int, sys.argv[3:7]); pt = int(sys.argv[7]) if len(sys.argv) > 7 else 2
x, y, z = project(P, pose['az'], pose['el'], pose['dist'], pose['roll'])
img, m = zsplat(x, y, z, C, 1024, (pose['cx'], pose['cy'], pose['s']), pt=pt)
ref = np.array(Image.open('ref.jpg'))
out = []
for im in (ref, img):
    pi = Image.fromarray(im); dr = ImageDraw.Draw(pi)
    for g in range(0, 1024, 50):
        c = (255, 0, 0) if g % 100 == 0 else (255, 160, 160)
        dr.line([(g, 0), (g, 1024)], fill=c); dr.line([(0, g), (1024, g)], fill=c)
        if g % 100 == 0: dr.text((g + 2, y0 + 2), str(g), fill=(255, 0, 0)); dr.text((x0 + 2, g + 2), str(g), fill=(255, 0, 0))
    out.append(np.array(pi)[y0:y1, x0:x1])
Image.fromarray(np.hstack(out)).save(sys.argv[2])
