"""Composes the Zapfinch comparison sheets from the matched renders (plain Python + Pillow; no Blender).

  python3 -I tools/alien3d/compare_sheet.py <package dir>

Reads <package>/renders/<id>_<view>.png (made by tools/alien3d/compare_render.py) and the GLBs for triangle counts, writes
<package>/renders/zapfinch_all_versions_sheet.jpg (one row a version, date order, five views) and
<package>/renders/zapfinch_vs_concept.jpg (the two concept sheets on top, the front three-quarter render of each version below).
Labels are facts only: name, date, triangle count measured from the GLB.
"""
import sys, os, json, struct
from PIL import Image, ImageDraw, ImageFont

PK = os.path.abspath(sys.argv[1])
REN = os.path.join(PK, "renders")
REF = os.path.join(PK, "00_concept_references", "owner_19b_package")
# id, label, date, glb path under the package, note
ROWS = [
    ("01_blocky", "B46 blocky cells (Oct 2026 in-game)", "2026-10-28", "01_blocky_2026-10/Zapfinch.glb", ""),
    ("03a_v2_B63", "models-v2 B63 pilot", "2026-12-02", "03_experiments_models-v2/v2_B63_round4_top/Zapfinch.glb", "not in game"),
    ("03b_round7", "models-v2 round 7", "2026-12-02", "03_experiments_models-v2/round7/Zapfinch_r7.glb", "not in game"),
    ("03c_round9", "models-v2 round 9", "2026-12-02", "03_experiments_models-v2/round9/Zapfinch_r9.glb", "not in game"),
    ("03d_round11", "models-v2 round 11", "2026-12-03", "03_experiments_models-v2/round11/Zapfinch_r11.glb", "not in game"),
    ("03i_trellis", "TRELLIS generated mesh", "2026-12-02", "03_experiments_models-v2/trellis_generated/Zapfinch_gen.glb", "not in game"),
    ("03h_v7_generated", "v7 voxelised TRELLIS", "2026-12-02", "03_experiments_models-v2/v7_generated/Zapfinch.glb", "not in game"),
    ("03e_round12", "models-v2 round 12", "2026-12-03", "03_experiments_models-v2/round12/Zapfinch_r12.glb", "not in game"),
    ("03f_round13bake", "models-v2 round 13 bake", "2026-12-03", "03_experiments_models-v2/round13_bake/Zapfinch_baked.glb", "not in game"),
    ("03g_round14", "models-v2 round 14 unbent", "2026-12-03", "03_experiments_models-v2/round14/Zapfinch_unbent.glb", "not in game"),
    ("03j_gen1203", "generated-2026-12-03", "2026-12-03", "03_experiments_models-v2/generated-2026-12-03/Zapfinch.glb", "not in game"),
    ("02b_cube_pilotP1", "cube pilot P1 (no colour in file)", "2026-12-09", "02_cube_pre19b_ingame/pilot_P1/P1.glb", "not in game"),
    ("02_cube_pre19b", "cube export, pre-19B in-game", "2026-12-09 / 12-20", "02_cube_pre19b_ingame/Zapfinch.glb", "uploaded 2026-12-14"),
    ("04a_r19b_first", "Round 19B first commit", "2026-12-27", "04_round19b/git_b660b8b3_first_19B_commit/Zapfinch.glb", ""),
    ("04b_r19b", "Round 19B (r19b folder)", "2026-12-27", "04_round19b/Zapfinch.glb", "Parts model in game"),
    ("05_r19c", "Round 19C", "2026-12-27", "05_round19c/Zapfinch.glb", "Parts model in game"),
    ("06a_cand3002", "mesh candidate 19B", "2026-12-27", "06_mesh_candidates/3002_tri_19b/Zapfinch.glb", "not uploaded"),
    ("06b_cand3138", "mesh candidate 19C", "2026-12-27", "06_mesh_candidates/3138_tri_19c/Zapfinch.glb", "not uploaded"),
    ("00_study", "owner study (reference)", "2026-12-26", "00_concept_references/owner_19b_package/Zapfinch-study.glb", "reference"),
]
VIEWS = ["front", "front34", "side", "rear34", "rear"]
VN = {"front": "front", "front34": "front 3/4", "side": "side", "rear34": "rear 3/4", "rear": "rear"}


def tris(path):
    b = open(path, "rb").read()
    n = struct.unpack("<I", b[12:16])[0]
    j = json.loads(b[20:20 + n])
    t = 0
    for m in j["meshes"]:
        for p in m["primitives"]:
            if p.get("mode", 4) == 4:
                t += (j["accessors"][p["indices"]]["count"] if "indices" in p else j["accessors"][p["attributes"]["POSITION"]]["count"]) // 3
    return t


def font(size):
    for f in ("/System/Library/Fonts/Helvetica.ttc", "/System/Library/Fonts/Supplemental/Arial.ttf"):
        if os.path.exists(f):
            return ImageFont.truetype(f, size)
    return ImageFont.load_default()


def label(row):
    rid, name, date, glb, note = row
    return [name, date, "{:,} triangles".format(tris(os.path.join(PK, glb))), note]


def render(rid, view, size):
    return Image.open(os.path.join(REN, f"{rid}_{view}.png")).convert("RGB").resize((size, size), Image.LANCZOS)


# (a) all versions
C = 232; LW = 250; H1 = 22
sheet = Image.new("RGB", (LW + C * 5, H1 + C * len(ROWS)), (255, 255, 255))
d = ImageDraw.Draw(sheet)
for i, v in enumerate(VIEWS):
    d.text((LW + i * C + 6, 4), VN[v], fill=(0, 0, 0), font=font(14))
for r, row in enumerate(ROWS):
    y = H1 + r * C
    for k, line in enumerate(label(row)):
        if line:
            d.text((8, y + 10 + k * 18), line, fill=(0, 0, 0), font=font(13 if k else 14))
    for i, v in enumerate(VIEWS):
        sheet.paste(render(row[0], v, C), (LW + i * C, y))
q = 82
out = os.path.join(REN, "zapfinch_all_versions_sheet.jpg")
while True:
    sheet.save(out, quality=q, optimize=True)
    if os.path.getsize(out) < 1_400_000 or q < 40:
        break
    q -= 6
print(out, sheet.size, os.path.getsize(out), "quality", q)

# (b) concept sheets over a strip of front three-quarter renders
W = 1800
refs = [Image.open(os.path.join(REF, n)).convert("RGB") for n in ("Zapfinch Rare Creature Reference Sheet.png", "Zapfinch Voxel Model Reference Sheet.png")]
rw = W // 2
refs = [im.resize((rw, int(im.height * rw / im.width)), Image.LANCZOS) for im in refs]
top = max(im.height for im in refs)
cols = 5; cw = W // cols; ch = cw + 62
rows_n = (len(ROWS) + cols - 1) // cols
canvas = Image.new("RGB", (W, top + 28 + rows_n * ch), (255, 255, 255))
d = ImageDraw.Draw(canvas)
for i, im in enumerate(refs):
    canvas.paste(im, (i * rw, 0))
d.text((8, top + 6), "Front three-quarter render of every version (same camera, same lights, same height); concept sheets above", fill=(0, 0, 0), font=font(14))
for n, row in enumerate(ROWS):
    x = (n % cols) * cw; y = top + 28 + (n // cols) * ch
    canvas.paste(render(row[0], "front34", cw), (x, y))
    for k, line in enumerate(label(row)[:3]):
        d.text((x + 6, y + cw + 2 + k * 17), line, fill=(0, 0, 0), font=font(13))
out = os.path.join(REN, "zapfinch_vs_concept.jpg")
q = 84
while True:
    canvas.save(out, quality=q, optimize=True)
    if os.path.getsize(out) < 1_400_000 or q < 40:
        break
    q -= 6
print(out, canvas.size, os.path.getsize(out), "quality", q)
