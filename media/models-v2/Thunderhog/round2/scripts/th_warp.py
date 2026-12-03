"""Warp the cleaned point cloud in screen space so that its render at the fitted pose lines up with the reference
(flow on colour-class maps, several passes), then save the warped cloud.
python3 -I zap_warp.py clean.npz pose_full.json REF.jpg REF_MASK.png OUT_warped.npz [passes]"""
import sys, os, json, numpy as np, cv2
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen')
from zap_splat import project, splat, unproject
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen/../../../media/models-v2/Thunderhog/round2/scripts')
from th_splat import zsplat
from zap_palette import to_lab
from PIL import Image
from scipy import ndimage as ndi
d = np.load(sys.argv[1]); P = d["P"].astype(float); C = d["C"]
pose = json.load(open(sys.argv[2])); ref = np.array(Image.open(sys.argv[3]).convert("RGB"))
R = np.array(Image.open(sys.argv[4]).convert("L")) > 127
passes = int(sys.argv[6]) if len(sys.argv) > 6 else 4
az, el, roll, dist = pose["az"], pose["el"], pose["roll"], pose["dist"]; box = (pose["cx"], pose["cy"], pose["s"])
def classes(rgb):
    hsv = np.array(Image.fromarray(rgb.astype(np.uint8)).convert("HSV")).astype(float)
    H, S, V = hsv[..., 0] * 360 / 255, hsv[..., 1] / 255, hsv[..., 2] / 255
    cl = np.zeros(rgb.shape[:2], np.float32)
    blue = (S > 0.4) & (H > 195) & (H < 260)
    cl[blue & (V >= 0.45)] = 90          # royal blue
    cl[blue & (V < 0.45)] = 60           # dark navy
    cl[(S > 0.25) & (H > 170) & (H < 215) & (V > 0.8)] = 120   # light cyan
    cl[(S > 0.55) & (H > 40) & (H < 66) & (V > 0.6)] = 200     # gold
    cl[(S < 0.25) & (V > 0.62)] = 255    # white / lilac grey
    cl[(S > 0.15) & (S < 0.5) & (H > 330) | ((S > 0.15) & (S < 0.5) & (H < 20)) & (V > 0.7)] = 160   # pink ear
    cl[(V < 0.2)] = 30                   # black eye
    return cl
def render(Pw):
    x, y, z = project(Pw, az, el, dist, roll)
    img, m = zsplat(x, y, z, C, 1024, box, pt=2)
    m = ndi.binary_closing(m, iterations=2)
    return img, m
refc = classes(ref) * R
dis = cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM)
Pw = P.copy()
x0, y0, z0 = project(P, az, el, dist, roll)
sx, sy = x0 * box[2] + box[0], -y0 * box[2] + box[1]          # screen pixels
for it in range(passes):
    img, m = render(Pw)
    iou = (m & R).sum() / (m | R).sum(); print("pass", it, "iou", round(float(iou), 4), flush=True)
    mc = classes(img) * m
    a = cv2.GaussianBlur(mc, (0, 0), 1.5).astype(np.uint8); b = cv2.GaussianBlur(refc.astype(np.float32), (0, 0), 1.5).astype(np.uint8)
    # blend a silhouette term so outline alignment dominates early
    a2 = np.maximum(a, cv2.GaussianBlur((m * 90).astype(np.float32), (0, 0), 3).astype(np.uint8))
    b2 = np.maximum(b, cv2.GaussianBlur((R * 90).astype(np.float32), (0, 0), 3).astype(np.uint8))
    if os.environ.get('SIL'):
        w = float(os.environ['SIL'])
        a2 = np.maximum((a * (1 - w)).astype(np.uint8), cv2.GaussianBlur((m * 255 * w).astype(np.float32), (0, 0), 2).astype(np.uint8)); b2 = np.maximum((b * (1 - w)).astype(np.uint8), cv2.GaussianBlur((R * 255 * w).astype(np.float32), (0, 0), 2).astype(np.uint8))
    fl = dis.calc(a2, b2, None)
    fl = cv2.GaussianBlur(fl, (0, 0), float(os.environ.get('SMOOTH', 5)))
    fl = np.clip(fl, -float(os.environ.get("CLIP", 45)), float(os.environ.get("CLIP", 45)))
    # apply to current screen coords of the warped cloud
    xw, yw, zw = project(Pw, az, el, dist, roll)
    px = xw * box[2] + box[0]; py = -yw * box[2] + box[1]
    fx = ndi.map_coordinates(fl[..., 0], [py, px], order=1, mode="nearest"); fy = ndi.map_coordinates(fl[..., 1], [py, px], order=1, mode="nearest")
    px2, py2 = px + fx, py + fy
    xn, yn = (px2 - box[0]) / box[2], -(py2 - box[1]) / box[2]
    Pw = unproject(xn, yn, zw, az, el, dist, roll)
img, m = render(Pw); iou = (m & R).sum() / (m | R).sum(); print("final iou", round(float(iou), 4))
np.savez_compressed(sys.argv[5], P=Pw.astype(np.float32), C=C, Nn=d["Nn"])
Image.fromarray(np.hstack([ref[40:830, 100:940], img[40:830, 100:940]])).save(sys.argv[5].replace(".npz", "_look.jpg"))
