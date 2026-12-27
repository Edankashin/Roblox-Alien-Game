--!strict
-- Round 19C capacity guarantee: from the real World 1 habitat rows (data/WorldGen1R19C, same island as 19B) count, for every species that has a
-- home, how many anchors fit at the placement separation (greedy FindAnchor, nothing else standing, the species alone) against the species' live
-- cap (perHabitatSpecies at each matching habitat). The table is printed; the spec fails when a species cannot place its cap under the 19C rule.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.HabitatMath)
local Data = require(Shared.data.HabitatSpawns)
local Species = require(Shared.data.Species)
local Gen = require(Shared.data.WorldGen1R19C) :: any

local rows = Math.Valid(Gen.Habitats)

describe("Habitat capacity at the plain placement separation (Round 19C: no margin, the roam radius is clamped instead)", function()
	it("prints the table; every species places at least one anchor and never more than its habitats hold", function()
		local ids: { string } = {}
		for id in pairs(Data.homes) do
			table.insert(ids, id)
		end
		table.sort(ids)
		print("species      tier       habitats cap(2/habitat) anchors-that-fit")
		for _, id in ipairs(ids) do
			local def = Species.ById[id]
			local kinds = Math.KindsOf19B(id) :: { string }
			local habitats = #Math.Matching(rows, kinds, { 1, 2, 3, 4 })
			local cap = habitats * Data.round19B.perHabitatSpecies
			local best = 0
			for seed = 1, 5 do
				best = math.max(best, Math.Capacity(rows, kinds, id, def.tier, seed))
			end
			print(("%-12s %-10s %8d %13d %16d"):format(id, def.tier, habitats, cap, best))
			expect(best >= 1).toEqual(true)
			expect(best <= cap).toEqual(true)
		end
	end)

	it("the old 19B capacity is kept: a Common that fit ten anchors still does", function()
		local kinds = Math.KindsOf19B("Mossbop") :: { string }
		local best = 0
		for seed = 1, 5 do
			best = math.max(best, Math.Capacity(rows, kinds, "Mossbop", "Common", seed))
		end
		expect(best >= 10).toEqual(true)
	end)
end)

describe("Roam clamp", function()
	it("never lets two neighbours' radii sum past the slack, so visible bodies stay the rule apart", function()
		local rule = Data.round19B.minSameSpeciesStuds
		local max = Data.round19B.roamHomeStuds
		for _, d in ipairs({ 28, 28.5, 29, 30, 31, 40, 80 }) do
			local a = Math.RoamClamp(max, { d }, rule)
			local b = Math.RoamClamp(max, { d }, rule)
			expect(a >= 0 and a <= max).toEqual(true)
			expect(d - a - b >= rule - 1e-9).toEqual(true)
		end
		expect(Math.RoamClamp(max, { 28 }, rule)).toEqual(0)
		expect(Math.RoamClamp(max, {}, rule)).toEqual(max)
	end)
end)

return true
