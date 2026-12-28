--!strict
-- ReplicatedStorage.Shared.GroundFade: which ground parts change colour this frame while the ground eases to or from its night tint (pure, tested).
-- One TweenService tween per ground part stalled the client for 1.6 s at every dusk and dawn once Round 19C tagged 12,550 parts (R-ASK-037:
-- plain colour writes of all of them cost 69 ms, starting the tweens 1,535 ms). So one fade walks the list instead: `passes` times over the
-- parts in `seconds`, each pass one step nearer the goal, never more than `maxPerFrame` writes in a frame.
local GroundFade = {}

-- How many writes should be done in all once `elapsed` seconds have passed, given `done` so far: on schedule, but at most `maxPerFrame` more.
function GroundFade.Target(done: number, elapsed: number, seconds: number, passes: number, count: number, maxPerFrame: number): number
	local total = passes * count
	local share = if seconds > 0 then math.clamp(elapsed / seconds, 0, 1) else 1
	return math.min(total, done + maxPerFrame, math.max(done, math.ceil(total * share)))
end

-- The part a write belongs to (1..count) and how far along its colour goes (the last pass is exactly 1).
function GroundFade.Write(index: number, passes: number, count: number): (number, number)
	local pass = (index - 1) // count + 1
	return (index - 1) % count + 1, pass / passes
end

return GroundFade
