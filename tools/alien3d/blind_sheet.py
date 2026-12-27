"""python3 -I tools/alien3d/blind_sheet.py: blind A/B comparison sheets (19B against 19C) for Zapfinch, Mossbop, Otis, from the renders in
media/models-v4/<Id>/ (19C) and media/models-v4/<Id>/r19b/ (19B). Sides are randomised with a fixed seed; the key goes to key.txt."""
import random, os
from PIL import Image, ImageDraw
R = 'media/models-v4/'
O = 'docs/production/reviews/r19c_media/aliens/'
REFS = {'Zapfinch': 'reference/round19b/Verdant19B/Zapfinch/Zapfinch Rare Creature Reference Sheet.png',
        'Mossbop': 'media/alien-production-v4/aliens/Moop/approved_source.png',
        'Otis': 'media/alien-production-v4/aliens/Otis/approved_source.png'}
W = 360
LABELS = ['front', 'rear', 'side', 'three-quarter', 'gameplay distance (25 studs)', 'Codex size (96 px x3)']


def fit(im, w):
    return im.resize((w, int(im.height * w / im.width)), Image.LANCZOS)


def views(sid, v):
    base = R + sid + ('/' if v == 'new' else '/r19b/') + sid
    tiles = [fit(Image.open('%s_%s.png' % (base, n)).convert('RGB'), W) for n in ('front', 'rear', 'side', 'turn')]
    tiles.append(fit(Image.open('%s_game.png' % base).convert('RGB'), W))
    c = Image.open('%s_codex.png' % base).convert('RGB').resize((288, 288), Image.NEAREST)
    t = Image.new('RGB', (W, 288), (147, 165, 189))
    t.paste(c, ((W - 288) // 2, 0))
    tiles.append(t)
    return tiles


def main(prefix="blind", seed=3, keyfile="key.txt", only=None, flip=None):
    rng = random.Random(seed)
    key = []
    os.makedirs(O, exist_ok=True)
    for sid in ('Zapfinch', 'Mossbop', 'Otis'):
        order = ('old', 'new') if rng.random() < .5 else ('new', 'old')
        if only and sid not in only:
            continue
        if flip:
            order = order[::-1]
        key.append('%s: A=%s B=%s' % (sid, '19C' if order[0] == 'new' else '19B', '19C' if order[1] == 'new' else '19B'))
        A, B = views(sid, order[0]), views(sid, order[1])
        ref = fit(Image.open(REFS[sid]).convert('RGB'), W)
        H = [max(a.height, b.height) for a, b in zip(A, B)]
        top = 40
        sheet = Image.new('RGB', (3 * W, top + sum(H) + len(H) * 18), (30, 30, 36))
        dr = ImageDraw.Draw(sheet)
        for i, t in enumerate(('approved reference', 'A', 'B')):
            dr.text((i * W + 10, 12), t, fill=(255, 255, 255))
        sheet.paste(ref, (0, top))
        y = top
        for i, (a, b) in enumerate(zip(A, B)):
            dr.text((W + 4, y), LABELS[i], fill=(200, 200, 200))
            y += 14
            sheet.paste(a, (W, y))
            sheet.paste(b, (2 * W, y))
            y += H[i] + 4
        sheet = sheet.crop((0, 0, 3 * W, y))
        for q in (84, 78, 72, 66):
            sheet.save(O + '%s_%s.jpg' % (prefix, sid), quality=q)
            if os.path.getsize(O + '%s_%s.jpg' % (prefix, sid)) < 600_000:
                break
    if only:  # replace only these species' lines in the existing key
        old = [l for l in open(O + keyfile).read().splitlines()[1:] if l.split(':')[0] not in only]
        key = old + key
    open(O + keyfile, 'w').write('Blind comparison key (do not show the reviewer). old = Round 19B, new = Round 19C.\n' + '\n'.join(key) + '\n')


import sys
if len(sys.argv) > 1 and sys.argv[1] == "2":
    main("blind2", 10, "key2.txt")
elif len(sys.argv) > 1 and sys.argv[1] == "3":
    main("blind3", 11, "key3.txt")
elif len(sys.argv) > 1 and sys.argv[1] == "otis3":  # pass 3: Otis only, sides swapped against pass 2
    main("blind2", 10, "key2.txt", only={"Otis"}, flip=True)
else:
    main()
