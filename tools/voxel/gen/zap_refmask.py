"""Reference mask for the Zapfinch picture (bird only, no grass base, no scenery) by colour classes.
python3 -I zap_refmask.py REF.jpg OUT_MASK.png OUT_OVERLAY.png"""
import sys, numpy as np
from PIL import Image
from scipy import ndimage as ndi
import colorsys
im = Image.open(sys.argv[1]).convert("RGB"); a = np.array(im).astype(float) / 255
hsv = np.array(Image.fromarray((a * 255).astype(np.uint8)).convert("HSV")).astype(float)
H, S, V = hsv[..., 0] * 360 / 255, hsv[..., 1] / 255, hsv[..., 2] / 255
r, g, b = a[..., 0], a[..., 1], a[..., 2]
cyan = (H > 165) & (H < 215) & (S > 0.35) & (V > 0.35)
yellow = (H > 42) & (H < 62) & (S > 0.55) & (V > 0.7)
white = (S < 0.14) & (V > 0.72) & (b >= r - 0.03)          # neutral/bluish white, not pink cloud
grey = (S < 0.12) & (V > 0.45) & (b >= r - 0.02)
m = cyan | yellow | white
strict_y = (H > 44) & (H < 56.5) & (S > 0.62) & (V > 0.88)
m[722:, :495] = False; m[722:, 705:] = False; m[705:722, :478] &= False
m[728:, 600:] &= (cyan | strict_y)[728:, 600:]
# remove yellow-green grass (hue 62..130 handled by not being in classes); keep component near bird
m = ndi.binary_closing(m, iterations=2)
m = ndi.binary_opening(m, iterations=2)
lab, n = ndi.label(m)
sizes = ndi.sum(m, lab, range(1, n + 1))
keep = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s > 400])
keep = ndi.binary_fill_holes(ndi.binary_closing(keep, iterations=3))
# drop anything under the feet ground: below y=815 nothing
keep[815:, :] = False
Image.fromarray((keep * 255).astype(np.uint8)).save(sys.argv[2])
ov = np.array(im).copy(); ov[~keep] = (ov[~keep] * 0.25 + 255 * 0.0).astype(np.uint8)
Image.fromarray(ov).save(sys.argv[3])
ys, xs = np.where(keep); print("bbox", xs.min(), ys.min(), xs.max(), ys.max(), "area", keep.sum())
