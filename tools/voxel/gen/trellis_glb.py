import sys, shutil, json, os
import huggingface_hub
from gradio_client import Client, handle_file
img, outdir = sys.argv[1], sys.argv[2]
os.makedirs(outdir, exist_ok=True)
c = Client("trellis-community/TRELLIS", verbose=False, token=huggingface_hub.get_token(), httpx_kwargs={"timeout": 600})
c.predict(api_name="/start_session")
pre = c.predict(image=handle_file(img), api_name="/preprocess_image")
p = pre["path"] if isinstance(pre, dict) else pre
r = c.predict(image=handle_file(p), multiimages=[], seed=1234, ss_guidance_strength=7.5, ss_sampling_steps=12, slat_guidance_strength=3.0, slat_sampling_steps=12, multiimage_algo="stochastic", mesh_simplify=0.95, texture_size=1024, api_name="/generate_and_extract_glb")
found = []
def walk(x):
    if isinstance(x, dict):
        for v in x.values(): walk(v)
    elif isinstance(x, (list, tuple)):
        for v in x: walk(v)
    elif isinstance(x, str) and os.path.isfile(x): found.append(x)
walk(r)
for i, f in enumerate(dict.fromkeys(found)):
    dst = os.path.join(outdir, "%d_%s" % (i, os.path.basename(f))); shutil.copy(f, dst); print("saved", dst, os.path.getsize(dst))
if not found: print("no files; result:", json.dumps(r, default=str)[:600])
