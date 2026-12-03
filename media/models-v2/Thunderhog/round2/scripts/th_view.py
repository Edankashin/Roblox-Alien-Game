"""Full-frame splat of a cloud at pose_full beside the reference, with a 100 px grid. python3 -I th_view.py cloud.npz out.jpg"""
import sys, json, numpy as np
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen')
from zap_splat import project, splat
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen/../../../media/models-v2/Thunderhog/round2/scripts')
from th_splat import zsplat
from PIL import Image, ImageDraw
d = np.load(sys.argv[1]); P = d['P'].astype(float); C = d['C']; pose = json.load(open('pose_full.json'))
x, y, z = project(P, pose['az'], pose['el'], pose['dist'], pose['roll'])
img, m = zsplat(x, y, z, C, 1024, (pose['cx'], pose['cy'], pose['s']), pt=2)
ref = np.array(Image.open('ref.jpg'))
out = []
for im in (ref, img):
    pi = Image.fromarray(im); dr = ImageDraw.Draw(pi)
    for g in range(0, 1024, 100):
        dr.line([(g, 0), (g, 1024)], fill=(255, 0, 0), width=1); dr.line([(0, g), (1024, g)], fill=(255, 0, 0), width=1)
        dr.text((g + 2, 2), str(g), fill=(255, 0, 0)); dr.text((2, g + 2), str(g), fill=(255, 0, 0))
    out.append(np.array(pi))
Image.fromarray(np.hstack(out)).resize((1600, 800)).save(sys.argv[2])
