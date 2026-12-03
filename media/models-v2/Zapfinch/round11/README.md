# Zapfinch round 11 (Mac, 2026-12-02): rebuilt part by part from the reference sheet

Ethan's method, run again from scratch: a coordinator blueprint (`BLUEPRINT.md`, one frame for every part, read off the sheet's turnaround), three Sonnet builders in parallel (the bird: body, legs, head, beak, eyes, antennae, wings; the fan's cyan back layer; the fan's yellow front layer and back panel), then three Sonnet checkers (colour by Lab clusters and family area shares, silhouette overlay, part sizes as fractions of the whole), one fix round from their numbers, then two coordinator steps (`src/sweep.py` sweeps the flat fan back into a cone, `src/lift.py` stands the bird on longer legs). `tools/voxel/preview.py` gives builders and checkers a picture and an overlap number in seconds.

- 13,686 cells, 3.69 studs tall, 12 palette colours. `compare_round11.jpg`: benchmark left, this round right.
- Where it is: for the first time a hand-built round reads as the same bird (plump scaled body, small head with a clear green eye, hooked beak, the fan standing behind and sweeping back). Silhouette overlap 0.64 to 0.67 (round 6: 0.64 with a floating head; the generated mesh: 0.76 on this measure but with no readable parts).
- Checkers' open points: the fan is too sparse and spiky (the benchmark's is dense and layered, with big ring panels); still about 10 points too yellow; the back panel reads as a yellow tower; the leg pillars went yellow when stretched; the body is a little small against the fan.
- Not in the game. `assets/` untouched. Not copied to the other aliens: Ethan sees this first.
