import sys,json; sys.path.insert(0,"/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
W="/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/trial/Gaiabloom"
# round-0 post: lower head, ears, halo by 4 cells; clip neck top
for n,dy in (("head",-4),("ears",-4),("halo",-4)):
    p=Part.load(W+"/parts/%s.json"%n); p.cells={(x,y+dy,z):c for (x,y,z),c in p.cells.items()}; p.save(W+"/parts/%s.json"%n)
p=Part.load(W+"/parts/neck.json"); p.cells={k:c for k,c in p.cells.items() if k[1]<=52 }; p.save(W+"/parts/neck.json")

p=Part.load(W+"/parts/ears.json"); cx,cy,cz=0,51,-8
p.cells={(round(cx+(x-cx)*.75),round(cy+(y-cy)*.75),round(cz+(z-cz)*.75)):c for (x,y,z),c in p.cells.items()}; p.save(W+"/parts/ears.json")
