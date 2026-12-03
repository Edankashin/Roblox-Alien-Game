"""Warp the cleaned point cloud in screen space so that its render at the fitted pose lines up with the reference
(flow on colour-class maps, several passes), then save the warped cloud.
python3 -I zap_warp.py clean.npz pose_full.json REF.jpg REF_MASK.png OUT_warped.npz [passes]"""
import sys, os, json, numpy as np, cv2
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zap_splat import project, splat, unproject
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
    cl[(S > 0.3) & (H > 165) & (H < 220)] = 100
    cl[(S > 0.45) & (H > 38) & (H < 64) & (V > 0.6)] = 200
    cl[(S < 0.2) & (V > 0.65)] = 255
    cl[(V < 0.3)] = 40
    cl[(S > 0.4) & (H > 85) & (H < 150) & (V > 0.4)] = 150
    return cl
def render(Pw):
    x, y, z = project(Pw, az, el, dist, roll)
    img, m = splat(x, y, z, C, 1024, box, pt=1)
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
    fl = dis.calc(a2, b2, None)
    fl = cv2.GaussianBlur(fl, (0, 0), 5 if it < 2 else 3)
    fl = np.clip(fl, -45, 45)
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
