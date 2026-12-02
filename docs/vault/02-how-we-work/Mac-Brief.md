---
tags: [how-we-work, mac]
aliases: [Mac brief]
up: "[[How-We-Work]]"
---
# Mac brief, 2026-12-02: what the Mac session does, and what it leaves to the cloud

Ethan's request of 2026-12-02 (leave the game at the worst moments and fix what is lost; four fake players; the emulator pass on every menu at every phone size; the store thumbnails; models rebuilt from reference photos part by part with three checkers; the new aliens and worlds) is split by who can do it. The Mac owns only what needs Studio, the Open Cloud key or Ethan's apps. Read [[Fake-Player-QA]] and [[Redesign-Review]] first.

## Rules
- Spend nothing: no purchases, no paid generator keys, no subscriptions, no Robux. If a step needs money, stop and tell Ethan.
- Never print or write the Open Cloud key. Never write Claude settings or permission rules. One Studio window; never force-quit Studio.
- `git pull` before each step, push after. Log under your own heading in `08-log/<date>.md`. Claim a [[Board]] row before work.

## The Mac's jobs, in order
1. **[[Overnight]] job 83, the real-client QA** (the half the cloud cannot run):
   - Studio's multi-client test, `Config.UseDataStoreInStudio = true` (revert after), API access on.
   - Leave (close the client) at each worst moment and rejoin: mid capture bar, after a Legendary's round 2, during a reveal, one second after a quest, gift and playtime claim, during the 5.5 s launch delay, right after the Warden catch. Log what was kept against what [[Fake-Player-QA]] says the code now does (the lure comes back, the horn sounds again at once, one Warden and one Core).
   - Stop the server with two players mid-action.
   - **The emulator pass**: every panel and screen at iPhone SE, a mid Android phone, iPhone 14 Pro Max and iPad. Find overlapping text, cut-off UI and taps under 44 px; fix in code (Scale, the theme module, the [[UI-Playbook]] in the same commit), `screen_capture` to `media/studio/<date>/qa-<panel>-<size>.png`, and repeat until every screen passes on every size.
   - Push after each fix. Run `./tools/analyze.sh`, `./tools/test.sh`, `./tools/lint.sh` before each push.
2. **The publish**, only after job 83 passes ("before we go live"): `python3 -I tools/publish.py --dry-run`, then ask Ethan in one line before `--apply`. Log the version numbers.
3. **Job 84 (photo-to-3D) stays blocked**: no generator is set up, and buying one is Ethan's call. Do not try other paid or trial generators. If Ethan turns a provider on himself, run job 84 as written.

## Leave to the cloud (do not start these on the Mac; they collide)
The alien rebuild (`tools/voxel/`, `media/models-v2/`), the new aliens' data, the world redesign audit and pilots, the thumbnails, and the fixes the fake players found that wait on Ethan's calls.
