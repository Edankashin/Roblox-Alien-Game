"""Upload the Round 13 candidate imports (media/models-v3/<Alien>/r13_candidate/<Alien>_<two|art>.glb) as NEW private Model assets.
Owner approval: Round 13 directive, 2026-12-23 (docs/production/ROUND_13_DIRECTIVE.md): only the supplied Round 11 Otis and Frostfang meshes.
python3 -I tools/voxel/hand/upload_candidates.py --dry-run | (no flag: upload what is not yet in the book)
Ids land in media/models-v3/candidate_asset_ids.json; media/models-v3/asset_ids.json (the live cube models) is never written."""
import sys, os, json, pathlib, datetime, hashlib
REPO = pathlib.Path(__file__).resolve().parents[3]
sys.path.insert(0, str(REPO / "tools"))
import upload_assets as U  # noqa: E402
ROOT = REPO / "media" / "models-v3"; BOOK = ROOT / "candidate_asset_ids.json"
ALLOWED = [("Otis", "two"), ("Otis", "art"), ("Frostfang", "two"), ("Frostfang", "art")]
def main():
    dry = "--dry-run" in sys.argv
    ids = json.loads(BOOK.read_text()) if BOOK.exists() else {}
    todo = []
    for alien, variant in ALLOWED:
        f = ROOT / alien / "r13_candidate" / ("%s_%s.glb" % (alien, variant)); sha = hashlib.sha256(f.read_bytes()).hexdigest()
        if ids.get(alien, {}).get(variant, {}).get("sha256") != sha: todo.append((alien, variant, f, sha))
    print("%d to upload: %s" % (len(todo), ", ".join("%s_%s" % t[:2] for t in todo)))
    if dry or not todo: return 0
    key, creator = U.api_key(), U.creator_from_env()
    if not key: print("no key in the shell; nothing uploaded"); return 2
    bad = 0
    for alien, variant, f, sha in todo:
        try: asset_id, state = U.upload_one("%s_r11_%s" % (alien, variant), f, key, creator, 2.0, "glb")
        except U.UploadError as exc: bad += 1; print("FAIL %s_%s %s" % (alien, variant, exc), flush=True); continue
        ids.setdefault(alien, {})[variant] = {"assetId": asset_id, "file": os.path.relpath(f, REPO), "sha256": sha, "moderation": state, "creator": creator,
                                              "uploadedAt": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")}
        BOOK.write_text(json.dumps(ids, indent=1, sort_keys=True) + "\n"); print("ok %s_%s %d %s" % (alien, variant, asset_id, state), flush=True)
    return 1 if bad else 0
if __name__ == "__main__": sys.exit(main())
