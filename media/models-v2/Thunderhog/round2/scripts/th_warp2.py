"""Warp as ONE smooth screen-space field of the original screen position (what project_bake reproduces): start from a landmark cloud (tps.npz),
then passes of optical flow (silhouette + colour classes) from the render to the reference, each pass re-binned to a smooth field.
python3 -I th_warp2.py clean.npz tps.npz pose_full.json REF.jpg REF_MASK.png OUT.npz [passes]   env SIL SMOOTH CLIP SIG"""
import sys, os, json, numpy as np, cv2
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen'); sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zap_splat import project, unproject
from th_splat import zsplat
from PIL import Image
from scipy import ndimage as ndi
d0 = np.load(sys.argv[1]); P = d0['P'].astype(float); C = d0['C']; T = np.load(sys.argv[2])['P'].astype(float)
pose = json.load(open(sys.argv[3])); ref = np.array(Image.open(sys.argv[4]).convert('RGB')); R = np.array(Image.open(sys.argv[5]).convert('L')) > 127
passes = int(sys.argv[7]) if len(sys.argv) > 7 else 8
az, el, roll, dist = pose['az'], pose['el'], pose['roll'], pose['dist']; box = (pose['cx'], pose['cy'], pose['s'])
SIL = float(os.environ.get('SIL', 0.8)); SMOOTH = float(os.environ.get('SMOOTH', 8)); CLIP = float(os.environ.get('CLIP', 25)); SIG = float(os.environ.get('SIG', 2.0))
def classes(rgb):
    hsv = np.array(Image.fromarray(rgb.astype(np.uint8)).convert('HSV')).astype(float)
    H, S, V = hsv[..., 0] * 360 / 255, hsv[..., 1] / 255, hsv[..., 2] / 255
    cl = np.zeros(rgb.shape[:2], np.float32); blue = (S > 0.4) & (H > 195) & (H < 260)
    cl[blue & (V >= 0.45)] = 90; cl[blue & (V < 0.45)] = 60
    cl[(S > 0.25) & (H > 170) & (H < 215) & (V > 0.8)] = 120
    cl[(S > 0.55) & (H > 40) & (H < 66) & (V > 0.6)] = 200
    cl[(S < 0.25) & (V > 0.62)] = 255
    cl[(V < 0.2)] = 30
    return cl
x0, y0, z0 = project(P, az, el, dist, roll); u0 = np.stack([x0 * box[2] + box[0], -y0 * box[2] + box[1]], 1)
xt, yt, _ = project(T, az, el, dist, roll); d = np.stack([xt * box[2] + box[0], -yt * box[2] + box[1]], 1) - u0
G = 256; k = G / 1024
gx = np.clip((u0[:, 0] * k).astype(int), 0, G - 1); gy = np.clip((u0[:, 1] * k).astype(int), 0, G - 1)
zmin = np.full((G, G), 1e9); np.minimum.at(zmin, (gy, gx), z0); front = z0 <= zmin[gy, gx] + 0.03
def refield(d):
    acc = np.zeros((G, G, 2)); cnt = np.zeros((G, G)); np.add.at(acc, (gy[front], gx[front]), d[front]); np.add.at(cnt, (gy[front], gx[front]), 1)
    have = cnt > 0; f = np.zeros((G, G, 2)); f[have] = acc[have] / cnt[have][:, None]
    idx = ndi.distance_transform_edt(~have, return_distances=False, return_indices=True); f = f[idx[0], idx[1]]
    f = np.stack([ndi.gaussian_filter(f[..., c], SIG) for c in range(2)], -1)
    ix = np.clip(u0[:, 0] * k, 0, G - 1.001); iy = np.clip(u0[:, 1] * k, 0, G - 1.001)
    return np.stack([ndi.map_coordinates(f[..., c], [iy, ix], order=1) for c in range(2)], 1)
d = refield(d)
refc = classes(ref) * R; dis = cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM)
b = cv2.GaussianBlur(refc.astype(np.float32), (0, 0), 1.5)
b2 = np.maximum((b * (1 - SIL)).astype(np.uint8), cv2.GaussianBlur((R * 255 * SIL).astype(np.float32), (0, 0), 2).astype(np.uint8))
def render(d):
    u = u0 + d; xn, yn = (u[:, 0] - box[0]) / box[2], -(u[:, 1] - box[1]) / box[2]
    Pw = unproject(xn, yn, z0, az, el, dist, roll)
    img, m = zsplat(xn, yn, z0, C, 1024, box, pt=int(os.environ.get('PT', 2))); m = ndi.binary_closing(m, iterations=int(os.environ.get('CLOSE', 2))) if os.environ.get('CLOSE', '2') != '0' else m
    return Pw, img, m
for it in range(passes + 1):
    Pw, img, m = render(d); iou = (m & R).sum() / (m | R).sum(); print('pass', it, 'iou', round(float(iou), 4), flush=True)
    if it == passes: break
    a = cv2.GaussianBlur((classes(img) * m).astype(np.float32), (0, 0), 1.5)
    a2 = np.maximum((a * (1 - SIL)).astype(np.uint8), cv2.GaussianBlur((m * 255 * SIL).astype(np.float32), (0, 0), 2).astype(np.uint8))
    fl = cv2.GaussianBlur(dis.calc(a2, b2, None), (0, 0), SMOOTH); fl = np.clip(fl, -CLIP, CLIP)
    u = u0 + d
    f = np.stack([ndi.map_coordinates(fl[..., c], [np.clip(u[:, 1], 0, 1023), np.clip(u[:, 0], 0, 1023)], order=1) for c in range(2)], 1)
    d = refield(d + f)
Pw, img, m = render(d)
np.savez_compressed(sys.argv[6], P=Pw.astype(np.float32), C=C, Nn=d0['Nn'])
dd = np.linalg.norm(Pw - P, axis=1); print('3D displacement median', np.median(dd), 'p95', np.percentile(dd, 95))
