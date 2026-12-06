"""Textured model from the board's hero figure on the Hunyuan3D-2.1 Space (the one free service found that returns 3D-consistent colour; it takes a single picture, not the four figures).
VENV_PYTHON tools/voxel/gen/hunyuan21_tex.py ID [OUT=t3d]   env: SEED=1234 STEPS=30 OCT=256
Sends only media/models-v2/ID/board1/hero.png. Writes media/models-v2/ID/OUT/textured.glb (git-ignored). Used as a colour source only (t3d_prep.py, then hull_cubes.py T3D=OUT), never as the shape.
The Hugging Face token is read from the library's cache."""
import sys, os, shutil, huggingface_hub
from gradio_client import Client, handle_file
ID = sys.argv[1]; OUT = sys.argv[2] if len(sys.argv) > 2 else "t3d"
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "media", "models-v2", ID); os.makedirs(os.path.join(D, OUT), exist_ok=True)
c = Client("tencent/Hunyuan3D-2.1", verbose=False, token=huggingface_hub.get_token(), httpx_kwargs={"timeout": 1200})
r = c.predict(image=handle_file(os.path.join(D, "board1", "hero.png")), mv_image_front=None, mv_image_back=None, mv_image_left=None, mv_image_right=None, steps=int(os.environ.get("STEPS", "30")), guidance_scale=5.0,
              seed=int(os.environ.get("SEED", "1234")), octree_resolution=int(os.environ.get("OCT", "256")), check_box_rembg=True, num_chunks=8000, randomize_seed=False, api_name="/generation_all")
p = r[1]; p = p["value"] if isinstance(p, dict) and "value" in p else p
shutil.copy(p, os.path.join(D, OUT, "textured.glb")); print(ID, "ok")
