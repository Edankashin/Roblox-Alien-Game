--!strict
-- Shared/ShipArtMath and data/ShipArt: the three Part-ship prototypes are valid, match their world's module list and reveal in steps.
local Shared = game:GetService("ReplicatedStorage").Shared
local Math = require(Shared.ShipArtMath)
local Data = require(Shared.data.ShipArt)
local Modules = require(Shared.data.Modules)
local Flags = require(Shared.data.Flags)

local function moduleIds(world: number): { string }
	local ids: { string } = {}
	for _, def in ipairs(Modules.Worlds[world]) do
		table.insert(ids, def.id)
	end
	return ids
end

local function joined(list: { string }): string
	return table.concat(list, "; ")
end

describe("ShipArt flag", function()
	it("is off by default", function()
		expect(Flags.ShipArt).toEqual(false)
	end)
end)

for _, name in ipairs(Data.Names) do
	describe("ShipArt " .. name, function()
		local ship = Data.Ships[name]
		it("passes every validation", function()
			expect(joined(Math.Validate(ship, moduleIds(ship.world)))).toEqual("")
		end)
		it("shows more pieces with every module and all of them at the end", function()
			local last = -1
			for n = 0, #ship.steps do
				local count = #Math.VisibleIndices(ship, n)
				expect(count > last or n == 0).toEqual(true)
				last = count
			end
			expect(last).toEqual(#ship.pieces)
		end)
		it("a step adds only its own pieces and removing it takes them back", function()
			for n = 1, #ship.steps do
				local added, removed = Math.Delta(ship, n - 1, n)
				expect(#removed).toEqual(0)
				for _, index in ipairs(added) do
					expect(ship.pieces[index].module).toEqual(n)
				end
				local back, gone = Math.Delta(ship, n, n - 1)
				expect(#back).toEqual(0)
				expect(#gone).toEqual(#added)
			end
		end)
		it("keeps the pad on the ground and out of the step count", function()
			expect(#ship.pad > 0).toEqual(true)
			expect(Math.PartCount(ship, 0)).toEqual(#ship.pad + #Math.VisibleIndices(ship, 0))
			expect(Math.PartCount(ship, nil)).toEqual(#ship.pad + #ship.pieces)
		end)
	end)
end

describe("ShipArtMath", function()
	it("the world of each ship has the steps it names", function()
		expect(#Data.Ships.SproutHopper.steps).toEqual(5)
		expect(#Data.Ships.Icebreaker.steps).toEqual(5)
		expect(#Data.Ships.HaloSkiff.steps).toEqual(6)
	end)
	it("rotates a box by 90 degrees about Z", function()
		local box = Math.PieceBox({ module = 0, shape = "Block", size = { 4, 2, 1 }, offset = { 0, 5, 0 }, rotation = { 0, 0, 90 }, color = "#000000", material = "Neon" })
		expect(math.floor(box.max[2] - box.min[2] + 0.5)).toEqual(4)
		expect(math.floor(box.max[1] - box.min[1] + 0.5)).toEqual(2)
	end)
	it("catches a piece under the ground and a module that reveals nothing", function()
		local ship = {
			name = "Bad",
			display = "Bad",
			world = 1,
			pad = {},
			pieces = { { module = 1, shape = "Block", size = { 1, 1, 1 }, offset = { 0, 0, 0 }, rotation = { 0, 0, 0 }, color = "#FFFFFF", material = "Neon" } },
			decalAnchors = {},
			steps = { { module = 1, moduleId = "A", group = "x" } },
		}
		local text = joined(Math.Validate(ship, { "A", "B" }))
		expect(string.find(text, "intersects the ground", 1, true) ~= nil).toEqual(true)
		expect(string.find(text, "reveals no piece", 1, true) ~= nil).toEqual(true)
		expect(string.find(text, "no decal anchors", 1, true) ~= nil).toEqual(true)
	end)
end)

return {}
