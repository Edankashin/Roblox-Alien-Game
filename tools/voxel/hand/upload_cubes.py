"""Upload the cube exports (media/models-v3/<Alien>/export/<Alien>.glb) to Roblox as private Model assets.
python3 -I tools/voxel/hand/upload_cubes.py --dry-run            what would upload
python3 -I tools/voxel/hand/upload_cubes.py [--only A,B] [--skip C,D]

Owner approval: Decisions B79 (2026-12-14), all 46, nothing live replaced. The key and creator id come from the
shell (ROBLOX_OPEN_CLOUD_KEY, ROBLOX_CREATOR_USER_ID), as in tools/upload_assets.py, whose upload call this uses.
Ids land in media/models-v3/asset_ids.json as { Alien: { model: { assetId, file, sha256, uploadedAt, moderation } } }.
A file whose sha256 matches its entry is skipped, so a re-run uploads only what was rebuilt.
The GLB carries its atlas; Roblox makes the texture asset itself (found 2026-12-14: MeshPart.TextureID is set on
load), so the atlas PNG is not uploaded separately."""
import sys, os, json, pathlib, datetime, hashlib

REPO = pathlib.Path(__file__).resolve().parents[3]
sys.path.insert(0, str(REPO / "tools"))
import upload_assets as U  # noqa: E402

ROOT = REPO / "media" / "models-v3"
BOOK = ROOT / "asset_ids.json"


def exports():
    out = {}
    for d in sorted(ROOT.iterdir()):
        f = d / "export" / (d.name + ".glb")
        if f.is_file():
            out[d.name] = f
    return out


def arg_list(flag):
    if flag in sys.argv:
        return [s for s in sys.argv[sys.argv.index(flag) + 1].split(",") if s]
    return None


def main():
    dry = "--dry-run" in sys.argv
    only, skip = arg_list("--only"), arg_list("--skip") or []
    ids = json.loads(BOOK.read_text()) if BOOK.exists() else {}
    todo = []
    for name, f in exports().items():
        if (only and name not in only) or name in skip:
            continue
        sha = hashlib.sha256(f.read_bytes()).hexdigest()
        if ids.get(name, {}).get("model", {}).get("sha256") == sha:
            continue
        todo.append((name, f, sha))
    print("%d to upload: %s" % (len(todo), ", ".join(n for n, _, _ in todo)))
    if dry or not todo:
        return 0
    key, creator = U.api_key(), U.creator_from_env()
    if not key:
        print("no key in the shell; nothing uploaded")
        return 2
    failed = []
    for name, f, sha in todo:
        try:
            asset_id, state = U.upload_one(name + "_cube", f, key, creator, 2.0, "glb")
        except U.UploadError as exc:
            failed.append(name)
            print("FAIL %s %s" % (name, exc), flush=True)
            continue
        ids.setdefault(name, {})["model"] = {
            "assetId": asset_id, "file": os.path.relpath(f, REPO), "sha256": sha, "moderation": state,
            "uploadedAt": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        }
        BOOK.write_text(json.dumps(ids, indent=1, sort_keys=True) + "\n")
        print("ok %s %d %s" % (name, asset_id, state), flush=True)
    print("done: %d uploaded, %d failed %s" % (len(todo) - len(failed), len(failed), failed))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
