--!strict
-- Shared.ActiveBonusMath: the catch bonus, the boost window, refresh without stacking, and the per-tick factor.
local Shared = game:GetService("ReplicatedStorage").Shared
local M = require(Shared.ActiveBonusMath)
local Data = require(Shared.data.ActiveBonus)

local function eq(a: number, b: number, label: string)
	assert(math.abs(a - b) < 1e-9, label .. ": " .. tostring(a) .. " ~= " .. tostring(b))
end

assert(Data.CatchPaysCrewSeconds == 8 and Data.BoostMultiplier == 1.25 and Data.BoostSeconds == 90, "round 12 combo numbers")

-- Catch bonus: 8 s of a 10/s crew is 80; fractions floor; no crew or a bad rate pays nothing.
eq(M.CatchBonus(10, 8), 80, "bonus")
eq(M.CatchBonus(1.3, 8), 10, "floor")
eq(M.CatchBonus(0, 8), 0, "no crew")
eq(M.CatchBonus(-5, 8), 0, "negative")
eq(M.CatchBonus(0 / 0, 8), 0, "nan")

-- Window: on strictly before the end time.
assert(not M.IsActive(nil, 100), "nil is off")
assert(M.IsActive(190, 100), "on")
assert(M.IsActive(190, 189.99), "on to the end")
assert(not M.IsActive(190, 190), "off at the end")
eq(M.Multiplier(190, 100, 1.25), 1.25, "boosted")
eq(M.Multiplier(190, 200, 1.25), 1, "expired")
eq(M.Multiplier(nil, 0, 1.25), 1, "never")

-- A catch during a boost refreshes to a full window: it does not stack.
local first = M.Refresh(100, 90)
eq(first, 190, "first")
local second = M.Refresh(150, 90)
eq(second, 240, "refresh is now + 90, not 190 + 90")
eq(M.Remaining(second, 150), 90, "full window")
eq(M.Remaining(second, 300), 0, "expired remaining")
eq(M.Remaining(nil, 5), 0, "none remaining")

-- Tick factor: wholly inside, wholly outside, and straddling the end.
eq(M.TickFactor(190, 110, 10, 1.25), 1.25, "inside")
eq(M.TickFactor(190, 210, 10, 1.25), 1, "outside")
eq(M.TickFactor(190, 195, 10, 1.25), 1.125, "half boosted")
eq(M.TickFactor(nil, 195, 10, 1.25), 1, "no boost")
eq(M.TickFactor(190, 195, 0, 1.25), 1, "zero dt")

return true
