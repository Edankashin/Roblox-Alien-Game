"""Lift landmarks to 3D at pose_full_bbox, then search pose (az, el, roll, dist) minimising the similarity-fit residual to the reference landmarks."""
import sys, json, numpy as np
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen')
from zap_splat import project
d = np.load('clean.npz'); P = d['P'].astype(float); p = json.load(open('pose_full_bbox.json'))
L = np.array(json.load(open('lm.json'))['pairs'], float); M, R = L[:, :2], L[:, 2:]
x, y, z = project(P, p['az'], p['el'], p['dist'], p['roll']); px = x * p['s'] + p['cx']; py = -y * p['s'] + p['cy']
X = []
for (mx, my) in M:
    dd = np.hypot(px - mx, py - my); near = np.where(dd < 8)[0]
    if len(near) == 0: near = np.argsort(dd)[:50]; print('far lm', mx, my, dd.min())
    X.append(P[near[np.argmin(z[near])]])
X = np.array(X)
def fit(az, el, roll, dist):
    x, y, z = project(X, az, el, dist, roll)
    # R = k*(x, -y) + t
    A = np.zeros((2 * len(X), 3)); b = np.zeros(2 * len(X)); u, v = x, -y
    A[0::2, 0] = u; A[0::2, 1] = 1; A[1::2, 0] = v; A[1::2, 2] = 1; b[0::2] = R[:, 0]; b[1::2] = R[:, 1]
    sol = np.linalg.lstsq(A, b, rcond=None)[0]; res = A @ sol - b
    return np.sqrt((res ** 2).mean()), sol
best = []
for dist in (2.0, 3.0, 5.0, None):
    for az in range(270, 345, 2):
        for el in range(-4, 30, 2):
            for roll in (-4, -2, 0, 2, 4):
                r, sol = fit(az, el, roll, dist); best.append((r, az, el, roll, dist, sol[0], sol[1], sol[2]))
best.sort(key=lambda t: t[0])
for b in best[:8]: print([round(float(v), 2) if v is not None else None for v in b])
print('current', fit(p['az'], p['el'], p['roll'], p['dist'])[0])
import os
az, el, roll, dist = [float(v) if v else None for v in os.environ.get('POSE', '304,2,2,3').split(',')]
r, sol = fit(az, el, roll, dist); k, tx, ty = sol
pose = {"az": az, "el": el, "roll": roll, "dist": dist, "cx": tx, "cy": ty, "s": k}
json.dump(pose, open('pose_full.json', 'w'), indent=1)
x, y, z = project(X, az, el, dist, roll)
json.dump({"pairs": [[float(x[i] * k + tx), float(-y[i] * k + ty), *map(float, R[i])] for i in range(len(X))]}, open('lm2.json', 'w'))
print('rms', r, pose)
