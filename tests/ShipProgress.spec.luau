--!strict
-- data/ShipProgress with FieldPolicy.ShipFraction: Neon Nexus reads 60% after four modules, 75% after City Grid, 100% with the engine.
local Shared = game:GetService("ReplicatedStorage").Shared
local FieldPolicy = require(Shared.FieldPolicy)
local ShipProgress = require(Shared.data.ShipProgress)
local Economy = require(Shared.Economy)

describe("ShipProgress", function()
	local weights = (ShipProgress.Weights :: { [number]: { number } })[3]
	local total = #Economy.moduleDefs(3)

	it("Neon Nexus has six steps and the weights match them", function()
		expect(total).toEqual(6)
		expect(#weights).toEqual(6)
	end)

	it("reads 0, 60, 75 and 100 percent at the milestones, rising each step", function()
		expect(FieldPolicy.ShipFraction(0, total, weights)).toEqual(0)
		expect(FieldPolicy.ShipFraction(4, total, weights)).toBeClose(0.6, 1e-9)
		expect(FieldPolicy.ShipFraction(5, total, weights)).toBeClose(0.75, 1e-9)
		expect(FieldPolicy.ShipFraction(6, total, weights)).toEqual(1)
		local last = 0
		for n = 1, total do
			local f = FieldPolicy.ShipFraction(n, total, weights)
			expect(f > last).toEqual(true)
			last = f
		end
	end)

	it("a world without weights shows a plain share, and the timeout is a short positive time", function()
		expect(FieldPolicy.ShipFraction(2, 5, nil)).toBeClose(0.4, 1e-9)
		expect(ShipProgress.RequestTimeoutSeconds > 0 and ShipProgress.RequestTimeoutSeconds <= 10).toEqual(true)
	end)
end)

return true
