# Active-play bonus, Round 13 development setting

## What was built
The Round 12 "combo" option as a reversible dev setting (`src/shared/data/ActiveBonus.luau`, `Enabled = true`): each wild catch pays 8 s of the crew's current Scrap/s as bonus Scrap, and online crew income is x1.25 for 90 s after a catch. A catch during a boost refreshes it to a full 90 s; it never stacks.
- Maths: `src/shared/ActiveBonusMath.luau`, spec `tests/ActiveBonusMath.spec.luau`.
- Server (`src/server/Services/Economy.luau`): the bonus is added to the catch's `scrapGained` inside `grantAlien`'s one PlayerData.Update, so it rides the existing reward feedback (the Reveal's Scrap line) and the Catch analytics source. Only a wild catch pays it: `Catching.luau` passes `isCatch = true`; eggs, gifts, Peddler, paid aliens and /dupes do not. The boost end is a server table plus a read-only player attribute (`CrewBoostUntil`). The income tick multiplies by a time-weighted factor, so a boost that starts or ends mid-tick is not rounded. Offline settlement (`onLoaded`) never reads it. No save field, no schema change. The client can only read the attribute; no remote touches it.
- Client: a green "Crew x1.25 0:57" chip in the right HUD stack (`UI/Hud.luau`), counting down from the attribute. String `HUD_CREW_BOOST`.

## How to revert
Set `Enabled = false` in `ActiveBonus.luau`. No bonus, no boost, no chip: today's behaviour. Nothing was saved, so there is nothing to migrate.

## Tests
Analyze clean; headless suite passes (97 specs, including the new one). Not run in Studio: the chip and the live server path are untested in play.

## Simulation (tools/economy_r13.py, reuses r12; combo, 4 h at 50% offline, midpoint on, 12 runs)
| World 3 scale | continuous | 30 min/day |
|---|---|---|
| 2x (today) | 3.7 h | 3.5 d |
| 2.5x | 4.6 h | 4.3 d |
| 3x | 5.2 h | 4.9 d |
| 3.5x | 6.0 h | 5.1 d |
| 4x | 6.8 h | 5.8 d |

The two targets cannot both be met by one scale. About 3.5x to 4x holds continuous play at 6 to 7 hours, and then the 30 min/day player takes 5 to 6 days, not 4. About 2.5x gives the 30 min/day player 4 days, but continuous play falls to 4.6 h. The bonus helps the continuous player most, because the boost scales with time spent catching. `DevScrapScale` was not changed.

## Critical view
The catch bonus is the better half: it scales with the crew, so a catch stays meaningful late on. The x1.25 boost is a 25% raise that a player will barely notice. Together they raise income by roughly half for someone who keeps catching, which the scale increase above then cancels, so the player ends up where they started with a bigger number. As built it mostly inflates. It would feel rewarding with a visible hit (a floating "+N crew bonus" on the catch, a chip that warns as it runs out), not with larger percentages. Before production, decide whether this is a pacing tool or a feel tool, and tune it for that one purpose.
