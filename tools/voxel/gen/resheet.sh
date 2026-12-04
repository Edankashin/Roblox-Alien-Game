#!/bin/bash
# resheet.sh Id [Id ...]: redraw media/models-v2/<Id>/multi1/<Id>_views.jpg with the model turned to its detected facing (facing.py),
# so each column shows the same side as the board figure above it. Needs multi1/m.npz from multi_batch.sh.
G=tools/voxel/gen
for ID in "$@"; do
  B=media/models-v2/$ID/board1; O=media/models-v2/$ID/multi1
  [ -f "$O/m.npz" ] || { echo "$ID: no m.npz"; continue; }
  F=$(python3 -I $G/facing.py "$O/m.npz" "$B/gen_front.png" 2>/dev/null)
  python3 -I $G/recolor_views.py "$O/m.npz" 000000 "$O/$ID" 0.0 front:$F:$B/view_front.png right:$(( (F+90)%360 )):$B/view_right.png back:$(( (F+180)%360 )):$B/view_back.png left:$(( (F+270)%360 )):$B/view_left.png hero:$(( (F+35)%360 )):$B/hero.png > /dev/null 2>&1
  echo "$ID: front at $F"
done
