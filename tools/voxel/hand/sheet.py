"""Side-by-side sheet: the board's figures on the top row, the hand model's renders under them.
python3 -I tools/voxel/hand/sheet.py Bob r1"""
import sys
from PIL import Image

def fit(im, h):
    return im.resize((max(1, int(im.width * h / im.height)), h), Image.LANCZOS)

def main(alien, tag, h=420):
    ref = f"media/models-v2/{alien}/board1/"
    mine = f"media/models-v3/{alien}/{tag}_"
    cols = [("hero.png", "hero"), ("gen_front.png", "front"), ("gen_right.png", "right"), ("gen_back.png", "back"), ("gen_left.png", "left")]
    top, bot = [], []
    for rf, mn in cols:
        a = Image.open(ref + rf).convert("RGBA")
        bgd = Image.new("RGBA", a.size, (255, 255, 255, 255)); bgd.alpha_composite(a)
        top.append(fit(bgd.convert("RGB"), h))
        b = Image.open(mine + mn + ".png").convert("RGBA")
        b = b.crop(b.getbbox())
        wb = Image.new("RGBA", b.size, (255, 255, 255, 255)); wb.alpha_composite(b)
        bot.append(fit(wb.convert("RGB"), h))
    ws = [max(t.width, b.width) for t, b in zip(top, bot)]
    out = Image.new("RGB", (sum(ws), 2 * h), (255, 255, 255))
    x = 0
    for t, b, w in zip(top, bot, ws):
        out.paste(t, (x + (w - t.width) // 2, 0)); out.paste(b, (x + (w - b.width) // 2, h)); x += w
    p = f"media/models-v3/{alien}/{tag}_sheet.jpg"
    out.save(p, quality=90); print(p, out.size)

main(*sys.argv[1:3])
