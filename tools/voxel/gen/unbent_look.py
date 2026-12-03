"""render the model (a texture png) at the hero pose beside the hero picture. python3 -I unbent_look.py TEX.png OUT.jpg [pose.json]"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from unbent_common import *
V, UV = load_mesh(); tex = np.array(Image.open(sys.argv[1]).convert("RGB")); pj = json.load(open(sys.argv[3] if len(sys.argv) > 3 else R15 + "/hero_pose.json"))
pic = load_hero(); H, W = pic.shape[:2]; zb, tid, B0, B1 = raster(V, pj, W, H); img = shade(tid, B0, B1, UV, tex)
a = pic[..., 3:] / 255.0; left = (pic[..., :3] * a + 255 * (1 - a)).astype(np.uint8)
Image.fromarray(np.concatenate([left, img], 1)).save(sys.argv[2], quality=90)
