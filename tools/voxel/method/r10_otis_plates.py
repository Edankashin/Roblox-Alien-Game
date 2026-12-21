"""python3 -I r10_otis_plates.py <renders_dir> <source_png> <out_dir>. Composes the labelled A/B plates (A = r7 candidate, B = supplied model; mapping only in stats.json)."""
import sys, os, random
from PIL import Image, ImageDraw, ImageFont, ImageFilter
R, SRC, OUT = sys.argv[1:4]
src = Image.open(SRC).convert('RGB')
try: F = ImageFont.truetype('/System/Library/Fonts/Helvetica.ttc', 26); Fs = ImageFont.truetype('/System/Library/Fonts/Helvetica.ttc', 18)
except Exception: F = Fs = ImageFont.load_default()
GREY = (200, 200, 200)
def ld(n): return Image.open(os.path.join(R, n + '.png')).convert('RGBA')
def over(bg, im, pos=(0, 0)): bg = bg.copy(); bg.paste(im, pos, im); return bg
def fit(im, w, h, bg=(255, 255, 255)):
    im = im.copy(); im.thumbnail((w, h), Image.LANCZOS); c = Image.new('RGB', (w, h), bg); c.paste(im, ((w-im.width)//2, (h-im.height)//2)); return c
def crop_ref(box, w, h): return fit(src.crop(box), w, h, (236, 232, 246))
def sheet(rows, cols, cell, labels_c, labels_r, title, fn):
    LW, TH = 90, 60
    im = Image.new('RGB', (LW + cell*len(cols), TH + cell*len(rows)), (255, 255, 255)); d = ImageDraw.Draw(im)
    d.text((6, 4), title, fill=(0, 0, 0), font=Fs)
    for i, c in enumerate(labels_c): d.text((LW + i*cell + 6, 34), c, fill=(0, 0, 90), font=Fs)
    for j, r in enumerate(rows):
        d.text((8, TH + j*cell + cell//2 - 12), labels_r[j], fill=(120, 0, 0), font=F)
        for i, c in enumerate(r): im.paste(c, (LW + i*cell, TH + j*cell))
    im.save(os.path.join(OUT, fn))
def flat(tag, k, cell): return fit(over(Image.new('RGBA', (640, 640), GREY + (255,)), ld(f'{tag}_flat_{k}')).convert('RGB'), cell, cell)
# reference crops from the approved source (turnaround has front/side/back/3-4 back only; hero is the 3/4 front)
REF = {'front': (25, 665, 245, 905), 'p45': (10, 20, 770, 575), 'profile': (250, 665, 450, 905), 'back': (445, 665, 650, 905)}
C = 300
cols = ['front', 'p45', 'm45', 'profile', 'back', 'top']
ref = [crop_ref(REF[k], C, C) if k in REF else Image.new('RGB', (C, C), (236, 232, 246)) for k in cols]
d0 = ImageDraw.Draw(ref[2]); d0.text((20, 140), 'not in art', fill=(120, 120, 140), font=Fs); d0 = ImageDraw.Draw(ref[5]); d0.text((20, 140), 'not in art', fill=(120, 120, 140), font=Fs)
sheet([ref, [flat('A', k, C) for k in cols], [flat('B', k, C) for k in cols]], cols, C, ['front', '+45', '-45', 'profile', 'back', 'overhead'], ['ref', 'A', 'B'], 'Otis: reference art, A, B. Fixed ortho camera, same height 3.0, flat light, VFX off.', 'plate_views.png')
# dark / bright
def backdrop(kind, n=640):
    random.seed(7); im = Image.new('RGB', (n, n)); d = ImageDraw.Draw(im)
    if kind == 'dark':
        for y in range(n): t = y/n; d.line([(0, y), (n, y)], fill=(int(8+20*t), int(10+14*t), int(30+30*t)))
        for _ in range(14):
            x = random.randint(0, n-60); w = random.randint(30, 70); h = random.randint(180, 480); d.rectangle([x, n-h-60, x+w, n], fill=(14, 16, 34))
            for yy in range(n-h-50, n-70, 22):
                for xx in range(x+6, x+w-8, 14):
                    if random.random() < 0.45: d.rectangle([xx, yy, xx+6, yy+9], fill=random.choice([(255, 214, 120), (120, 220, 255), (255, 120, 200)]))
        im = im.filter(ImageFilter.GaussianBlur(1.2))
    else:
        for y in range(n): t = y/n; d.line([(0, y), (n, y)], fill=(int(110+110*t), int(170+60*t), int(250-10*t)))
        for _ in range(7):
            x, y = random.randint(0, n), random.randint(30, n//2); 
            for k in range(6): d.ellipse([x+k*28-30, y-14+random.randint(-8, 8), x+k*28+40, y+26], fill=(250, 252, 255))
        im = im.filter(ImageFilter.GaussianBlur(2))
    return im.convert('RGBA')
C2 = 300; rows = []; names = []
for var in ('dark', 'bright'):
    bgd = backdrop(var)
    for tag in ('A', 'B'):
        rows.append([fit(over(bgd, ld(f'{tag}_{var}_{k}')).convert('RGB'), C2, C2) for k in ('front', 'p45', 'back', 'below')]); names.append(f'{tag}\n{var[:4]}')
sheet(rows, range(4), C2, ['front', '+45', 'back', 'below (-30 deg)'], [n.replace('\n', ' ') for n in names], 'Otis: dark city backdrop (rows 1-2) and bright sky (rows 3-4); same views, per-variant light', 'plate_dark_bright.png')
# below/back
C3 = 330; rows = []
for tag in ('A', 'B'):
    rows.append([fit(over(Image.new('RGBA', (640, 640), GREY + (255,)), ld(f'{tag}_{k}')).convert('RGB'), C3, C3) for k in ('below_front', 'below_back', 'back_hi', 'back_low')])
sheet(rows, range(4), C3, ['below, front (feet, chest)', 'below, back', 'behind, high (dish, reactor)', 'behind, low'], ['A', 'B'], 'Otis: from below and from behind. Same camera, flat light.', 'plate_below_back.png')
# face
C4 = 480; refface = crop_ref((250, 80, 600, 430), C4, C4)
face = [refface] + [fit(over(Image.new('RGBA', (1000, 1000), GREY + (255,)), ld(f'{t}_face')).convert('RGB'), C4, C4) for t in 'AB']
face2 = [crop_ref((250, 80, 600, 430), C4, C4)] + [fit(over(Image.new('RGBA', (1000, 1000), GREY + (255,)), ld(f'{t}_face45')).convert('RGB'), C4, C4) for t in 'AB']
sheet([face, face2], range(3), C4, ['reference art', 'A', 'B'], ['front', '+25'], 'Otis: tight face / dome crop', 'plate_face.png')
# codex 96
def small(tag, px):
    im = ld(f'{tag}_hero'); bg = Image.new('RGBA', im.size, (236, 232, 246, 255)); im = over(bg, im).convert('RGB')
    return im.resize((px, px), Image.LANCZOS)
t96 = [fit(src.crop((150, 30, 770, 575)), 96, 96, (236, 232, 246))] + [small(t, 96) for t in 'AB']
W = 3*(288+10)+10; big = Image.new('RGB', (W, 34+96+16+288+10), (255, 255, 255)); d = ImageDraw.Draw(big); d.text((6, 4), 'Otis 96 px tiles: actual size (top row) and 3x nearest (bottom row). ref / A / B', fill=(0, 0, 0), font=Fs)
for i, t in enumerate(t96): big.paste(t, (10 + i*(288+10), 34)); big.paste(t.resize((288, 288), Image.NEAREST), (10 + i*(288+10), 34+96+16))
big.save(os.path.join(OUT, 'plate_codex96.png'))
# distance ~120 px tall: hero view, model height ~120
def dist(tag):
    im = ld(f'{tag}_hero'); bb = im.getbbox(); im = im.crop(bb); s = 120/im.height; im = im.resize((max(1, round(im.width*s)), 120), Image.LANCZOS); return im
refd = src.crop((150, 30, 740, 575)); refd = refd.resize((round(refd.width*120/refd.height), 120), Image.LANCZOS).convert('RGBA')
ims = [refd, dist('A'), dist('B')]; W = sum(i.width for i in ims) + 40*4
out = Image.new('RGB', (W, 190), (206, 224, 190)); d = ImageDraw.Draw(out); d.text((6, 4), 'Otis at gameplay distance (~120 px tall): ref / A / B, on grass-green ground', fill=(0, 0, 0), font=Fs)
x = 40
for im in ims: out.paste(im, (x, 40), im); x += im.width + 40
out.save(os.path.join(OUT, 'plate_distance.png'))
