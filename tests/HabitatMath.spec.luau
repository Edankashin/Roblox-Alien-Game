--!strict
-- Round 19A habitat-tied spawning maths, on a hand-written fixture (the real rows come from data/WorldGen1R19 Habitats).
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.HabitatMath)
local Data = require(Shared.data.HabitatSpawns)
local Species = require(Shared.data.Species)
local Behavior = require(Shared.data.Behavior)

local rows: { Math.Habitat } = {
	{ id = "CloverHollow", kind = "clover", ring = 1, x = 30, z = 0, radius = 10, points = { 30, 0, 33, 2, 28, -3, 35, 5 } },
	{ id = "FarClover", kind = "clover", ring = 2, x = 80, z = 0, radius = 10, points = { 80, 0, 82, 3 } },
	{ id = "FoxDen", kind = "den", ring = 3, x = 0, z = 60, radius = 8, points = { 0, 60, 3, 62 } },
	{ id = "HighPoint", kind = "viewpoint", ring = 4, x = 0, z = -90, radius = 6, points = { 0, -90 } },
}

describe("habitat rows", function()
	it("keeps well-formed rows and tolerates anything else", function()
		expect(#Math.Valid(rows)).toEqual(4)
		expect(#Math.Valid(nil)).toEqual(0)
		expect(#Math.Valid({ { id = "x" }, 5 })).toEqual(0)
		expect(#Math.Valid({ { id = "x", kind = "den", ring = 1, x = 0, z = 0, radius = 1, points = {} } })).toEqual(0)
	end)
	it("the accessor answers nil when the ground module is absent", function()
		expect(Math.For(999)).toEqual(nil)
	end)
end)

describe("species homes", function()
	it("every World 1 species with a locomotion row has a home, and every home names a species", function()
		for id, _ in pairs(Behavior.locomotion) do
			expect(Data.homes[id] ~= nil).toEqual(true)
		end
		for id, kinds in pairs(Data.homes) do
			expect(Species.ById[id] ~= nil).toEqual(true)
			expect(#kinds > 0).toEqual(true)
		end
	end)
	it("every tier has rings and the commons cluster while the rest stand alone", function()
		for _, tier in ipairs({ "Common", "Uncommon", "Rare", "Epic", "Legendary", "Cosmic", "Secret" }) do
			expect(#Data.tierRings[tier] > 0).toEqual(true)
		end
		expect(Math.GroupSize("Common", 0)).toEqual(2)
		expect(Math.GroupSize("Common", 0.99)).toEqual(3)
		expect(Math.GroupSize("Rare", 0.5)).toEqual(1)
		expect(Math.GroupSize("Legendary", 0.5)).toEqual(1)
	end)
end)

describe("ring choice", function()
	it("uses the tier's rings where they have the kind", function()
		expect(Math.RingsFor(rows, { "clover" }, "Common")[1]).toEqual(1)
		expect(#Math.RingsFor(rows, { "clover" }, "Common")).toEqual(2)
	end)
	it("falls back to the nearest ring that has the kind", function()
		local rare = Math.RingsFor(rows, { "clover" }, "Rare") -- clover is in rings 1 and 2, a Rare wants 3: ring 2 is nearest
		expect(#rare).toEqual(1)
		expect(rare[1]).toEqual(2)
		expect(#Math.RingsFor(rows, { "cave" }, "Common")).toEqual(0)
	end)
	it("matches kinds in rings", function()
		expect(#Math.Matching(rows, { "clover" }, { 1 })).toEqual(1)
		expect(Math.Matching(rows, { "den" }, { 3, 4 })[1].id).toEqual("FoxDen")
	end)
end)

describe("points", function()
	it("never offers a point within the spacing of a taken one, and honours the filter", function()
		local row = rows[1]
		local free = Math.FreePoints(row, { 30, 0 }, Data.minSpacingStuds, nil)
		for i = 1, #free - 1, 2 do
			local dx, dz = free[i] - 30, free[i + 1]
			expect(math.sqrt(dx * dx + dz * dz) >= Data.minSpacingStuds).toEqual(true)
		end
		expect(#Math.FreePoints(row, {}, 0.1, nil)).toEqual(8)
		expect(#Math.FreePoints(row, {}, 0.1, function(x: number, _z: number): boolean return x > 31 end)).toEqual(4)
	end)
end)

describe("the cap", function()
	it("grows with the playable area under the flag only", function()
		expect(Math.ScaledCap(80, false)).toEqual(80)
		expect(Math.ScaledCap(80, true)).toEqual(108)
	end)
end)

return true
