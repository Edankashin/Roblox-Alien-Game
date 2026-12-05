#!/bin/sh
# Hunyuan3D multi-view depth guide, then the figure-carved cube build that trusts it. tools/voxel/gen/hy_batch.sh VENV_PYTHON Id...
# Per alien: media/models-v2/Id/hy1/{shape.glb,baked.npz,stats.json} and media/models-v2/Id/hull_hy/ (cube model and sheet). Skips a finished alien; stops after three failures in a row (quota or outage).
PY=$1; shift; fails=0
for i in "$@"; do
  d=media/models-v2/$i
  if [ ! -f $d/hy1/shape.glb ]; then
    $PY tools/voxel/gen/hunyuan_mv.py $i hy1 > $d/hy.log 2>&1 || { echo "$i generation FAILED: $(tail -1 $d/hy.log | cut -c1-160)"; fails=$((fails+1)); [ $fails -ge 3 ] && { echo "stopping: three failures in a row"; exit 1; }; continue; }
  fi
  fails=0
  $PY tools/voxel/gen/hy_prep.py $i hy1 >> $d/hy.log 2>&1 && DIL=1 LOOSE=0 ELL=0 SRC=hy1 DST=hull_hy python3 -I tools/voxel/gen/hull_cubes.py $i >> $d/hy.log 2>&1 && echo "$i ok" || echo "$i build FAILED: $(tail -1 $d/hy.log | cut -c1-160)"
done
