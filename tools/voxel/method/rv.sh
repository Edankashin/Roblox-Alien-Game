#!/bin/sh
# rv.sh <glb> <prefix>  -> renders into $R8/renders
R8=${R8:-/private/tmp/claude-501/s/681227793266/scratchpad/r8method}
/Applications/Blender.app/Contents/MacOS/Blender -b --python /Users/edankashin/Roblox-Alien-Game/tools/voxel/method/render_views.py -- "$1" $R8/renders "$2" 2>&1 | grep RESULT
