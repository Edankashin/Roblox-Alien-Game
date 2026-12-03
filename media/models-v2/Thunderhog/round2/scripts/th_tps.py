"""Landmark warp in screen space (thin plate spline) of a cloud at pose_full. python3 -I th_tps.py in.npz landmarks.json out.npz
landmarks.json: {"pairs": [[mx,my,rx,ry],...]} in 1024 reference pixels (model position -> reference position); zero-displacement anchors added at the frame corners."""
import sys, json, numpy as np
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen')
from zap_splat import project, unproject
from scipy.interpolate import RBFInterpolator
d = np.load(sys.argv[1]); P = d['P'].astype(float); pose = json.load(open('pose_full.json'))
az, el, roll, dist = pose['az'], pose['el'], pose['roll'], pose['dist']; cx, cy, s = pose['cx'], pose['cy'], pose['s']
L = np.array(json.load(open(sys.argv[2]))['pairs'], float)
src = L[:, :2]; dsp = L[:, 2:] - L[:, :2]
anc = np.array([[-300, -300], [1324, -300], [-300, 1324], [1324, 1324], [512, -300], [512, 1324], [-300, 512], [1324, 512]], float)
src = np.vstack([src, anc]); dsp = np.vstack([dsp, np.zeros((len(anc), 2))])
f = RBFInterpolator(src, dsp, kernel='thin_plate_spline', smoothing=float(sys.argv[4]) if len(sys.argv) > 4 else 20.0)
x, y, z = project(P, az, el, dist, roll)
px, py = x * s + cx, -y * s + cy
dd = f(np.stack([px, py], 1))
xn, yn = (px + dd[:, 0] - cx) / s, -(py + dd[:, 1] - cy) / s
Pw = unproject(xn, yn, z, az, el, dist, roll)
np.savez_compressed(sys.argv[3], P=Pw.astype(np.float32), C=d['C'], Nn=d['Nn'])
print('screen disp px median/95', np.median(np.hypot(*dd.T)), np.percentile(np.hypot(*dd.T), 95))
