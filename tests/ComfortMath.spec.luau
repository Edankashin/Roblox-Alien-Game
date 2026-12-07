--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.ComfortMath)
local Settings = require(Shared.data.Settings)

describe("ComfortMath", function()
	local floor = Settings.Comfort.MeaningfulMinParticles
	it("Full leaves counts and rates alone", function()
		expect(Math.ParticleCount(12, 1, false, floor)).toEqual(12)
		expect(Math.ParticleRate(30, 1)).toEqual(30)
	end)
	it("levels map to the data multipliers", function()
		local def = Settings.ById.Particles
		assert(def and def.levels, "Particles row")
		expect(def.levels[1]).toEqual(1)
		assert(def.levels[2] < def.levels[1] and def.levels[3] < def.levels[2], "descending")
		expect(def.default).toEqual(0)
		expect(Math.ParticleCount(10, def.levels[2], false, floor)).toEqual(5)
		expect(Math.ParticleRate(10, def.levels[2])).toEqual(5)
	end)
	it("Minimal never returns 0 for a meaningful effect", function()
		local minimal = (Settings.ById.Particles.levels :: { number })[3]
		for count = 1, 40 do
			assert(Math.ParticleCount(count, minimal, true, floor) >= 1, "meaningful keeps one")
		end
		expect(Math.ParticleCount(1, minimal, true, floor)).toEqual(1)
	end)
	it("a decorative effect may scale to 0 and 0 stays 0", function()
		expect(Math.ParticleCount(1, 0.2, false, floor)).toEqual(0)
		expect(Math.ParticleCount(0, 1, true, floor)).toEqual(0)
		expect(Math.ParticleRate(0, 1)).toEqual(0)
	end)
	it("the new settings exist with their defaults", function()
		expect(Settings.ById.Flashes.default).toEqual(1)
		expect(Settings.ById.ScreenShake.default).toEqual(1)
		expect(Settings.ById.SkipCinematics.default).toEqual(0)
	end)
end)
return true
