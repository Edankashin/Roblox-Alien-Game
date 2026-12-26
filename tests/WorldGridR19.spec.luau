--!strict
-- The larger Verdant ground (Round 19A, data/WorldGen1R19 from tools/blocky/worlds/world1_r19.json): it is read only under Flags.Round19A,
-- its layout agrees with its grid, its camp ground and the spawn's 60 studs are the production ground's, and its Habitats rows are whole:
-- the kinds, the minimum counts per kind, 6 to 12 points each, the points on the grid and on dry ground, 5 studs apart, in the biome the
-- kind belongs to. (The generator proves reachability, headroom and the area ratio: tools/tests/test_world_gen.py.)
local Shared = game:GetService("ReplicatedStorage").Shared
local WorldGrid = require(Shared.WorldGrid)
local Flags = require(Shared.data.Flags)
local Layouts = require(Shared.data.Layouts)
local Meadow = require(Shared.data.Meadow)
local R19 = require(Shared.data.WorldGen1R19) :: any
local Base = require(Shared.data.WorldGen1) :: any

local KINDS = { "clover", "dandelion", "bloom", "den", "ridge", "stream", "grove", "cave", "glade", "viewpoint" }
local MIN = { clover = 3, dandelion = 2, bloom = 2, den = 2, ridge = 1, stream = 2, grove = 3, cave = 2, glade = 1, viewpoint = 2 }

describe("the Round 19A selector", function()
	it("reads WorldGen1R19 only for World 1 and only with the flag on", function()
		expect(WorldGrid.ModuleName(1, true)).toEqual("WorldGen1R19")
		expect(WorldGrid.ModuleName(1, false)).toEqual("WorldGen1")
		expect(WorldGrid.ModuleName(2, true)).toEqual("WorldGen2")
		expect(WorldGrid.ModuleName(2, false)).toEqual("WorldGen2")
	end)

	it("hands out the production ground and layout while the flag is off", function()
		if Flags.Round19A then
			return -- a build with the flag on reads the larger ground by design
		end
		local grid = WorldGrid.For(1)
		assert(grid, "no grid")
		expect(grid.gen.Count).toEqual(Base.Count)
		expect(grid.gen.Habitats == nil).toEqual(true)
		expect(Layouts[1] == Meadow).toEqual(true)
		expect(Meadow.FloorSize).toEqual(400)
		expect(Meadow.FloorSize).toEqual(Base.Count * Base.Cell)
	end)

	it("gives the larger layout the grid's span (the Meadow layout's FloorSizeR19)", function()
		expect(Meadow.FloorSizeR19).toEqual(R19.Count * R19.Cell)
		expect(R19.Origin).toEqual(-(Meadow.FloorSizeR19 :: number) / 2)
		expect(R19.Count * R19.Cell > Base.Count * Base.Cell).toEqual(true)
		expect(R19.Count * R19.Cell).toEqual(560)
	end)
end)

describe("the larger ground keeps the camp and the spawn area", function()
	local old = WorldGrid.Build(Base)
	local new = WorldGrid.Build(R19)
	local function same(x: number, z: number): boolean
		return old.heights[WorldGrid.Index(old, x, z)] == new.heights[WorldGrid.Index(new, x, z)]
	end
	it("has the production heights within 60 studs of the spawn", function()
		for x = -72, 48, 4 do
			for z = -44, 76, 4 do
				if math.sqrt((x + 12) ^ 2 + (z - 16) ^ 2) <= 60 then
					expect(same(x, z)).toEqual(true)
				end
			end
		end
	end)
	it("has the production heights on the crash-site ground", function()
		for x = -52, 58, 4 do
			for z = -55, 26, 4 do
				expect(same(x, z)).toEqual(true)
			end
		end
	end)
	it("keeps the shrine ground", function()
		expect(same(0, 155)).toEqual(true)
	end)
end)

local function biomeAt(x: number, z: number): string
	for name, region in pairs(Meadow.Regions) do
		if (x - region.x) ^ 2 + (z - region.z) ^ 2 <= region.radius ^ 2 then
			return name
		end
	end
	return "Meadow"
end

describe("WorldGen1R19 Habitats", function()
	local rows = R19.Habitats :: { any }
	it("has the rows", function()
		expect(type(rows)).toEqual("table")
		expect(#rows >= 23).toEqual(true)
	end)
	it("has the three outer pockets as habitats", function()
		local ids: { [string]: boolean } = {}
		for _, h in ipairs(rows) do
			ids[h.id] = true
		end
		expect(ids.StreamBend).toEqual(true)
		expect(ids.RootDen).toEqual(true)
		expect(ids.LakeBluff).toEqual(true)
		expect(ids.SwitchbackLookout).toEqual(true)
	end)
	it("is whole and meets the minimum counts per kind", function()
		local per: { [string]: number } = {}
		local ids: { [string]: boolean } = {}
		for _, h in ipairs(rows) do
			expect(table.find(KINDS, h.kind) ~= nil).toEqual(true)
			expect(ids[h.id] == nil).toEqual(true)
			ids[h.id] = true
			expect(h.ring >= 1 and h.ring <= 4).toEqual(true)
			expect(#h.points % 2).toEqual(0)
			local n = #h.points / 2
			expect(n >= 6 and n <= 12).toEqual(true)
			per[h.kind] = (per[h.kind] or 0) + 1
		end
		for kind, want in pairs(MIN) do
			expect((per[kind] or 0) >= want).toEqual(true)
		end
	end)
	it("puts its points on dry ground of the grid, 5 studs apart, in the kind's biome", function()
		local grid = WorldGrid.Build(R19)
		for _, h in ipairs(rows) do
			local biome = biomeAt(h.x, h.z)
			if h.kind == "grove" then
				expect(biome).toEqual("Forest")
			elseif h.kind == "cave" then
				expect(biome).toEqual("Cave")
			elseif h.kind ~= "glade" then
				expect(biome).toEqual("Meadow")
			end
			for a = 1, #h.points, 2 do
				local x, z = h.points[a], h.points[a + 1]
				expect(WorldGrid.Inside(grid, x, z)).toEqual(true)
				expect(grid.water[WorldGrid.Index(grid, x, z)] == nil).toEqual(true)
				for b = a + 2, #h.points, 2 do
					local dx, dz = x - h.points[b], z - h.points[b + 1]
					expect(math.sqrt(dx * dx + dz * dz) >= 4.99).toEqual(true)
				end
			end
		end
	end)
end)

return {}
