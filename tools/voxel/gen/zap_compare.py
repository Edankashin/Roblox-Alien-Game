"""compare image: reference cut-out (left) and model render (right), same frame, white background.
python3 -I zap_compare.py REF.jpg REF_MASK.png RENDER.png OUT.jpg"""
import sys, numpy as np
from PIL import Image
ref = np.array(Image.open(sys.argv[1]).convert("RGB")); m = np.array(Image.open(sys.argv[2]).convert("L")) > 127
left = np.where(m[..., None], ref, 255).astype(np.uint8)
im = Image.open(sys.argv[3]).convert("RGBA"); bg = Image.new("RGB", im.size, (255, 255, 255)); bg.paste(im, mask=im.split()[3])
b = (100, 40, 940, 830)
out = np.hstack([left[b[1]:b[3], b[0]:b[2]], np.array(bg)[b[1]:b[3], b[0]:b[2]]])
Image.fromarray(out).save(sys.argv[4], quality=92)
