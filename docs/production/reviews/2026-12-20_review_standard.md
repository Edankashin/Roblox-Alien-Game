# Model review standard: why reviews said "PASS 80" and what V5 requires (2026-12-20)

## What happened

V5 (`docs/production/MASTER_PROMPT_V5.md` §3 and §7) sets the model standard as:
- a weighted reviewer rubric: silhouette 25, signature details 20, proportions 15, face 15, voxel fidelity 10, palette and materials 10, technical compatibility 5; target **95/100**, "not an automatic approval", with hard fails for a wrong or missing signature component;
- measured checks on matched views: hero silhouette IoU ≥ 0.90 (aim ≥ 0.95), major component ratios within about 5%, key landmark error ≤ 3% of object extent;
- saved evidence per species: masks, component spec, editable source, exports, real orthographic and hero renders, part renders, overlays and JSON metrics.

From the 2026-12-08 independent reviews onward, the coordinator (Claude) used a shorter triage rubric instead: Sil /30, Parts /25, Face /20, Colour /15, Clean /10, with **PASS 80+, FIX 60–79, REDO under 60**. It was made for fast, comparable rounds across 46 aliens and to decide which models to rework first. It was never V5's acceptance bar, but reports called 80+ "PASS", which read like acceptance. That was a mistake in wording and in standard: no model should have been described as passing below V5's bar.

## From now on

- **Preliminary triage** (the old rubric, kept only for continuity of trend lines): labels are "TRIAGE-HIGH 80+", "TRIAGE-MID 60–79", "TRIAGE-LOW under 60". Never "PASS". Used only to rank rework.
- **Production review** (V5): the weighted rubric above, scored by reviewers who did not build the model and see no earlier scores, plus the measured IoU, ratio and landmark numbers on matched orthographic views. A model is production quality only at 95 with the measured checks met where the reference truly shows the view. Where the reference shows a view only as a small thumbnail, the report says so and the measured check for that view is marked "low-trust reference".
- Blind before/after (A/B) stays the tool for deciding whether a change helps; its scores are relative to the pair and are not compared across tests.

## Where the models stand on this standard

None of the 46 aliens has been scored on V5's production rubric with measured checks. The round 7 numbers (Radish 74, Wisplet 70–76, Atlas 67–69, Frostfang 64–70) are triage scores. On V5's bar the honest status of every alien is "not yet production quality". The round 8 method study on Frostfang (`2026-12-20_model_method_study.md`) adds the measured checks; production reviews of candidates use `RUBRIC_V5.md`.
