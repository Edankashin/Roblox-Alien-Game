"""Turn a Hunyuan3D shape (media/models-v2/ID/DIR/shape.glb, Y up) into the depth-guide form hull_cubes.py reads: DIR/baked.npz (V, Z up, front facing the azimuth-0 camera)
and DIR/stats.json (views: front 0, right 90, back 180, left 270, hero 32/8). VENV_PYTHON tools/voxel/gen/hy_prep.py ID [DIR=hy1] [TURN=0]   TURN: quarter turns about the up axis if the front is elsewhere."""
import sys, os, json, numpy as np, trimesh
ID = sys.argv[1]; DIR = sys.argv[2] if len(sys.argv) > 2 else "hy1"; TURN = int(sys.argv[3]) if len(sys.argv) > 3 else 0
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "media", "models-v2", ID, DIR)
m = trimesh.load(os.path.join(D, "shape.glb"), force="mesh"); v = np.asarray(m.vertices, float); f = np.asarray(m.faces)
w = np.stack([v[:, 0], -v[:, 2], v[:, 1]], 1)                      # Y up, front +Z  ->  Z up, front -Y
for _ in range(TURN % 4): w = np.stack([-w[:, 1], w[:, 0], w[:, 2]], 1)
w -= (w.min(0) + w.max(0)) / 2; w[:, 2] -= w[:, 2].min()
np.savez_compressed(os.path.join(D, "baked.npz"), V=w[f].astype(np.float32))
json.dump({"views": {"front": {"az": 0, "el": 0}, "right": {"az": 90, "el": 0}, "back": {"az": 180, "el": 0}, "left": {"az": 270, "el": 0}, "hero": {"az": 32, "el": 8}}, "source": "Hunyuan3D-2mv shape"}, open(os.path.join(D, "stats.json"), "w"), indent=1)
print(ID, len(f), "triangles", np.ptp(w, 0).round(3))
