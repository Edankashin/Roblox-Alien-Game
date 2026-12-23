--!strict
-- Shared/CandidateGlowMath: the cap on glow lights.
local Math = require(game:GetService("ReplicatedStorage").Shared.CandidateGlowMath)

describe("CandidateGlowMath", function()
	it("keeps the nearest lights within range and no more than the cap", function()
		local picked = Math.PickLights({ 30, 5, 90, 12, math.huge }, 2, 60)
		expect(picked[1]).toEqual(false)
		expect(picked[2]).toEqual(true)
		expect(picked[3]).toEqual(false)
		expect(picked[4]).toEqual(true)
		expect(picked[5]).toEqual(false)
	end)
	it("lights everything in range when under the cap", function()
		local picked = Math.PickLights({ 1, 2 }, 8, 60)
		expect(picked[1] and picked[2]).toEqual(true)
	end)
	it("scales offsets with the clone", function()
		expect(Math.Factor(6, 3)).toEqual(2)
		expect(Math.Factor(3, 3)).toEqual(1)
	end)
end)

return {}
