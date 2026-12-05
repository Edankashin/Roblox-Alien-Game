"""One textured model from SEVERAL pictures of the same creature (hero first, then the sheet's turnaround figures), through the TRELLIS
Space's multi-image mode. The Hugging Face token is read by the library from its own cache; it is never printed or stored here.
python trellis_multi.py OUTDIR HERO.png VIEW2.png [VIEW3.png ...]   (run with the scratch venv that has gradio_client)"""
import sys, shutil, json, os
import huggingface_hub
from gradio_client import Client, handle_file
outdir, imgs = sys.argv[1], sys.argv[2:]
os.makedirs(outdir, exist_ok=True)
c = Client("trellis-community/TRELLIS", verbose=False, token=huggingface_hub.get_token(), httpx_kwargs={"timeout": 600})
c.predict(api_name="/start_session")
# The Space keeps "multi-image mode" as hidden tab state: selecting the Multiple Images tab is endpoint /lambda_1 (/lambda is the single tab).
# Without this call the multiimages list is ignored and only the hero is used (found 2026-12-04: hero alone gave the same model).
if len(imgs) > 1 and os.environ.get("SINGLE") != "1": c.predict(api_name="/lambda_1")
pre = []
for im in imgs:
    r = c.predict(image=handle_file(im), api_name="/preprocess_image"); pre.append(r["path"] if isinstance(r, dict) else r)
r = c.predict(image=handle_file(pre[0]), multiimages=[{"image": handle_file(p), "caption": None} for p in pre], seed=int(os.environ.get("SEED", "1234")), ss_guidance_strength=7.5,
              ss_sampling_steps=12, slat_guidance_strength=3.0, slat_sampling_steps=12, multiimage_algo="stochastic", mesh_simplify=0.95, texture_size=1024,
              api_name="/generate_and_extract_glb")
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
