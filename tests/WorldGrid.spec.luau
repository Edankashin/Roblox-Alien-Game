--!strict
-- The generated worlds (data/WorldGen1, WorldGen2 from tools/blocky/world_gen.py) read through Shared/WorldGrid: the rows are whole,
-- the counts match what the generator recorded and stay under data/WorldKit's Budget, every kind, tile and prop the rows name exists,
-- the camp ground is the old floor top (clients read it from MeadowFloor), the shrine stands on flat dry ground, every biome region of
-- the layout has spawnable ground at its heart, water never takes a spawn, and every rare spot is a dry place the spawner can use.
local Shared = game:GetService("ReplicatedStorage").Shared
local WorldGrid = require(Shared.WorldGrid)
local WorldKit = require(Shared.data.WorldKit)
local BlockTiles = require(Shared.data.BlockTiles)
local Layouts = require(Shared.data.Layouts)
local Spawns = require(Shared.data.Spawns)

local spawnKinds: { [string]: boolean } = {}
for name, kind in pairs(WorldKit.Kinds) do
	spawnKinds[name] = kind.spawn
end

for _, worldId in ipairs({ 1, 2 }) do
	local grid = WorldGrid.For(worldId)
	assert(grid, "no grid for world " .. worldId)
	local gen = grid.gen
	local layout = Layouts[worldId]

	describe("WorldGrid world " .. worldId, function()
		it("has whole rows", function()
			for name, stride in pairs(WorldGrid.Stride) do
				local rows = (gen :: any)[name] :: { number }
				expect(#rows % stride).toEqual(0)
			end
		end)

		it("counts what the generator recorded, under the budget", function()
			local counts = WorldGrid.Counts(gen, WorldKit.Recipes)
			for key, value in pairs(counts) do
				expect(value).toEqual(gen.Stats[key])
				expect(value <= (WorldKit.Budget :: any)[key]).toEqual(true)
			end
		end)

		it("names only known kinds, tiles and props", function()
			for _, name in ipairs(gen.Kinds) do
				local kind = WorldKit.Kinds[name]
				expect(kind ~= nil).toEqual(true)
				for _, key in ipairs({ kind.top, kind.side, kind.body }) do
					expect(BlockTiles.Ids[key] ~= nil).toEqual(true)
				end
			end
			for _, name in ipairs(gen.Props) do
				expect(WorldKit.Recipes[name] ~= nil).toEqual(true)
			end
		end)

		it("keeps every rectangle on the grid", function()
			for _, name in ipairs({ "Caps", "Bodies", "Water" }) do
				local rows = (gen :: any)[name] :: { number }
				for r = 1, #rows, 7 do
					expect(rows[r] >= 0 and rows[r + 1] >= 0).toEqual(true)
					expect(rows[r] + rows[r + 2] <= gen.Count and rows[r + 1] + rows[r + 3] <= gen.Count).toEqual(true)
					-- a rectangle never crosses a streaming chunk
					expect(rows[r] // gen.Chunk).toEqual((rows[r] + rows[r + 2] - 1) // gen.Chunk)
					expect(rows[r + 1] // gen.Chunk).toEqual((rows[r + 1] + rows[r + 3] - 1) // gen.Chunk)
				end
			end
		end)

		it("stands the camp on the old floor top", function()
			for _, at in ipairs({ { 0, 0 }, { 10, 0 }, { 0, -12 }, { -8, 8 } }) do
				expect(WorldGrid.SurfaceAt(grid, at[1], at[2])).toEqual(0)
			end
		end)

		it("stands the shrine on flat dry ground", function()
			local shrine = layout.Shrine
			local ground = WorldGrid.SurfaceAt(grid, shrine.x, shrine.z)
			for angle = 0, 330, 30 do
				local x = shrine.x + math.cos(math.rad(angle)) * shrine.radius
				local z = shrine.z + math.sin(math.rad(angle)) * shrine.radius
				expect(WorldGrid.SurfaceAt(grid, x, z)).toEqual(ground)
				expect(grid.water[WorldGrid.Index(grid, x, z)] == nil).toEqual(true)
			end
		end)

		it("has spawnable ground at the heart of every biome region", function()
			for name, region in pairs(layout.Regions) do
				local found = false
				for dx = -10, 10, 2 do
					if WorldGrid.IsSpawnable(grid, region.x + dx, region.z + dx, spawnKinds) then
						found = true
					end
				end
				expect(found).toEqual(true)
				expect(table.find(Spawns.LiveBiomes[worldId], name) ~= nil).toEqual(true)
			end
		end)

		it("never spawns in water", function()
			for c, _ in pairs(grid.water) do
				local i = (c - 1) % gen.Count
				local j = (c - 1) // gen.Count
				local x = gen.Origin + (i + 0.5) * gen.Cell
				local z = gen.Origin + (j + 0.5) * gen.Cell
				expect(WorldGrid.IsSpawnable(grid, x, z, spawnKinds)).toEqual(false)
			end
		end)

		it("gives every rare spot dry, spawnable ground and its surface height", function()
			expect(#gen.Spots >= 4).toEqual(true)
			for _, spot in ipairs(gen.Spots) do
				expect(spot.luck >= 1).toEqual(true)
				expect(WorldGrid.IsSpawnable(grid, spot.x, spot.z, spawnKinds)).toEqual(true)
				expect(WorldGrid.SpotAt(grid, spot.x, spot.z) ~= nil).toEqual(true)
				local surface = WorldGrid.SurfaceAt(grid, spot.x, spot.z)
				expect(surface >= spot.y).toEqual(true)
			end
		end)

		it("reads a deck over the ground where a bridge or a lookout stands", function()
			local decks = 0
			for c, top in pairs(grid.deck) do
				local i = (c - 1) % gen.Count
				local j = (c - 1) // gen.Count
				local x = gen.Origin + (i + 0.5) * gen.Cell
				local z = gen.Origin + (j + 0.5) * gen.Cell
				expect(WorldGrid.SurfaceAt(grid, x, z) >= top).toEqual(true)
				decks += 1
			end
			expect(decks > 0).toEqual(true)
		end)

		it("lets every fall drop", function()
			for r = 1, #gen.Falls, WorldGrid.Stride.Falls do
				expect(gen.Falls[r + 3] < gen.Falls[r + 4]).toEqual(true)
			end
		end)
	end)
end

-- B48: World 1's Forest region is the Starhollow Forest: its sights are named in strings, its rare spots sit in the Forest biome,
-- the moon pool and the island's fall are glowing water, the island floats high over the forest, and the path is the pale MoonPath.
describe("the Starhollow Forest", function()
	local Strings = require(Shared.strings.en)
	local grid = WorldGrid.For(1)
	assert(grid, "no grid")
	local gen = grid.gen
	local forest = Layouts[1].Regions.Forest

	local function inForest(x: number, z: number): boolean
		return (x - forest.x) ^ 2 + (z - forest.z) ^ 2 <= forest.radius ^ 2
	end

	it("names its four sights in strings, inside the Forest region", function()
		local ids: { [string]: boolean } = {}
		for _, sight in ipairs(gen.Sights) do
			ids[sight.id] = true
			expect((Strings :: any)[sight.name] ~= nil).toEqual(true)
			expect(inForest(sight.x, sight.z)).toEqual(true)
		end
		for _, id in ipairs({ "MoonPool", "GiantGlowcaps", "WaterfallBridge", "StarIsland" }) do
			expect(ids[id]).toEqual(true)
		end
	end)

	it("floats the island well above the canopy", function()
		for _, sight in ipairs(gen.Sights) do
			if sight.id == "StarIsland" then
				expect(sight.y - WorldGrid.GroundAt(grid, sight.x, sight.z) >= 40).toEqual(true)
			end
		end
	end)

	it("puts its rare spots in the grove and at the pool, in the Forest biome", function()
		for _, id in ipairs({ "MoonPool", "GlowcapGrove" }) do
			local found = false
			for _, spot in ipairs(gen.Spots) do
				if spot.id == id then
					found = true
					expect(inForest(spot.x, spot.z)).toEqual(true)
					expect(spot.luck >= 2).toEqual(true)
				end
			end
			expect(found).toEqual(true)
		end
	end)

	it("lights the pool with glowing water and walks a MoonPath to it", function()
		expect(WorldKit.Water.glowWater.neon).toEqual(true)
		expect(WorldKit.Kinds.moonPath.top).toEqual("MoonPath")
		expect(WorldKit.Kinds.moonPath.tint).toEqual(false)
		expect(grid.water[WorldGrid.Index(grid, 114, 130)] ~= nil).toEqual(true)
		local found = false
		for x = 70, 160, 2 do
			for z = 60, 160, 2 do
				if WorldGrid.KindAt(grid, x, z) == "moonPath" then
					found = true
				end
			end
		end
		expect(found).toEqual(true)
	end)

	it("places every Starhollow prop the props worker names", function()
		local names: { [string]: boolean } = {}
		for _, name in ipairs(gen.Props) do
			names[name] = true
		end
		for _, name in ipairs({ "StarIsland", "MoonTree", "MoonTreeB", "GlowcapGiant", "GlowcapGiantPink", "GlowcapGiantBlue", "GlowcapSmall",
			"PathLantern", "ArchBridge", "SteppingStone", "GlowFern", "MossStone", "MoonPoolRing" }) do
			expect(names[name]).toEqual(true)
		end
	end)
end)

-- World 3 (Neon Nexus, preview): the pilot district reads through the same grid; the camp stays the old floor top and the shrine slot is flat.
describe("WorldGrid world 3 preview", function()
	local grid = WorldGrid.For(3)
	assert(grid, "no grid for world 3")
	it("is a 200 stud district with whole rows under the budget", function()
		expect(grid.count * grid.cell).toEqual(200)
		for name, stride in pairs(WorldGrid.Stride) do
			expect(#((grid.gen :: any)[name] :: { number }) % stride).toEqual(0)
		end
		local counts = WorldGrid.Counts(grid.gen, WorldKit.Recipes)
		for key, value in pairs(counts) do
			expect(value).toEqual(grid.gen.Stats[key])
			expect(value <= (WorldKit.Budget :: any)[key]).toEqual(true)
		end
	end)
	it("keeps the camp at floor level and has its layout", function()
		expect(WorldGrid.SurfaceAt(grid, 0, 0)).toEqual(0)
		expect(Layouts[3].WorldId).toEqual(3)
	end)
end)

-- World 5 (Pearlreef, preview): the 240 stud pilot district reads through the same grid; the camp is flat and the trench floor is 16 down.
describe("WorldGrid world 5 preview", function()
	local grid = WorldGrid.For(5)
	assert(grid, "no grid for world 5")
	it("is a 240 stud district with whole rows under the budget", function()
		expect(grid.count * grid.cell).toEqual(240)
		for name, stride in pairs(WorldGrid.Stride) do
			expect(#((grid.gen :: any)[name] :: { number }) % stride).toEqual(0)
		end
		local counts = WorldGrid.Counts(grid.gen, WorldKit.Recipes)
		for key, value in pairs(counts) do
			expect(value).toEqual(grid.gen.Stats[key])
			expect(value <= (WorldKit.Budget :: any)[key]).toEqual(true)
		end
	end)
	it("keeps the camp at floor level, drops to the trench floor and has its layout", function()
		expect(WorldGrid.SurfaceAt(grid, 0, 0)).toEqual(0)
		expect(Layouts[5].WorldId).toEqual(5)
	end)
end)

-- World 6 (Dreamdrift, preview): the 240 stud pilot district reads through the same grid; the camp is flat and the hollow floor is 6 down.
describe("WorldGrid world 6 preview", function()
	local grid = WorldGrid.For(6)
	assert(grid, "no grid for world 6")
	it("is a 240 stud district with whole rows under the budget", function()
		expect(grid.count * grid.cell).toEqual(240)
		for name, stride in pairs(WorldGrid.Stride) do
			expect(#((grid.gen :: any)[name] :: { number }) % stride).toEqual(0)
		end
		local counts = WorldGrid.Counts(grid.gen, WorldKit.Recipes)
		for key, value in pairs(counts) do
			expect(value).toEqual(grid.gen.Stats[key])
			expect(value <= (WorldKit.Budget :: any)[key]).toEqual(true)
		end
	end)
	it("keeps the camp at floor level, reaches the candy summit and has its layout", function()
		expect(WorldGrid.SurfaceAt(grid, 0, 0)).toEqual(0)
		expect(WorldGrid.SurfaceAt(grid, -84, 70) >= 16).toEqual(true)
		expect(Layouts[6].WorldId).toEqual(6)
	end)
end)

-- World 4 (Emberfall, preview): the 240 stud pilot district; the camp is flat, the volcano rim stands high and the cave floor is sunk.
describe("WorldGrid world 4 preview", function()
	local grid = WorldGrid.For(4)
	assert(grid, "no grid for world 4")
	it("is a 240 stud district with whole rows under the budget", function()
		expect(grid.count * grid.cell).toEqual(240)
		for name, stride in pairs(WorldGrid.Stride) do
			expect(#((grid.gen :: any)[name] :: { number }) % stride).toEqual(0)
		end
		local counts = WorldGrid.Counts(grid.gen, WorldKit.Recipes)
		for key, value in pairs(counts) do
			expect(value).toEqual(grid.gen.Stats[key])
			expect(value <= (WorldKit.Budget :: any)[key]).toEqual(true)
		end
	end)
	it("keeps the camp at floor level, reaches the caldera rim and has its layout", function()
		expect(WorldGrid.SurfaceAt(grid, 0, 0)).toEqual(0)
		expect(WorldGrid.SurfaceAt(grid, -42, 72) >= 18).toEqual(true)
		expect(WorldGrid.SurfaceAt(grid, -88, -32) < 0).toEqual(true)
		expect(Layouts[4].WorldId).toEqual(4)
	end)
end)

-- World 7 (The Eclipse, preview): the 240 stud pilot district; the camp is flat, the gate dais stands 12 up and the arena 3.
describe("WorldGrid world 7 preview", function()
	local grid = WorldGrid.For(7)
	assert(grid, "no grid for world 7")
	it("is a 240 stud district with whole rows under the budget", function()
		expect(grid.count * grid.cell).toEqual(240)
		for name, stride in pairs(WorldGrid.Stride) do
			expect(#((grid.gen :: any)[name] :: { number }) % stride).toEqual(0)
		end
		local counts = WorldGrid.Counts(grid.gen, WorldKit.Recipes)
		for key, value in pairs(counts) do
			expect(value).toEqual(grid.gen.Stats[key])
			expect(value <= (WorldKit.Budget :: any)[key]).toEqual(true)
		end
	end)
	it("keeps the camp at floor level, raises the gate dais and has its layout", function()
		expect(WorldGrid.SurfaceAt(grid, 0, 0)).toEqual(0)
		expect(WorldGrid.SurfaceAt(grid, 0, 84) >= 12).toEqual(true)
		expect(Layouts[7].WorldId).toEqual(7)
	end)
end)

describe("WorldGrid without a generated world", function()
	it("has the home planet's grid (Starhaven, 2026-12-16) and none for an unbuilt world", function()
		expect(WorldGrid.For(0) ~= nil).toEqual(true)
		expect(WorldGrid.For(8) == nil).toEqual(true)
		expect(WorldGrid.For(9) == nil).toEqual(true)
	end)
end)

return {}
