#!/bin/bash
# Full round on a warped cloud: voxelise + carve/fill, white shade pass, paint from the reference, lit render, checks, compare.
# usage (inside media/models-v2/Zapfinch/round12):  [POSE=pose_g.json] [GAIN=1] zap_round.sh N [warped.npz]
set -e
G=/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen; D=$PWD; N=$1; WARP=${2:-warped.npz}; POSE=${POSE:-pose_full.json}
REF=/Users/edankashin/Roblox-Alien-Game/media/redesign-2026-12/alien/references/Zapfinch-approved-original.jpg
BOXES=/Users/edankashin/Roblox-Alien-Game/media/models-v2/Zapfinch/bench_boxes.json
GAIN=${GAIN:-1.0}
python3 -I - <<PY
import json
p=json.load(open('$POSE')); l=json.load(open('light.json')); p.update(l); p['palette']=['FFFFFF']*16; json.dump(p,open('pose_white_$N.json','w'))
PY
python3 -I $G/zap_paint.py 1 $WARP $POSE r$N ref_mask.png
blender -b --python $G/zap_render.py -- $D/r${N}_white_mesh.npz $D/pose_white_$N.json $D/r${N}_white 48 2>&1 | grep -E "rror" || true
python3 -I $G/zap_paint.py 2 $WARP $POSE r$N $REF ref_mask.png r${N}_white_render.png
python3 -I - <<PY
import json
p=json.load(open('$POSE')); q=json.load(open('r${N}_palette.json')); l=json.load(open('light.json'))
k=$GAIN/q['p95']
p.update(ambient_col=l['ambient_col'],palette=q['palette'],ambient=l['ambient']*k,key=l['key']*k,fill=l['fill']*k); json.dump(p,open('pose_r${N}.json','w'))
PY
blender -b --python $G/zap_render.py -- $D/r${N}_mesh.npz $D/pose_r${N}.json $D/r${N} 128 $D/Zapfinch_r${N}.glb 2>&1 | grep -E "rror" || true
python3 -I $G/zap_compare.py $REF ref_mask.png r${N}_render.png compare_r${N}.jpg
python3 -I $G/zap_checks.py $REF ref_mask.png r${N}_render.png $BOXES checks_r${N}.json
