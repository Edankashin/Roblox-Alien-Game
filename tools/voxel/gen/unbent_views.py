"""round 15 step 5: figures (top) and the model from the same directions (bottom), plus the hero picture / hero pose. python3 -I unbent_views.py TEX.png OUT.jpg"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from unbent_common import *
NAMES = ["front", "q3right", "side", "back", "q3left"]
V, UV = load_mesh(); tex = np.array(Image.open(sys.argv[1]).convert("RGB")); fit = json.load(open(R15 + "/turn_fit.json")); pj = json.load(open(R15 + "/hero_pose.json"))
Nt = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]); Nt /= np.linalg.norm(Nt, axis=1, keepdims=True) + 1e-12
TH = 440; top, bot = [], []
def fitw(im, h=TH):
    return np.array(Image.fromarray(im).resize((int(im.shape[1] * h / im.shape[0]), h), Image.LANCZOS))
for n in NAMES:
    r = fit[n]; im = np.array(Image.open(f"{R14}/turn_{n}.png")); H4, W4 = im.shape[:2]; a = im[..., 3:] / 255.0; fg = (im[..., :3] * a + 255 * (1 - a)).astype(np.uint8)
    cam = dict(az=r["az"], el=r["el"], s=r["s"], cx=r["ox"], cy=r["oy"]); zb, tid, B0, B1 = raster(V, cam, W4 // 2, H4 // 2, 0.5)
    L = cam_basis(r["az"] - 35, 45)[2] * -1; mod = shade(tid, B0, B1, UV, tex, light=L, N=Nt)
    tp = fitw(fg); top.append(tp); bot.append(np.array(Image.fromarray(mod).resize((tp.shape[1], TH), Image.LANCZOS)))
pic = load_hero(); H, W = pic.shape[:2]; zb, tid, B0, B1 = raster(V, pj, W, H); mod = shade(tid, B0, B1, UV, tex); a = pic[..., 3:] / 255.0
tp = fitw((pic[..., :3] * a + 255 * (1 - a)).astype(np.uint8)); top.append(tp); bot.append(np.array(Image.fromarray(mod).resize((tp.shape[1], TH), Image.LANCZOS)))
Image.fromarray(np.concatenate([np.concatenate(top, 1), np.concatenate(bot, 1)], 0)).save(sys.argv[2], quality=88)
