"""First generator pass for every alien that has a board and no package yet.
python3 -I tools/voxel/hand/batch.py [Alien ...]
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


if __name__ == "__main__":
    names = sys.argv[1:] or sorted(d for d in os.listdir("media/models-v2") if os.path.isdir(f"media/models-v2/{d}/board1"))
    for nm in names:
        if not sys.argv[1:] and (os.path.exists(f"media/models-v3/{nm}/A1_sheet.jpg") or nm in ("Pebblet", "Moop", "Zapfinch")):
            continue
        print(json.dumps(one(nm)), flush=True)
