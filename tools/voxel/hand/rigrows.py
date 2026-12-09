"""Staging rig rows for the hullpaint models, from what each export really has.
python3 -I tools/voxel/hand/rigrows.py
Reads media/models-v3/<Alien>/export/stats.json (parts and pivots in studs) and src/shared/data/Rigs.luau (the rows of the old
models). For every moving part it proposes clips: the old row's clips when the old row has a part of that name, otherwise a
default by the kind of part (wing flap, ear wag, tail wag, leg sway with four legs trotting, antenna/horn sway, ring turn and bob, numbered parts in sequence, floating thing bob). Writes
media/models-v3/rig_rows.json (staging: nothing under src changes; the game still reads Rigs.luau) and
docs/production/reviews/rig_parts_table.md (alien, parts, old-row names with no part on the new model)."""
import os, re, json
import numpy as np

here = os.path.dirname(os.path.abspath(__file__)); root = os.path.abspath(os.path.join(here, "..", "..", ".."))
DEF = [(r"^ring[RL]$", ("bob", 0.06, 2.2, "y")), (r"^ring", ("wag", 20, 6.0, "y")), (r"^tusk", ("sway", 2, 3.6, "z")), (r"^wing", ("flap", 18, 0.5, "z")), (r"^ear|^crest", ("wag", 12, 3.2, "z")), (r"^tail", ("wag", 14, 2.4, "y")),
       # legs: a slow shift of weight, not a walk. The rig has one always-on loop and no walking state (the leash walk is a
       # whole-body pose from World.Spectacle), so a real trot would step in place while the alien stands; the old rows gave
       # leg clips to only two of 35 species. Arms, claws and picks keep the livelier sway.
       (r"^leg|^foot", ("sway", 3, 2.6, "x")), (r"^arm|^claw|^pick", ("sway", 8, 1.6, "x")), (r"^antenna|^horn|^antler|^feeler|^chime|^tendril|^leaf|^quill|^tusk|^tentacle", ("sway", 6, 2.8, "z")),
       (r".", ("bob", 0.05, 2.0, "y"))]


def old_rows():
    s = open(os.path.join(root, "src", "shared", "data", "Rigs.luau")).read(); out = {}
    for m in re.finditer(r'^\t(\w+) = \{\n\t\theight.*?^\t\},', s, flags=re.M | re.S):
        parts = {}
        for pm in re.finditer(r'\{ name = "(\w+)", pivot = \{[^}]*\},(?: rest = \{[^}]*\},)? clips = \{ (.*?) \} \},', m.group(0)):
            parts[pm.group(1)] = [{"kind": k, "amp": float(a), "period": float(p), "phase": float(ph), "axis": ax} for k, a, p, ph, ax in
                                  re.findall(r'kind = "(\w+)", amp = ([-\d.]+), period = ([-\d.]+), phase = ([-\d.]+), axis = "(\w)"', pm.group(2))]
        out[m.group(1)] = parts
    return out


# Heights proposed for the aliens that have no row in Rigs.luau yet: the mean built height of the existing rows of the same tier
# (Common 2.54, Uncommon 2.80, Rare 3.26, Epic 3.44, Legendary 3.48, Cosmic and Secret 3.50; tiers from
# media/alien-production-v4/species_proposals.json), Moop its legacy height. A proposal: the owner can change any of them at import.
PROPOSED_HEIGHT = {"Atlas": 3.48, "Opal": 3.48, "Yuki": 3.48, "Kenshi": 3.44, "Kevin": 3.44, "Levi": 3.5, "Sol": 3.5, "Sora": 3.5,
                   "Bob": 3.5, "Nobody": 3.5, "Otis": 3.26, "Moop": 2.87}


# Clips corrected after the motion review of 2026-12-09 (motion_preview.py sheets in media/models-v3/_motion, two reviewers):
# the old row's clip was written for the old model's part and pivot and tears or over-swings on the new one.
def _c(kind, amp, period, axis, phase=0.0):
    return {"kind": kind, "amp": amp, "period": period, "phase": phase, "axis": axis}


MOTION_FIX = {
    # at 20 degrees the ring's flower ornament swung across to the right eye (motion sheet 2026-12-09); 9 still crowded it for an independent reviewer, 5 keeps clear
    ("Nobody", "ring"): [_c("wag", 5, 6.0, "y"), _c("bob", 0.06, 2.2, "y")],
    # the halo's pivot is its foot on the leaves, not its centre: a full spin swung it upright and off the leaves
    ("Radish", "halo"): [_c("bob", 0.05, 2.4, "y"), _c("sway", 3.0, 3.2, "z")],
    # 18 degrees threw the ear out until its edge looked detached
    ("Flufflet", "earR"): [_c("wag", 9.0, 5.0, "z"), _c("sway", 3.0, 3.0, "x", 0.25)],
    ("Flufflet", "earL"): [_c("wag", -9.0, 5.0, "z"), _c("sway", 3.0, 3.0, "x", 0.25)],
    # the handle joins the body at both ends: any real turn lifts one end off
    ("Kettlepuff", "handle"): [_c("sway", 2.0, 2.4, "x")],
    # the ear bent until its lower segment looked split from the head
    ("Snowbun", "earR"): [_c("sway", 6.0, 2.6, "z"), _c("wag", 8.0, 4.0, "x")],
    ("Snowbun", "earL"): [_c("sway", -6.0, 2.6, "z")],
    # nothing visibly moved (a 0.05 stud bob): the cairn carries the motion; the legs only shift a little more than the default
    ("Pebblet", "cairn"): [_c("bob", 0.09, 2.0, "y"), _c("sway", 4.0, 2.8, "z")],
    ("Pebblet", "legFR"): [_c("sway", 5.0, 2.6, "x", 0.0)], ("Pebblet", "legBL"): [_c("sway", 5.0, 2.6, "x", 0.0)],
    ("Pebblet", "legFL"): [_c("sway", 5.0, 2.6, "x", 0.5)], ("Pebblet", "legBR"): [_c("sway", 5.0, 2.6, "x", 0.5)],
}


def old_heights():
    s = open(os.path.join(root, "src", "shared", "data", "Rigs.luau")).read()
    return {m.group(1): float(m.group(2)) for m in re.finditer(r'^\t(\w+) = \{\n\t\theight = ([\d.]+)', s, flags=re.M)}


def sockets(alien, height):
    """FX_Root, FX_Capture, FX_Work in studs (model space of export.py: Y up, -Z front, origin bottom centre), from the built grid:
    Root = the middle of the footprint (lowest two rows of cubes) on the ground, or under the body's centre when those cubes are far from it; Capture = the centre of mass of the body;
    Work = the front surface on the body's centre line at 40 percent of the height (where hands and mouths are)."""
    gp = os.path.join(here, alien.lower(), "grid.npz")
    if not os.path.exists(gp):
        return None
    g = np.load(gp, allow_pickle=True); solid = g["v"] > 0
    body = solid & (g["part"] <= 1) if (solid & (g["part"] <= 1)).any() else solid
    zs = np.nonzero(solid.any((0, 1)))[0]; z0, tall = int(zs.min()), int(zs.max() - zs.min() + 1)
    xs, ys = np.nonzero(solid.any((1, 2)))[0], np.nonzero(solid.any((0, 2)))[0]
    cx, cy = (xs.min() + xs.max() + 1) / 2.0, (ys.min() + ys.max() + 1) / 2.0; s = height / tall
    game = lambda p: [round(float(v), 3) for v in (-(p[0] - cx) * s, (p[2] - z0) * s, (p[1] - cy) * s)]
    fx, fy, _ = np.nonzero(solid[:, :, z0:z0 + 2]); bx, by, bz = np.nonzero(body)
    com = (bx.mean() + 0.5, by.mean() + 0.5, bz.mean() + 0.5)
    zw = int(round(z0 + 0.4 * tall)); xw = int(round(com[0] - 0.5))
    col = np.nonzero(body[max(0, xw - 1):xw + 2, :, max(z0, zw - 1):zw + 2].any((0, 2)))[0]
    front = col.min() if len(col) else by.min()
    foot = (fx.mean() + 0.5, fy.mean() + 0.5)
    if abs(foot[0] - com[0]) > 0.2 * (xs.max() - xs.min() + 1) or abs(foot[1] - com[1]) > 0.2 * (ys.max() - ys.min() + 1):
        foot = (com[0], com[1])  # the lowest cubes are a tail tip or a trailing feather, not feet: stand the socket under the body
    return {"FX_Root": game((foot[0], foot[1], z0)), "FX_Capture": game(com), "FX_Work": game((com[0], front, zw + 0.5))}


def main():
    old = old_rows(); heights = old_heights(); rows = {}; lines = ["# Rig parts on the hullpaint models", "", "Staging only; written by `tools/voxel/hand/rigrows.py`.", "",
                                            "| Alien | Height | Moving parts | Old-row names with no part |", "|---|---|---|---|"]
    lines[2] += " `rig_rows.json` also carries `sockets` per alien (FX_Root, FX_Capture, FX_Work in studs, model space), computed from the built grid."
    mdir = os.path.join(root, "media", "models-v3")
    for a in sorted(os.listdir(mdir)):
        sp = os.path.join(mdir, a, "export", "stats.json")
        if not os.path.exists(sp):
            continue
        st = json.load(open(sp)); parts = []
        for nm, info in st["parts"].items():
            if nm in ("Body", "body", "FacePlate"):
                continue
            clips = old.get(a, {}).get(nm)
            src = "old row"
            if not clips:
                k, amp, per, ax = next(d for pat, d in DEF if re.search(pat, nm))
                sign = -1 if nm.endswith("L") and k in ("flap", "wag") else 1
                phase = 0.5 if nm.endswith("L") and k == "sway" else 0
                if re.match(r"^leg[FB][RL]$", nm):
                    phase = 0 if nm[3:] in ("FR", "BL") else 0.5  # four legs: a trot, diagonal pairs together
                num_ = re.search(r"(\d+)$", nm)
                if num_:  # tentacle1..5, tail1..9: the same clip, each a step later, so they move in sequence
                    sibs = [q for q in st["parts"] if re.sub(r"\d+$", "", q) == re.sub(r"\d+$", "", nm)]
                    phase = round((int(num_.group(1)) - 1) / max(1, len(sibs)), 3)
                clips = [{"kind": k, "amp": amp * sign, "period": per, "phase": phase, "axis": ax}]; src = "default"
                if nm.startswith("ring") and k == "wag":  # a whole ring turns and bobs; two halves (ringR, ringL) only bob, together, or the ring would tear
                    clips.append({"kind": "bob", "amp": 0.06, "period": 2.2, "phase": 0, "axis": "y"})
            if (a, nm) in MOTION_FIX:
                clips = [dict(c) for c in MOTION_FIX[(a, nm)]]; src = "motion review 2026-12-09"
            parts.append({"name": nm, "pivot": info["pivot"], "triangles": info["triangles"], "clips": clips, "clips_from": src})
        missing = sorted(set(old.get(a, {})) - {p["name"] for p in parts})
        rows[a] = {"height": st["height_studs"], "triangles": st["triangles"], "parts": parts, "face": "FacePlate" in st["parts"], "old_names_without_part": missing,
                   "sockets": sockets(a, st["height_studs"]),
                   # the height the game's row gives this alien today; exports are all 3.0, so pivots and sockets scale by target / height on import
                   "target_height": heights.get(a, PROPOSED_HEIGHT.get(a)), "target_height_from": "Rigs.luau" if a in heights else "proposed by tier" if a in PROPOSED_HEIGHT else None}
        lines.append(f'| {a} | {st["height_studs"]} | {", ".join(p["name"] for p in parts) or "none"} | {", ".join(missing) or ("no old row" if a not in old else "")} |')
    json.dump(rows, open(os.path.join(mdir, "rig_rows.json"), "w"), indent=1)
    n = sum(len(r["parts"]) for r in rows.values()); none = [a for a, r in rows.items() if not r["parts"]]
    lines[3:3] = [f"{len(rows)} aliens, {n} moving parts; without any: {', '.join(none) or 'none'}.", ""]
    open(os.path.join(root, "docs", "production", "reviews", "rig_parts_table.md"), "w").write("\n".join(lines) + "\n")
    print(len(rows), "aliens,", n, "parts; none:", none, "; no height in Rigs.luau:", [a for a, r in rows.items() if r["target_height"] is None])


if __name__ == "__main__":
    main()
