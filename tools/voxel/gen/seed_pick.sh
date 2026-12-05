#!/bin/bash
# seed_pick.sh VENV_PYTHON ID SEED [SEED ...]: the generator's shape changes with the seed, so make the same alien with other seeds
# (true multi-view, into media/models-v2/ID/multi3_s<SEED>/), bake each from the board (bake4_s<SEED>/) and print the outline overlap per view,
# to choose the seed whose shape sits closest to the board's four figures. Stops at a quota error. [FRONT=az passes through to board_bake.py]
PY="$1"; ID="$2"; shift 2; G=tools/voxel/gen; B=media/models-v2/$ID/board1
for S in "$@"; do
  O=media/models-v2/$ID/multi3_s$S; mkdir -p "$O"
  if [ ! -f "$O/1_sample.glb" ]; then
    SEED=$S "$PY" $G/trellis_multi.py "$O" "$B/hero.png" "$B/gen_front.png" "$B/gen_right.png" "$B/gen_back.png" "$B/gen_left.png" > "$O/gen.log" 2>&1
    if grep -q "quota" "$O/gen.log"; then echo "$ID seed $S: QUOTA $(grep -o 'Try again in [0-9:]*' "$O/gen.log")"; exit 3; fi
  fi
  GLB=$(ls "$O"/*.glb 2>/dev/null | head -1); [ -z "$GLB" ] && { echo "$ID seed $S: FAILED"; continue; }
  [ -f "$O/m.npz" ] || { blender -b --python $G/zap_export.py -- "$GLB" "$O/m.npz" "$O/m_tex.png" > /dev/null 2>&1; rm -f "$O/m_tex.png"; }
  SRC=multi3_s$S DST=bake4_s$S python3 -I $G/board_bake.py $ID > "$O/bake.log" 2>&1
  python3 -I -c "
import json,sys
s=json.load(open('media/models-v2/$ID/bake4_s$S/stats.json'))['views']
o=[s[k]['overlap_after_warp'] for k in ('front','right','back','left')]
print('$ID seed $S: ortho mean %.3f min %.3f hero %.3f'%(sum(o)/4,min(o),s['hero']['overlap_after_warp']))" 2>/dev/null || echo "$ID seed $S: bake failed"
done
