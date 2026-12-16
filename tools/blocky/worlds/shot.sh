#!/bin/zsh
# shot.sh <world> <out dir> <shot,shot,...> [pieces]: draws the named cameras and tiles them two across into <out dir>/w<world>_sheet.jpg;
# "pieces" as the third word draws the world's set pieces on a lawn instead.
cd "$(dirname "$0")/../../.."; mkdir -p "$2"
if [[ $3 == pieces ]]; then exec blender -b --factory-startup -P tools/blocky/world_shot.py -- --world $1 --pieces all --px 1600 --out "$2" 2>&1 | grep -E "SHOT|Error|File|line"; fi
blender -b --factory-startup -P tools/blocky/world_shot.py -- --world $1 --out "$2" --shots $3 2>&1 | grep -E "Error|File|line"
python3 - "$2" $1 $3 <<'P'
import sys
from PIL import Image
out, w, names = sys.argv[1], sys.argv[2], sys.argv[3].split(",")
s = Image.new("RGB", (1920, 540 * ((len(names) + 1) // 2)))
for i, k in enumerate(names):
    s.paste(Image.open(f"{out}/w{w}_{k}.jpg").resize((960, 540)), ((i % 2) * 960, (i // 2) * 540))
s.save(f"{out}/w{w}_sheet.jpg", quality=85)
print(f"{out}/w{w}_sheet.jpg")
P
