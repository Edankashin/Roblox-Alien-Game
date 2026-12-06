#!/bin/sh
# Textured colour source (Hunyuan3D-2.1 from the hero figure), then the cube build with tops and bottoms coloured from it. tools/voxel/gen/t3d_batch.sh VENV_PYTHON Id...
# Per alien: media/models-v2/Id/t3d/{textured.glb,points.npz} and media/models-v2/Id/hull_t3/, cut settings taken from the alien's hull_hy5/stats.json. Skips finished work; stops after three generation failures in a row.
PY=$1; shift; fails=0
for i in "$@"; do
  d=media/models-v2/$i
  [ -f $d/hull_t3/stats.json ] && { echo "$i done"; continue; }
  if [ ! -f $d/t3d/textured.glb ]; then
    $PY tools/voxel/gen/hunyuan21_tex.py $i t3d > $d/t3d.log 2>&1 || { echo "$i generation FAILED: $(tail -1 $d/t3d.log | cut -c1-160)"; fails=$((fails+1)); [ $fails -ge 3 ] && { echo "stopping: three failures in a row"; exit 1; }; continue; }
  fi
  fails=0
  ENVS=$(python3 -I -c "import json,sys;e=json.load(open('$d/hull_hy5/stats.json'))['env'];print(' '.join('%s=%s'%(k,v) for k,v in e.items()))")
  $PY tools/voxel/gen/t3d_prep.py $i t3d >> $d/t3d.log 2>&1 && env $ENVS SRC=hy1 DST=hull_t3 T3D=t3d python3 -I tools/voxel/gen/hull_cubes.py $i >> $d/t3d.log 2>&1 && echo "$i ok" || echo "$i build FAILED: $(tail -1 $d/t3d.log | cut -c1-160)"
done
