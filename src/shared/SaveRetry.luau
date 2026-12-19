--!strict
-- The timing rules of the save layer, pure (tests/SaveRetry.spec.luau): how long to wait between failed save attempts and
-- whether a save may wait for a fuller DataStore request budget. PlayerData supplies the numbers from Config.
local SaveRetry = {}

-- Pause before attempt number `attempt + 1` after `attempt` failed: base, 2x base, 4x base ... never above cap.
function SaveRetry.Backoff(attempt: number, base: number, cap: number): number
	local a = math.max(1, math.floor(attempt))
	return math.min(cap, base * 2 ^ (a - 1))
end

-- A save that nobody is waiting on (the autosave, SaveSoon) yields to the budget when fewer than `floor` requests are left;
-- an urgent save (a receipt, the leave save, a teleport) never does. A budget that could not be read (nil) does not defer.
function SaveRetry.ShouldDefer(budget: number?, floor: number, urgent: boolean): boolean
	if urgent or budget == nil then
		return false
	end
	return budget < floor
end

return SaveRetry
