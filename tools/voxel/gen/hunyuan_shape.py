import sys, shutil
from gradio_client import Client, handle_file
img, out, space = sys.argv[1], sys.argv[2], sys.argv[3]
c = Client(space, verbose=False)
api = c.view_api(return_format="dict")["named_endpoints"]["/shape_generation"]
names = [p["parameter_name"] for p in api["parameters"]]; print(names)
kw = dict(steps=30, guidance_scale=5.0, seed=1234, octree_resolution=256, check_box_rembg=True, num_chunks=8000, randomize_seed=False)
kw = {k: v for k, v in kw.items() if k in names}
if "image" in names: kw["image"] = handle_file(img)
if "caption" in names: kw["caption"] = None
r = c.predict(api_name="/shape_generation", **kw)
print("result", [(x if not isinstance(x, str) or len(x) < 200 else x[:100]) for x in r])
import json; print(json.dumps(r, default=str)[:1500])
