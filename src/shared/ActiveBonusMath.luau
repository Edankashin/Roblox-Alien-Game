--!strict
-- Shared.ActiveBonusMath: the pure maths of the active-play bonus (data/ActiveBonus). The server pays with it and the HUD counts
-- down with it; no state lives here. `boostUntil` is a server time (nil or in the past = no boost).
local ActiveBonusMath = {}

-- Bonus Scrap for one catch: `seconds` of the crew's income, whole Scrap, never negative.
function ActiveBonusMath.CatchBonus(crewRate: number, seconds: number): number
	if crewRate ~= crewRate or crewRate <= 0 or seconds <= 0 then
		return 0
	end
	return math.floor(crewRate * seconds)
end

-- Whether the boost is on at time `now`.
function ActiveBonusMath.IsActive(boostUntil: number?, now: number): boolean
	return boostUntil ~= nil and now < boostUntil
end

-- The crew income factor at `now`: `multiplier` while the boost is on, 1 otherwise.
function ActiveBonusMath.Multiplier(boostUntil: number?, now: number, multiplier: number): number
	if ActiveBonusMath.IsActive(boostUntil, now) then
		return multiplier
	end
	return 1
end

-- The new end time after a catch at `now`: a full `seconds` from now, whatever was left (a refresh, never a stack).
function ActiveBonusMath.Refresh(now: number, seconds: number): number
	return now + seconds
end

-- Seconds left at `now`, 0 when off.
function ActiveBonusMath.Remaining(boostUntil: number?, now: number): number
	if boostUntil == nil then
		return 0
	end
	return math.max(0, boostUntil - now)
end

-- The factor to pay for an income tick that ran from `now - dt` to `now`: the boosted share of the tick pays `multiplier`, the rest 1,
-- so a boost that ends (or a catch that starts one) mid-tick is not rounded to a whole tick.
function ActiveBonusMath.TickFactor(boostUntil: number?, now: number, dt: number, multiplier: number): number
	if boostUntil == nil or dt <= 0 then
		return 1
	end
	local boosted = math.clamp(boostUntil - (now - dt), 0, dt)
	return 1 + (multiplier - 1) * boosted / dt
end

return ActiveBonusMath
