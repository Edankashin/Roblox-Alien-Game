"""python3 -I tools/alien3d/sheet.py <dir> <Id> <out.jpg> [suffix]: the six review renders of one species on one sheet."""
import sys
from PIL import Image
d, sid, out = sys.argv[1], sys.argv[2], sys.argv[3]
suffix = sys.argv[4] if len(sys.argv) > 4 else ""
names = ["front", "turn", "side", "rear", "rear34", "top"]
ims = [Image.open("%s/%s_%s%s.png" % (d, sid, n, suffix)).convert("RGB") for n in names]
w, h = ims[0].size
sheet = Image.new("RGB", (w * 3, h * 2))
for i, im in enumerate(ims):
    sheet.paste(im, ((i % 3) * w, (i // 3) * h))
sheet.save(out, quality=86)
