--!strict
-- ReplicatedStorage.Shared.CrewWorkMath: the pure decisions of the crew's first-work sequence and its Scrap pops (data/CrewWork; headless-tested).
-- Phase: what an alien newly seated at a station is doing `elapsed` seconds after it was assigned, and how far it still is from its slot
-- (1 at the arrival point, 0 at the slot). Pops: Add folds one real income amount in and answers the amount to show now, or nil.

local Data = require(script.Parent.data.CrewWork)

local CrewWorkMath = {}

export type Phase = "Cheer" | "Walk" | "Nod" | "Done"

local function ease(x: number): number
	local t = math.clamp(x, 0, 1)
	return t * t * (3 - 2 * t)
end

function CrewWorkMath.IntroSeconds(): number
	return Data.Intro.CheerSeconds + Data.Intro.WalkSeconds + Data.Intro.NodSeconds
end

-- The phase and the remaining distance share (1 to 0) at `elapsed` seconds.
function CrewWorkMath.Phase(elapsed: number): (Phase, number)
	local intro = Data.Intro
	if elapsed < intro.CheerSeconds then
		return "Cheer", 1
	end
	local walked = elapsed - intro.CheerSeconds
	if walked < intro.WalkSeconds then
		return "Walk", 1 - ease(walked / intro.WalkSeconds)
	end
	if walked < intro.WalkSeconds + intro.NodSeconds then
		return "Nod", 0
	end
	return "Done", 0
end

export type PopState = { shownAt: number?, pending: number }

function CrewWorkMath.NewPops(): PopState
	return { shownAt = nil, pending = 0 }
end

-- Adds `amount` Scrap the server paid for crew work at `now`. Returns the total to show as a pop now (the first event at once, then
-- at most one per EverySeconds, carrying what arrived in between), or nil to keep waiting. Non-positive or non-finite amounts add nothing.
function CrewWorkMath.Add(state: PopState, amount: number, now: number): number?
	if amount == amount and amount > 0 and amount < math.huge then
		state.pending += amount
	end
	if state.pending <= 0 then
		return nil
	end
	local last = state.shownAt
	local wait = if last == nil then Data.Pop.FirstSeconds else Data.Pop.EverySeconds
	if last ~= nil and now - last < wait then
		return nil
	end
	local show = state.pending
	state.pending = 0
	state.shownAt = now
	return show
end

return CrewWorkMath
