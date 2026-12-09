# Independent review of four late changes (2026-12-09)

Reviewer: a Sonnet agent, read-only, given the diffs and the questions, not the coordinator's conclusions.

| Change | Finding | Disposition |
|---|---|---|
| `Net.luau`: quiet 60 s wait for late remotes (da69753c) | None. A truly missing remote now warns after 60 s, not 5 s. | Accepted as the intended trade. |
| `AliensScreen.luau`: one deferred rebuild per frame (e5bd87ac) | None blocking. Low: the `inventory` and `purchases` handlers stay synchronous, so in a frame that also carries a stations push the rows update before the grid; a tap in that same frame acts on the old cards. | Left: the window is under one frame and the server refuses stale actions. To watch when the screen can be seen. |
| `Dev.luau`: `/habitat` on an unset clock (60db3a8b) | None. | |
| `export.py` `adopt_islands` | Medium: rule (b) could hand a small piece that is meant to be separate (a tuft, an antenna tip) to the body or the face plate. Rule (a), the slicing and the label maths are sound; (b) cannot undo (a). | Fixed: a crumb that touches its own part by an edge or corner stays with the part, and nothing is handed to the face plate. Re-export changed one model (Gaiabloom, antler tufts stay antler); 46 pass geomcheck. |
