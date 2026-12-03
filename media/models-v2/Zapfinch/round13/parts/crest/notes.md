# Zapfinch round 13, crest, redo at cell level (rounds s1 to s7; v1_blocks/ holds the refused 2-cell-block version)
Unit = base cell (6.6 px). Region: rect x392-688,y60-300 + rect x495-688,y300-580 + the antenna ball rect (686-714, 236-282). `selected.npy` = 7734 base cubes removed.
Method (`cellbuild.py`): per grid column (j,k) of the selected cubes, front depth = median of the base front surface (5x5 columns), then class relief (gold and white 2 cells in front of cyan); the reference is sampled (3x3 px) at each cell's own projected centre at its final depth (this fixed the smear of s1 to s5, where it was sampled at the wrong depth); class = white / gold (two golds) / cyan (two cyans); isolated cells cleaned; each cell a slab 3 cells thick, merged into boxes of at most 2x2 on the visible face (3x3 cap in `cap` param); the 12-cell core behind is cyan, merged freely. Boxes: 2315. Palette = base 14 + F5C32D.
Checks (`checks_s7.json`): overlap 0.97, colour worst delta E < 5, size diffs under 2 percent.
## Six elements, last round (s7), after looking at the side by side
1 three feathers with ring/diamond panels: partial. Tips jagged and the middle gold one leans, left ring shows as a thin gold curve; right feather has no panel. FAIL on panels.
2 gold V-brace under the feathers: FAIL, not readable (merged into the gold mass).
3 gold arch ~2 cubes thick with notches: partial, the band is there but irregular and thicker.
4 white top block, stepped lump: partial, lump present, edges noisy.
5 white strap with gold-outlined cyan windows and cyan diamond at upper right: partial. Cyan windows and strap read; gold outlines and diamond mostly missing.
6 antenna ball: not verified as a clean ball (region included, shape from the noisy base surface). FAIL.
Cause: the base front surface (warped generated mesh) is noisy, so depth layers are fuzzy; thin 1-cell gold outlines are lost where the 8 px reference cubes fall between 6.6 px cells.
