import json, numpy as np
from PIL import Image
R1 = "/Users/edankashin/Roblox-Alien-Game/media/models-v2/Thunderhog/round1/"
PALETTE_HEX = ["EFE9EA","132A6D","1B4DB3","F9D70D","BFB3D1","308DE5","8691D1","6D6C90","131C3B","F4B40A","62CEF6","CF830F","4C5ACD","FDA5AA"]
def hx(h): return np.array([int(h[i:i+2],16) for i in (0,2,4)],float)
PAL = np.array([hx(h) for h in PALETTE_HEX])
def to_lab(rgb):
    c = np.asarray(rgb, float)/255.0
    c = np.where(c <= 0.04045, c/12.92, ((c+0.055)/1.055)**2.4)
    m = np.array([[0.4124,0.3576,0.1805],[0.2126,0.7152,0.0722],[0.0193,0.1192,0.9505]])
    xyz = c @ m.T / np.array([0.95047,1.0,1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787*xyz+16/116)
    return np.stack([116*f[...,1]-16, 500*(f[...,0]-f[...,1]), 200*(f[...,1]-f[...,2])], -1)
PAL_LAB = to_lab(PAL)
def snap(rgb):
    lab = to_lab(rgb); d = np.linalg.norm(lab[...,None,:]-PAL_LAB, axis=-1)
    return d.argmin(-1), d.min(-1)
def load_boxes(): return json.load(open(R1+"bench_boxes.json"))
