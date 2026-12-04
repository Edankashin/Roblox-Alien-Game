# File checklist — Catch an Alien v4

Download every ZIP below. Extract all into one staging folder; no old v3 packs required. Do not overwrite game assets.

- `Catch-an-Alien-v4-00-Control.zip` — master prompt, feature specifications, all animation/VFX proposals, CSV/JSON roster, source specs and legacy geometry, verification script.
- `Catch-an-Alien-v4-01-Visuals.zip` — Moop, Clod, Gloop, Sticks, Pip, Gus, Bix, Lumi, Boris, Zapfinch.
- `Catch-an-Alien-v4-02-Visuals.zip` — Vixa, Ruckus, Iris, Alora, Ra, Puck.
- `Catch-an-Alien-v4-03-Visuals.zip` — Wick, Boo, Murmur, Mitt, Mochi, Waddles, Rudy, Drip, Doug, Fidget, Floe, Vesper, Kip, Bert.
- `Catch-an-Alien-v4-04-Visuals.zip` — Sizz, Naps, Tundra, Ezekiel, Fenrir, Bob, Otis, Kenshi, Opal, Nobody.
- `Catch-an-Alien-v4-05-Visuals.zip` — Levi, Kevin, Atlas, Sol, Yuki, Sora.

## Required entry points after extraction
- READ_FIRST.md
- MASTER_CLAUDE_CODE_PROMPT.md
- COLLECTION_AND_SHIP_FEATURES.md
- ALL_46_ANIMATION_VFX.md
- roster_audit.csv
- species_proposals.json
- source/ (original roster, approved Zapfinch, technical specs, legacy geometry)
- aliens/<display_name>/approved_source.png, candidate_board.png, PROPOSAL.md (46 folders)
- aliens/Sizz/geometry_candidate/ (provisional GLB, rendered views, modular references, JSON, build script)
- payload_manifest.json and verify_package.py

From the staging directory run `python3 verify_package.py` (standard library only). It checks every payload file hash and 46 required profile folders. A PASS verifies file completeness, not artistic fidelity or runtime compatibility.
