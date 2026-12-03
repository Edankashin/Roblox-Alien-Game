"""round 15 step 1: upscale the texture to 2048 (nearest) and build the texel table (cached)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, time
from unbent_common import *
t0 = time.time(); tex = np.array(Image.open(R14 + "/zf_tex.png").convert("RGB"))
up = np.array(Image.fromarray(tex).resize((T, T), Image.NEAREST)); Image.fromarray(up).save(SCR + "/tex2048.png")
tb = texel_table(); print("texels", len(tb["ty"]), "of", T * T, "time", round(time.time() - t0))
pal, pc = dominant_palette(tex); print(np.round(pal).astype(int).tolist()); np.save(SCR + "/pal.npy", pal); np.save(SCR + "/palc.npy", pc)
al = np.array(Image.open(ZF + "/benchmark_cut.png"))[..., 3]; print("alpha uniq", np.unique(al)[:10], (al > 127).mean())
