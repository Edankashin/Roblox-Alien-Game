import sys, json, math, pathlib
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = pathlib.Path("/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/trial/Snailbyte")
P = json.loads((W / "spec.json").read_text())["palette"]
CX = -0.5  # mirror axis
def save(p): p.save(W / "parts_raw" / (p.name + ".json"))
