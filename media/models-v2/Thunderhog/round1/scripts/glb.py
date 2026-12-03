"""glb.py OUT.glb [cell_m]: cubes.npz -> shell, greedy-merged same-colour coplanar faces, vertex colours, feet on y=0, centred on x/z. Prints triangle count."""
import sys, os, json, struct, numpy as np
sys.path.insert(0, os.path.dirname(__file__))
from common import *
out = sys.argv[1]; cell = float(sys.argv[2]) if len(sys.argv) > 2 else 0.05
d = np.load(R1+"cubes.npz"); cu = d["cubes"]
# dedupe by position (first colour wins)
_, ui = np.unique(cu[:, :3], axis=0, return_index=True); cu = cu[np.sort(ui)]
# world: X=i, Y=j (up), Z=k (toward viewer)  [glTF: +Z toward viewer, +Y up]
P = cu[:, [0, 1, 2]].astype(int); C = cu[:, 3]
mn = P.min(0); P = P-mn
S = P.max(0)+3
grid = -np.ones(tuple(S), int)
grid[P[:,0]+1, P[:,1]+1, P[:,2]+1] = C
occ = grid >= 0
quads = []  # (axis, sign, layer, u0, v0, du, dv, colour)
for ax in range(3):
    u_ax, v_ax = [a for a in range(3) if a != ax]
    for sgn in (1, -1):
        nb = np.roll(occ, -sgn, axis=ax)  # neighbour in direction sgn
        ext = occ & ~nb
        for L in range(S[ax]):
            sl = [slice(None)]*3; sl[ax] = L
            m = ext[tuple(sl)]; colg = grid[tuple(sl)]
            if not m.any(): continue
            used = np.zeros_like(m)
            nu, nv = m.shape
            for u in range(nu):
                for v in range(nv):
                    if not m[u, v] or used[u, v]: continue
                    col = colg[u, v]; dv = 1
                    while v+dv < nv and m[u, v+dv] and not used[u, v+dv] and colg[u, v+dv] == col: dv += 1
                    du = 1; ok = True
                    while ok and u+du < nu:
                        for vv in range(v, v+dv):
                            if not m[u+du, vv] or used[u+du, vv] or colg[u+du, vv] != col: ok = False; break
                        if ok: du += 1
                    used[u:u+du, v:v+dv] = True
                    quads.append((ax, sgn, L, u, v, du, dv, col))
pos = []; nor = []; colr = []; idx = []
srgb = PAL/255.0; lin = np.where(srgb <= 0.04045, srgb/12.92, ((srgb+0.055)/1.055)**2.4)
for (ax, sgn, L, u, v, du, dv, col) in quads:
    u_ax, v_ax = [a for a in range(3) if a != ax]
    base = len(pos)
    for (a, b) in ((0,0),(du,0),(du,dv),(0,dv)):
        p = [0, 0, 0]; p[ax] = L+(1 if sgn > 0 else 0); p[u_ax] = u+a; p[v_ax] = v+b
        pos.append([(p[0]-1)*cell, (p[1]-1)*cell, (p[2]-1)*cell]); n = [0, 0, 0]; n[ax] = sgn; nor.append(n); colr.append(list(lin[col])+[1.0])
    # winding: normal must be sgn along ax; (u,v) order cross = +ax when (u_ax,v_ax,ax) cyclic
    cyc = ((u_ax, v_ax, ax) in ((0,1,2),(1,2,0),(2,0,1)))
    front = (sgn > 0) == cyc
    idx += ([base, base+1, base+2, base, base+2, base+3] if front else [base, base+2, base+1, base, base+3, base+2])
pos = np.array(pos, np.float32); nor = np.array(nor, np.float32); colr = np.array(colr, np.float32); idx = np.array(idx, np.uint32)
# feet on ground, centre x/z
pos[:, 0] -= (pos[:, 0].min()+pos[:, 0].max())/2; pos[:, 2] -= (pos[:, 2].min()+pos[:, 2].max())/2; pos[:, 1] -= pos[:, 1].min()
def pad(b): return b+b"\0"*((4-len(b)%4)%4)
bufs = [pad(pos.tobytes()), pad(nor.tobytes()), pad(colr.tobytes()), pad(idx.tobytes())]
offs = np.cumsum([0]+[len(b) for b in bufs]); blob = b"".join(bufs)
js = {"asset": {"version": "2.0", "generator": "Thunderhog round1"}, "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0, "name": "Thunderhog"}],
 "meshes": [{"primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "COLOR_0": 2}, "indices": 3, "material": 0}]}],
 "materials": [{"name": "cubes", "pbrMetallicRoughness": {"baseColorFactor": [1,1,1,1], "metallicFactor": 0.0, "roughnessFactor": 0.9}}],
 "buffers": [{"byteLength": len(blob)}],
 "bufferViews": [{"buffer": 0, "byteOffset": int(offs[i]), "byteLength": len(bufs[i]), "target": 34963 if i == 3 else 34962} for i in range(4)],
 "accessors": [{"bufferView": 0, "componentType": 5126, "count": len(pos), "type": "VEC3", "min": pos.min(0).tolist(), "max": pos.max(0).tolist()},
  {"bufferView": 1, "componentType": 5126, "count": len(pos), "type": "VEC3"}, {"bufferView": 2, "componentType": 5126, "count": len(pos), "type": "VEC4"},
  {"bufferView": 3, "componentType": 5125, "count": len(idx), "type": "SCALAR"}]}
jb = pad(json.dumps(js).encode()).replace(b"\0", b" ") if False else json.dumps(js).encode(); jb += b" "*((4-len(jb)%4)%4)
with open(out, "wb") as f:
    f.write(struct.pack("<III", 0x46546C67, 2, 12+8+len(jb)+8+len(blob))); f.write(struct.pack("<II", len(jb), 0x4E4F534A)); f.write(jb)
    f.write(struct.pack("<II", len(blob), 0x004E4942)); f.write(blob)
print("cubes", len(cu), "shell cubes", int((occ & ~(np.roll(occ,1,0)&np.roll(occ,-1,0)&np.roll(occ,1,1)&np.roll(occ,-1,1)&np.roll(occ,1,2)&np.roll(occ,-1,2))).sum()), "quads", len(quads), "triangles", len(idx)//3, "size m", (pos.max(0)-pos.min(0)).round(2).tolist())
