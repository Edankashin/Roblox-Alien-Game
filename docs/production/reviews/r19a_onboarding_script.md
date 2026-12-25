# Round 19A onboarding script (first ten minutes, as the player reads it)

Behind `Flags.Round19A` (needs Round18). Flag off: Round 18 lines, unchanged. Plate = the top-right console objective plate: place + ship chip on row 1, instruction row 2, reason row 3.

## Briefing format
One panel, four beats as a left-to-right chain with arrows, one button. Chosen over four taps because at 568x320 the whole loop is one glance and one tap, the chain shows cause and effect as a sequence, and it costs a 7-year-old no extra taps. Closes on: button, Space/E/Enter/A/B/Esc (after a 0.6 s guard), or after 16 s. It never locks movement (no backdrop; only the jump/interact keys are taken while it is open). Once per profile (`profile.seen.Briefing_1`, saved by the server's MarkSeen). Reopen: tap the ship chip on the plate ("How to play"). The Menu drop-down is built in Hud.luau (not mine), so no Menu row exists yet; add one that calls `MissionBriefing.Open()`.

## Lines in order
| # | Trigger | Line(s) |
|---|---|---|
| 1 | Loading screen holds, crash arrival plays (Round 18) | (arrival lines, unchanged) |
| 2 | Arrival ends or is skipped, 0.5 s later, first time only | Briefing "Your mission": "Your ship crashed!" > "Catch friendly aliens to be your crew." > "Crew earn Scrap." > "Scrap repairs your ship. Then blast off!" Button "Let's go!" |
| 3 | Plate appears after the arrival (intro, a few seconds) | Verdant [Ship: 0 of N parts] / "Your ship needs repairs." / "Aliens can help fix it." (ShipBroken picture) |
| 4 | Step T2 (catch Mossbop) | "Catch your first alien." / "Aliens become your crew." (Alien) |
| 5 | Mossbop caught (live step change), once | "Moop joined your crew." / "Crew earn Scrap." |
| 6 | Step T1 | "Collect 3 wreck plates." / "Ship parts need them." (Repair) |
| 7 | Step T3 | "Pay for the Hull Frame." / "Your crew will build it." (Ship) |
| 8 | Hull Frame paid (T3 done), once | "Your crew is building it." / "Watch the ship bar fill." |
| 9 | First server-confirmed crew payout, once | "<Name> earned your first Scrap." / "Scrap buys ship parts." (Scrap) |
| 10 | Step T4 | "Catch a second alien." / "More crew, more Scrap." |
| 11 | Step T5 (counter 0/3 on the chip) | "Catch 3 more aliens." / "Every alien earns Scrap." |
| 12 | Step T6 | "Watch your crew build." / "Finish parts to launch." |
| 13 | First part finished, not the last, once | "1 of N parts done." / "Do them all to launch." |
| 14 | Step T7 | "Explore the forest." / "Thrusters need Glowroot." (Verdant) |
| 15 | Tutorial done (one toast-length) | "You know the loop!" / "Catch, earn, build, fly." |
| 16 | After the tutorial, ship need | the need line (e.g. "Thrusters: find 4 Glowroot") / "Finish parts to launch." |

Each milestone (5, 8, 9, 13) shows for 7 s counted from when the plate is visible (it waits behind a catch or card), once per profile (`Milestone_Crew|Paid|Scrap|Done` in `profile.seen`).

## Comprehension check (after two minutes)
1. Why catch aliens? "Catch friendly aliens to be your crew." (briefing beat 2), "Aliens become your crew." (plate T2).
2. What does crew do? "Crew earn Scrap." (beat 3, and milestone "Crew earn Scrap."), "Your crew will build it." (T3).
3. What is Scrap for? "Scrap repairs your ship." (beat 4), "Scrap buys ship parts." (milestone 9).
4. What am I fixing? "Your ship crashed!" (beat 1), "Your ship needs repairs." and the "Ship: 0 of N parts" chip, always on screen.
5. What happens when it is fixed? "Then blast off!" (beat 4), "Finish parts to launch." (T6, ship need, milestone 13).

Not verified in play: needs a real new-player run in Studio (art pictures also arrive from the Art worker).
