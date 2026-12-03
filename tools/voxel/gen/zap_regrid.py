"""Rotate the cloud about its vertical axis by DELTA degrees and turn the camera with it (same picture, new cube-grid yaw).
python3 -I zap_regrid.py warped.npz pose_full.json DELTA OUT.npz OUT_pose.json"""
import sys, json, numpy as np
d = np.load(sys.argv[1]); pose = json.load(open(sys.argv[2])); delta = float(sys.argv[3])
P = d["P"].astype(float); cen = np.array([0.0, 0.0, 0.0])
c, s = np.cos(np.radians(delta)), np.sin(np.radians(delta)); Rz = np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])
P2 = P @ Rz.T
pose["az"] = pose["az"] + delta; pose["grid_yaw"] = delta
np.savez_compressed(sys.argv[4], P=P2.astype(np.float32), C=d["C"], Nn=d["Nn"]); json.dump(pose, open(sys.argv[5], "w"), indent=1)
