#!/bin/bash
# multi_batch.sh VENV_PYTHON Id [Id ...]: multi-view generation for each alien from media/models-v2/<Id>/board1/{hero,gen_front,gen_right,gen_back,gen_left}.png
# into media/models-v2/<Id>/$OUT/ (default multi1; multi1 was hero-only by mistake, true multi-view lives in multi3), then export and a comparison sheet. Stops at the first quota error (never works around it).
PY="$1"; shift
G=tools/voxel/gen
for ID in "$@"; do
  B=media/models-v2/$ID/board1; O=media/models-v2/$ID/${OUT:-multi1}
  [ -f "$O/1_sample.glb" ] && { echo "$ID: already done"; continue; }
  [ -f "$B/hero.png" ] || { echo "$ID: no hero.png"; continue; }
  mkdir -p "$O"
  "$PY" $G/trellis_multi.py "$O" "$B/hero.png" "$B/gen_front.png" "$B/gen_right.png" "$B/gen_back.png" "$B/gen_left.png" > "$O/gen.log" 2>&1
  if grep -q "quota" "$O/gen.log"; then echo "$ID: QUOTA: $(grep -o 'Try again in [0-9:]*' "$O/gen.log")"; exit 3; fi
  GLB=$(ls "$O"/*.glb 2>/dev/null | head -1)
  [ -z "$GLB" ] && { echo "$ID: FAILED: $(tail -1 "$O/gen.log")"; continue; }
  blender -b --python $G/zap_export.py -- "$GLB" "$O/m.npz" "$O/m_tex.png" > /dev/null 2>&1
  F=$(python3 -I $G/facing.py "$O/m.npz" "$B/gen_front.png" 2>/dev/null); F=${F:-90}   # the generator keeps no fixed facing
  python3 -I $G/recolor_views.py "$O/m.npz" 000000 "$O/$ID" 0.0 front:$F:$B/view_front.png right:$(( (F+90)%360 )):$B/view_right.png back:$(( (F+180)%360 )):$B/view_back.png left:$(( (F+270)%360 )):$B/view_left.png hero:$(( (F+35)%360 )):$B/hero.png > /dev/null 2>&1
  rm -f "$O/m_tex.png"
  echo "$ID: ok"
done
