# Zapfinch round 9 (Mac, 2026-12-02): detail painted by rule onto the round 7 base

`tools/voxel/paint_zapfinch.py` repaints the surface cells of the round 7/8 block model: ringed panels on the fan (a 10-cell tile of
concentric squares in the feather's own and opposite colour), feather rows on the body (three cyans, offset every 4 cells), a 9-cell eye
on each side of the head (lash ring, white, green iris, pupil, glint). Shape unchanged (silhouette still 0.818).

- Better than round 7: the eye reads from a distance, the fan and body are no longer two flat colours.
- Still short of the benchmark (`compare_round9.jpg`, benchmark left): the body is squat where the benchmark stands tall on legs, the
  fan leans forward instead of standing behind, the rings read as stripes where the fan is seen edge-on. The shape is the limit now.
- Also tried and dropped the same day: projecting the benchmark picture's colours onto the model (they scatter, the shapes do not line up).
- Not in the game; `assets/` untouched until Ethan approves a model.
