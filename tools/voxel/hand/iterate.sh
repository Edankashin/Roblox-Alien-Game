#!/bin/zsh
# One build-and-look step for a recipe: tools/voxel/hand/iterate.sh <Alien> <tag> [height_studs]
# Builds the grid, renders the comparison sheet (board on top, model below), exports the game file and renders it from both front quarters.
# Outputs: media/models-v3/<Alien>/<tag>_sheet.jpg, media/models-v3/<Alien>/export/preview.png and preview_left.png, export/stats.json
set -e -o pipefail   # a recipe that crashes the generator stops the step; without pipefail the old model was re-exported silently
cd "$(dirname "$0")/../../.."
A=$1; T=$2; H=${3:-3}
B=/Applications/Blender.app/Contents/MacOS/Blender
python3 -I tools/voxel/hand/hullpaint.py $A | tail -1
$B -b --python tools/voxel/hand/render_cli.py -- $A $T 900 > /dev/null 2>&1
python3 -I tools/voxel/hand/sheet.py $A $T | tail -1
python3 -I tools/voxel/hand/export.py $A $H | cut -c1-110
$B -b --python tools/voxel/hand/preview_glb.py -- media/models-v3/$A/export/$A.glb media/models-v3/$A/export/preview.png -0.45 > /dev/null 2>&1
$B -b --python tools/voxel/hand/preview_glb.py -- media/models-v3/$A/export/$A.glb media/models-v3/$A/export/preview_left.png 0.45 > /dev/null 2>&1
$B -b --python tools/voxel/hand/preview_glb.py -- media/models-v3/$A/export/$A.glb media/models-v3/$A/export/preview_hero.png -0.95 > /dev/null 2>&1
echo "sheet media/models-v3/$A/${T}_sheet.jpg ; previews media/models-v3/$A/export/preview.png preview_left.png preview_hero.png (the wider angle most boards are drawn from)"
