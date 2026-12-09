# Approval queue

Only what the owner must decide. Each has a recommendation; work that does not depend on it continues.

| ID | Question | Recommendation | Blocks | Asked |
|---|---|---|---|---|
| AQ-1 | The Claude Desktop handoff (audit, fix and optimise the whole game after models) is not in the repo. Can you export or paste its summary? | Paste it into `docs/production/DESKTOP_HANDOFF.md`, or tell the Desktop session to write it there. | Whole-game audit scope beyond what V5 section 5 lists | 2026-12-07 |
| AQ-2 | Triangle cap per alien. With colour moved into a small texture, board-accurate Pebblet is 3,886 triangles, Moop 2,268, Zapfinch about 4,100 (the old cap was 2,500). Update 2026-12-09: all 46 now fit under 4,000, but four are held back by it: Kevin (a ring as thick as the reference needs about 5,000), Levi, Yuki and Radish. | Raise the cap to 4,000 and rely on Roblox automatic LOD at distance; I will test 30 on screen before any import. For Kevin, Levi, Yuki and Radish only, allow up to 5,500 so they can be finished. | Import of new models | 2026-12-07, updated 2026-12-09 |
| AQ-3 | Session-start and pre-compaction hooks that check the ledger (V5 section 2). The project rule is that sessions never write their own Claude settings. | I draft the hook as a proposal file; you apply it. | Nothing | 2026-12-07 |
| AQ-4 | Species sounds: about 8 shared sounds and one chirp per alien family, with source and licence. | You said you would work on these; send asset ids when ready. | Audio milestone | 2026-12-07 |
| AQ-5 | Publish of the playtest fixes waiting since 2026-12-02 (`python3 -I tools/publish.py --apply`). | Run it when convenient; it is independent of the model work. | Live game has none of those fixes | 2026-12-02 |
| AQ-6 | The Secret alien's row (Puck today, Bob later) ships to every client in the shared data, strings and icons. An exploit tool can read that it exists and its name; it cannot catch it or change odds. Accept, or build a server-only path across about 30 shared modules (T-SEC-001)? | Accept, as most collection games do. | Nothing under "accept" | 2026-12-08 |
