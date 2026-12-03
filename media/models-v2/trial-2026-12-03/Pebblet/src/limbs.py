import sys, json
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/trial/Pebblet"
P = json.load(open(W + "/spec.json"))["palette"]
legs = Part("legs")
for (x0, x1, z0, z1) in [(4, 9, -10, -4), (4, 9, 4, 9)]:
    legs.box((x0, 0, z0), (x1, 3, z1), P["charcoal"])
    legs.box((x0, 2, z0), (x1, 3, z1), P["rock_dark"])
    legs.box((x0, 0, z0 - 1), (x0 + 1, 1, z0), P["beige"])
    legs.box((x1 - 1, 0, z0 - 1), (x1, 1, z0), P["beige_light"])
legs.mirror_x()
legs.save(W + "/parts/legs.json")
