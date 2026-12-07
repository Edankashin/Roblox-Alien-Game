"""The gate: a part's change is kept only if the whole model's score gets better and the model stays one piece.
python3 -I tools/voxel/hand/gate.py Pebblet init            accept the package as it is now (the baseline)
python3 -I tools/voxel/hand/gate.py Pebblet try <part>      score the working files; ACCEPTED (becomes the new baseline) or REJECTED
python3 -I tools/voxel/hand/gate.py Pebblet finish <part>   try once more, then put back the last accepted files whatever happened
python3 -I tools/voxel/hand/gate.py Pebblet status          the accepted score and its history
Only p_<part>.py may differ from the baseline: every other file of the package is put back before scoring, so a builder can
never change another part or shared.py. The baseline lives in tools/voxel/hand/<alien>/.accepted/ with log.json."""
import sys, os, json, shutil, filecmp
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
import score

MIN_GAIN = 0.0005


def files(d):
    return sorted(f for f in os.listdir(d) if f.endswith(".py") or f == "frame.json")


def main(alien, cmd, part=None):
    pkg = os.path.join(here, alien.lower())
    acc = os.path.join(pkg, ".accepted")
    logp = os.path.join(acc, "log.json")
    if cmd == "init":
        os.makedirs(acc, exist_ok=True)
        _, _, _, _, total, comp = score.evaluate(alien)
        for f in files(pkg):
            shutil.copy2(os.path.join(pkg, f), os.path.join(acc, f))
        json.dump([{"part": "init", "score": total, "pieces": comp}], open(logp, "w"), indent=1)
        print(f"baseline score {total:.4f}, pieces {comp}")
        return
    log = json.load(open(logp))
    if cmd == "status":
        print(json.dumps(log, indent=1)); return
    mine = f"p_{part}.py"
    if not os.path.exists(os.path.join(acc, mine)):
        raise SystemExit(f"no such part: {part}")
    for f in files(acc):
        if f != mine and not (os.path.exists(os.path.join(pkg, f)) and filecmp.cmp(os.path.join(pkg, f), os.path.join(acc, f), shallow=False)):
            shutil.copy2(os.path.join(acc, f), os.path.join(pkg, f))
            print(f"(put back {f}: only {mine} may change)")
    base = log[-1]["score"]
    try:
        _, _, _, res, total, comp = score.evaluate(alien)
        loaded = True
    except Exception as e:
        print("BUILD ERROR:", e); loaded = False
    ok = False
    if loaded:
        import importlib
        g = importlib.import_module(alien.lower()).build()
        if part not in g.parts:
            print(f"REJECTED: part '{part}' failed to build (see the traceback above)")
        elif comp != 1:
            print(f"REJECTED: the model is {comp} separate pieces; it must be 1")
        elif total > base - MIN_GAIN:
            print(f"REJECTED: score {total:.4f} is not better than the accepted {base:.4f}  (" + "  ".join(f"{v} {res[v]['score']:.3f}" for v in score.VIEWS) + ")")
        else:
            ok = True
            shutil.copy2(os.path.join(pkg, mine), os.path.join(acc, mine))
            log.append({"part": part, "score": total, "pieces": comp})
            json.dump(log, open(logp, "w"), indent=1)
            print(f"ACCEPTED: {base:.4f} -> {total:.4f}  (" + "  ".join(f"{v} {res[v]['score']:.3f}" for v in score.VIEWS) + ")")
    if cmd == "finish":
        shutil.copy2(os.path.join(acc, mine), os.path.join(pkg, mine))
        print(f"finished '{part}': working file = last accepted version; accepted score {log[-1]['score']:.4f}")


main(*sys.argv[1:4])
