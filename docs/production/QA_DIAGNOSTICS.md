# QA diagnostics (Round 17, priority 6)

Runs only in Studio or a QA build (Workspace attribute `QaBuild` true and not the production universe, the same rule as `Analytics`). In production every hook is a no-op, no remote is created and nothing connects. Output is `print` only: no HttpService, no DataStore, no new AnalyticsService calls. Numbers and names: `src/shared/data/QaDiagnostics.luau`. Maths: `src/shared/QaDiagMath.luau` (`tests/QaDiagMath.spec.luau`).

## Where to read it
Creator Dashboard, Monitoring / Server logs (or Developer Console F9, Server tab). Filter on `[QA]`. Each player line is `[QA] <event> t=<secs into session> user=<name>(<id>) world=<id> <details>`. The per-player summary prints when a player leaves and, for players still in, when the server closes.

## What is logged (new vs reused)
| Area | Line | Source |
|---|---|---|
| Frames (client) | `perf frames p50 p95 worst long (per min) memMb errors uiErrors firstError`, one per minute | NEW: client sampler to the one remote `QaDiagReport` |
| Frames (server) | `server_perf players frames p50 p95 worst`, one per minute | NEW |
| Saving | `save ok seconds [SLOW]` (only failed or slow saves) and summary `saves= failed= slow= avg max` | NEW hook `OnSave`. Failed saves also already fire the existing `SaveFailed` analytics event: not duplicated |
| Rejoin | `join viaTeleport=` then `load ok attempts seconds`; a rejoin is a second join/load pair | NEW hooks `OnLoad` + PlayerAdded |
| Travel | `travel phase=start/arrive/fail route=from>to`, `teleport_failed result=` (TeleportInitFailed), summary notes `LEFT-DURING-TRAVEL` | NEW hook `OnTravel`. Launch and Fly analytics events already exist: not duplicated |
| Progression | `milestone name=` | NEW hook `OnMilestone`; the funnel `Milestone` event already exists in Analytics (QA prints it as `analytics [QA, not sent]`) |
| Catches | `catch_attempt tier=`, `catch_result outcome= wins=/attempts`, summary rate and tier counts | NEW hooks. Analytics `Catch`, `CatchMiss`, `Flee` already exist: not duplicated |
| UI / client errors | `clientErrors`, `uiErrors` (an error trace naming UI, Screen or Panel), first message in `perf` | NEW (ScriptContext.Error) |
| Unexpected disconnect | summary `reason=left` with `LEFT-DURING-TRAVEL`, last perf, saves; `server_closing` summaries on shutdown | NEW |

Event lines are capped at 40 a minute per player; summaries and load/travel lines are not. The server clamps every client number, drops reports closer than 20 s and rate limits the remote; client data is used for the log only.

## Sample log
```
[QA] diagnostics on (Studio or QA build): filter the log on [QA]
[QA] join t=0s user=Tester(123) world=1 viaTeleport=false players=1
[QA] load t=2s user=Tester(123) world=1 ok=true attempts=1 seconds=1.84
[QA] milestone t=40s user=Tester(123) world=1 name=Interact
[QA] catch_attempt t=61s user=Tester(123) world=1 tier=Common attempts=1
[QA] catch_result t=66s user=Tester(123) world=1 outcome=caught wins=1/1
[QA] perf t=60s user=Tester(123) world=1 frames=3510 p50=16.7ms p95=22.1ms worst=180ms long=4 (4.0/min) memMb=612 errors=0 uiErrors=0
[QA] server_perf players=1 frames=3600 p50=16.7ms p95=17.0ms worst=40ms
[QA] travel t=300s user=Tester(123) world=1 phase=start route=1>2
[QA] summary t=312s user=Tester(123) world=1 reason=left seconds=312 viaTeleport=false
[QA] summary t=312s user=Tester(123) world=1 load ok=true attempts=1 seconds=1.84
[QA] summary t=312s user=Tester(123) world=1 saves=6 failed=0 slow=0 avg=0.41s max=0.90s
[QA] summary t=312s user=Tester(123) world=1 travel start=1 teleportFails=0 LEFT-DURING-TRAVEL=1>2
[QA] summary t=312s user=Tester(123) world=1 catch attempts=1 caught=1 rate=100% tiers[Common=1] results[caught=1]
[QA] summary t=312s user=Tester(123) world=1 milestones[Interact=1]
[QA] summary t=312s user=Tester(123) world=1 perf reports=5 frames=17400 p50=16.8ms p95max=24.0ms worst=180ms long=9 (1.8/min) memMax=640MB clientErrors=0 uiErrors=0
```

## Wiring (coordinator)
The server service is picked up by name from `Services/` (no ORDER edit). Hooks and the client start are listed in the Round 17 hand-off; every call is guarded by `QaDiagnostics` being a no-op outside QA/Studio.

Wired 2026-12-24: client start in `src/client/init.client.luau` (after `PerfProbe.Start()`); `OnCatchAttempt` and `OnCatchResult` in `Services/Catching.luau`; `OnMilestone` in `Analytics.Milestone`; `OnTravel` in `Services/Launch.luau` (launch and fly); `OnSave` and `OnLoad` in `Services/PlayerData.luau`. Seen printing in Studio: join, milestone, catch_attempt, catch_result, perf, server_perf. Not yet seen (need a real server): save, load after a teleport, travel, disconnect summary.
