"""render_r.py N [az el persp]: render cubes.npz -> model_r<N>.png (transparent) and compare_r<N>.jpg"""
import sys, os, numpy as np
sys.path.insert(0, os.path.dirname(__file__))
from common import *
import raster
from raster import render
raster.EDGE = float(os.environ.get('EDGE','0.8')); raster.STRIP = float(os.environ.get('STRIP','0'))
N = sys.argv[1]; az = float(sys.argv[2]) if len(sys.argv)>2 else 0; el = float(sys.argv[3]) if len(sys.argv)>3 else 8; persp = float(sys.argv[4]) if len(sys.argv)>4 else 0
d = np.load(R1+"cubes.npz"); cu = d["cubes"]
img, fr = render(cu, PAL, az, el, persp)
img.save(R1+f"model_r{N}.png")
print("ok")
