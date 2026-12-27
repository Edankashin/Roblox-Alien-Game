--!strict
-- Round 19B (data/HabitatSpawns round19B): group size, same-species limits, fewest-first habitat choice, variety weighting, ring preference.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.HabitatMath)
local Data = require(Shared.data.HabitatSpawns)

local function seeded(seed: number): () -> number
	local state = seed
	return function(): number
		state = (state * 1103515245 + 12345) % 2147483648
		return state / 2147483648
	end
end

describe("group size", function()
	it("a Common is a single or a pair, by the data weights; other tiers alone", function()
		local singles, pairs_ = 0, 0
		for i = 0, 999 do
			local n = Math.GroupSize19B("Common", i / 1000)
			expect(n == 1 or n == 2).toEqual(true)
			if n == 1 then
				singles += 1
			else
				pairs_ += 1
			end
		end
		expect(singles).toEqual(700)
		expect(pairs_).toEqual(300)
		expect(Math.GroupSize19B("Rare", 0.5)).toEqual(1)
	end)
end)

describe("same-species limits", function()
	it("the habitat cap stops at the data value", function()
		expect(Math.SpeciesCapAllows(0)).toEqual(true)
		expect(Math.SpeciesCapAllows(Data.round19B.perHabitatSpecies - 1)).toEqual(true)
		expect(Math.SpeciesCapAllows(Data.round19B.perHabitatSpecies)).toEqual(false)
	end)
	it("a point too near the same species is refused, except the first of a pair", function()
		local same = { 0, 0 }
		expect(Math.SameSpeciesClear(10, 0, same, 18, nil, nil)).toEqual(false)
		expect(Math.SameSpeciesClear(20, 0, same, 18, nil, nil)).toEqual(true)
		expect(Math.SameSpeciesClear(10, 0, same, 18, 0, 0)).toEqual(true)
		expect(Math.SameSpeciesClear(10, 0, { 0, 0, 12, 0 }, 18, 0, 0)).toEqual(false)
	end)
end)

describe("mixed homes", function()
	it("secondary homes extend the kinds and keep the originals", function()
		local kinds = Math.KindsOf19B("Mossbop") :: { string }
		expect(table.find(kinds, "clover") ~= nil).toEqual(true)
		expect(table.find(kinds, "dandelion") ~= nil).toEqual(true)
		expect(#(Math.KindsOf("Mossbop") :: { string })).toEqual(1) -- the 19A table is unchanged
		expect(Math.KindsOf19B("Nobody")).toEqual(nil)
	end)
	it("Rare and better homes are not widened", function()
		for id, _ in pairs(Data.round19B.secondaryHomes) do
			expect(Data.homes[id] ~= nil).toEqual(true)
		end
		expect(Math.KindsOf19B("Thunderhog")).toEqual(Data.homes.Thunderhog)
	end)
end)

describe("habitat choice", function()
	it("fewest of the species first", function()
		local cands: { Math.Candidate } = { { ring = 1, count = 2 }, { ring = 1, count = 0 }, { ring = 1, count = 1 } }
		local order = Math.RankHabitats(cands, "Common", seeded(7))
		expect(order[1]).toEqual(2)
		expect(order[2]).toEqual(3)
		expect(order[3]).toEqual(1)
	end)
	it("ties lean to the preferred ring", function()
		local cands: { Math.Candidate } = { { ring = 3, count = 0 }, { ring = 4, count = 0 } }
		local rand = seeded(11)
		local fourFirst = 0
		for _ = 1, 2000 do
			if Math.RankHabitats(cands, "Epic", rand)[1] == 2 then
				fourFirst += 1
			end
		end
		-- weights 1.0 vs 1.8: ring 4 first about 64% of the time
		expect(fourFirst > 1100 and fourFirst < 1450).toEqual(true)
	end)
end)

describe("variety and rings", function()
	it("the species with more standing is weighted down", function()
		local k = Data.round19B.varietyK
		expect(Math.VarietyWeight(1, 0, k)).toEqual(1)
		expect(Math.VarietyWeight(1, 5, k) < Math.VarietyWeight(1, 1, k)).toEqual(true)
		expect(Math.PickWeighted({ 1, 3 }, 0.1)).toEqual(1)
		expect(Math.PickWeighted({ 1, 3 }, 0.9)).toEqual(2)
	end)
	it("Commons are densest near, farther rings are favoured for rarer tiers", function()
		expect(Math.RingWeight("Common", 1) > Math.RingWeight("Common", 3)).toEqual(true)
		expect(Math.RingWeight("Rare", 4) > Math.RingWeight("Rare", 3)).toEqual(true)
		expect(Math.RingWeight("Secret", 4)).toEqual(1)
	end)
	it("the diagnostics count distinct species per ring and the largest same-species stack", function()
		local s, m = Math.Diagnostics({
			{ species = "A", ring = 1, habitat = "h1" },
			{ species = "A", ring = 1, habitat = "h1" },
			{ species = "B", ring = 1, habitat = "h1" },
			{ species = "C", ring = 3, habitat = "h2" },
		})
		expect(s).toEqual("1:2,2:0,3:1,4:0")
		expect(m).toEqual(2)
	end)
end)

return true
