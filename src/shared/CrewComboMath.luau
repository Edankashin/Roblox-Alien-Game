--!strict
-- Shared.CrewComboMath: the pure maths of the Crew Combo (data/CrewCombo). No state: the server keeps the count in the profile.
local CrewComboMath = {}

-- The count after one more genuine catch and whether that catch pays. `count` is the saved count (nil, negative, fractional or
-- NaN reads as 0); the result is always a whole number from 0 to every - 1.
function CrewComboMath.Step(count: number?, every: number): (number, boolean)
	local n = if count ~= nil and count == count and count > 0 then math.floor(count) else 0
	if every < 1 then
		return 0, false
	end
	n = (n % every) + 1
	if n >= every then
		return 0, true
	end
	return n, false
end

-- One payout: `seconds` of the crew's baseline rate, whole Scrap, at least `minScrap` and at most `maxScrap`.
function CrewComboMath.Payout(crewRate: number, seconds: number, minScrap: number, maxScrap: number): number
	local rate = if crewRate == crewRate and crewRate > 0 and crewRate < math.huge then crewRate else 0
	local pay = math.floor(rate * math.max(seconds, 0))
	return math.max(0, math.min(math.max(pay, math.floor(minScrap)), math.floor(maxScrap)))
end

return CrewComboMath
