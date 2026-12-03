#!/bin/bash
# usage: th_pipe.sh "az,el,roll,dist" passes   (inside round2). landmark pose -> TPS -> silhouette flow field -> mesh carve -> project_bake
G=/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen
POSE=$1 python3 -I scripts/th_lmpose.py | tail -1 | cut -c1-70
python3 -I scripts/th_tps.py clean.npz lm2.json tps.npz 3 | cut -c1-80
PT=1 CLOSE=0 SIG=2.0 SIL=1.0 SMOOTH=${SMOOTH:-3} CLIP=${CLIP:-40} python3 -I scripts/th_warp2.py clean.npz tps.npz pose_full.json ref.jpg ref_mask.png warped2.npz ${2:-24} | tail -2
FRAC=${FRAC:-0.25} python3 -I scripts/th_meshcarve.py $PWD ref_mask.png 1 | tail -1
python3 -I $G/project_bake.py $PWD ref.jpg ref_mask.png $PWD/th 2>&1 | tail -1
