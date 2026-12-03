--!strict
-- Shared/StationNames: a world with its own station skins (data/StationSkins, Neon Nexus) names them by variant; every other
-- world and job keeps the job id, and every variant's three strings exist.
local Shared = game:GetService("ReplicatedStorage").Shared
local StationNames = require(Shared.StationNames)
local StationSkins = require(Shared.data.StationSkins)
local Strings = require(Shared.strings.en)

describe("StationNames.Variant", function()
	it("keeps the job id in the worlds without skins and for jobs the skin does not list", function()
		for _, worldId in ipairs({ 0, 1, 2 }) do
			expect(StationNames.Variant(worldId, "Gather")).toEqual("Gather")
		end
		expect(StationNames.Variant(3, "Tinker")).toEqual("Tinker")
	end)
	it("gives world 3 its own variants, each with a name, a short name and a hint", function()
		for job, skin in pairs(StationSkins[3]) do
			expect(StationNames.Variant(3, job)).toEqual(skin.variant)
			for _, prefix in ipairs({ "STATION_", "STATION_SHORT_", "STATION_HINT_" }) do
				expect(type((Strings :: any)[prefix .. skin.variant])).toEqual("string")
			end
			expect(#skin.boxes >= 4).toEqual(true)
		end
	end)
end)

return {}
