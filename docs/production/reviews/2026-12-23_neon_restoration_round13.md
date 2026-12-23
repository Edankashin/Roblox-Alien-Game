# Neon Nexus restoration (Round 13)

**Design.** The city is in a blackout on arrival. The client dims the city's own neon: every Neon part under `Workspace.World` Scatter and Landmarks gets SmoothPlastic and a dark blue blend, and its PointLights go off. A faint cool ColorCorrection adds mood. 12 percent of the parts and lights, picked by position, never dim, so the city stays navigable.

Each finished World 3 module restores a share of the rest: CircuitHull 10%, PlasmaThrusters 10%, HoloPod 12%, LinkArray 12%, NexusEngine 12%. Light Up Neon Nexus (CityGrid) restores everything left, 34% on top of the 12% emergency and the 56% from the five modules. It plays as a 3.5 s wave outward from the camp, with the ambient mood easing out over 2.5 s. Ordinary modules sweep over 1.2 s.

Which parts come back is `CityAliveMath.Rank`, half a stable position hash and half distance from the camp. Districts therefore fill outward and the order is identical every session. The renderer (`src/client/World/CityBlackout.luau`, started from `CityAliveRenderer.Start`) stores each part's Colour and Material and restores them exactly. Lights lose the LampDirector tag while dim and get it back when restored, so LampDirector's day/night logic is untouched. Streamed-in props are classified on arrival. Per-frame work happens only during a sweep (40 parts a frame at most).

A player who has launched from World 3, or who finished CityGrid, sees the city exactly as built. Other worlds are untouched.

**Revert.** Set `Blackout = false` in `data/CityAlive.luau`.

**Tests.** `tests/CityAliveMath.spec.luau` covers: hash stability and range, share growth, grid or launch giving 1, monotonic lit sets, emergency fraction near 12%, sweep order, and that the module ids are real.

**Studio check** (I could not run Studio).
1. `/world 3`, then look at the same viewpoint from the camp. Expect a dark city with some neon left.
2. `/scrap 1000000`, then `/mats` (the "mats exist" command) to get materials. Complete CircuitHull and then each further module. Each should add a visible wave.
3. `/complete` on CityGrid should trigger the full sweep.
4. Compare screenshots at 0 modules, mid and all lit. All lit must match the R12 look.
5. Check day and night (lamps), low graphics, and `Blackout = false`.

**Designer view.** A dark arrival does risk a flat first impression of a world sold as neon. Mitigations: 12% emergency neon, mild ambient dimming, and a first module that already restores 10%. The first hour will still look subdued; if testers find it dull, raise `Emergency` to about 0.25.

**Risk.** Props recoloured at runtime by other scripts could fight the stored colours.
