--!strict
-- Round 19C discovery clues: which clue a species leaves, the distance band, the cap, the trail (Shared/DiscoveryCluesMath over data/DiscoveryClues).
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.DiscoveryCluesMath)
local Data = require(Shared.data.DiscoveryClues)
local Behavior = require(Shared.data.Behavior)
local Habitat = require(Shared.data.HabitatSpawns)
local Species = require(Shared.data.Species)

describe("DiscoveryClues", function()
	it("only Uncommon and rarer leave clues", function()
		expect(Math.Eligible("Common", Data)).toEqual(false)
		expect(Math.Eligible("Uncommon", Data)).toEqual(true)
		expect(Math.Eligible("Rare", Data)).toEqual(true)
	end)

	it("maps species to footprints, vegetation, ripples and feathers", function()
		expect(Math.KindFor("Zapfinch", "grove", "hop", Data)).toEqual("feathers")
		expect(Math.KindFor("Lanternewt", "stream", "walk", Data)).toEqual("ripples")
		expect(Math.KindFor("Rocklobber", "stream", "scuttle", Data)).toEqual("ripples")
		expect(Math.KindFor("Rocklobber", "cave", "scuttle", Data)).toEqual("footprints")
		expect(Math.KindFor("Sparkfox", "den", "trot", Data)).toEqual("footprints")
		expect(Math.KindFor("Glimmo", "grove", "hover", Data)).toEqual("vegetation")
		expect(Math.KindFor("Unknown", nil, nil, Data)).toEqual(Data.Fallback)
	end)

	it("every species that lives in World 1 habitats gets a known clue kind", function()
		local known = { footprints = true, vegetation = true, ripples = true, feathers = true }
		for id, kinds in pairs(Habitat.homes) do
			local loco = (Behavior.locomotion :: any)[id]
			for _, habitatKind in ipairs(kinds) do
				expect(known[Math.KindFor(id, habitatKind, loco, Data)]).toEqual(true)
			end
			expect(Species.ById[id] ~= nil).toEqual(true)
		end
	end)

	it("the band is invisible far away, rises, holds, then fades as the player arrives", function()
		local b = Data.Band
		expect(Math.Alpha(b.ShowFrom + 1, b)).toEqual(0)
		expect(Math.Alpha((b.ShowFrom + b.FullBy) / 2, b) > 0).toEqual(true)
		expect(Math.Alpha((b.ShowFrom + b.FullBy) / 2, b) < 1).toEqual(true)
		expect(Math.Alpha(60, b)).toEqual(1)
		expect(Math.Alpha((b.FadeFrom + b.GoneBy) / 2, b) > 0).toEqual(true)
		expect(Math.Alpha((b.FadeFrom + b.GoneBy) / 2, b) < 1).toEqual(true)
		expect(Math.Alpha(b.GoneBy, b)).toEqual(0)
		expect(Math.Alpha(2, b)).toEqual(0)
	end)

	it("draws at most the cap, nearest first, and none out of the band", function()
		local list = {}
		for i = 1, 9 do
			table.insert(list, { id = "s" .. i, distance = 20 + i * 10 })
		end
		table.insert(list, { id = "far", distance = 500 })
		table.insert(list, { id = "here", distance = 3 })
		local picked = Math.Select(list, Data.Band, Data.MaxActive)
		expect(#picked).toEqual(Data.MaxActive)
		expect(picked[1]).toEqual("s1")
		for _, id in ipairs(picked) do
			expect(id ~= "far" and id ~= "here").toEqual(true)
		end
	end)

	it("the part budget covers the cap for every kind", function()
		local per = math.max(Data.Footprints.Count, Data.Vegetation.Tufts * Data.Vegetation.Blades, Data.Ripples.Rings, Data.Feathers.Count)
		expect(per * Data.MaxActive <= Data.PoolParts).toEqual(true)
	end)

	it("a trail leads toward the alien, ends short of it, and is stable", function()
		local f = Data.Footprints
		local a = Math.Trail(0, 0, 40, 0, f.Count, f.SpacingStuds, f.TrailEndShort, f.SideStuds, f.JitterStuds, "abc")
		local b = Math.Trail(0, 0, 40, 0, f.Count, f.SpacingStuds, f.TrailEndShort, f.SideStuds, f.JitterStuds, "abc")
		expect(#a).toEqual(f.Count)
		for i, p in ipairs(a) do
			expect(p.x).toEqual(b[i].x)
			expect(p.x <= 40 - f.TrailEndShort + 1e-6).toEqual(true)
			expect(p.x >= 0).toEqual(true)
		end
		expect(a[#a].x > a[1].x).toEqual(true)
		expect(#Math.Trail(5, 5, 5, 5, 3, 2, 1, 0.5, 0.1, "x")).toEqual(0)
	end)
end)

return true
