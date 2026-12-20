import sys
from PIL import Image
S='/private/tmp/claude-501/s/681227793266/scratchpad/r8method/'
p=sys.argv[1]
vs=['front','right','back','top','q_front','q_back','hero','bottom']
W=Image.new('RGB',(4*400,800),'white')
for i,v in enumerate(vs):
    im=Image.open(S+f'renders/{p}_{v}.png').convert('RGBA').resize((400,400))
    bg=Image.new('RGBA',im.size,(255,255,255,255)); bg.alpha_composite(im); W.paste(bg.convert('RGB'),((i%4)*400,(i//4)*400))
W.save(S+f'chk_{p}.png')
