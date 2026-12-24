# Measurement plan (Round 16)

Everything here is server-side `AnalyticsService` through `src/server/Services/Analytics.luau`; names live in `src/shared/data/Analytics.luau`. Nothing is sent to any other service: the module calls only `AnalyticsService` (no `HttpService`, no webhook). Pure logic is in `src/shared/AnalyticsMath.luau` with `tests/AnalyticsMath.spec.luau`.

## QA builds and Studio
`AnalyticsMath.Mode` decides, per event: `off` (Config.AnalyticsEnabled false), `qa` (Workspace attribute `QaBuild` true and the universe is not production), `print` (Studio, Config.AnalyticsInStudio false), `send`. A QA build never sends, in Studio or live: lines print as `analytics [QA, not sent]: ...`. Studio prints lines without sending by default. A QA build published over production by mistake counts as production (same rule as `Place.IsQaUniverse`). QA places are also a separate private universe, so there are two layers.

## Measure by measure
Funnel step numbers: the onboarding funnel `Onboarding` step N = tutorial step N reached, named by its id: 1 `T2` (Catch a Moop shown), 2 `T1` (first Moop caught), 3 `T3` (3 plates collected), 4 `T4` (Hull Frame started), 5 `T5` (Puffpuff caught), 6 `T6` (3 catches), 7 `T7` (Hull Frame finished), 8 `Done` (Forest reached: tutorial complete). Roblox counts each user once per step, so it is once-per-player with no saved flag. The session funnel `Session` (new, per session) steps: 1 Join, 2 Interact, 3 CatchAttempt, 4 Catch, 5 Assign, 6 ModulePaid.

| Measure | How | Status |
|---|---|---|
| First interaction | `Session` funnel step 2 `Interact` and event `Milestone step=Interact` (value = seconds since join): the server sees the character walk 6 studs (data `Interact.MoveStuds`), polled every 2 s | NEW, self-contained, once per session (a per-player-ever flag would need a saved field) |
| First catch attempt | `Session` step 3 `CatchAttempt` + `Milestone step=CatchAttempt`, fired when the server accepts an encounter | NEW, needs patch 1 |
| First successful catch | Already: `Onboarding` step 2 (once per user), `FirstCatchSeconds` (once ever, from `profile.stats.catches == 1`). New: `Session` step 4 `Catch` | needs patch 2 for the session step |
| First alien assignment | `Session` step 5 `Assign` + `Milestone step=Assign`, when an alien is seated on a station | NEW, needs patch 3 (a catch auto-seats, so it follows the catch within a second for most players) |
| First ship repair | Paid: `Session` step 6 `ModulePaid` + `Economy Sink Module` events (already). Completed: `ModuleComplete` (moduleId, worldId), `FirstModuleSeconds` (once ever), `Onboarding` step 7 | paid step needs patch 4 |
| Tutorial completion | `Onboarding` step 8 `Done` (already). Skipped: `TutorialSkipped` | exists |
| Session duration | `SessionSeconds` event on leave (already); built-in Creator Hub Engagement chart (average session time) | exists |
| World progression | `Launch` (from, to), `Fly` (from, to), `ModuleComplete` worldId, `FirstShipSeconds` (World 1's last module) | exists |
| Return visits | NEW `SessionStart` event (value = whole days since last save, fields kind new/return, cohort D0/D1/D2_6/D7_13/D14), needs patch 5. Built-in: Creator Hub Analytics, Engagement, returning users | patch 5 |
| Day 1 and Day 7 retention | Built-in only: Creator Hub, Analytics, Retention (D1, D7). `SessionStart cohort=D1 / D7_13` is the in-game cross-check by counting those events | exists (built-in) |

## Audit: every event fired today
Funnel: `Onboarding` (Tutorial.reportFunnel). Custom events and where: `Catch`, `CatchMiss`, `Flee`, `SuspectTiming` (Catching), `SuspectMove` (MoveGuard), `FirstCatchSeconds`, `FirstModuleSeconds`, `FirstShipSeconds`, `ModuleComplete`, `Fuse` (Economy), `ShowerAttend` (Events), `PeddlerBuy`, `GiftClaim`, `Spin`, `PlaytimeGift`, `WardrobeBuy`, `MasteryStar`, `SetComplete`, `ShopBuy`, `ShopDuplicate`, `ShopPending`, `ShopPendingDelivered`, `SessionSeconds` (Analytics, on leave), `Launch`, `Fly`, `GroupReward`, `Referral`, `NotifyAsk`, `DailyQuest`, `Code`, `FriendsInServer`, `Party`, `CatchRush`, `Companion`, `Mount`, `MailClaim`, `Display`, `HomePlace`, `HomeRemove`, `SaveFailed`, `SaveLockRefused`, `Admin`, `Sighting`, `WeeklyFlip`, `SeasonStart`, `SeasonClaim`, `Rest`, `Visit`, `Wave`, `UiOpen` (client report, capped), `TutorialSkipped`. Economy: sources Catch, Codex, Income (60 s flush), Gift, Playtime, Spin, Offline, Outpost, Social, Rush, Habitat, Mail, Wave, Release, Overflow; sinks Module, Shop, Peddler, Heater (sku not in the data table), Outpost, Home, StorageBay, Wardrobe. Defined in data but never fired: none found. Gaps this round closes: first interaction, first attempt, first assignment, first part paid (as a funnel), return visits.

## Patches to files outside the analytics files (one line each)
1. `src/server/Services/Catching.luau`, right after `encounters[player.UserId] = encounter`: `Analytics.Milestone(player, AnalyticsData.Milestones.CatchAttempt)`
2. `src/server/Services/Economy.luau`, right after the `Analytics.Event(player, AnalyticsData.Events.Catch, ...)` line: `Analytics.Milestone(player, AnalyticsData.Milestones.Catch)`
3. `src/server/Services/Economy.luau`, in `seatAndPush`, after `pushCamp(player, profile)`: `local seated = profile.aliens[uid]; if seated and seated.station ~= nil then Analytics.Milestone(player, AnalyticsData.Milestones.Assign) end`
4. `src/server/Services/Economy.luau`, after the `Analytics.Economy(player, "Sink", paid, ... Sinks.Module)` line: `Analytics.Milestone(player, AnalyticsData.Milestones.ModulePaid)`
5. `src/server/Services/PlayerData.luau`, right after `profiles[player.UserId] = profile` and the left-early check (before the OnLoaded callbacks, so `lastSeen` is still the previous save): `Analytics.SessionStart(player, profile.firstSeen, profile.lastSeen)`

Without the patches nothing breaks: only `Join` and `Interact` fire.

## Once-per-player rules and limits
No saved field was added. `Onboarding` steps are once per user (Roblox). `Session` funnel steps and `Milestone` events are once per player per session in memory, so a returning player produces them again; count first sessions by joining with `SessionStart kind=new`, or read the funnel for the day-0 cohort. Custom event charts count every event, so use the funnel (not `Milestone`) for conversion rates.

## Dev instrumentation: reading events in Studio
Studio prints, it does not send (Config.AnalyticsInStudio false). Output lines, filter on `analytics`:
`[<WorkingTitle>] analytics: funnel Session step=3 CatchAttempt session=<userId>-<joinTime> (<name>)`
`[<WorkingTitle>] analytics: event Milestone value=42 step=CatchAttempt (<name>)`
`[<WorkingTitle>] analytics: event SessionStart value=0 cohort=D0 kind=new (<name>)`
`[<WorkingTitle>] analytics: funnel Onboarding step=2 T1 (<name>)`
Fields are sorted by name; the first three go to CustomField01..03 as `name=value`. A QA build prints `analytics [QA, not sent]:` instead. Startup line: `Analytics: Studio print mode` (or `QA build (print only, nothing sent)`).
