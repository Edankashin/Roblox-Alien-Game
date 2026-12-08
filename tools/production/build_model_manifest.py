#!/usr/bin/env python3
"""Generate docs/production/MODEL_MANIFEST.json from files on disk. Run: python3 -I tools/production/build_model_manifest.py"""
import csv, glob, hashlib, json, os, re, struct

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
os.chdir(ROOT)
PKG = "media/alien-production-v4"
LIFECYCLE = ["SOURCE_AUDITED", "MODEL_STAGED", "MESH_RENDER_VERIFIED", "RIG_VERIFIED", "MOTION_PREVIEWED",
             "FX_AUDIO_PREVIEWED", "INTEGRATION_TESTED", "PERFORMANCE_TESTED", "OWNER_APPROVED", "SHIPPED",
             "NOT_STARTED", "BLOCKED"]

def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for c in iter(lambda: f.read(1 << 20), b""):
            h.update(c)
    return h.hexdigest()

def png_size(p):
    with open(p, "rb") as f:
        d = f.read(24)
    if d[:8] == b"\x89PNG\r\n\x1a\n":
        return struct.unpack(">II", d[16:24])
    return (None, None)

def ref(p):
    if not os.path.isfile(p):
        return None
    w, h = png_size(p)
    return {"path": p, "sha256": sha(p), "width": w, "height": h}

def read(p):
    return open(p, encoding="utf-8").read() if os.path.isfile(p) else ""

# live registry
live = {}
for m in re.finditer(r'\{ id = "(\w+)", name = "([^"]+)".*?tier = "(\w+)"', read("src/shared/data/Species.luau")):
    live[m.group(1)] = {"name": m.group(2), "tier": m.group(3)}

rows = list(csv.DictReader(open(f"{PKG}/roster_audit.csv", encoding="utf-8")))
props = {p["display_name"]: p for p in json.load(open(f"{PKG}/species_proposals.json"))}

man = read("docs/vault/07-alien-game/Alien-Roster-Manifest.md").splitlines()
roster_note = next((l for l in man if l.startswith("**Crosswalk.**")), "")
manifest_row = {}
for l in man:
    if l.startswith("| ") and l.count("|") >= 7 and "Live id" not in l:
        c = [x.strip() for x in l.strip().strip("|").split("|")]
        if len(c) >= 7 and c[1] and c[1] not in manifest_row and c[0].startswith("(none)") or (len(c) >= 7 and c[0] in live):
            manifest_row.setdefault(c[1], l)
log = read("docs/vault/08-log/2026-12-07.md").splitlines()

HAND = {"Bob": ["tools/voxel/hand/bob.py"],
        "Moop": ["tools/voxel/hand/moop_hand.py", "tools/voxel/hand/moop"],
        "Zapfinch": ["tools/voxel/hand/zapfinch_hand.py", "tools/voxel/hand/zapfinch"],
        "Clod": ["tools/voxel/hand/pebblet", "tools/voxel/hand/pebblet_agents"]}
V3 = {"Bob": "Bob", "Moop": "Moop", "Clod": "Pebblet", "Zapfinch": "Zapfinch"}
RULES = {"Zapfinch": ["Original WebP is authoritative for Zapfinch."],
         "Bob": ["Bob is an ordinary alien, orange, one-eyed, no ornaments."],
         "Kevin": ["Kevin has no tentacles."],
         "Sora": ["Sora has no green."]}

aliens = []
for r in rows:
    n = r["display_name"]
    lid = r["existing_species_id"] or None
    d = f"{PKG}/aliens/{n}"
    cand = [n] + ([lid] if lid else [])
    v2 = next((c for c in cand if os.path.isdir(f"media/models-v2/{c}")), None)
    legacy = sorted(os.listdir(f"media/models-v2/{v2}")) if v2 else []
    legacy = [x for x in legacy if os.path.isdir(f"media/models-v2/{v2}/{x}")]
    board = bool(v2) and all(os.path.isfile(f"media/models-v2/{v2}/board1/gen_{v}.png") for v in ("front", "back", "left", "right"))
    extra = []
    gc = f"{d}/geometry_candidate"
    if os.path.isdir(gc):
        extra = [f"{gc}/{x}" for x in sorted(os.listdir(gc))]
    rec = {"name": n, "live_id": lid, "in_live_registry": bool(lid and lid in live)}
    rd, rl = r["tier_proposed_or_existing"], (live[lid]["tier"] if lid in live else None)
    if rd and rl:
        rec["rarity_design"], rec["rarity_live"], rec["rarity_conflict"] = rd, rl, rd != rl
    else:
        rec["rarity_design"] = rd or None
    rec["references"] = {"candidate_board": ref(f"{d}/candidate_board.png"), "approved_source": ref(f"{d}/approved_source.png"),
                         "proposal": f"{d}/PROPOSAL.md" if os.path.isfile(f"{d}/PROPOSAL.md") else None, "extra": extra}
    rec["board_views_cropped"] = board
    rec["models_v2_folder"] = v2
    rec["legacy_attempts"] = legacy
    # current pipeline
    v3 = V3.get(n)
    scripts = [s for s in HAND.get(n, []) if os.path.exists(s)]
    tag = sheet = stats = None
    if v3 and os.path.isdir(f"media/models-v3/{v3}"):
        sheets = glob.glob(f"media/models-v3/{v3}/*_sheet.jpg")
        if sheets:
            sheet = max(sheets, key=os.path.getmtime)
            tag = os.path.basename(sheet)[:-len("_sheet.jpg")]
            sp = f"media/models-v3/{v3}/{tag}_stats.json"
            if os.path.isfile(sp):
                j = json.load(open(sp))
                stats = {"cubes": j.get("cubes"), "quads": j.get("quads")}
    rec["current_pipeline"] = {"script_or_package": scripts[0] if scripts else None, "all_scripts": scripts,
                               "latest_tag": tag, "sheet": sheet, "stats": stats,
                               "latest_tag_rule": "newest mtime among *_sheet.jpg"}
    rec["game_asset"] = sorted(glob.glob(f"assets/models/{lid}/*")) if lid else []
    if sheet:
        rec["lifecycle"] = "MODEL_STAGED"
        rec["lifecycle_reason"] = f"{sheet} is a rendered sheet from the current hand/generator pipeline; unreviewed, unrigged, not imported."
    else:
        rec["lifecycle"] = "SOURCE_AUDITED"
        rec["lifecycle_reason"] = f"{d}/candidate_board.png and approved_source.png exist; no models-v3 sheet" + (f" (only older attempts under media/models-v2/{v2})." if v2 else ".")
    if rec["game_asset"]:
        rec["game_asset_note"] = "Older B46-set model in assets/models; does not change the lifecycle of the new work."
    rec["manifest_row"] = manifest_row.get(n)
    if n in V3:
        key = {"Clod": "pebblet", "Moop": "moop", "Zapfinch": "zapfinch", "Bob": "bob"}[n]
        rec["log_2026_12_07"] = [l.strip()[:600] for l in log if re.search(r"\b" + key + r"\b", l, re.I)]
    rec["owner_rules"] = RULES.get(n, [])
    unc = []
    if rec["references"]["candidate_board"] is None: unc.append("candidate_board.png missing")
    elif min(rec["references"]["candidate_board"]["width"] or 0, rec["references"]["candidate_board"]["height"] or 0) and max(rec["references"]["candidate_board"]["width"], rec["references"]["candidate_board"]["height"]) < 1000:
        unc.append("candidate_board.png long side under 1000 px")
    if not lid: unc.append("no live species id")
    if rec.get("rarity_conflict"): unc.append(f"rarity differs: design {rd}, live {rl}; not resolved")
    if not board: unc.append("no board1 cropped views in media/models-v2")
    unc.append("candidate board is CANDIDATE_REVIEW_REQUIRED per roster_audit.csv visual_gate: " + r["visual_gate"])
    rec["uncertainties"] = unc
    aliens.append(rec)

counts = {k: 0 for k in LIFECYCLE}
for a in aliens: counts[a["lifecycle"]] += 1
out = {"generated": "2026-12-07", "counts": counts, "roster_note": roster_note, "aliens": aliens}
os.makedirs("docs/production", exist_ok=True)
with open("docs/production/MODEL_MANIFEST.json", "w", encoding="utf-8") as f:
    json.dump(out, f, indent=1, ensure_ascii=False); f.write("\n")
print("wrote", len(aliens), counts)
