--!strict
-- The blocky sky (Shared/SkyMath, data/Skies): the clock's night share and the data rows World.SkyDome draws from.
local Shared = game:GetService("ReplicatedStorage").Shared
local SkyMath = require(Shared.SkyMath)
local Skies = require(Shared.data.Skies)
local Worlds = require(Shared.data.Worlds)

describe("SkyMath.Night", function()
	it("is full at midnight, none at noon and half way through the dusk", function()
		local dawn, dusk = Skies.Build.Dawn, Skies.Build.Dusk
		expect(SkyMath.Night(0, dawn, dusk)).toEqual(1)
		expect(SkyMath.Night(23.9, dawn, dusk)).toEqual(1)
		expect(SkyMath.Night(12, dawn, dusk)).toEqual(0)
		expect(SkyMath.Night((dusk[1] + dusk[2]) / 2, dawn, dusk)).toEqual(0.5)
	end)
end)

describe("data/Skies", function()
	it("gives each sky at least two colours, matching night lists, and colours for its stars", function()
		for id, sky in pairs(Skies.Worlds) do
			expect(Worlds[id] ~= nil).toEqual(true)
			expect(#sky.day >= 2).toEqual(true)
			if sky.night then
				expect(#sky.night).toEqual(#sky.day)
			end
			expect(sky.stars == 0 or #sky.starColors > 0).toEqual(true)
		end
	end)
end)

return {}
