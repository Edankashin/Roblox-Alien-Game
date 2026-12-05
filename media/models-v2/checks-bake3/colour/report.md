# Colour check, bake3 (Otis, Sparkfox, Wisplet, Shimmerlynx, Gloomoth, Radish)

Method: colour_check.py (numpy+PIL). Figures masked (border-connected near-white removed), cropped to bbox, resized to 256 px, k-means 10 in Lab. Heat map = 12x12 mean dE76 over overlapping figure area. Note: heat maps read red almost everywhere (mean dE 23-62) because the model and board silhouettes differ in size/pose, so cell-wise compare is dominated by shape misregistration; the palette tables and eyeballing carry the verdicts. Images: <Id>_colour.jpg (rows: target, model, heat). Palette tables: tables.md (full numbers; the "model share on target colour" column assigns model pixels to the nearest target colour and is the fair share comparison).

## Verdicts and faults

### Otis: near
1. All views: the helmet glass is sharper blue-white and the purple head shows through as blotchy; the board glass is a soft pale blue. Model has an extra light-blue #80c7e4 (6%) vs board #9ab2df, and a lilac #a088cb (6%).
2. Front: face is smaller and darker; eyes are amber on the board, but in the model they are half hidden by the visor rim/glass and read dark with thin amber. Cheek blush faint.
3. Front/hero: the helmet gold ring and ear-pods are thinner and speckled with white/cyan stray voxels; the board's are solid chunky gold. Back/right gold backpack has loose white/cyan speckle.
4. Tentacles: board has bright magenta (#c665df) tips next to deep purple; model merges these into one mid purple #943db8 (23.9% vs 16.4%), so lighter violet is missing and the pink-tip ring pattern is blurrier.
5. Hero: gold/white noise around the visor and back module (texture speckle).
Palette otherwise matches (pink, gold, brown, dark purple within dE 2-6). Mostly a shape and texture-noise problem rather than a hue problem.

### Sparkfox: near
1. Hero 3/4: model tail flame rim and ear edges show scattered white/cyan speckle; tail is washed mixed orange-white rather than clean yellow core with cyan wisps. (Worst view, dE 56.)
2. Back: texture holes/white specks across the back and tail base; board is a clean orange.
3. Teal parts: armour chest and ear inner cyan are duller (#4d737a vs #448ea1 mid-teal share fine) and cream fur/chest tan (#c5a07c vs board pale #d5b5a3 cream) slightly browner/darker.
4. Front: face muzzle white is greyer; head is wider (shape).
Orange, yellow, cyan, brown all within dE 1-5, no missing or extra colours.

### Wisplet: near
1. Hero 3/4: lantern body is shattered; rim/handle gold broken, blue body speckled with white; face readable but washed out.
2. Back view: board back has a plain pale body and no ember wisp over the dome top; model shows the front-like cream swirl and gold ring ok but blue bands differ (board back shows teal roof, model similar). Colour is largely right; difference is mostly shape (board is wider flatter lantern in side views).
3. Body blue: board has three distinct blues (#b3eef9 pale, #93c9f7, #6da5f4); model collapses the light ones into #85baec (17% vs 10%) and #e1f1f2, so highlight cyan-white gradient is flatter; extra olive #9ba16f/#ddcd65 (5-6%) at gold edges, a dirty yellow-green not on the board.
4. Wisps: model smoke fragments are detached blue dots, board is continuous curls (shape).
5. Roof teal slightly lighter (#3eadad vs #30999b).

### Shimmerlynx: near
1. Right/left tail: board tail is bright violet #7750ea with a magenta (#e461fa) bright tip share 7%; the model uses a single #a955f1 for both (10%), so the tail is a bit more uniform magenta-violet and lacks the deep indigo #422e71 (11.9% vs 5.9%) in ears, inner face and crest shadows (dark ears are paler in the model).
2. Front/hero: crystal mane is paler/greener cyan with few magenta tips; board crystals grade cyan to hot pink at the tips, model tips are pinker but fewer. Pale chest fur good.
3. Body purple: model #c17ee7 vs board #a06cd5, lighter and pinker (dE 9).
4. Hero: a thin ground-plane line and grey artefact under the model (not a colour fault of the alien). Front: model is much smaller and narrower (shape).

### Gloomoth: near
1. Palette is the closest of all (all main colours dE under 3; none missing or extra), so the faults are in detail. Right/left: model wings are folded back and fragmented with white streak artefacts; the board shows the wing broadly with yellow/orange border and green-yellow edge colours. Model's gold/yellow edge trim is thinner and the board's multicolour (yellow, green, orange) trim on side view is mostly lost.
2. Tassel crystals: board has pink/cyan drops, the model has fewer, paler ones; blue (#6d9bf1 target vs #8192d1) greyer.
3. Hero/front: face blue eyes are visible and match; dark purple (#5730a0) is a bit lighter (#623ca5).
4. Side views: a thin grey ring (ground) under the model.
Mostly a shape/wing-pose fault, not colour.

### Radish: near
1. Front/hero: the board's front halo disc is deep purple with a pale star, with the sun rays behind it; the model keeps this, but the hero view is broken, with the body right side torn into shards and missing pixel patches.
2. Side views: the model body is a washed lighter pink/white lower half with tan smears; extra #d58a8c salmon 11% and the deep magenta #b14e7e (11.5%) becomes dark wine #87345c (7%); bright pink #d036a4 share drops 14.9% to 8.2%, so the body is less saturated and the crimson shading is darker.
3. Yellows: board has two golds (#f9c21a and lemon #f0e93c 11.6%); model has only one #f3cb29 (23.6%), so the lemon highlight tone is lost and halo reads one flat gold.
4. Leaves: model leaves are brighter lime (#89c643) vs board mid green (#63af43). 
5. Front: board's purple dangling blossom at lower left is a thing the model lacks (shape/prop), and the model has small purple blossoms either side on the figure that are fine.
## Palette tables (target vs nearest model colour)

## Otis
per-view mean dE: front 36.0, right 34.5, back 42.8, left 22.9, hero 42.8

| target | share | nearest model | model share | dE | model share on target colour |
|---|---|---|---|---|---|
| #e3d4cc | 16.7% | #e0d9df | 13.4% | 8.3 | 17.8% |
| #7b2da8 | 16.4% | #943db8 | 23.9% | 7.5 | 14.8% |
| #de5995 | 11.7% | #db5697 | 11.8% | 2.3 | 11.7% |
| #c665df | 10.6% | #943db8 | 23.9% | 16.1 | 11.0% |
| #f5b226 | 10.0% | #f1b228 | 9.0% | 2.0 | 9.5% |
| #411a5d | 9.3% | #3c1951 | 9.5% | 6.1 | 8.9% |
| #9ab2df | 9.1% | #80c7e4 | 5.9% | 17.3 | 9.7% |
| #4a3c46 | 7.6% | #665256 | 7.0% | 10.7 | 7.3% |
| #b1692d | 5.9% | #b16929 | 5.5% | 1.7 | 7.1% |
| #59e8f5 | 2.6% | #80c7e4 | 5.9% | 21.8 | 2.2% |
extra model colours: #d9ba94 8% (dE 20 from any target), #a088cb 6% (dE 25 from any target), #80c7e4 6% (dE 17 from any target)

## Sparkfox
per-view mean dE: front 43.5, right 36.2, back 31.1, left 41.1, hero 56.3

| target | share | nearest model | model share | dE | model share on target colour |
|---|---|---|---|---|---|
| #ef5c0c | 20.0% | #ed5d0d | 19.3% | 1.3 | 19.0% |
| #f49c1c | 16.6% | #f09c1d | 16.6% | 1.6 | 17.0% |
| #5beded | 12.5% | #64e4e4 | 10.9% | 4.0 | 9.7% |
| #e6f3ee | 12.4% | #e2e7df | 14.7% | 4.6 | 12.1% |
| #f5d746 | 9.5% | #ecd24b | 8.9% | 4.8 | 8.8% |
| #402b2a | 9.1% | #422c28 | 8.7% | 2.2 | 9.5% |
| #d5b5a3 | 7.2% | #c5a07c | 7.0% | 13.0 | 9.0% |
| #9d3915 | 6.2% | #a23f18 | 6.7% | 2.3 | 7.1% |
| #448ea1 | 4.0% | #4d737a | 4.0% | 14.1 | 3.9% |
| #9fcd81 | 2.5% | #85c37f | 2.9% | 8.2 | 4.0% |
extra model colours: none

## Wisplet
per-view mean dE: front 28.2, right 27.2, back 42.1, left 39.8, hero 50.5

| target | share | nearest model | model share | dE | model share on target colour |
|---|---|---|---|---|---|
| #f5ca39 | 20.2% | #f4c328 | 15.6% | 4.7 | 20.4% |
| #f3f1ea | 14.4% | #e1f1f2 | 17.5% | 7.5 | 13.4% |
| #93c9f7 | 10.6% | #85baec | 17.2% | 5.8 | 11.8% |
| #d78418 | 10.4% | #ce811a | 9.4% | 3.9 | 9.7% |
| #b3eef9 | 10.1% | #e1f1f2 | 17.5% | 14.7 | 7.5% |
| #865226 | 8.8% | #804b20 | 7.6% | 3.1 | 9.9% |
| #6da5f4 | 8.6% | #85baec | 17.2% | 18.9 | 9.5% |
| #4674e6 | 6.5% | #5281e4 | 10.3% | 10.1 | 5.8% |
| #30999b | 6.1% | #3eadad | 6.2% | 7.6 | 7.7% |
| #464a5c | 4.4% | #4a5b6b | 5.4% | 8.3 | 4.3% |
extra model colours: #ddcd65 6% (dE 22 from any target), #9ba16f 5% (dE 38 from any target)

## Shimmerlynx
per-view mean dE: front 42.6, right 42.7, back 34.6, left 43.4, hero 47.4

| target | share | nearest model | model share | dE | model share on target colour |
|---|---|---|---|---|---|
| #a06cd5 | 14.7% | #c17ee7 | 14.2% | 9.4 | 15.5% |
| #e7e3eb | 14.4% | #e3dfe5 | 11.7% | 1.9 | 12.8% |
| #deabf2 | 13.9% | #d4afeb | 12.3% | 7.1 | 13.7% |
| #55f0f4 | 13.2% | #57ebf3 | 13.8% | 2.5 | 12.7% |
| #422e71 | 11.9% | #2d2654 | 5.9% | 14.2 | 11.2% |
| #7750ea | 7.5% | #a955f1 | 10.3% | 13.3 | 6.9% |
| #e461fa | 7.1% | #a955f1 | 10.3% | 18.2 | 5.8% |
| #43bde2 | 7.0% | #4cb6e0 | 8.7% | 4.9 | 8.5% |
| #5f6c8f | 5.9% | #687494 | 6.3% | 4.0 | 7.4% |
| #669eef | 4.5% | #7390e8 | 5.3% | 8.8 | 5.5% |
extra model colours: #66439e 11% (dE 17 from any target)

## Gloomoth
per-view mean dE: front 53.5, right 45.4, back 47.8, left 47.5, hero 57.1

| target | share | nearest model | model share | dE | model share on target colour |
|---|---|---|---|---|---|
| #e4c2f1 | 17.4% | #dfbdea | 17.6% | 1.9 | 18.6% |
| #7430e5 | 15.9% | #7530e1 | 14.9% | 1.9 | 13.8% |
| #f3eaf1 | 15.5% | #efe6ec | 13.3% | 1.6 | 13.3% |
| #c48ce2 | 14.2% | #c18adf | 14.8% | 1.2 | 16.3% |
| #c164f3 | 12.2% | #bc64ef | 12.6% | 2.4 | 12.5% |
| #f2d277 | 7.0% | #f3d379 | 5.4% | 0.7 | 5.5% |
| #5730a0 | 6.5% | #623ca5 | 8.5% | 5.9 | 8.6% |
| #76e6f7 | 5.3% | #73dcef | 5.3% | 3.7 | 5.4% |
| #6d9bf1 | 3.3% | #8192d1 | 4.9% | 14.0 | 3.5% |
| #cc7a69 | 2.8% | #c3826f | 2.7% | 7.6 | 2.6% |
extra model colours: none

## Radish
per-view mean dE: front 62.2, right 44.7, back 46.4, left 50.0, hero 61.3

| target | share | nearest model | model share | dE | model share on target colour |
|---|---|---|---|---|---|
| #f9c21a | 17.1% | #f3cb29 | 23.6% | 7.2 | 16.4% |
| #d036a4 | 14.9% | #b63fac | 8.2% | 12.8 | 13.6% |
| #f8e1d9 | 13.1% | #f2e3d2 | 10.0% | 4.9 | 11.3% |
| #f0e93c | 11.6% | #f3cb29 | 23.6% | 17.6 | 9.5% |
| #b14e7e | 11.5% | #87345c | 7.1% | 14.1 | 14.0% |
| #e88318 | 8.9% | #da7f26 | 10.8% | 8.3 | 8.1% |
| #f8e493 | 7.5% | #ead27d | 8.7% | 6.7 | 8.8% |
| #d1725d | 6.2% | #d58a8c | 11.0% | 19.6 | 9.1% |
| #63af43 | 4.6% | #89c643 | 4.8% | 13.5 | 4.7% |
| #235430 | 4.6% | #316634 | 5.6% | 10.2 | 4.6% |
extra model colours: #d58a8c 11% (dE 20 from any target), #de398e 10% (dE 16 from any target)
