#!/usr/bin/env python3
"""Write qa.world0..3.project.json from the production project files (Round 9, private QA experience).

Each is the production project unchanged except the Workspace attribute QaBuild = true (data/QaPlaces) and, while QA_FIELD_HUD is True, the DevFlags folder, so a QA build runs
the same code and the same approved uploaded models as production, with no dev Part models and no DevTools. Run:
    python3 -I tools/qa_projects.py            # write the four files
    python3 -I tools/qa_projects.py --check    # exit 1 when a file is missing or stale
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
# Round 16: the QA places carry ReplicatedStorage.DevFlags with FieldHud = true (src/shared/data/Flags.luau reads it), so the alpha
# tests the Field HUD now being polished. Set False and rerun the generator to test the shipped interface instead.
QA_FIELD_HUD = True
# Round 17: the QA places also run the development economy (data/EconomyTrial, data/CrewCombo). Needs QA_FIELD_HUD (the folder).
QA_ECON_TRIAL = True
SOURCES = {0: "home.project.json", 1: "default.project.json", 2: "world2.project.json", 3: "world3.project.json"}


def qa_project(world: int) -> str:
    project = json.loads((ROOT / SOURCES[world]).read_text())
    project["name"] = f"QA World {world}"
    props = project["tree"].setdefault("Workspace", {}).setdefault("$properties", {})
    attrs = props.setdefault("Attributes", {})
    attrs["QaBuild"] = {"Bool": True}
    if QA_FIELD_HUD:
        project["tree"].setdefault("ReplicatedStorage", {})["DevFlags"] = {
            "$className": "Folder",
            "$properties": {"Attributes": {"FieldHud": {"Bool": True}, "EconTrial": {"Bool": QA_ECON_TRIAL}, "Round18": {"Bool": True}}},
        }
    return json.dumps(project, indent=2) + "\n"


def main() -> int:
    check = "--check" in sys.argv
    stale = []
    for world in SOURCES:
        path = ROOT / f"qa.world{world}.project.json"
        text = qa_project(world)
        if check:
            if not path.is_file() or path.read_text() != text:
                stale.append(path.name)
        else:
            path.write_text(text)
            print("wrote", path.name)
    if stale:
        print("qa_projects: stale, run python3 -I tools/qa_projects.py:", ", ".join(stale))
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
