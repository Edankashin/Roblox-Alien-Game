"""part_cmp.py N part [part...]: side-by-side crops (reference | model) into parts_r<N>/<part>.png"""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from common import *
N = sys.argv[1]; names = sys.argv[2:]
ref = Image.open(R1+"benchmark_clean.png").convert("RGBA"); al = Image.open(R1+f"aligned_r{N}.png").convert("RGBA")
os.makedirs(R1+f"parts_r{N}", exist_ok=True)
cfg = {p["name"]: p["box"] for p in load_boxes()["parts"]}
for n in names:
    b = tuple(cfg[n]); s = max(1, 520//max(b[2]-b[0], b[3]-b[1]))
    out = Image.new("RGB", ((b[2]-b[0])*s*2+10, (b[3]-b[1])*s), (255,255,255))
    for k, im in enumerate((ref, al)):
        c = im.crop(b).resize(((b[2]-b[0])*s, (b[3]-b[1])*s), Image.NEAREST); out.paste(c, (k*((b[2]-b[0])*s+10), 0), c)
    out.save(R1+f"parts_r{N}/{n}.png")
