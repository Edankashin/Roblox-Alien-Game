"""First generator pass for every alien that has a board and no package yet.
python3 -I tools/voxel/hand/batch.py [Alien ...] [--tag A2] [--redo]     build, render and sheet (all aliens when none is named)
python3 -I tools/voxel/hand/batch.py --overview --tag A2              one picture of every board beside its model
python3 -I tools/voxel/hand/batch.py --finish [Alien ...]             rebuild, export and preview each, then media/models-v3/overview_export.jpg (board beside the game file)
For each: guesses the big-block pitch (pitch.py), sets BLOCKS_TALL to twice the rows it gives (the boards draw detail at half the
big block), writes tools/voxel/hand/<alien>/ (generic recipe: big-block body, two-scale colour, no relief, no volumes), builds,
renders tag A1 with a time limit (a headless render once hung across a Mac sleep) and makes the sheet.
The result is a triage pass: it shows which aliens the outline route already carries and which need TRIM, SHAPES and VOLUMES."""
import sys, os, json, subprocess, shutil
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
import pitch

BLENDER = "/Applications/Blender.app/Contents/MacOS/Blender"
RECIPE = '''"""{name} recipe for hullpaint.py: first pass from batch.py (outline, big-block body, cell colours; no relief or volumes yet).
Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. {rows} rows (pitch guess {guess})."""
BLOCKS_TALL = {rows}
ROUND = 2.8
CHUNK = 2
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
'''


def rows_for(name):
    h, cands = pitch.guess(name)
    ok = [(s, p, r) for p, s, r in cands if 16 <= r <= 46]
    if not ok:
        return 60, cands
    s, p, r = max(ok)
    return int(round(r)) * 2, cands


def one(name, tag="A1"):
    pkg = os.path.join(here, name.lower())
    if not os.path.exists(os.path.join(pkg, "recipe.py")):
        os.makedirs(pkg, exist_ok=True)
        rows, cands = rows_for(name)
        open(os.path.join(pkg, "recipe.py"), "w").write(RECIPE.format(name=name, rows=rows, guess=cands[:2]))
        src = open(os.path.join(here, "moop", "__init__.py")).read().replace("Moop", name)
        open(os.path.join(pkg, "__init__.py"), "w").write(src)
        open(os.path.join(pkg, "shared.py"), "w").write(f"BLOCKS_TALL = {rows}\n")
    r = subprocess.run([sys.executable, "-I", os.path.join(here, "hullpaint.py"), name.lower() if False else name], capture_output=True, text=True)
    if r.returncode:
        return {"alien": name, "error": r.stderr[-300:]}
    built = r.stdout.strip().splitlines()[-1]
    try:
        subprocess.run([BLENDER, "-b", "--python", os.path.join(here, "render_cli.py"), "--", name, tag, "1000"], capture_output=True, timeout=240)
    except subprocess.TimeoutExpired:
        return {"alien": name, "built": built, "error": "render timed out"}
    s = subprocess.run([sys.executable, "-I", os.path.join(here, "sheet.py"), name, tag], capture_output=True, text=True)
    return {"alien": name, "built": built, "sheet": s.stdout.strip().splitlines()[-1] if s.stdout.strip() else s.stderr[-200:]}


SIDE_ON = {"Fenripup", "Levi", "Sora", "Yuki", "Frostfang", "Gaiabloom", "Thunderhog", "Sparkfox", "Shimmerlynx", "Lanternewt", "Panpipe", "Snailbyte", "Shellberg", "Toastoad", "Twiglet", "Reindazzle", "Capybubble", "Chipmole", "Bob", "Zapfinch", "Kenshi"}  # boards drawn from the side-quarter: the overview shows these from the wider angle


def finish(name):
    """rebuild with the current generator, export the game file and render it from both front quarters (no comparison sheet)"""
    r = subprocess.run([sys.executable, "-I", os.path.join(here, "hullpaint.py"), name], capture_output=True, text=True)
    if r.returncode:
        return {"alien": name, "error": r.stderr[-300:]}
    e = subprocess.run([sys.executable, "-I", os.path.join(here, "export.py"), name], capture_output=True, text=True)
    if e.returncode:
        return {"alien": name, "error": e.stderr[-300:]}
    st = json.loads(e.stdout.strip().splitlines()[-1])
    glb = f"media/models-v3/{name}/export/{name}.glb"
    for out, az in (("preview.png", "-0.45"), ("preview_left.png", "0.45"), ("preview_hero.png", "-0.95")):
        try:
            subprocess.run([BLENDER, "-b", "--python", os.path.join(here, "preview_glb.py"), "--", glb, f"media/models-v3/{name}/export/{out}", az], capture_output=True, timeout=240)
        except subprocess.TimeoutExpired:
            return {"alien": name, "error": "preview timed out"}
    return {"alien": name, "triangles": st["triangles"], "parts": len(st["parts"])}


def overview(tag, names, out):
    """one picture: for every alien the board's three-quarter view beside the model's, to triage the whole roster at a glance"""
    from PIL import Image, ImageDraw
    cell, per_row, tiles = 220, 5, []
    for nm in names:
        b, m = f"media/models-v2/{nm}/board1/hero.png", ((f"media/models-v3/{nm}/export/preview_hero.png" if os.path.exists(f"media/models-v3/{nm}/export/preview_hero.png") and nm in SIDE_ON else f"media/models-v3/{nm}/export/preview.png") if tag == "export" else f"media/models-v3/{nm}/{tag}_hero.png")
        if not (os.path.exists(b) and os.path.exists(m)):
            continue
        t = Image.new("RGB", (cell * 2, cell + 18), "white")
        for k, f in enumerate((b, m)):
            im = Image.open(f).convert("RGBA")
            if k == 1 and tag == "export":  # the preview has a grey ground: cut the model out by difference from the corner colour
                import numpy as np
                a = np.asarray(im).astype(int); d = np.abs(a[..., :3] - a[2, 2, :3]).sum(-1) > 24
                ys, xs = np.nonzero(d)
                if len(ys):
                    im = im.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
            else:
                im = im.crop(im.getbbox() or (0, 0, *im.size))
            im.thumbnail((cell - 8, cell - 8))
            t.paste(im, (k * cell + (cell - im.width) // 2, 18 + (cell - im.height) // 2), im)
        ImageDraw.Draw(t).text((4, 2), nm, fill="black")
        tiles.append(t)
    rows = (len(tiles) + per_row - 1) // per_row
    sheet = Image.new("RGB", (per_row * cell * 2, rows * (cell + 18)), "white")
    for i, t in enumerate(tiles):
        sheet.paste(t, ((i % per_row) * cell * 2, (i // per_row) * (cell + 18)))
    sheet.save(out, quality=88)
    return out


if __name__ == "__main__":
    args = sys.argv[1:]
    tag = args[args.index("--tag") + 1] if "--tag" in args else "A1"
    redo = "--redo" in args
    names = [a for a in args if not a.startswith("--") and a != tag]
    every = sorted(d for d in os.listdir("media/models-v2") if os.path.isdir(f"media/models-v2/{d}/board1"))
    if "--overview" in args:
        print(overview(tag, names or every, f"media/models-v3/overview_{tag}.jpg")); sys.exit(0)
    if "--finish" in args:
        for nm in names or every:
            print(json.dumps(finish(nm)), flush=True)
        print(overview("export", names or every, "media/models-v3/overview_export.jpg")); sys.exit(0)
    for nm in names or every:
        if not names and not redo and (os.path.exists(f"media/models-v3/{nm}/{tag}_sheet.jpg") or nm in ("Pebblet", "Moop", "Zapfinch")):
            continue
        print(json.dumps(one(nm, tag)), flush=True)
