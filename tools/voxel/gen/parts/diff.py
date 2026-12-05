"""Silhouette diff of a cube_sheet jpg: top row board figure, bottom row model. Usage: python3 -I diff.py sheet.jpg out.png
Grey = both, red = board only, blue = model only. Prints overlap (IoU) per view; hero is aligned by bounding box first."""
import sys, numpy as np
from PIL import Image
im = np.array(Image.open(sys.argv[1]).convert("RGB")).astype(int); W = im.shape[0] // 2
names = ["front", "right", "back", "left", "hero"]; out = []
def bbox_crop(m):
    ys, xs = np.nonzero(m); return m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
for i in range(5):
    t = im[:W, i * W:(i + 1) * W].sum(2) < 740; b = im[W:, i * W:(i + 1) * W].sum(2) < 740
    if i == 4:
        tc = bbox_crop(t); bc = bbox_crop(b); bc = np.array(Image.fromarray(bc.astype(np.uint8) * 255).resize((tc.shape[1], tc.shape[0]))) > 127
        o = np.full((W, W, 3), 255, np.uint8); h, w = tc.shape; sub = o[:h, :w]
        sub[tc & bc] = (150, 150, 150); sub[tc & ~bc] = (255, 0, 0); sub[~tc & bc] = (0, 0, 255); iou = (tc & bc).sum() / (tc | bc).sum()
    else:
        o = np.full((W, W, 3), 255, np.uint8); o[t & b] = (150, 150, 150); o[t & ~b] = (255, 0, 0); o[~t & b] = (0, 0, 255); iou = (t & b).sum() / (t | b).sum()
    out.append(o); print(names[i], round(float(iou), 3))
Image.fromarray(np.hstack(out)).save(sys.argv[2])
