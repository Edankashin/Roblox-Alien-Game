"""Multi-view generation (shape, or shape and texture with TEX=1) on the Hunyuan3D-2mv Space (front, back, left, right figures given as such).
VENV_PYTHON tools/voxel/gen/hunyuan_mv.py ID [OUT=hy1]   env: SEED=1234 STEPS=30 OCT=380
Sends only the four board figures of media/models-v2/ID/board1/. Writes media/models-v2/ID/OUT/shape.glb. The Hugging Face token is read from the library's cache."""
import sys, os, shutil, huggingface_hub
from gradio_client import Client, handle_file
TEX = os.environ.get("TEX") == "1"; ID = sys.argv[1]; OUT = sys.argv[2] if len(sys.argv) > 2 else "hy1"
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "media", "models-v2", ID); B = os.path.join(D, "board1"); os.makedirs(os.path.join(D, OUT), exist_ok=True)
c = Client("tencent/Hunyuan3D-2mv", verbose=False, token=huggingface_hub.get_token(), httpx_kwargs={"timeout": 900})
f = lambda k: handle_file(os.path.join(B, "gen_%s.png" % k))
r = c.predict(caption=None, image=None, mv_image_front=f("front"), mv_image_back=f("back"), mv_image_left=f("left"), mv_image_right=f("right"),
              steps=int(os.environ.get("STEPS", "30")), guidance_scale=5.0, seed=int(os.environ.get("SEED", "1234")), octree_resolution=int(os.environ.get("OCT", "380")),
              check_box_rembg=True, num_chunks=8000, randomize_seed=False, api_name="/generation_all" if TEX else "/shape_generation")
p = r[1 if TEX else 0]; p = p["value"] if isinstance(p, dict) and "value" in p else p
shutil.copy(p, os.path.join(D, OUT, "textured.glb" if TEX else "shape.glb")); print(ID, "ok", r[2] if len(r) > 2 and isinstance(r[2], dict) else "")
