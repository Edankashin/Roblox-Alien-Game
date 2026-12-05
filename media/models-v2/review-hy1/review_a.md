# Review A (hy2 sheets)

## Atlas
Scores: silhouette 17/25, signature 13/20, proportions 11/15, face 9/15, voxel 5/10, palette 7/10, technical 2/5. Total 64.
HARD FAIL: yes - 3/4 and back views broken: arms/head shredded, body hollow, floating debris; top view is smeared strips
Differences: 1) 3/4: torso and chest core collapsed into a hole, fists streaked. 2) Back: shoulders/torso torn, face dark. 3) Top: stretched colour bars, no readable layout.
Fix: Rebuild geometry from all views (multi-view carve), not single-front projection; add floating-part connectivity

## Bob
Scores: silhouette 20/25, signature 10/20, proportions 12/15, face 12/15, voxel 6/10, palette 8/10, technical 3/5. Total 71.
HARD FAIL: yes - Both antennae with gold tips are missing in every view; back view has holes and a bow-tie artifact
Differences: 1) Front/back/side: no antennae. 2) Back/left: belt has torn holes and a purple bow-tie smear. 3) 3/4: eye ring smeared, speckled noise near eye; top view shows stray stub.
Fix: Add antenna parts and re-carve; clean belt and eye ring

## Buzzlebee
Scores: silhouette 15/25, signature 10/20, proportions 11/15, face 12/15, voxel 5/10, palette 6/10, technical 2/5. Total 61.
HARD FAIL: yes - Wings are thin shards/transparent fragments, not two solid wings; legs hooked
Differences: 1) Wings: spiky shards instead of two broad blue wings (all views). 2) Legs: thin curled hooks vs chunky legs. 3) Backpack/back view: pierced by wing debris and holes.
Fix: Model wings as explicit thick cube slabs; thicken legs

## Capybubble
Scores: silhouette 23/25, signature 17/20, proportions 13/15, face 13/15, voxel 7/10, palette 9/10, technical 4/5. Total 86.
HARD FAIL: no
Differences: 1) Back/3/4: body shows striping and rough side patches. 2) 3/4: face edge and nose smeared. 3) Top: orange fruit has odd dark band, leaf shape off.
Fix: Minor clean-up pass on surface noise

## Chipmole
Scores: silhouette 18/25, signature 12/20, proportions 11/15, face 10/15, voxel 5/10, palette 7/10, technical 2/5. Total 65.
HARD FAIL: yes - Claws mangled in side/3/4 views and a stray eye smear appears on the back
Differences: 1) Side/3/4: claws are streaked diagonal bars. 2) Back: eye/eyelid smear on the rear of the body. 3) Side: snout and ear/lamp detail dissolved.
Fix: Re-carve claws and snout as discrete parts; strip back texture projection leakage

## Drippo
Scores: silhouette 22/25, signature 16/20, proportions 13/15, face 13/15, voxel 7/10, palette 9/10, technical 4/5. Total 84.
HARD FAIL: no
Differences: 1) Back: top spike is ragged. 2) 3/4: waving arm is thick and distorted; cheek/face smudged. 3) Top: arms read as flat strips.
Fix: Small geometry clean-up of spike and arm

## Emberchin
Scores: silhouette 19/25, signature 14/20, proportions 12/15, face 11/15, voxel 5/10, palette 8/10, technical 3/5. Total 72.
HARD FAIL: no
Differences: 1) 3/4: spikes fused into long horizontal bars, streaky. 2) Side/back: horizontal spike bars at mid-body unlike target's separate cones. 3) Eye glows and white specks look noisy.
Fix: Rebuild spikes as separate cones from the target; clean texture

## Fenripup
Scores: silhouette 15/25, signature 10/20, proportions 10/15, face 11/15, voxel 4/10, palette 7/10, technical 2/5. Total 59.
HARD FAIL: yes - Front legs/paws and curled tail are missing or collapsed in 3/4 and front; horn and crystal tail wrong
Differences: 1) Front/3/4: legs vanish, body rests on a fur skirt. 2) 3/4: fur mass blob, tail gone, head tiny. 3) Side: head horn, crystal tail spike, gold chain simplified.
Fix: Re-model limbs and tail separately; multi-view carve

## Flapsicle
Scores: silhouette 24/25, signature 18/20, proportions 13/15, face 14/15, voxel 8/10, palette 9/10, technical 4/5. Total 90.
HARD FAIL: no
Differences: 1) Legs thinner/shorter and barely visible. 2) 3/4: slight texture noise on ears and wing edge. 3) Top: ears flat and wings thin strip.
Fix: Minor tweak: leg length and ear patches

## Flufflet
Scores: silhouette 21/25, signature 15/20, proportions 13/15, face 12/15, voxel 6/10, palette 8/10, technical 3/5. Total 78.
HARD FAIL: no
Differences: 1) Back view: stray eyelid marks painted on back of head. 2) 3/4: scarf tail and snowflake smeared. 3) Side: speckle noise around earmuff and legs.
Fix: Clean noise and back-face leakage

## Frostfang
Scores: silhouette 21/25, signature 15/20, proportions 12/15, face 11/15, voxel 6/10, palette 8/10, technical 3/5. Total 76.
HARD FAIL: no
Differences: 1) 3/4: head and tusks smeared, body blobby. 2) Side: tail spikes ragged vs separate crystals. 3) Top: head dark blob, back crystals streaky.
Fix: Cleanup of 3/4 geometry and crystal separation

## Gaiabloom
Scores: silhouette 16/25, signature 10/20, proportions 11/15, face 7/15, voxel 4/10, palette 7/10, technical 2/5. Total 57.
HARD FAIL: yes - 3/4 view: head and face unreadable, antlers smeared into a bar; halo star missing
Differences: 1) 3/4: antlers a streaked slab, head hidden. 2) Front: face pale, flowers noisy, halo gone. 3) Top: scrambled blobs.
Fix: Rebuild antlers, head and leaf coat as separate parts

## Glimmo
Scores: silhouette 22/25, signature 16/20, proportions 13/15, face 12/15, voxel 6/10, palette 8/10, technical 3/5. Total 80.
HARD FAIL: no
Differences: 1) 3/4: lantern stalk dripping/dissolving, orb translucent streaks. 2) Wings noisy edges/back wings smudged. 3) Face: eyes smeared with pupil bleed in 3/4.
Fix: Clean lantern stalk geometry, wing edges

## Gloomoth
Scores: silhouette 18/25, signature 12/20, proportions 11/15, face 9/15, voxel 5/10, palette 8/10, technical 3/5. Total 66.
HARD FAIL: no
Differences: 1) Crown/antennae feathers smudged, small. 2) 3/4: body, wing and legs blend, hanging crystals missing. 3) Side/back: crystal ornaments fewer and flat; top view flat arc.
Fix: Rebuild crown, crystals, and body volume

## Kenshi
Scores: silhouette 21/25, signature 16/20, proportions 12/15, face 11/15, voxel 6/10, palette 9/10, technical 3/5. Total 78.
HARD FAIL: no
Differences: 1) 3/4: wings and body smeared stripes, helmet crest unreadable. 2) Legs: thinner, blur at ends. 3) Top: helmet disk and wings streaky.
Fix: Clean 3/4 and wing geometry
