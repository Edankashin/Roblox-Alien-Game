--!strict
-- Shared.CrewComboMath: the count never expires or skips, every third catch pays once, and the payout is floored and capped.
local Shared = game:GetService("ReplicatedStorage").Shared
local M = require(Shared.CrewComboMath)
local Data = require(Shared.data.CrewCombo)

assert(Data.Every == 3 and Data.CrewSeconds == 30, "round 17 combo numbers")
assert(Data.Enabled == false, "off without the EconTrial flag (headless specs see the defaults)")

-- Nine catches: exactly three payouts, on the 3rd, 6th and 9th.
local count: number? = nil
local pays = {}
for i = 1, 9 do
	local nextCount, paid = M.Step(count, 3)
	count = nextCount
	if paid then
		table.insert(pays, i)
	end
	assert(nextCount >= 0 and nextCount <= 2, "count stays in range")
end
assert(#pays == 3 and pays[1] == 3 and pays[2] == 6 and pays[3] == 9, "pays on every third catch")

-- A saved count carries over (no expiry): 2 saved, the next catch pays.
do
	local c, paid = M.Step(2, 3)
	assert(paid and c == 0, "the saved count continues")
end
-- Bad saved values read as 0; an out-of-range one wraps rather than paying twice.
do
	local c, paid = M.Step(-4, 3)
	assert(c == 1 and not paid, "negative reads as 0")
	c, paid = M.Step(0 / 0, 3)
	assert(c == 1 and not paid, "NaN reads as 0")
	c, paid = M.Step(7, 3)
	assert(c == 2 and not paid, "7 wraps to 1, then 2")
	c, paid = M.Step(1, 0)
	assert(c == 0 and not paid, "every below 1 never pays")
end

assert(M.Payout(8, 30, 10, 2000) == 240, "30 s of 8 a second")
assert(M.Payout(2.6, 30, 10, 2000) == 78, "floored")
assert(M.Payout(0, 30, 10, 2000) == 10, "no crew still pays the minimum")
assert(M.Payout(500, 30, 10, 2000) == 2000, "capped")
assert(M.Payout(0 / 0, 30, 10, 2000) == 10, "NaN rate")
assert(M.Payout(math.huge, 30, 10, 2000) == 10, "infinite rate is not trusted")
assert(M.Payout(8, -5, 10, 2000) == 10, "negative seconds")

return true
