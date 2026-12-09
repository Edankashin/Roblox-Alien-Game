"""Staging rig rows for the hullpaint models, from what each export really has.
python3 -I tools/voxel/hand/rigrows.py
Reads media/models-v3/<Alien>/export/stats.json (parts and pivots in studs) and src/shared/data/Rigs.luau (the rows of the old
models). For every moving part it proposes clips: the old row's clips when the old row has a part of that name, otherwise a
default by the kind of part (wing flap, ear wag, tail wag, leg sway, antenna/horn sway, floating thing bob). Writes
media/models-v3/rig_rows.json (staging: nothing under src changes; the game still reads Rigs.luau) and
docs/production/reviews/rig_parts_table.md (alien, parts, old-row names with no part on the new model)."""
import os, re, json

here = os.path.dirname(os.path.abspath(__file__)); root = os.path.abspath(os.path.join(here, "..", "..", ".."))
DEF = [(r"^wing", ("flap", 18, 0.5, "z")), (r"^ear|^crest", ("wag", 12, 3.2, "z")), (r"^tail", ("wag", 14, 2.4, "y")),
       (r"^leg|^foot|^arm|^claw|^pick", ("sway", 8, 1.6, "x")), (r"^antenna|^horn|^antler|^feeler|^chime|^tendril|^leaf|^quill|^tusk|^tentacle", ("sway", 6, 2.8, "z")),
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


def main():
    old = old_rows(); rows = {}; lines = ["# Rig parts on the hullpaint models", "", "Staging only; written by `tools/voxel/hand/rigrows.py`.", "",
                                            "| Alien | Height | Moving parts | Old-row names with no part |", "|---|---|---|---|"]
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
                clips = [{"kind": k, "amp": amp * sign, "period": per, "phase": 0.5 if nm.endswith("L") and k == "sway" else 0, "axis": ax}]; src = "default"
            parts.append({"name": nm, "pivot": info["pivot"], "triangles": info["triangles"], "clips": clips, "clips_from": src})
        missing = sorted(set(old.get(a, {})) - {p["name"] for p in parts})
        rows[a] = {"height": st["height_studs"], "triangles": st["triangles"], "parts": parts, "face": "FacePlate" in st["parts"], "old_names_without_part": missing}
        lines.append(f'| {a} | {st["height_studs"]} | {", ".join(p["name"] for p in parts) or "none"} | {", ".join(missing) or ("no old row" if a not in old else "")} |')
    json.dump(rows, open(os.path.join(mdir, "rig_rows.json"), "w"), indent=1)
    n = sum(len(r["parts"]) for r in rows.values()); none = [a for a, r in rows.items() if not r["parts"]]
    lines[3:3] = [f"{len(rows)} aliens, {n} moving parts; without any: {', '.join(none) or 'none'}.", ""]
    open(os.path.join(root, "docs", "production", "reviews", "rig_parts_table.md"), "w").write("\n".join(lines) + "\n")
    print(len(rows), "aliens,", n, "parts; none:", none)


if __name__ == "__main__":
    main()
