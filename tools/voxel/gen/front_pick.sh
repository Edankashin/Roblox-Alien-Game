#!/bin/bash
# front_pick.sh SRC DST ID [ID ...]: facing.py sometimes picks the wrong quarter turn. Bake the model at all four facings and keep the one whose
# five views overlap the board best (sum of overlaps) as media/models-v2/ID/DST; the three others are removed.
SRC="$1"; DST="$2"; shift 2; G=tools/voxel/gen
for ID in "$@"; do
  D=media/models-v2/$ID
  printf "%s\n" 0 90 180 270 | xargs -P 4 -I{} sh -c "SRC=$SRC DST=${DST}_f{} FRONT={} python3 -I $G/board_bake.py $ID > /dev/null 2>&1"
  BEST=$(python3 -I -c "
import json
r=[]
for f in (0,90,180,270):
    try: v=json.load(open('$D/${DST}_f%d/stats.json'%f))['views']; r.append((sum(x['overlap_after_warp'] for x in v.values()),f))
    except Exception: pass
print(max(r)[1] if r else '')")
  [ -z "$BEST" ] && { echo "$ID: all four failed"; continue; }
  rm -rf "$D/$DST"; mv "$D/${DST}_f$BEST" "$D/$DST"; for f in 0 90 180 270; do rm -rf "$D/${DST}_f$f"; done
  python3 -I -c "
import json
v=json.load(open('$D/$DST/stats.json'))['views']; o=[v[k]['overlap_after_warp'] for k in ('front','right','back','left')]
print('$ID: front at $BEST, ortho mean %.2f min %.2f hero %.2f'%(sum(o)/4,min(o),v['hero']['overlap_after_warp']))"
done
