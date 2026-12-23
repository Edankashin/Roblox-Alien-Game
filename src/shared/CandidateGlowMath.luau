--!strict
-- ReplicatedStorage.Shared.CandidateGlowMath: the pure rules of World/CandidateGlow (data/CandidateModels Glow): which glow lights may be on.

local CandidateGlowMath = {}

-- `distances[i]` is candidate i's distance from the camera (math.huge when it has no light to show). Returns a parallel list of booleans:
-- true for the nearest `maxCount` candidates that are within `maxDistance`.
function CandidateGlowMath.PickLights(distances: { number }, maxCount: number, maxDistance: number): { boolean }
	local order: { number } = {}
	for i, d in ipairs(distances) do
		if d <= maxDistance then
			table.insert(order, i)
		end
	end
	table.sort(order, function(a, b)
		return distances[a] < distances[b]
	end)
	local picked: { boolean } = {}
	for i = 1, #distances do
		picked[i] = false
	end
	for rank = 1, math.min(maxCount, #order) do
		picked[order[rank]] = true
	end
	return picked
end

-- The studs-to-clone factor: how much bigger or smaller the clone is than the height-3 reference the offsets were written for.
function CandidateGlowMath.Factor(height: number, refHeight: number): number
	return height / math.max(refHeight, 0.001)
end

return CandidateGlowMath
